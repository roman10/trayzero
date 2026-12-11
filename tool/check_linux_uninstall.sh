#!/usr/bin/env bash
# Removes the installed package while an AI assistant uses Trayzero in the
# background, and checks that nothing is left running (ADR 0023). For CI: it
# needs sudo, an X display and a session bus, and uses a throwaway home.
set -euo pipefail

home=$(mktemp -d)
trap 'rm -rf "$home"' EXIT
export HOME=$home XDG_RUNTIME_DIR=$home/run
unset XDG_DATA_HOME
mkdir -m 700 "$XDG_RUNTIME_DIR"
mkdir -p "$home/.local/share/app.cleartray"
touch "$home/.local/share/app.cleartray/assistants-enabled"

# Holds the helper's input open, as a client does.
mkfifo "$home/in"
/opt/trayzero/trayzero-mcp < "$home/in" > "$home/out" &
exec 3> "$home/in"
echo '{"jsonrpc":"2.0","id":1,"method":"ping"}' >&3
for _ in $(seq 150); do
  [ -s "$home/out" ] && break
  sleep 0.1
done
grep -q '"id":1' "$home/out"
pgrep -f '^/opt/trayzero/trayzero --assistant-background' > /dev/null

sudo dpkg --remove trayzero
for _ in $(seq 50); do
  pgrep -f '^/opt/trayzero/' > /dev/null || break
  sleep 0.1
done
if pgrep -af '^/opt/trayzero/'; then
  echo 'Trayzero is still running after it was removed.' >&2
  exit 1
fi
test ! -e /opt/trayzero
echo 'Nothing is left running.'
