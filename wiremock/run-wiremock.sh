#!/usr/bin/env bash
set -euo pipefail

# Run WireMock in Docker on port 8081 using the local mappings in this directory.
# Uses the official wiremock/wiremock image by default; override with WIREMOCK_IMAGE if needed.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WIREMOCK_IMAGE="${WIREMOCK_IMAGE:-wiremock/wiremock:latest}"
CONTAINER_NAME="${WIREMOCK_CONTAINER_NAME:-wiremock-pricing}"
HOST_PORT="${WIREMOCK_PORT:-8081}"
CONTAINER_PORT=8080

if ! command -v docker >/dev/null 2>&1; then
  echo "docker is not installed or not on PATH" >&2
  exit 1
fi

docker run --rm \
  --name "$CONTAINER_NAME" \
  -p "${HOST_PORT}:${CONTAINER_PORT}" \
  -v "$SCRIPT_DIR:/home/wiremock" \
  "$WIREMOCK_IMAGE" \
  --root-dir /home/wiremock
