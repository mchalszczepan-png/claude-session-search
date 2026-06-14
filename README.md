# claude-session-search

> Search, sync, and browse Claude Code conversation history across all your projects from the terminal.

If you use Claude Code across multiple projects, your conversation history is scattered across dozens of `.jsonl` files in `~/.claude/projects/`. This tool consolidates them into a single searchable index.

## Features

- **`claude-sync`** — Consolidates all Claude Code + Cursor conversations into one file
- **`claude-find <keyword>`** — Full-text search across every conversation you've ever had with Claude Code
- **`claude-find <uuid>`** — Get the exact `cd` + `claude --resume` command for a session ID
- **`claude-recent [n]`** — List your most recent sessions with project paths

## Install

### zsh (recommended)

```bash
git clone git@github.com:mchalszczepan-png/claude-session-search.git
echo 'source ~/claude-session-search/claude-session-search.zsh' >> ~/.zshrc
source ~/.zshrc
```

### bash

```bash
git clone git@github.com:mchalszczepan-png/claude-session-search.git
echo 'source ~/claude-session-search/claude-session-search.zsh' >> ~/.bashrc
source ~/.bashrc
```

## Usage

```bash
# First time: build the index
claude-sync
# → Syncing conversation history...
# → Done: 847 conversations, 12M

# Search for something you worked on
claude-find authentication
# → [2026-05-28 14:32] ganzy
# →   Session: b4523eb6-15e4-4f32-abdc-f5b6c6045e39
# →   Command: Fix JWT auth flow in the API gateway

# Resume that session
claude-find b4523eb6-15e4-4f32-abdc-f5b6c6045e39
# → To resume session b4523eb6-...:
# →   cd ~/projects/ganzy && claude --resume b4523eb6-...

# See what you were working on recently
claude-recent 10
```

## Configuration

Override the default history file location:

```bash
export CLAUDE_HISTORY_FILE="/custom/path/sessions.jsonl"
```

## Requirements

- [Claude Code](https://claude.ai/code) installed
- zsh or bash
- Standard Unix tools (`grep`, `sed`, `find`, `date`, `wc`)

## License

MIT
