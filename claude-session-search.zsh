#!/usr/bin/env zsh
# claude-session-search.zsh
# Search, sync, and browse Claude Code conversation history across all projects.
# Source this file in your .zshrc or .bashrc to get: claude-find, claude-sync, claude-recent
#
# Usage:
#   source /path/to/claude-session-search.zsh
#
# Requirements:
#   - Claude Code installed (https://claude.ai/code)
#   - zsh or bash
#   - Standard Unix tools: grep, sed, date, find, wc

# ============================================================================
# Configuration
# ============================================================================
# The consolidated history file where all sessions are synced to.
# Change this if you want a different location.
CLAUDE_HISTORY_FILE="${CLAUDE_HISTORY_FILE:-$HOME/.claude/projects/all-sessions.jsonl}"

# ============================================================================
# claude-sync: Sync all Claude Code conversations into one consolidated file
# ============================================================================
claude-sync() {
  echo "Syncing conversation history..."

  # Collect from Claude Code and Cursor project dirs
  {
    find "$HOME/.claude/projects" -name "*.jsonl" -type f \
      ! -name "all-sessions.jsonl" -exec cat {} \; 2>/dev/null
    find "$HOME/.cursor/projects" -name "*.jsonl" -type f \
      -exec cat {} \; 2>/dev/null
  } > "$CLAUDE_HISTORY_FILE"

  local lines=$(wc -l < "$CLAUDE_HISTORY_FILE")
  local size=$(du -h "$CLAUDE_HISTORY_FILE" | cut -f1)
  echo "Done: $lines conversations, $size"
}

# ============================================================================
# claude-find: Search Claude Code conversations by keyword or resume by ID
# ============================================================================
claude-find() {
  local keyword="$1"

  if [ -z "$keyword" ]; then
    echo "Usage: claude-find <keyword>"
    echo ""
    echo "Examples:"
    echo "  claude-find authentication"
    echo "  claude-find react-hooks"
    echo "  claude-find b4523eb6-15e4-4f32-abdc-f5b6c6045e39"
    return 1
  fi

  # If it looks like a UUID, try to find and resume that session
  if [[ "$keyword" =~ ^[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}$ ]]; then
    local project=$(grep -o '"project":"[^"]*"' "$CLAUDE_HISTORY_FILE" | \
      grep -B1 "$keyword" | head -1 | cut -d'"' -f4)
    if [ -n "$project" ]; then
      echo "To resume session $keyword:"
      echo "  cd $project && claude --resume $keyword"
    else
      echo "Session $keyword not found in history"
    fi
    return 0
  fi

  echo "Searching for '$keyword' in Claude conversations..."
  echo ""

  grep -i "$keyword" "$CLAUDE_HISTORY_FILE" 2>/dev/null | \
    while read -r line; do
      local timestamp=$(echo "$line" | grep -o '"timestamp":[0-9]*' | cut -d':' -f2)
      local display=$(echo "$line" | grep -o '"display":"[^"]*"' | cut -d'"' -f4 | head -1)
      local project=$(echo "$line" | grep -o '"project":"[^"]*"' | cut -d'"' -f4)
      local session=$(echo "$line" | grep -o '"sessionId":"[^"]*"' | cut -d'"' -f4)

      if [ -n "$timestamp" ]; then
        local date_str=$(date -d "@$((timestamp / 1000))" "+%Y-%m-%d %H:%M" 2>/dev/null || echo "unknown")
        local project_name=$(basename "$project" 2>/dev/null || echo "unknown")
        echo "[$date_str] $project_name"
        echo "  Session: $session"
        echo "  Command: $display"
        echo ""
      fi
    done | head -30

  echo "To resume a session:"
  echo "  cd <project-path> && claude --resume <session-id>"
}

# ============================================================================
# claude-recent: Show recent Claude Code sessions
# ============================================================================
claude-recent() {
  local count="${1:-20}"
  echo "Recent Claude Code sessions:"
  echo ""

  grep -E '(timestamp|project|sessionId)' "$CLAUDE_HISTORY_FILE" 2>/dev/null | \
    tail "$([ "$count" -gt 0 ] && echo "-$((count * 3))" || echo "-60")" | \
    grep -B2 'project' | \
    grep -E '(project|sessionId)' | \
    sed 's/"//g' | sed 's/project://' | sed 's/sessionId://' | \
    paste - - | \
    while read -r proj session; do
      local name=$(basename "$proj" 2>/dev/null || echo "$proj")
      echo "  $name"
      echo "    → $session"
    done
}

# ============================================================================
# claude-sessions-help: Quick reference
# ============================================================================
claude-sessions-help() {
  echo "Claude Session Search Commands:"
  echo ""
  echo "  claude-sync              Sync all Claude Code conversations into one file"
  echo "  claude-find <keyword>    Search conversations by keyword"
  echo "  claude-find <uuid>       Get resume command for a specific session"
  echo "  claude-recent [n]        Show n most recent sessions (default: 20)"
  echo ""
  echo "History file: $CLAUDE_HISTORY_FILE"
  echo ""
  echo "Tip: Run 'claude-sync' after Claude Code sessions to update the index."
}

echo "✓ Claude Session Search loaded. Run 'claude-sessions-help' for usage."
