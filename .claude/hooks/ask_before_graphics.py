"""Before Claude changes a graphic that is already on main, asks the owner and shows the rule. New graphics pass.
Gets the tool call as JSON on stdin (a PreToolUse hook, see ../settings.json). Can't see what a script outside tools/assets/ writes.
"""
import json
import re
import subprocess
import sys

FOLDER = "assets/art/"
RULE = "Graphics rule: change only the ones the owner named, by hand at their real size, never in bulk, and leave the rest as they are."
WRITES = r"\b(?:cp|mv|rm|tee|truncate|sed\s+-i|magick|convert|git\s+(?:checkout|restore|rm|mv)|Remove-Item|Move-Item|Copy-Item|Set-Content|Out-File)\b[^;&|\n]*"
PATH = r"assets[/\\]+art\b[^\s'\"`;,)]*"


def is_on_main(path): return subprocess.run(["git", "cat-file", "-e", "main:" + path], capture_output=True).returncode == 0


def is_old(path):
    path = path.replace("\\", "/").rstrip("/")
    return bool(re.search(r"[*?%{$\[]", path)) or is_on_main(path)  # A pattern may mean any


def changed(call):
    given = call.get("tool_input", {})
    if "file_path" in given:
        path = given["file_path"].replace("\\", "/")
        return [path[path.index(FOLDER):]] if FOLDER in path and is_old(path[path.index(FOLDER):]) else []
    command = given.get("command", "")
    found = [path for part in re.findall(WRITES, command) for path in re.findall(PATH, part)]
    found += re.findall(r">\s*['\"]?(" + PATH + ")", command)
    found += [path for part in re.findall(r"\.save\(([^\n]*)", command) for path in re.findall(PATH, part)]
    found = [path for path in found if is_old(path)]
    if re.search(PATH, command) and re.search(r"\.save\(\s*(?!sys\.argv)\w+\s*[,)]", command): found.append("a picture it saves")
    scripts = re.findall(r"python\S*\s+(?:-\S+\s+)*['\"]?(?:\S*/)?(tools[/\\]assets[/\\][\w/\\]+\.py)", command)
    return found + [script for script in scripts if is_on_main(script.replace("\\", "/"))]


found = changed(json.load(sys.stdin))
if found:
    reason = "%s This would change: %s" % (RULE, ", ".join(dict.fromkeys(found)))
    print(json.dumps({"hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": "ask", "permissionDecisionReason": reason}}))
