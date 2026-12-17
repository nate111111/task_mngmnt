#!/usr/bin/env bash
# Run inside the closed network, from the unpacked airgap-bundle folder.
# Linux/macOS/WSL shell. On native Windows, run the equivalent commands by hand.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

echo "== Verify checksums"
sha256sum -c SHA256SUMS --quiet

echo "== Load Docker images"
if command -v docker >/dev/null; then
  for f in images/*.tar; do [ -e "$f" ] && docker load -i "$f"; done
else
  echo "docker not found, skipping images"
fi

echo "== Install Python connectors from local wheels"
if ls wheels/*.whl >/dev/null 2>&1; then
  python3 -m pip install --no-index --find-links wheels wheels/*.whl || echo "WARN: some wheels failed to install"
fi

echo "== Install Claude Code from local npm tarball (if present)"
if ls npm/anthropic-ai-claude-code-*.tgz >/dev/null 2>&1; then
  npm install -g npm/anthropic-ai-claude-code-*.tgz --offline || echo "WARN: offline npm install failed (dependencies may be needed)"
fi

echo "== Copy this repo's skills into ~/.claude/skills"
mkdir -p "$HOME/.claude/skills"
cp -r skills/* "$HOME/.claude/skills/"

echo "== Copy vendored third-party skills (pure skills only)"
TP=third_party_skills
# Obsidian Tasks syntax skill
[ -d $TP/zpankz-obsidian-skills/tasks ] && cp -r $TP/zpankz-obsidian-skills/tasks "$HOME/.claude/skills/obsidian-tasks"
# ballred PKM skills, EXCEPT push (git push) and upgrade (fetches updates) which do not fit a closed network
for d in $TP/ballred-obsidian-claude-pkm/skills/*/; do
  n="$(basename "$d")"; case "$n" in push|upgrade) continue;; esac
  cp -r "$d" "$HOME/.claude/skills/pkm-$n"
done
# talent-factory skills that work on a vault (wiki-* and today need extra setup; copy only these)
for n in tasknotes weekly-review ideas; do
  [ -d $TP/talent-factory-obsidian/obsidian/skills/$n ] && cp -r $TP/talent-factory-obsidian/obsidian/skills/$n "$HOME/.claude/skills/tf-$n"
done
echo "NOT auto-installed: skaji18-task-tracker (plugin with a SessionStart hook that runs scripts) and the rest of talent-factory-obsidian. Read them, then load as local plugins if you want them."

echo
echo "Done. Next:"
echo "  1. cd deploy/vikunja and edit docker-compose.yml (set the JWT secret), then: docker compose up -d"
echo "  2. Copy config/claude-code-airgap.settings.example.json to ~/.claude/settings.json and fill it in"
echo "  3. Read third_party/ before copying anything from it. Commit hashes are in third_party/COMMITS.txt"
echo "  4. Follow docs/TESTING.md"
