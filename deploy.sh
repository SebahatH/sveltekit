#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

HASH=$(sha256sum package-lock.json | cut -d' ' -f1)
if [ "$(cat node_modules/.lock-hash 2>/dev/null)" != "$HASH" ]; then
  echo "lockfile changed -> npm ci"
  npm ci
  echo "$HASH" > node_modules/.lock-hash
fi

REL="releases/$(date +%s)"
mkdir -p releases
npm run build            # adapter-node writes ./build
mv build "$REL"
ln -sfn "$REL" current.tmp && mv -Tf current.tmp current
mkdir -p tmp && touch tmp/restart.txt
echo "deployed $REL"
