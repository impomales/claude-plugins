---
name: catchup
description: Use when returning to a project after time away — summarizes what's in progress, what's planned, and what's done by reading the Trello board
---

# Pulse Catchup — Get Back Up to Speed

Summarize the current state of the project by reading the Trello board and cross-referencing with the local codebase. Designed for the "I haven't touched this in weeks, where was I?" moment.

## Flow

**Step 1: Check Pulse is configured**

Read `.pulse/config.json`. If it doesn't exist, tell the user to run `/init` first.

**Step 2: Read the Trello board**

Using the Trello MCP, fetch all cards from the board. Group them by list (Todo, In Progress, Done).

**Step 3: Check git activity**

Run `git log --oneline --since="2 months ago" --all` to find recent branch activity. Note the most recent commit date to determine how long it's been since the last session.

**Step 4: Cross-reference with codebase**

For each In Progress card:
- Check if a matching `.pulse/pulses/<branch>.json` exists
- Check if the branch still exists locally (`git branch --list`)
- Look for spec docs in `docs/superpowers/specs/`
- Look for plan docs in `docs/superpowers/plans/`
- If a plan exists, count total tasks vs completed tasks (look for `- [x]` vs `- [ ]`)

**Step 5: Search conversation history**

Use episodic-memory to search past conversations using card names and branch names from the Trello board as queries. Surface decisions made, blockers hit, and implementation context — the "what was I thinking" layer that Trello and git can't provide.

**Step 6: Present the summary**

Format the output like this:

```
# Pulse Catchup — [Project Name]

Last activity: [date of most recent commit] ([N days/weeks ago])

## In Progress
- [Card name] [branch: branch-name]
  [Stage summary: Brainstorm ✓ | Plan ✓ | Implementation (3/12 tasks)]
  [Spec: path/to/spec if exists]
  [Plan: path/to/plan if exists]

## Todo
- [Card name]
- [Card name]

## Recently Done
- [Card name]
```

Keep it concise. The goal is to orient, not to dump every detail.

**Step 7: Suggest next steps**

Based on the In Progress items, suggest what to pick up:
- If a plan exists with incomplete tasks, suggest continuing implementation
- If brainstorming is done but no plan, suggest writing the plan
- If nothing is in progress, suggest picking a Todo item
