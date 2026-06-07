# Pulse

**Never lose your place again.** Pulse is a Claude Code plugin that automatically tracks your development progress in Trello. It hooks into [Superpowers](https://github.com/obra/superpowers) workflows — brainstorming, planning, TDD, review — and keeps your Trello board in sync so you always know where you left off.

```
You: "Let's add Spotify history sync"
  > brainstorming fires
  > [Pulse] Card created: "Spotify History Sync"
  > [Pulse] Checked off: brainstorm

You: "looks good, let's plan"
  > writing-plans fires
  > [Pulse] Checked off: plan

  ... 3 weeks later ...

You: "/catchup"
  > Pulse Catchup — Vibepool
  > In Progress:
  >   Spotify History Sync [branch: 6.3-listening-history]
  >   Brainstorm ✓ | Plan ✓ | Implementation (3/12 tasks)
```

## How It Works

Pulse observes your Superpowers workflow through Claude Code hooks. When you brainstorm, plan, implement, or review — Pulse updates a Trello card with a checklist tracking each stage. Cards move from **Todo** to **In Progress** to **Done** automatically.

Your work is tracked per git branch, so parallel features stay organized.

## Skills

| Skill | What it does |
|---|---|
| `/init` | Set up Pulse for a new project — connects to a Trello board, maps lists, checks prerequisites |
| `/pulse-sync` | Manually push status to Trello when working outside the normal workflow |
| `/catchup` | Get back up to speed — reads your board, checks git history, searches past conversations |

## Quick Start

```bash
# 1. Add the marketplace
claude plugin marketplace add impomales/claude-plugins

# 2. Install Pulse
claude plugin install pulse@impomales-plugins

# 3. In any project, run /init to connect a Trello board
```

## Prerequisites

Pulse packages three tools for the best experience. `/init` checks all of these and guides you through setup.

| Dependency | Why |
|---|---|
| [Superpowers](https://github.com/obra/superpowers) | Pulse hooks into its workflow stages (brainstorm, plan, TDD, review) |
| [Episodic Memory](https://github.com/obra/episodic-memory) | `/catchup` searches past conversations for the "what was I thinking" context |
| [Trello MCP](https://www.npmjs.com/package/@delorenj/mcp-server-trello) | All Trello board interactions go through this MCP server |

### Trello MCP Setup

```bash
# Get your API key from https://trello.com/power-ups/admin
# Generate a token at:
#   https://trello.com/1/authorize?expiration=never&scope=read,write&response_type=token&key=YOUR_API_KEY

claude mcp add trello -e TRELLO_API_KEY=<key> -e TRELLO_TOKEN=<token> -- npx @delorenj/mcp-server-trello
```

## How Tracking Works

When Superpowers skills fire, Pulse's `PostToolUse` hook detects them and instructs Claude to update Trello via MCP:

| Workflow Stage | Trello Action |
|---|---|
| Brainstorming | Create card in In Progress, add checklist, check "Brainstorm" |
| Writing Plans | Check off "Plan" |
| TDD / Implementation | Check off "Implementation" |
| Verification | Check off "Review" |
| Finishing Branch | Check off "Done", move card to Done list |

State is stored locally in `.pulse/pulses/<branch>.json` — one file per branch, so parallel work streams don't collide.

## License

MIT
