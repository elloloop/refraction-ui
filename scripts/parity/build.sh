#!/usr/bin/env bash
# Builds the React and the Flutter app that scripts/parity/compare.mjs looks at. The packages have to be built.
set -euo pipefail
cd "$(dirname "$0")/../.."
node scripts/parity/registry.mjs
out="$PWD/packages/flutter/example/build/web-parity"
(cd docs-site && pnpm exec vite build --config parity/vite.config.mjs --logLevel warn) &
react=$!
(cd packages/flutter/example && flutter build web --release --no-web-resources-cdn --target lib/parity.dart --output "$out")
wait "$react"
