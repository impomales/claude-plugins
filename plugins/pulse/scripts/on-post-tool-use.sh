#!/bin/bash

# Pulse PostToolUse hook
# Detects superpowers skill invocations and outputs Trello update
# instructions for Claude to execute via MCP.

INPUT=$(cat)

TOOL_NAME=$(echo "$INPUT" | jq -r '.tool_name // empty' 2>/dev/null)

if [ "$TOOL_NAME" != "Skill" ]; then
  exit 0
fi

# Try tool_input.skill first, fall back to tool_input.args
SKILL_NAME=$(echo "$INPUT" | jq -r '.tool_input.skill // .tool_input.args // empty' 2>/dev/null)

if [ -z "$SKILL_NAME" ]; then
  exit 0
fi

PULSE_DIR=".pulse"
CONFIG_FILE="$PULSE_DIR/config.json"

if [ ! -f "$CONFIG_FILE" ]; then
  exit 0
fi

BOARD_ID=$(jq -r '.boardId' "$CONFIG_FILE" 2>/dev/null)

if [ -z "$BOARD_ID" ] || [ "$BOARD_ID" = "null" ]; then
  exit 0
fi

# Determine the workflow action for this skill
case "$SKILL_NAME" in
  "superpowers:brainstorming")
    ACTION="brainstorm"
    ;;
  "superpowers:writing-plans")
    ACTION="plan"
    ;;
  "superpowers:test-driven-development")
    ACTION="implementation"
    ;;
  "superpowers:verification-before-completion")
    ACTION="review"
    ;;
  "superpowers:finishing-a-development-branch")
    ACTION="done"
    ;;
  *)
    exit 0
    ;;
esac

BRANCH=$(git branch --show-current 2>/dev/null)

if [ -z "$BRANCH" ] || [ "$BRANCH" = "main" ] || [ "$BRANCH" = "master" ]; then
  exit 0
fi

SAFE_BRANCH=$(echo "$BRANCH" | tr '/' '-')
PULSE_FILE="$PULSE_DIR/pulses/$SAFE_BRANCH.json"

TODO_LIST=$(jq -r '.lists.todo' "$CONFIG_FILE" 2>/dev/null)
IN_PROGRESS_LIST=$(jq -r '.lists.inProgress' "$CONFIG_FILE" 2>/dev/null)
DONE_LIST=$(jq -r '.lists.done' "$CONFIG_FILE" 2>/dev/null)

if [ "$ACTION" = "brainstorm" ] && [ ! -f "$PULSE_FILE" ]; then
  # Derive a feature name from the branch
  FEATURE_NAME=$(echo "$BRANCH" | sed 's/[-_]/ /g' | sed 's/[0-9.]* *//')
  FEATURE_NAME="$(echo "$FEATURE_NAME" | awk '{for(i=1;i<=NF;i++) $i=toupper(substr($i,1,1)) substr($i,2)} 1')"

  echo "[Pulse] New work detected on branch '$BRANCH'."
  echo "[Pulse] ACTION REQUIRED: Use the Trello MCP to:"
  echo "  1. Create a card named \"$FEATURE_NAME\" in list ID \"$IN_PROGRESS_LIST\" with description \"Branch: $BRANCH\""
  echo "  2. Add a checklist named \"Development Progress\" with items: Brainstorm, Plan, Implementation, Review, Done"
  echo "  3. Check off the \"Brainstorm\" checklist item"
  echo "  4. Save the card ID, checklist ID, and check item IDs to $PULSE_FILE in this format:"
  echo '  {"cardId":"<id>","name":"'"$FEATURE_NAME"'","branch":"'"$BRANCH"'","checklistId":"<id>","checkItemIds":["<id>","<id>","<id>","<id>","<id>"],"stages":{"brainstorm":true,"plan":false,"implementation":false,"review":false,"done":false},"createdAt":"<now>","updatedAt":"<now>"}'
  echo "  Make sure to create the directory: mkdir -p $PULSE_DIR/pulses"

elif [ -f "$PULSE_FILE" ]; then
  CARD_ID=$(jq -r '.cardId' "$PULSE_FILE" 2>/dev/null)
  CARD_NAME=$(jq -r '.name' "$PULSE_FILE" 2>/dev/null)
  ALREADY_DONE=$(jq -r ".stages.$ACTION" "$PULSE_FILE" 2>/dev/null)

  if [ "$ALREADY_DONE" = "true" ]; then
    exit 0
  fi

  # Map action to checklist item index
  case "$ACTION" in
    "brainstorm") INDEX=0 ;;
    "plan") INDEX=1 ;;
    "implementation") INDEX=2 ;;
    "review") INDEX=3 ;;
    "done") INDEX=4 ;;
  esac

  CHECK_ITEM_ID=$(jq -r ".checkItemIds[$INDEX]" "$PULSE_FILE" 2>/dev/null)

  echo "[Pulse] Workflow stage '$ACTION' completed for \"$CARD_NAME\" (card: $CARD_ID)."
  echo "[Pulse] ACTION REQUIRED: Use the Trello MCP to:"
  echo "  1. Check off checklist item $CHECK_ITEM_ID on card $CARD_ID (set state to \"complete\")"

  if [ "$ACTION" = "done" ]; then
    echo "  2. Move card $CARD_ID to the Done list (list ID: $DONE_LIST)"
  fi

  echo "  3. Update $PULSE_FILE: set stages.$ACTION to true and updatedAt to current timestamp"
fi
