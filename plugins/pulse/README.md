# Pulse

A personal Claude Code plugin that automatically tracks development progress in Trello.

## Setup

1. Install the plugin: `claude plugin add /path/to/pulse`
2. Run `/init` in any project to connect it to a Trello board
3. Work normally with superpowers — Pulse tracks progress automatically

## Skills

- `/init` — Onboard a new project (connect to Trello board)
- `/pulse-sync` — Manually push status to Trello
- `/catchup` — Summarize where you left off after time away

## Prerequisites

- Superpowers plugin (Pulse hooks into its workflows)
- Episodic Memory plugin (conversation history for /catchup)
- Trello MCP: `@delorenj/mcp-server-trello`
- Environment variables: `TRELLO_API_KEY`, `TRELLO_TOKEN`
