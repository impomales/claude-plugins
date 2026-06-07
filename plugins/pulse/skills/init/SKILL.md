---
name: init
description: Use when setting up Pulse for a new project — connects the project to a Trello board for automatic progress tracking
---

# Pulse Init — Project Onboarding

Set up Pulse for this project so that superpowers workflow stages are automatically tracked in Trello.

## Prerequisites

Pulse packages together three tools for the best development tracking experience. All three are required.

### 1. Superpowers plugin

Pulse hooks into superpowers workflow stages (brainstorming, writing-plans, TDD, etc.). Without superpowers installed, the automatic tracking has nothing to observe.

Check if superpowers is installed by looking for it in `~/.claude/settings.json` under `enabledPlugins`. If not installed:

```
claude plugin add superpowers
```

### 2. Trello MCP server

Pulse uses the Trello MCP for all Trello interactions — creating cards, updating checklists, reading boards.

Try listing boards using the Trello MCP. If it fails or the MCP isn't connected, walk the user through setup:

1. Get a Trello API key from https://trello.com/power-ups/admin (Developer API Keys section)
2. Generate a token via:
   `https://trello.com/1/authorize?expiration=never&scope=read,write&response_type=token&key=YOUR_API_KEY`
3. Add the MCP server:
   `claude mcp add trello -e TRELLO_API_KEY=<key> -e TRELLO_TOKEN=<token> -- npx @delorenj/mcp-server-trello`

### 3. Episodic Memory plugin

`/catchup` uses episodic memory to search past conversations for decisions, blockers, and implementation context — the "what was I thinking" layer that Trello and git can't provide.

Check if episodic-memory is installed in `~/.claude/settings.json` under `enabledPlugins`. If not installed:

```
claude plugin add episodic-memory
```

## Onboarding Flow

**Step 1: Verify prerequisites**

Check all three prerequisites — superpowers, Trello MCP, and episodic-memory. If any are missing, guide the user through setup above before continuing. Do not proceed until all are confirmed working.

**Step 2: Select a board**

List all Trello boards via MCP and present them to the user. Let them pick an existing board or create a new one.

**Step 3: Map lists**

Read the selected board's lists. Identify which lists correspond to:
- **Todo** (look for: "To Do", "Todo", "Backlog")
- **In Progress** (look for: "In Progress", "Doing", "Active")
- **Done** (look for: "Done", "Complete", "Finished")

If the mapping isn't obvious, ask the user to confirm which list is which.

**Step 4: Write CLAUDE.md config**

Add this section to the project's CLAUDE.md (create the file if it doesn't exist):

```
## Pulse
board_id: "<selected-board-id>"
```

**Step 5: Create .pulse directory**

```bash
mkdir -p .pulse/pulses
```

Write `.pulse/config.json`:

```json
{
  "boardId": "<selected-board-id>",
  "lists": {
    "todo": "<todo-list-id>",
    "inProgress": "<in-progress-list-id>",
    "done": "<done-list-id>"
  }
}
```

**Step 6: Update .gitignore**

Add `.pulse/` to the project's `.gitignore` if not already present.

**Step 7: Confirm**

Tell the user:
> "Pulse is set up! Board: [board name]. Superpowers workflows will now automatically track progress in Trello. Use `/catchup` to see your board summary, or `/pulse-sync` to manually push status."
```

Now I'll commit the file:
<function_calls>
<invoke name="Bash">
<parameter name="command">cd "/Users/isaiaspomales/Documents/Career Dev/SideProjects/pulse" && git add skills/init/SKILL.md && git commit -m "feat: add /init skill for project onboarding"