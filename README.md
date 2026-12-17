# airgap-ai-tasks

Notes, tasks and Outlook with Claude Code in a closed (air-gapped) network.

This repo has three parts:

1. `skills/` - three original Claude Code skills (mail to tasks, daily review, Vikunja tasks).
2. `deploy/` and `config/` - a Vikunja compose file and an example Claude Code settings file.
3. `scripts/` - one script to run on a machine WITH internet that collects everything into a single bundle, and one to install that bundle inside the closed network.

Nothing here has been tested with outbound traffic blocked. Treat every file as a starting point and prove it in the trial described in `docs/TESTING.md`.

## Catalog: open-source apps and connectors

| Item | What it is | Why it is here | Source |
|---|---|---|---|
| Vikunja | Self-hosted task manager, single binary or Docker image, SQLite option, REST API | Main task app | https://github.com/go-vikunja/vikunja |
| Joplin | Open-source notes with to-dos and a built-in localhost MCP server | Notes and tasks in one app | https://github.com/laurent22/joplin |
| vikunja-mcp (aimbitgmbh) | Community MCP server for Vikunja | Lets Claude Code manage tasks | https://github.com/aimbitgmbh/vikunja-mcp |
| joplin-mcp (alondmnt) | Community MCP server for Joplin, deletes off by default | Optional | https://github.com/alondmnt/joplin-mcp |
| outlook-mcp-readonly (r-rohit) | Read-only COM server for classic Outlook | Mail input, cannot send or delete | https://github.com/r-rohit/outlook-mcp-readonly |
| mail-mcp-server (igorolv) | Syncs on-prem Exchange mail to local files over EWS or IMAP | Alternative mail input | https://github.com/igorolv/mail-mcp-server |

Packaging: `joplin-mcp` is on PyPI and `vikunja-mcp` is on npm, so the bundle script downloads them. `outlook-mcp-readonly` and `mail-mcp-server` are NOT on PyPI; the script clones their source into `third_party/`, and you must read it and download their Python dependencies yourself (`pip download -r requirements.txt` on a connected machine, matching the closed network's Windows/Python version).

All connectors above are small community projects. None has been audited. Read the source and pin the version before use.

## Third-party skills (vendored in `third_party_skills/`)

These four are MIT-licensed, so they are copied in with their LICENSE file and a SOURCE.txt (URL and commit). Obsidian itself is not open source.

| Folder | What it does | Notes |
|---|---|---|
| `zpankz-obsidian-skills/tasks` | Writes valid syntax for the Obsidian Tasks plugin | Installed as `obsidian-tasks` |
| `ballred-obsidian-claude-pkm/skills` | 13 vault skills: daily, weekly, monthly, review, goal-tracking, project, search and more | Installed as `pkm-*`, except `push` and `upgrade` (git push and self-update do not fit a closed network) |
| `talent-factory-obsidian/obsidian` | TaskNotes API tasks, daily briefings, weekly review, wiki skills | Installer copies only `tasknotes`, `weekly-review`, `ideas` as `tf-*`. The `today` skill is built around Gmail and Plane. Its scripts talk only to localhost |
| `skaji18-task-tracker/task-tracker` | Markdown tasks with inbox and done folders, daily log, add/done/list/delete commands | A plugin with a SessionStart hook that runs a script. Not auto-installed. Read `hooks/` and `scripts/` first |

NOT included: the ArtemXTech `claude-code-obsidian-starter` (query, tasknotes and review skills). I found no license file in it, so I did not copy it. `scripts/bundle-online.sh` still clones it into the bundle for you to read, and you decide whether to use it.

Obsidian plugins these skills expect (Tasks, TaskNotes) are installed by copying their folder into `<vault>/.obsidian/plugins/`.

## Skills in this repo

- `skills/mail-to-tasks` - reads mail (read-only), proposes tasks, writes only the ones you approve.
- `skills/daily-review` - builds a short plan from open and overdue tasks.
- `skills/vikunja-tasks` - rules for managing Vikunja through its MCP server.

Copy a skill by copying its folder into `~/.claude/skills/` (or a project's `.claude/skills/`).

## Quick start

On a machine with internet:

```
./scripts/bundle-online.sh
```

This produces `airgap-bundle.tar.gz`. Move it across with your approved transfer method. Inside the closed network:

```
tar -xzf airgap-bundle.tar.gz && cd airgap-bundle
./install-offline.sh
```

Then:

1. Start Vikunja: `cd deploy/vikunja && docker compose up -d`, open http://localhost:3456, create a user and an API token.
2. Copy `config/claude-code-airgap.settings.example.json` to `~/.claude/settings.json`, fill in your internal endpoint and token.
3. Register the connectors you chose with `claude mcp add`, then run `/mcp` inside Claude Code to see the exact tool names.
4. Follow `docs/TESTING.md` before trusting any of it.

## Settings notes

The example settings file comes from Claude Code documentation and issue reports, not from a tested run. Known gaps:

- Interactive startup in some versions was reported to call api.anthropic.com despite a base URL. A default-deny firewall that allows only your model endpoint is the real control.
- Deny rules for mail-writing tools need the exact tool names from `/mcp`. Add them to `permissions.deny` after install.
- Keep MCP servers to the minimum. One report found that hundreds of tool definitions made a small model stop calling tools.
