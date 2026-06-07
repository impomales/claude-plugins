---
name: pulse-sync
description: Use when manually pushing development status to Trello — for ad-hoc updates outside the automatic hook flow
---

# Pulse Sync — Manual Status Push

Push the current development status to Trello for the active branch. Use this when you want to update Trello outside the normal superpowers workflow hooks, or when starting work that didn't go through brainstorming.

## Flow

**Step 1: Check Pulse is configured**

Read `.pulse/config.json`. If it doesn't exist, tell the user to run `/init` first.

**Step 2: Get current branch**

Run `git branch --show-current`. If on `main` or `master`, ask the user which feature branch to sync (or offer to create a pulse for current work on main).

**Step 3: Check for existing pulse**

Look for `.pulse/pulses/<branch>.json` (replacing `/` with `-` in the branch name).

**If no pulse exists:**
- Read the branch name and recent git log for context
- Ask the user for a short name for this work
- Create a Trello card in the In Progress list using the Trello MCP
- Add a "Development Progress" checklist with items: Brainstorm, Plan, Implementation, Review, Done
- Write the pulse file to `.pulse/pulses/<branch>.json` with the card ID, checklist ID, and check item IDs

**If pulse exists:**
- Read the local pulse state
- Read the Trello card state via MCP to check for discrepancies
- Update the Trello card to match local state (checklist items, list position)
- Report what was synced

**Step 4: Report**

Show the user the current state of the pulse:
```
Pulse synced: [card name]
Branch: [branch]
Stage: [current stage based on checklist]
Trello card: [card URL if available]
```
