---
name: vikunja-tasks
description: Manage tasks in Vikunja through its MCP server. Use when the user asks to list, add, update, complete or organize tasks, projects or labels in Vikunja.
---

# Vikunja tasks

Tool names differ between Vikunja MCP servers. Run `/mcp` once to see the exact names, then use them.

## Rules

- Reading is always fine. Creating and updating needs a clear instruction from the user.
- Ask before deleting anything. Prefer marking done over deleting.
- Before creating a task, search for an existing one with a similar title and show it instead of creating a duplicate.
- Never print the API token or the contents of the environment.
- If a tool returns 401 or 403, stop and tell the user the token is missing or lacks the permission. Do not try other routes.

## Common requests

- "What is open?" - list open tasks, grouped by project, overdue first.
- "Add X to Y" - find project Y (ask if several match), create the task, confirm with title and project.
- "Done with X" - find the task, show it, mark it done.
- "Move X to Y" - show the task and both projects, then update.

Report each change in one line: what changed, in which project.
