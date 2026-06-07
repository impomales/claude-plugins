#!/bin/bash

# Pulse SessionStart hook
# Reads CLAUDE.md for Pulse board config and outputs context

CLAUDE_MD="CLAUDE.md"

if [ ! -f "$CLAUDE_MD" ]; then
  exit 0
fi

BOARD_ID=$(grep -A1 "## Pulse" "$CLAUDE_MD" | grep "board_id:" | sed 's/.*board_id: *"\([^"]*\)".*/\1/')

if [ -z "$BOARD_ID" ]; then
  exit 0
fi

PULSE_DIR=".pulse"
PULSE_COUNT=0
if [ -d "$PULSE_DIR/pulses" ]; then
  PULSE_COUNT=$(ls "$PULSE_DIR/pulses/"*.json 2>/dev/null | wc -l | tr -d ' ')
fi

echo "[Pulse] Active for this project. Board: $BOARD_ID. Tracked pulses: $PULSE_COUNT."
echo "[Pulse] When superpowers workflows complete, update the corresponding Trello card via MCP."
echo "[Pulse] Use /catchup to see project status, /pulse-sync to manually push updates."
