#!/usr/bin/env bash
set -euo pipefail

# Run WireMock standalone on port 8081 using the local mappings in this directory.
# Assumes a WireMock standalone JAR is present alongside this script as
#   wiremock-standalone.jar
# You can download a specific version from https://wiremock.org/docs/download-and-installation/

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
JAR_PATH="$SCRIPT_DIR/wiremock-standalone.jar"

if [ ! -f "$JAR_PATH" ]; then
  echo "WireMock JAR not found at $JAR_PATH" >&2
  echo "Download wiremock-standalone.jar and place it in the wiremock/ directory." >&2
  exit 1
fi

java -jar "$JAR_PATH" \
  --port 8081 \
  --root-dir "$SCRIPT_DIR"
