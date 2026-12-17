# Egress-blocked trial

Do this before relying on anything. Nothing in this repo has been tested with outbound traffic blocked.

## 1. Build the rig

- A machine with a default-deny outbound firewall that logs dropped packets. Allow only the host and port of your model endpoint (and localhost).
- Install a pinned Claude Code. Apply `config/claude-code-airgap.settings.example.json`.
- Start Claude Code interactively (not only with `-p`) and watch the firewall log.

Pass: it starts, answers a prompt through your endpoint, and the log shows no dropped packets to other hosts.
If it fails: try setting `"hasCompletedOnboarding": true` in `~/.claude.json`. Some versions were reported to contact api.anthropic.com at startup anyway.

## 2. Prove the model can use tools

- Set the model's context to 64K or more.
- Ask it to create a file with Write, then change it with Edit, then call one simple MCP tool.

Pass: all three work in 5 tries out of 5. If not, try another model before going further.

## 3. Add apps one at a time

1. Vikunja plus its MCP server: list tasks, then create one.
2. Skills: copy `skills/vikunja-tasks`, test, then `daily-review`.
3. Mail, read-only: connect one read-only mail server, test listing and reading. Check `/mcp` for tool names and add every send, delete, move and forward tool to `permissions.deny`.
4. `skills/mail-to-tasks`: run it on a test mailbox first.

## 4. Review third-party code

Read every SKILL.md and every MCP server's source from the bundle before use. Pin versions. Re-run the firewall check after each addition.
