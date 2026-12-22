#!/bin/bash
# Runs install.sh against a throwaway HOME with no claude/herdr/uv on PATH.
set -euo pipefail
cd "$(dirname "$0")"
export HOME; HOME="$(mktemp -d "${TMPDIR:-/tmp}/claude-setup.XXXXXX")"
trap 'rm -rf "$HOME"' EXIT
export PATH=/usr/bin:/bin

# every skill has a licence entry, and skillOverrides names only real skills
for d in skills/*/; do
  grep -qF "\`$(basename "$d")\`" THIRD_PARTY_NOTICES.md || { echo "THIRD_PARTY_NOTICES.md is missing $d"; exit 1; }
done
while read -r skill; do
  [ -d "skills/$skill" ] || { echo "skillOverrides names a missing skill: $skill"; exit 1; }
done < <(jq -r '.skillOverrides | keys[]' claude/settings.json)

mkdir -p "$HOME/.claude/skills/grilling"
echo '{"localOnly":1,"effortLevel":"low"}' > "$HOME/.claude/settings.json"
echo mine > "$HOME/.claude/CLAUDE.md"
echo old > "$HOME/.claude/skills/grilling/SKILL.md"

./install.sh >/dev/null
jq -e '.localOnly == 1 and .effortLevel == "high"' "$HOME/.claude/settings.json" >/dev/null
grep -qx mine "$HOME"/.claude/backups/*/.claude/CLAUDE.md
grep -qx old "$HOME"/.claude/backups/*/.claude/skills/grilling/SKILL.md
diff -r skills "$HOME/.claude/skills"

sleep 1; ./install.sh >/dev/null   # re-run changes nothing
[ "$(find "$HOME/.claude/backups" -mindepth 1 -maxdepth 1 | wc -l)" -eq 1 ]
[ "$(grep -c claude.zsh "$HOME/.zshrc")" -eq 1 ]
zsh -fc 'source "$HOME/.zshrc"; whence claude-switch claude-which >/dev/null'
# hook is a silent no-op without iTerm2
[ -z "$(jq -r '.hooks.Stop[0].hooks[0].command' claude/settings.json | sh 2>&1)" ]
echo PASS
