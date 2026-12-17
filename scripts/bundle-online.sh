#!/usr/bin/env bash
# Run on a machine WITH internet. Needs: docker, git, python3 + pip, npm.
# Produces airgap-bundle.tar.gz. Edit the lists below to choose what goes in.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$REPO_DIR/airgap-bundle"
rm -rf "$OUT"
mkdir -p "$OUT"/{images,wheels,npm,third_party,skills,deploy,config,docs}

# Target platform for Python wheels. Change if the closed network differs.
PY_PLATFORM="${PY_PLATFORM:-win_amd64}"
PY_VERSION="${PY_VERSION:-3.12}"

echo "== Docker images"
IMAGES=(vikunja/vikunja:latest)   # pin exact tags for reproducible bundles
if [ "${SKIP_DOCKER:-0}" = "1" ]; then
  echo "SKIP_DOCKER=1: skipping images"
else
  for img in "${IMAGES[@]}"; do
    docker pull "$img"
    docker save "$img" -o "$OUT/images/$(echo "$img" | tr '/:' '__').tar"
  done
fi

echo "== Python wheels (connectors)"
PY_PKGS=(joplin-mcp)   # outlook-mcp-readonly is NOT on PyPI: it is cloned below, build its wheels yourself
for p in "${PY_PKGS[@]}"; do
  pip download --only-binary=:all: --platform "$PY_PLATFORM" --python-version "$PY_VERSION" \
    --implementation cp --abi "cp${PY_VERSION//./}" -d "$OUT/wheels" "$p" \
    || echo "WARN: could not fetch wheel for $p (check name, or build from source)"
done

echo "== npm packages"
# Claude Code ships its native binary through per-platform optional dependencies, so a plain
# "npm pack" is not enough. Install for the target platform into a folder and carry that folder.
NPM_OS="${NPM_OS:-win32}"; NPM_CPU="${NPM_CPU:-x64}"
mkdir -p "$OUT/npm/claude-code-install"
( cd "$OUT/npm/claude-code-install" && npm init -y >/dev/null && npm install --os="$NPM_OS" --cpu="$NPM_CPU" @anthropic-ai/claude-code vikunja-mcp ) \
  || echo "WARN: npm install for $NPM_OS/$NPM_CPU failed"

echo "== Third-party repos cloned for reading (MCP servers and the unlicensed starter kit)"
REPOS=(
  https://github.com/ArtemXTech/claude-code-obsidian-starter
  https://github.com/aimbitgmbh/vikunja-mcp
  https://github.com/alondmnt/joplin-mcp
  https://github.com/igorolv/mail-mcp-server
  https://github.com/r-rohit/outlook-mcp-readonly
)
for r in "${REPOS[@]}"; do
  name="$(echo "$r" | sed -E 's#https://github.com/##; s#/#-#')"
  git clone --depth 1 "$r" "$OUT/third_party/$name" || echo "WARN: clone failed: $r"
  ( cd "$OUT/third_party/$name" 2>/dev/null && echo "$r $(git rev-parse HEAD)" >> "$OUT/third_party/COMMITS.txt" ) || true
  rm -rf "$OUT/third_party/$name/.git"
done

echo "== Repo files"
cp -r "$REPO_DIR/skills/." "$OUT/skills/"
mkdir -p "$OUT/third_party_skills" && cp -r "$REPO_DIR/third_party_skills/." "$OUT/third_party_skills/"
cp -r "$REPO_DIR/deploy/." "$OUT/deploy/"
cp -r "$REPO_DIR/config/." "$OUT/config/"
cp -r "$REPO_DIR/docs/." "$OUT/docs/"
cp "$REPO_DIR/README.md" "$OUT/"
cp "$REPO_DIR/scripts/install-offline.sh" "$OUT/"

echo "== Checksums"
( cd "$OUT" && find . -type f ! -name SHA256SUMS -print0 | xargs -0 sha256sum > SHA256SUMS )

tar -czf "$REPO_DIR/airgap-bundle.tar.gz" -C "$REPO_DIR" airgap-bundle
echo "Done: $REPO_DIR/airgap-bundle.tar.gz"
echo "Verify on the other side with: sha256sum -c SHA256SUMS"
