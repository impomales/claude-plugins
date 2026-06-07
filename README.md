# impomales-plugins

A personal Claude Code plugin marketplace.

## Plugins

| Plugin | Repo | Description |
|---|---|---|
| **Pulse** | [impomales/pulse](https://github.com/impomales/pulse) | Automatic development progress tracking via Trello. Hooks into Superpowers workflows and keeps your board in sync. |

## Install

```bash
# Add the marketplace
claude plugin marketplace add impomales/claude-plugins

# Install a plugin
claude plugin install pulse@impomales-plugins
```

## Releasing a Plugin Update

Each plugin lives in its own repo. To release a new version:

1. Develop and tag in the plugin repo (e.g., `impomales/pulse`)
2. Update the `sha` in `.claude-plugin/marketplace.json` to point to the new commit
3. Push the marketplace — users pick up the update with `claude plugin update`
