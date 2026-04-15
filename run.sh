#!/bin/bash
set -euo pipefail

IMAGE_NAME="claude-code-dsp"
CONTAINER_NAME="claude-dsp"

BUILD=false
WORKSPACE=""

# Parse arguments
for arg in "$@"; do
    case "$arg" in
        --build) BUILD=true ;;
        *) WORKSPACE="$arg" ;;
    esac
done

WORKSPACE="${WORKSPACE:-$(pwd)}"

if [ ! -d "$WORKSPACE" ]; then
    echo "Error: workspace '$WORKSPACE' is not a directory"
    exit 1
fi

# Build if image doesn't exist or --build flag passed
if [ "$BUILD" = true ] || ! docker image inspect "$IMAGE_NAME" >/dev/null 2>&1; then
    echo "Building image..."
    docker build -t "$IMAGE_NAME" "$(dirname "$0")"
fi

echo "Starting container with workspace: $WORKSPACE"

# Pass host git identity into the container
GIT_USER_NAME="$(git config --global user.name 2>/dev/null || true)"
GIT_USER_EMAIL="$(git config --global user.email 2>/dev/null || true)"

docker run -it --rm \
    --name "$CONTAINER_NAME" \
    --cap-add=NET_ADMIN \
    --cap-add=NET_RAW \
    -e GIT_USER_NAME="$GIT_USER_NAME" \
    -e GIT_USER_EMAIL="$GIT_USER_EMAIL" \
    -v "$WORKSPACE":/workspace \
    -v "$HOME/.claude":/home/node/.claude \
    -v claude-code-history:/commandhistory \
    "$IMAGE_NAME" \
    claude --dangerously-skip-permissions
