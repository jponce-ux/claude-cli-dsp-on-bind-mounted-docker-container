#!/bin/bash
set -euo pipefail

echo "=== Claude Code Container ==="

# Initialize firewall (requires NET_ADMIN capability)
echo "Initializing firewall..."
if sudo /usr/local/bin/init-firewall.sh; then
    echo "Firewall active."
else
    echo "WARNING: Firewall setup failed. Refusing to start in DSP mode without firewall."
    echo "Make sure you ran with: --cap-add=NET_ADMIN --cap-add=NET_RAW"
    exit 1
fi

# Configure git identity from host if provided
if [ -n "${GIT_USER_NAME:-}" ]; then
    git config --global user.name "$GIT_USER_NAME"
    echo "Git user.name: $GIT_USER_NAME"
fi
if [ -n "${GIT_USER_EMAIL:-}" ]; then
    git config --global user.email "$GIT_USER_EMAIL"
    echo "Git user.email: $GIT_USER_EMAIL"
fi

echo ""
echo "Ready. Claude Code is available with --dangerously-skip-permissions."
echo "Usage: claude --dangerously-skip-permissions"
echo ""

# Reset terminal state and disable bracketed paste (fixes paste on WSL2)
stty sane 2>/dev/null || true
printf '\e[?2004l'

exec "$@"
