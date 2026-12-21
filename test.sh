#!/usr/bin/env bash
# Checks that every skill and agent is well formed and that both install modes work.
# Installs only into a temp folder; never touches the real home directory.
set -euo pipefail
cd "$(dirname "$0")"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
fail() { echo "FAIL: $*" >&2; exit 1; }

for s in skills/*/; do
  n="$(basename "$s")"
  grep -qx "name: $n" "$s/SKILL.md" || fail "$n: SKILL.md is missing or its name is not '$n'"
  [ -f "$s/agents/openai.yaml" ] || fail "$n: agents/openai.yaml is missing"
  grep -qF "\`$n\`" README.md || fail "$n: not listed in README.md"
done

for a in agents/*/; do
  n="$(basename "$a")"
  grep -qx "name: $n" "$a/$n.md" || fail "$n: $n.md is missing or its name is not '$n'"
  python3 - "$a/$n.toml" "$n" <<'EOF' || fail "$n: $n.toml is invalid"
import sys, tomllib
t = tomllib.load(open(sys.argv[1], "rb"))
assert t["name"] == sys.argv[2] and t["description"] and t["developer_instructions"]
EOF
  grep -qF "\`$n\`" README.md || fail "$n: not listed in README.md"
done

# the demo briefing must be the current template with only its data block filled in
python3 - <<'EOF' || fail "docs/briefings/installer.html is out of date: copy skills/cto-gone-fishing/template.html over it and put its JSON block back"
import json, re
block = re.compile(r'(<script type="application/json" id="briefing">\n).*?(</script>)', re.S)
demo = open("docs/briefings/installer.html").read()
json.loads(block.search(demo).group(0).split("\n", 1)[1].rsplit("</script>", 1)[0])
assert block.sub(r"\1{}\n\2", demo) == open("skills/cto-gone-fishing/template.html").read()
EOF

# per-project install: real copies
"$BASH" ./install.sh --project "$tmp" >/dev/null
for s in skills/*/; do
  n="$(basename "$s")"
  [ -f "$tmp/.claude/skills/$n/SKILL.md" ] && [ -f "$tmp/.agents/skills/$n/SKILL.md" ] || fail "project install: skill $n"
done
for a in agents/*/; do
  n="$(basename "$a")"
  [ -f "$tmp/.claude/agents/$n.md" ] && [ -f "$tmp/.codex/agents/$n.toml" ] || fail "project install: agent $n"
done
if "$BASH" ./install.sh --project "$tmp" no-such-name >/dev/null 2>&1; then fail "unknown name was accepted"; fi

# machine-wide install into a fake home: symlinks, and an existing file is backed up
mkdir -p "$tmp/home/.claude"; echo mine > "$tmp/home/.claude/CLAUDE.md"
# Simulate a previous installation with linked Codex roles.
mkdir -p "$tmp/home/.codex/agents"
for a in agents/*/; do
  n="$(basename "$a")"
  ln -s "$PWD/$a$n.toml" "$tmp/home/.codex/agents/$n.toml"
done
HOME="$tmp/home" "$BASH" ./install.sh >/dev/null
for s in skills/*/; do
  n="$(basename "$s")"
  [ -L "$tmp/home/.claude/skills/$n" ] && [ -L "$tmp/home/.agents/skills/$n" ] || fail "global install: skill $n"
done
for a in agents/*/; do
  n="$(basename "$a")"
  [ -L "$tmp/home/.claude/agents/$n.md" ] || fail "global install: Claude agent $n"
  role="$tmp/home/.codex/agents/$n.toml"
  if [ -L "$role" ] || ! cmp -s "$a$n.toml" "$role"; then
    fail "global install: Codex agent $n must be a copy"
  fi
done
[ -L "$tmp/home/.claude/CLAUDE.md" ] || fail "global install: CLAUDE.md not linked"
grep -rqx mine "$tmp/home/.ai-room-backups" || fail "global install: existing CLAUDE.md was not backed up"

echo "OK"
