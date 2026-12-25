"""Runs test suites and drawn dungeons at the same time, headless, and prints only results and failures.
Usage: python debug/run_tests.py [what ...] [--seeds=1,2,3]
  without what: every suite and every dungeon, but not archipelago
  smoke             a suite, or multiworld
  spell:mana        only its tests with "mana" in their name
  dungeons          every drawn dungeon
  dungeon:swamp     one, by part of its file name
  archipelago       builds and installs the apworld, then its plans, options, parity with the game and a real server
  --seeds           plays the solutions of dungeons with other chances; they should all work
GODOT in the environment names another Godot. Full output goes to the folder printed at the end."""
import glob
import os
import re
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

GODOT = os.environ.get("GODOT", "C:/Program Files (x86)/Steam/steamapps/common/Godot Engine/godot.windows.opt.tools.64.exe")
AT_ONCE = max(2, min(8, (os.cpu_count() or 4) - 2))
SECONDS = 400
LOGS = os.path.join(tempfile.gettempdir(), "eclipse_tests", os.path.basename(os.getcwd())) # Worktrees may test at the same time
SUITES = {os.path.basename(file)[:-8]: file for file in sorted(glob.glob("debug/tests/*_test.gd"))}
SUITES["multiworld"] = "archipelago_multiworld/tests/multiworld_test.gd"
MULTIWORLD = "archipelago_multiworld/"
ARCHIPELAGO = {
    "plan": [sys.executable, MULTIWORLD + "tests/plan_test.py"],
    "options": [sys.executable, MULTIWORLD + "tests/options_test.py"],
    "parity": [sys.executable, MULTIWORLD + "tests/parity_test.py", GODOT],
    "live": [sys.executable, MULTIWORLD + "tests/live_test.py", GODOT],
    "web_socket": [GODOT, "--headless", "--path", ".", "-s", MULTIWORLD + "tests/web_socket_test.gd"],
}
DUNGEONS = [os.path.basename(file)[:-5] for file in sorted(glob.glob("world/generator/maps/*/*.json"))]


def jobs_for(what, seeds):
    name, _, part = what.partition(":")
    if name in ("dungeon", "dungeons"):
        found = [dungeon for dungeon in DUNGEONS if part in dungeon]
        if not found: sys.exit("No dungeon " + part)
        if not seeds: return [(dungeon, SUITES["dungeon"], ["--dungeon=" + dungeon]) for dungeon in found]
        return [("%s seed %s" % (dungeon, seed), SUITES["dungeon"], ["--dungeon=" + dungeon, "--only=solved", "--seed=" + seed]) for dungeon in found for seed in seeds]
    if name not in SUITES: sys.exit("No suite %s. There are: %s" % (name, ", ".join(SUITES)))
    return [(what, SUITES[name], ["--only=" + part] if part else [])]


def run(job):
    name, file, options = job
    log = os.path.join(LOGS, re.sub(r"\W+", "_", name) + ".log")
    with open(log, "w", encoding="utf8") as output:
        try:
            code = subprocess.run([GODOT, "--headless", "--fixed-fps", "60", "--path", ".", "-s", file, "--", *options], stdout=output, stderr=subprocess.STDOUT, timeout=SECONDS).returncode
        except subprocess.TimeoutExpired: code = "timeout"
    lines = open(log, encoding="utf8", errors="replace").read().splitlines()
    result = next((line for line in reversed(lines) if re.match(r"\d+ tests, ", line)), "no result")
    problems = list(dict.fromkeys(line[:300] for line in lines if re.search(r"FAILED|SCRIPT ERROR|Parse Error", line)))
    is_good = code == 0 and result.endswith(" 0 failures") and not result.startswith("0 ") and not problems
    print("%s %s: %s%s" % ("ok  " if is_good else "FAIL", name, result, "" if code == 0 else " (exit %s)" % code), *problems[:12], sep="\n     ", flush=True)
    return is_good


# These say by their exit code whether they passed
def run_archipelago():
    build = subprocess.run([sys.executable, MULTIWORLD + "build_apworld.py", "--install"], capture_output=True, text=True)
    if build.returncode:
        print("FAIL build_apworld:", (build.stdout + build.stderr)[-1500:])
        return [False]

    def check(name):
        log = os.path.join(LOGS, "archipelago_" + name + ".log")
        with open(log, "w", encoding="utf8") as output:
            try: code = subprocess.run(ARCHIPELAGO[name], stdout=output, stderr=subprocess.STDOUT, timeout=SECONDS).returncode
            except subprocess.TimeoutExpired: code = "timeout"
        print("ok   archipelago " + name if code == 0 else "FAIL archipelago %s (exit %s):\n%s" % (name, code, open(log, encoding="utf8", errors="replace").read()[-1500:]), flush=True)
        return code == 0

    with ThreadPoolExecutor(len(ARCHIPELAGO)) as pool: return list(pool.map(check, ARCHIPELAGO))


def main():
    if "--help" in sys.argv: sys.exit(__doc__)
    seeds = next((word[8:].split(",") for word in sys.argv if word.startswith("--seeds=")), [])
    wanted = [word for word in sys.argv[1:] if not word.startswith("--")] or [name for name in SUITES if name != "dungeon"] + ["dungeons"]
    os.makedirs(LOGS, exist_ok=True)
    has_archipelago = "archipelago" in wanted
    wanted = [what for what in wanted if what != "archipelago"]
    with ThreadPoolExecutor(AT_ONCE) as pool: results = list(pool.map(run, [job for what in wanted for job in jobs_for(what, seeds)]))
    if has_archipelago: results += run_archipelago()
    print("%d of %d passed. Logs: %s" % (sum(results), len(results), LOGS))
    sys.exit(0 if all(results) else 1)


main()
