#!/bin/bash
# Installs this setup into $HOME. Safe to re-run: anything it replaces is moved to
# ~/.claude/backups/claude-setup-<timestamp>/ first.
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
CLAUDE="$HOME/.claude"
BACKUP="$CLAUDE/backups/claude-setup-$(date +%Y%m%d-%H%M%S)"
FAILED=()

command -v jq >/dev/null || { echo "jq is required: brew install jq"; exit 1; }

backup() { # move an existing path (or symlink) aside, keeping its path under $HOME
  local dest="$BACKUP/${1#"$HOME"/}"
  mkdir -p "$(dirname "$dest")"
  mv "$1" "$dest"
}

put() { # copy file or directory $1 to $2 unless already identical
  if [ -e "$2" ] || [ -L "$2" ]; then
    diff -rq "$1" "$2" >/dev/null 2>&1 && return 0
    backup "$2"
  fi
  mkdir -p "$(dirname "$2")"
  cp -R "$1" "$2"
  echo "installed ${2/#$HOME/~}"
}

try() { "$@" </dev/null || FAILED+=("$*"); }

put "$REPO/claude/CLAUDE.md" "$CLAUDE/CLAUDE.md"
put "$REPO/claude/keybindings.json" "$CLAUDE/keybindings.json"
for f in "$REPO"/claude/agents/*.md;   do put "$f" "$CLAUDE/agents/$(basename "$f")"; done
for f in "$REPO"/claude/commands/*.md; do put "$f" "$CLAUDE/commands/$(basename "$f")"; done
for d in "$REPO"/skills/*/;            do put "${d%/}" "$CLAUDE/skills/$(basename "$d")"; done
put "$REPO/config/herdr/config.toml" "$HOME/.config/herdr/config.toml"
put "$REPO/config/eklavya/config.json" "$HOME/.eklavya/config.json"

# Settings are merged: keys only on this machine survive, repo wins on conflict.
# Arrays (hooks, permission lists) are replaced, not combined.
merged="$(mktemp "${TMPDIR:-/tmp}/claude-setup.XXXXXX")"
trap 'rm -f "$merged"' EXIT
if [ -s "$CLAUDE/settings.json" ]; then
  jq -s '.[0] * .[1]' "$CLAUDE/settings.json" "$REPO/claude/settings.json" > "$merged"
else
  cp "$REPO/claude/settings.json" "$merged"
fi
put "$merged" "$CLAUDE/settings.json"

line="source \"$REPO/shell/claude.zsh\""
grep -qxF "$line" "$HOME/.zshrc" 2>/dev/null || printf '\n%s\n' "$line" >> "$HOME/.zshrc"

if command -v claude >/dev/null; then
  while read -r repo; do try claude plugin marketplace add "$repo"; done \
    < <(jq -r '.extraKnownMarketplaces[].source.repo' "$REPO/claude/settings.json")
  while read -r plugin; do try claude plugin install "$plugin"; done \
    < <(jq -r '.enabledPlugins | to_entries[] | select(.value and (.key | endswith("@builtin") | not)) | .key' "$REPO/claude/settings.json")
else
  echo "claude not found: install Claude Code, then re-run to add plugins"
fi

if command -v herdr >/dev/null; then
  try herdr integration install claude
  while read -r repo; do try herdr plugin install "$repo" --yes; done < "$REPO/config/herdr/plugins.txt"
fi

if command -v uv >/dev/null; then try uv tool install graphifyy; fi

[ -d "$BACKUP" ] && echo "replaced files saved in $BACKUP"
if [ ${#FAILED[@]} -gt 0 ]; then
  echo "These steps failed; run them by hand:"
  printf '  %s\n' "${FAILED[@]}"
  exit 1
fi
echo "Done. Open a new shell and restart Claude Code."
