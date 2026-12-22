# claude-setup

[![Test](https://github.com/sourabh-khot65/claude-setup/actions/workflows/test.yml/badge.svg)](https://github.com/sourabh-khot65/claude-setup/actions/workflows/test.yml)
[![Licence: MIT](https://img.shields.io/badge/licence-MIT-blue.svg)](LICENSE)

A complete [Claude Code](https://code.claude.com/docs) setup for macOS and zsh, installed with one script.

- **28 skills and 18 plugins**, with most skills off by default to save context
- **Safer defaults**: shell commands run in a sandbox, and Claude's Read tool cannot open saved logins
- **Two accounts, one history**: switch between personal and work logins without losing sessions
- **Several agents at once**: [herdr](https://herdr.dev) set up with diff review, notifications and shortcuts
- **Safe to try**: the installer backs up every file it replaces and can be run again

[Quick start](#quick-start) · [Daily use](#daily-use) · [What's included](#whats-included) · [How it works](#how-the-installer-works) · [Guide](docs/guide.md)

## Quick start

You need macOS, zsh, [Claude Code](https://code.claude.com/docs), `jq` and Node.js.

> [!IMPORTANT]
> These are personal defaults. Before installing, read [`claude/CLAUDE.md`](claude/CLAUDE.md), which tells Claude how to work, and [`claude/settings.json`](claude/settings.json). Auto mode is on, so Claude acts without asking each time. You can [change that](docs/guide.md#change-permissions).

1. Clone the repo somewhere permanent, because `.zshrc` loads the account switcher from it.

   ```bash
   git clone https://github.com/sourabh-khot65/claude-setup.git ~/personal/claude-setup
   cd ~/personal/claude-setup
   ```

2. Run the installer. It lists any step that fails so you can run it by hand.

   ```bash
   ./install.sh
   ```

3. Install Eklavya's own skills.

   ```bash
   npm install -g eklavya && eklavya install
   ```

4. Open a new shell, run `claude` and log in.

To check the result, run `/plugin` and `/skills` in Claude Code. The status line should appear below the prompt.

### Optional tools

Install these before running `./install.sh`, or run it again afterwards.

| Tool | Adds |
|---|---|
| [herdr](https://herdr.dev) | Several agents side by side |
| [lazygit](https://github.com/jesseduffield/lazygit) | The git pop-up in herdr |
| [uv](https://docs.astral.sh/uv/) | graphify and the Atlassian MCP server |
| [iTerm2](https://iterm2.com) | Session status in the terminal |

## Daily use

| To | Use |
|---|---|
| Change account | `claude-switch personal` or `claude-switch work` |
| See the active account | `claude-which` |
| Review Claude's changes in herdr | `ctrl+b`, then `f` |
| Watch a session as a live graph in herdr | `ctrl+b`, then `shift+z` |
| Open lazygit in herdr | `ctrl+b`, then `alt+w` (Option+W) |
| Update this machine | `git pull && ./install.sh` |

The [guide](docs/guide.md) covers account setup, MCP servers, skills, plugins, permissions, the sandbox and undoing an install.

## What's included

### Settings

- Auto mode, with `mvn clean` and `tectonic` blocked unless asked for
- Sandbox for shell commands, with `gh` and git's network commands running outside it
- Saved logins and SSH, AWS, Azure, GnuPG and `gh` credentials blocked from Claude's Read tool
- High effort, full-screen interface and hold-to-talk voice (`space`)
- No Claude attribution in commits or pull requests
- claude-hud status line
- iTerm2 session status hooks, which do nothing if iTerm2 is not set up

### Agents and commands

| Name | Does |
|---|---|
| `code-reviewer` | Reviews correctness, readability, architecture, security and performance |
| `security-auditor` | Finds vulnerabilities and suggests fixes |
| `/worklog` | Shows today's log from `~/.claude/worklog/`. Nothing in this repo writes that log |

### Plugins

| Marketplace | Plugins |
|---|---|
| `anthropic-plugin-directory` (built in) | superpowers, code-review, commit-commands, claude-md-management, context7, design, github, it-reelsmaker, playwright, ralph-loop |
| [`claude-plugins-official`](https://github.com/anthropics/claude-plugins-official) | figma, jdtls-lsp, swift-lsp, typescript-lsp |
| [`claude-hud`](https://github.com/jarrodwatts/claude-hud) | claude-hud |
| [`eklavya`](https://github.com/ProjectAJ14/eklavya) | eklavya |
| [`ponytail`](https://github.com/DietrichGebert/ponytail) | ponytail |
| Built into Claude Code | cc-plugin-you-should-know |

### herdr plugins

| Plugin | Does |
|---|---|
| [herdr-reviewr](https://github.com/persiyanov/herdr-reviewr) | Reviews diffs and sends line comments to the agent |
| [zoetrope](https://github.com/furkankly/zoetrope) | Shows a session as a live graph |
| [herdr-terminal-notifier](https://github.com/dot/herdr-terminal-notifier) | Sends macOS notifications |
| [herdr-warp](https://github.com/ProjectAJ14/herdr-warp) | Sends Warp notifications |
| [herdr-claude-title](https://github.com/ProjectAJ14/herdr-claude-title) | Names tabs and panes after the work in them |
| [herdr-tab-agent](https://github.com/ProjectAJ14/herdr-tab-agent) | Opens new tabs straight into Claude Code |

### Skills

**On (4)**

| Skill | Use it to | Source |
|---|---|---|
| `archify` | Draw architecture, workflow and sequence diagrams | [tt-a1i/archify](https://github.com/tt-a1i/archify) |
| `ask-matt` | Pick the right Matt Pocock skill | [mattpocock/skills](https://github.com/mattpocock/skills) |
| `graphify` | Turn code or documents into a knowledge graph | [safishamsi/graphify](https://github.com/safishamsi/graphify) |
| `grilling` | Stress-test a plan before building | [mattpocock/skills](https://github.com/mattpocock/skills) |

**Off (24)**: installed, but not loaded until you [turn them on](docs/guide.md#turn-a-skill-on-or-off).

<details>
<summary>Show the skills that are off</summary>

| Source | Skills |
|---|---|
| [mattpocock/skills](https://github.com/mattpocock/skills) | code-review, codebase-design, diagnosing-bugs, domain-modeling, grill-me, grill-with-docs, handoff, implement, improve-codebase-architecture, prototype, research, setup-matt-pocock-skills, tdd, teach, to-issues, to-prd, to-spec, to-tickets, triage, wayfinder, writing-great-skills |
| [herdrdev/herdr](https://github.com/herdrdev/herdr) | herdr |
| [pluginagentmarketplace/custom-plugin-java](https://github.com/pluginagentmarketplace/custom-plugin-java) | java-spring-boot |
| [supabase/agent-skills](https://github.com/supabase/agent-skills) | supabase-postgres-best-practices |

</details>

## How the installer works

- It copies files into `~/.claude`, `~/.config/herdr` and `~/.eklavya`, and moves anything it replaces to `~/.claude/backups/claude-setup-<timestamp>/` first.
- It merges `settings.json`. This repo wins on conflicts, settings that exist only on the machine are kept, and lists such as hooks and permissions are replaced.
- It adds one `source` line to `~/.zshrc`.
- It installs the plugins, herdr add-ons and graphify if `claude`, `herdr` and `uv` are available.

It never installs logins, tokens, session history or memory, because none of them are in this repo.

## Repository layout

```text
claude/       CLAUDE.md, settings, keyboard shortcuts, agents, commands
skills/       One folder per skill
shell/        Account switcher
config/       herdr and Eklavya settings
docs/         Guide
licenses/     Licences of the third-party skills
install.sh    Installer
test.sh       Installer test
```

## Development

Run the test after any change:

```bash
./test.sh
```

It installs into a temporary home folder, so your own setup is not touched. It skips the plugin, herdr and graphify downloads. GitHub Actions runs it on macOS for every push to `main` and every pull request, along with [ShellCheck](https://www.shellcheck.net).

## Licence

[MIT](LICENSE) for this repo's own files. Most skills are third-party work under their own licences, listed in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
