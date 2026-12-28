#!/usr/bin/env bash
set -euo pipefail
# Usage: ./tools/push_episode.sh /path/to/episode_dir ep06 [render_shorts:true|false] [build_previews:true|false]

EP_DIR="${1:-}"
TAG="${2:-ep}"
SHORTS="${3:-true}"
PREVIEWS="${4:-true}"
KEY_FILE="${RENDER_KEY_FILE:-$HOME/.less_render_key}"

if [ -z "$EP_DIR" ] || [ ! -d "$EP_DIR" ]; then
  echo "Usage: $0 /path/to/episode_dir <tag> [shorts:true|false] [previews:true|false]"
  exit 1
fi
if [ ! -f "$KEY_FILE" ]; then
  echo "Key file not found: $KEY_FILE"
  exit 1
fi

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export RENDER_KEY="$(cat "$KEY_FILE")"
mkdir -p "$REPO_ROOT/bundle"

echo "1/4 Packing episode (excluding node_modules, out, .git)..."
TMP_TAR="/tmp/${TAG}_bundle.tar.gz"
tar --exclude='node_modules' --exclude='out' --exclude='.git' --exclude='audio/vo_kokoro_backup' --exclude='audio/vo_gemini_raw' \
  -czf "$TMP_TAR" -C "$EP_DIR" .

echo "2/4 Encrypting with AES-256-CBC (PBKDF2)..."
openssl enc -aes-256-cbc -pbkdf2 -iter 200000 -salt -md sha256 \
  -in "$TMP_TAR" \
  -out "$REPO_ROOT/bundle/episode.tar.gz.enc" \
  -pass env:RENDER_KEY
rm -f "$TMP_TAR"
ls -lh "$REPO_ROOT/bundle/episode.tar.gz.enc"

echo "3/4 Pushing encrypted bundle to less_render..."
cd "$REPO_ROOT"
git add bundle/episode.tar.gz.enc
git commit -m "chore: upload encrypted bundle for ${TAG}" --allow-empty
git push

echo "4/4 Triggering encrypted render workflow..."
gh workflow run render_encrypted.yml \
  -f episode_tag="$TAG" \
  -f render_shorts="$SHORTS" \
  -f build_previews="$PREVIEWS"

echo "Done! Check status with: gh run list -R Neel2667/less_render -L 3"
