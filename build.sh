#!/bin/bash
# Build (or rebuild) the claude-sandbox image.
# Run this once per project, or when you want to update the Claude CLI.
set -e
cd "$(dirname "$0")"

echo "Building claude-sandbox image..."
container build -t claude-sandbox .
echo "Done. Image 'claude-sandbox' is ready."
