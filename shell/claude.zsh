# ============================================================================
# Claude Code account switcher  (shared-sessions edition)
# ----------------------------------------------------------------------------
# Sessions, projects, todos, history, memory, settings, MCP all live in
# ~/.claude and are SHARED across accounts. Switching an account swaps ONLY the
# auth identity: the macOS Keychain token + the oauthAccount/userID fields in
# ~/.claude.json. Nothing in ~/.claude is moved, so all history stays visible
# no matter which account you're on.
#
# Per-account secrets live in ~/.claude-accounts/<name>.{cred,acct.json}.
# (Note: zsh echoes `local v="$(cmd)"` when the value has spaces, so every
#  command-substitution assignment below is split: declare, then assign.)
# ============================================================================
CLAUDE_MAIN="$HOME/.claude"
CLAUDE_JSON="$HOME/.claude.json"
CLAUDE_STATE_FILE="$HOME/.claude-current-account"
CLAUDE_ACCT_DIR="$HOME/.claude-accounts"
CLAUDE_KC_SERVICE="Claude Code-credentials"

# Snapshot the live account's credential (keychain) + identity (.claude.json).
_claude_snapshot() {
    local name="$1"
    [ -z "$name" ] || [ "$name" = "none" ] && return 0
    mkdir -p "$CLAUDE_ACCT_DIR"; chmod 700 "$CLAUDE_ACCT_DIR"
    local cred
    cred="$(security find-generic-password -s "$CLAUDE_KC_SERVICE" -w 2>/dev/null)"
    if [ -n "$cred" ]; then
        printf '%s' "$cred" > "$CLAUDE_ACCT_DIR/$name.cred"
        chmod 600 "$CLAUDE_ACCT_DIR/$name.cred"
    fi
    [ -f "$CLAUDE_JSON" ] && jq '{oauthAccount, userID}' "$CLAUDE_JSON" \
        > "$CLAUDE_ACCT_DIR/$name.acct.json" 2>/dev/null
}

# Load an account's credential into the keychain + merge its identity into
# ~/.claude.json (every other field in .claude.json is preserved / shared).
_claude_load() {
    local name="$1"
    if [ -s "$CLAUDE_ACCT_DIR/$name.cred" ]; then
        security delete-generic-password -s "$CLAUDE_KC_SERVICE" 2>/dev/null
        security add-generic-password -s "$CLAUDE_KC_SERVICE" -a "$(whoami)" \
            -w "$(cat "$CLAUDE_ACCT_DIR/$name.cred")" 2>/dev/null
        echo "🔑 Loaded $name credential into keychain"
    else
        echo "⚠️  No saved credential for '$name' — run 'claude' and /login once"
    fi
    local has_id
    has_id="$(jq -r '.oauthAccount // empty' "$CLAUDE_ACCT_DIR/$name.acct.json" 2>/dev/null)"
    if [ -n "$has_id" ]; then
        local tmp
        tmp="$(mktemp)"
        if jq -s '.[0] * .[1]' "$CLAUDE_JSON" "$CLAUDE_ACCT_DIR/$name.acct.json" > "$tmp" 2>/dev/null; then
            mv "$tmp" "$CLAUDE_JSON"
        else
            rm -f "$tmp"
        fi
    fi
}

# Core switch. Usage: claude-switch personal|work
claude-switch() {
    local target="$1"
    if [ "$target" != "personal" ] && [ "$target" != "work" ]; then
        echo "Usage: claude-switch personal|work"; return 1
    fi
    local current
    current="$(cat "$CLAUDE_STATE_FILE" 2>/dev/null || echo none)"

    # Re-snapshot the live account first so its freshest (rotated) token is
    # captured before we overwrite the keychain.
    [ "$current" != "none" ] && _claude_snapshot "$current"

    [ "$current" = "$target" ] && echo "✅ Already on $target — refreshing credential..."
    _claude_load "$target"
    echo "$target" > "$CLAUDE_STATE_FILE"
    local mail
    mail="$(jq -r '.oauthAccount.emailAddress // "?"' "$CLAUDE_JSON" 2>/dev/null)"
    echo "✅ Active account: $target ($mail)"
    echo "📚 Sessions are SHARED — all history stays visible on both accounts."
    echo "📧 Restart 'claude' (or run /login if it complains) to apply."
}
claude-switch-personal() { claude-switch personal; }
claude-switch-work()     { claude-switch work; }

# Re-save the current account's credential after a token refresh / fresh /login.
claude-save() {
    local current
    current="$(cat "$CLAUDE_STATE_FILE" 2>/dev/null || echo none)"
    if [ "$current" = "none" ]; then
        echo "❓ No active account set — run claude-switch-personal|work first"; return 1
    fi
    _claude_snapshot "$current"
    echo "💾 Saved $current credential + identity"
}

# Show the active account.
claude-which() {
    local current
    current="$(cat "$CLAUDE_STATE_FILE" 2>/dev/null || echo none)"
    local mail
    mail="$(jq -r '.oauthAccount.emailAddress // "?"' "$CLAUDE_JSON" 2>/dev/null)"
    case "$current" in
        personal) echo "🔵 Active: Personal ($mail)";;
        work)     echo "🟢 Active: Work ($mail)";;
        *)        echo "❓ No active account set";;
    esac
    local n
    n="$(find "$CLAUDE_MAIN/projects" -name '*.jsonl' 2>/dev/null | wc -l | tr -d ' ')"
    echo "📚 $n shared session transcripts in ~/.claude/projects"
}

# List saved accounts.
claude-list() {
    echo "📦 Saved Claude accounts ($CLAUDE_ACCT_DIR):"
    local name mail
    for name in personal work; do
        if [ -s "$CLAUDE_ACCT_DIR/$name.cred" ]; then
            mail="$(jq -r '.oauthAccount.emailAddress // empty' "$CLAUDE_ACCT_DIR/$name.acct.json" 2>/dev/null)"
            [ -z "$mail" ] && mail="(identity set on next start)"
            echo "  ✅ $name — $mail"
        else
            echo "  ❌ $name — no credential saved"
        fi
    done
    local current
    current="$(cat "$CLAUDE_STATE_FILE" 2>/dev/null || echo none)"
    echo "  🔹 current: $current"
}
