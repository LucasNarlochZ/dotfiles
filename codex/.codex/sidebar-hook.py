import json
import os
from pathlib import Path
import subprocess
import sys

payload = sys.stdin.read()
data = json.loads(payload)
cwd = data.get("cwd")
if not cwd:
    sys.exit(0)
cwd = Path(cwd).resolve()
result = subprocess.run(
    ["tmux", "list-panes", "-a", "-F",
     "#{pane_id}\t#{pane_current_command}\t#{pane_current_path}"],
    capture_output=True, text=True, check=True,
)
matches = []
for line in result.stdout.splitlines():
    pane, command, directory = line.split("\t", 2)
    if command == "codex" and Path(directory).resolve() == cwd:
        matches.append(pane)
if len(matches) != 1:
    sys.exit(0)
env = dict(os.environ, TMUX_PANE=matches[0])
subprocess.run(
    ["bash", str(Path.home() / ".tmux/plugins/tmux-agent-sidebar/hook.sh"),
     "codex", sys.argv[1]],
    input=payload, text=True, env=env, check=True,
)
