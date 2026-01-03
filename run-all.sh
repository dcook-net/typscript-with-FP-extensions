#!/usr/bin/env bash
set -euo pipefail

SKIP_FABLE="${SKIP_FABLE:-0}"

if [ "$SKIP_FABLE" != "1" ]; then
  echo "=== Fable: build ==="
  (cd fable && npm run build)

  echo "=== Fable: test:node (precompiled JS) ==="
  (cd fable && npm run test:node:prebuilt)
else
  echo "=== Fable: skipped (SKIP_FABLE=1) ==="
fi

# PureScript
echo "=== PureScript: build ==="
(cd purescript && npm run build)

echo "=== PureScript: test:ps ==="
(cd purescript && npm run test:ps)

echo "=== PureScript: test:node ==="
(cd purescript && npm run test:node)

# ReScript
echo "=== ReScript: build ==="
(cd rescript && npm run build)

echo "=== ReScript: test ==="
(cd rescript && npm test)

# Gleam
echo "=== Gleam: build ==="
(cd gleam && npm run build)

echo "=== Gleam: test:node ==="
(cd gleam && npm run test:node)

echo "=== All samples: OK ==="
