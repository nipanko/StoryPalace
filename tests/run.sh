#!/bin/sh
# Runs a check on throwaway data, never on your real palaces. Fails on a failed check, any script error, or no result.
#   sh tests/run.sh                 the whole app, no window
#   sh tests/run.sh res://tests/x.gd  one test script (extends SceneTree)
G="${GODOT:-D:/Claude/Godot/Engine/Godot_v4.7.2-stable_win64_console.exe}"
cd "$(dirname "$0")/.." || exit 1
T="$(mktemp -d)"; export APPDATA="$(cygpath -m "$T" 2>/dev/null || echo "$T")" XDG_DATA_HOME="$T"
if [ -n "$1" ]; then "$G" --headless --path . -s "$1" > "$T/log" 2>&1; else "$G" --headless --path . -- --shots=none > "$T/log" 2>&1; fi
code=$?
grep -E "^(PASS|FAIL)|SCRIPT ERROR|Parse Error|^ +at: .*res://|self-check" "$T/log"
grep -qE "SCRIPT ERROR|Parse Error|^FAIL" "$T/log" && code=1
grep -q "^PASS" "$T/log" || code=1
rm -rf "$T"; [ $code = 0 ] && echo "OK" || echo "FAILED"; exit $code
