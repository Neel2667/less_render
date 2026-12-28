#!/usr/bin/env bash
set -euo pipefail
# Usage: ./tools/download_and_decrypt.sh <release_tag> /path/to/output_dir

TAG="${1:-}"
OUT_DIR="${2:-./decrypted_out}"
KEY_FILE="${RENDER_KEY_FILE:-$HOME/.less_render_key}"

if [ -z "$TAG" ]; then
  echo "Usage: $0 <release_tag> [output_dir]"
  echo "Recent releases:"
  gh release list -R Neel2667/less_render -L 5
  exit 1
fi
if [ ! -f "$KEY_FILE" ]; then
  echo "Key file not found: $KEY_FILE"
  exit 1
fi

export RENDER_KEY="$(cat "$KEY_FILE")"
TMP_DIR="/tmp/${TAG}_dl"
rm -rf "$TMP_DIR"
mkdir -p "$TMP_DIR" "$OUT_DIR"

echo "1/3 Downloading encrypted assets from $TAG..."
gh release download "$TAG" -R Neel2667/less_render -D "$TMP_DIR"

echo "2/3 Decrypting..."
for f in "$TMP_DIR"/*.enc; do
  base="$(basename "$f" .enc)"
  openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -md sha256 \
    -in "$f" \
    -out "$OUT_DIR/$base" \
    -pass env:RENDER_KEY
  echo "  -> $OUT_DIR/$base"
done

for gz in "$OUT_DIR"/*.tar.gz; do
  [ -f "$gz" ] && tar -xzf "$gz" -C "$OUT_DIR" && rm -f "$gz"
done

rm -rf "$TMP_DIR"
echo "3/3 Done! Files saved in: $OUT_DIR"
ls -lh "$OUT_DIR"
