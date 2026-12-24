"""Plays every kind of world against a real local server: generates, hosts, and runs multiworld_test.gd.

Usage: python live_test.py <Godot executable> [screenshot folder]. Needs the apworld installed (build_apworld.py --install).

RANDOM generation: a test of it.
"""
import socket
import subprocess
import sys
import tempfile
import time
from pathlib import Path

ARCHIPELAGO = Path("C:/ProgramData/Archipelago")
PROJECT = Path(__file__).resolve().parents[2]
YAML = """name: Pre
game: Eclipse
Eclipse:
  premade_world: placeholder
---
name: Old
game: Eclipse
Eclipse:
  premade_world: old_kingdom
---
name: Gen
game: Eclipse
Eclipse:
  world_type: generated
"""


def main():
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as folder:
        (Path(folder) / "players").mkdir()
        (Path(folder) / "players/all.yaml").write_text(YAML, encoding="utf-8")
        made = subprocess.run([ARCHIPELAGO / "ArchipelagoGenerate.exe", "--player_files_path", Path(folder) / "players",
                               "--outputpath", folder], stdin=subprocess.DEVNULL, capture_output=True, text=True)
        seeds = list(Path(folder).glob("AP_*.zip"))
        if not seeds:
            sys.exit(made.stdout[-3000:] + made.stderr[-3000:])
        with socket.socket() as free:
            free.bind(("127.0.0.1", 0))
            port = free.getsockname()[1]
        log = open(Path(folder) / "server.log", "w+", encoding="utf-8", errors="replace")  # A pipe would fill up and block it
        server = subprocess.Popen([ARCHIPELAGO / "ArchipelagoServer.exe", seeds[0], "--host", "localhost", "--port", str(port),
                                   "--disable_save"], stdin=subprocess.PIPE, stdout=log, stderr=subprocess.STDOUT, text=True)
        try:
            for _ in range(60):
                time.sleep(1)
                with socket.socket() as probe:
                    if probe.connect_ex(("127.0.0.1", port)) == 0:
                        break
            shots = [f"--shots={sys.argv[2]}"] if len(sys.argv) > 2 else []
            mode = [] if shots else ["--headless"]
            result = subprocess.run([sys.argv[1], *mode, "--path", PROJECT, "-s", "archipelago_multiworld/tests/multiworld_test.gd",
                                     "--", "--only=live", f"--server=localhost:{port}", *shots],
                                    stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=180)
            print(result.stdout[-3000:], result.stderr[-3000:])
        finally:
            server.kill()
            server.wait()
            log.seek(0)
            server_log = log.read()
            print(server_log[-2500:])
            log.close()
        # A script error ends a test early, without counting as a failure
        passed = "1 tests, 0 failures" in result.stdout and "SCRIPT ERROR" not in result.stderr
        if "does not support compressed" in server_log:
            print("The server says connections are not compressed")
            passed = False
        print("PASSED" if passed else f"FAILED, exit code {result.returncode}")
        sys.exit(0 if passed else 1)


if __name__ == "__main__":
    main()
