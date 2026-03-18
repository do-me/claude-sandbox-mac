#!/bin/bash
set -e

CONTAINER_NAME="claude-sandbox"
WORKSPACE="$(pwd)"

# Ensure Apple Container service is running
if ! container system status &>/dev/null; then
  container system start
fi

# Check if the persistent container already exists
EXISTING=$(container list -a --format json 2>/dev/null \
  | jq -r ".[] | select(.name == \"$CONTAINER_NAME\") | .name" 2>/dev/null || true)

if [ -z "$EXISTING" ]; then
  # First run — create the container (no --rm, stays around)
  echo "Creating persistent sandbox container..."
  container run -it \
    --name "$CONTAINER_NAME" \
    --cpus 2 --memory 4G \
    -v "$WORKSPACE:/workspace" \
    -v "$HOME/.claude:/home/node/.claude" \
    --mount "type=bind,source=$HOME/Downloads,target=/home/node/Downloads,readonly" \
    ${ANTHROPIC_API_KEY:+-e ANTHROPIC_API_KEY="${ANTHROPIC_API_KEY}"} \
    -u node -w /workspace \
    "$CONTAINER_NAME" \
    claude --dangerously-skip-permissions "$@"
else
  # Container exists — check if it's running
  RUNNING=$(container list --format json 2>/dev/null \
    | jq -r ".[] | select(.name == \"$CONTAINER_NAME\") | .name" 2>/dev/null || true)

  if [ -z "$RUNNING" ]; then
    # Stopped — start it and attach
    echo "Starting sandbox..."
    container start -ai "$CONTAINER_NAME"
  else
    # Already running — exec into it
    echo "Attaching to running sandbox..."
    exec container exec -it \
      -u node -w /workspace \
      ${ANTHROPIC_API_KEY:+-e ANTHROPIC_API_KEY="${ANTHROPIC_API_KEY}"} \
      "$CONTAINER_NAME" \
      claude --dangerously-skip-permissions "$@"
  fi
fi
