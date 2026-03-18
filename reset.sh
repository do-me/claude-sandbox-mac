#!/bin/bash
# Destroy the persistent sandbox container so it gets recreated fresh next time.
set -e

CONTAINER_NAME="claude-sandbox"

EXISTING=$(container list -a --format json 2>/dev/null \
  | jq -r ".[] | select(.name == \"$CONTAINER_NAME\") | .name" 2>/dev/null || true)

if [ -n "$EXISTING" ]; then
  echo "Stopping and removing sandbox container..."
  container stop "$CONTAINER_NAME" 2>/dev/null || true
  container rm "$CONTAINER_NAME" 2>/dev/null || true
  echo "Done. Run .dev/sandbox.sh to create a fresh one."
else
  echo "No sandbox container found."
fi
