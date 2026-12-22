# Guide

How to use and change this setup. To install it, see the [README](../README.md#quick-start). Run the commands from the repo folder.

- [Switch between two Claude accounts](#switch-between-two-claude-accounts)
- [Add the MCP servers](#add-the-mcp-servers)
- [Turn a skill on or off](#turn-a-skill-on-or-off)
- [Add a skill](#add-a-skill)
- [Add a plugin](#add-a-plugin)
- [Change permissions](#change-permissions)
- [Use the herdr shortcuts](#use-the-herdr-shortcuts)
- [Let Claude control herdr in one project](#let-claude-control-herdr-in-one-project)
- [Fix a command the sandbox blocks](#fix-a-command-the-sandbox-blocks)
- [Save changes made on this machine](#save-changes-made-on-this-machine)
- [Update another machine](#update-another-machine)
- [Undo an install](#undo-an-install)

## Switch between two Claude accounts

Both accounts share the same history, settings and memory. Only the login changes.

Save each account once:

```bash
claude-switch personal   # then run claude, /login with the personal account, and exit
claude-save
claude-switch work       # then run claude, /login with the work account, and exit
claude-save
```

After that, run `claude-switch personal` or `claude-switch work` and restart Claude Code.

| Command | Does |
|---|---|
| `claude-switch personal\|work` | Changes account |
| `claude-save` | Saves the current login again, for example after a new `/login` |
| `claude-which` | Shows the active account |
| `claude-list` | Shows the saved accounts |

Logins are saved in `~/.claude-accounts/`, outside this repo. Never commit that folder.

## Add the MCP servers

For Jira and Confluence, set the six variables below in your shell first:

```bash
claude mcp add -s user mcp-atlassian \
  -e JIRA_URL="$JIRA_URL" \
  -e JIRA_USERNAME="$JIRA_USERNAME" \
  -e JIRA_API_TOKEN="$JIRA_API_TOKEN" \
  -e CONFLUENCE_URL="$CONFLUENCE_URL" \
  -e CONFLUENCE_USERNAME="$CONFLUENCE_USERNAME" \
  -e CONFLUENCE_API_TOKEN="$CONFLUENCE_API_TOKEN" \
  -- uvx --native-tls mcp-atlassian
```

For JetBrains IDEs, use the port your IDE shows:

```bash
claude mcp add -s user --transport sse jetbrains http://localhost:64342/sse
```

## Turn a skill on or off

Most skills are installed but off. In `claude/settings.json`, delete a skill's line from `skillOverrides` to turn it on, or set it to `"off"`. Then run `./install.sh`. To turn on a skill that is already off on this machine, also delete its line from `~/.claude/settings.json`, because the installer keeps settings that exist only there.

## Add a skill

Copy its folder into the repo and run the installer:

```bash
cp -RL ~/.claude/skills/my-skill skills/my-skill
./install.sh
```

Then add its source and licence to `THIRD_PARTY_NOTICES.md`. `./test.sh` fails if a skill is missing there.

## Add a plugin

Add it to `enabledPlugins` in `claude/settings.json` as `"name@marketplace": true`. If the marketplace is new, add it to `extraKnownMarketplaces` too. Then run `./install.sh`.

## Change permissions

Auto mode is the default, and its confirmation prompt is skipped. To be asked before actions instead, set `permissions.defaultMode` to `"default"` in `claude/settings.json` and run `./install.sh`.

## Use the herdr shortcuts

Focus the agent's pane, then press `ctrl+b` followed by:

| Key | Opens |
|---|---|
| `f` | reviewr: the diff beside the chat. Press again to close it |
| `shift+z` | zoetrope: a live graph of the session |
| `alt+w` | lazygit: stage, commit and browse history |

In reviewr, `v` selects lines, `c` comments and `s` sends the comments to Claude. In zoetrope, `space` pauses and `q` quits.

If zoetrope fails to install through Homebrew, put the `zoe` binary from its [releases](https://github.com/furkankly/zoetrope/releases) in `~/.local/bin` and run `./install.sh` again.

On a Mac, `alt` is the Option key. If Option+W types `∑` instead of opening lazygit, change your terminal's setting:

| Terminal | Setting |
|---|---|
| iTerm2 | Settings → Profiles → Keys → General: set **Left Option key** to **Esc+** |
| Ghostty | Add `macos-option-as-alt = left` to its config |

## Let Claude control herdr in one project

The herdr skill lets Claude open panes and start other agents. It is off by default, and the sandbox blocks it. To allow it in one project, add this to that project's `.claude/settings.local.json`:

```json
{
  "skillOverrides": { "herdr": "on" },
  "sandbox": { "excludedCommands": ["herdr *"] }
}
```

Claude can then see and control every agent in the same herdr session. To keep projects apart, start this one in its own session with `herdr --session <name>`.

## Fix a command the sandbox blocks

Claude can ask to rerun a blocked command outside the sandbox. If the same command keeps failing, change `sandbox` in `claude/settings.json` and run `./install.sh`:

| Problem | Setting |
|---|---|
| It writes to a folder outside the project | Add the folder to `filesystem.allowWrite` |
| It connects to a website or server | Add the host to `network.allowedDomains` |
| It cannot work in the sandbox at all, such as `docker` | Add a narrow pattern to `excludedCommands` |

To turn the sandbox off for one project, run `/sandbox` there and choose **No sandbox**.

## Save changes made on this machine

The installer copies files, so edits under `~/.claude` do not reach the repo. Copy them back:

```bash
cp ~/.claude/CLAUDE.md ~/.claude/keybindings.json claude/
```

Edit `claude/settings.json` by hand rather than copying it. The live file collects absolute paths and project details that do not belong here. Review `git diff` before committing.

## Update another machine

```bash
git pull && ./install.sh
```

## Undo an install

Replaced files are in `~/.claude/backups/claude-setup-<timestamp>/`, under the same paths they had in your home folder. Copy back the ones you want, and delete the `source ".../shell/claude.zsh"` line from `~/.zshrc`.
