#!/usr/bin/env bash
set -Eeuo pipefail

info() { echo "→ $1"; }

info "Installing PI coding agent..."

if command -v pi > /dev/null 2>&1; then
  current_version=$(pi --version 2>/dev/null || echo "unknown")
  info "PI already installed (v${current_version}), upgrading..."
  pi update || echo "Warning: pi update failed, continuing..."
else
  npm install -g --ignore-scripts @earendil-works/pi-coding-agent
fi

# Verify installation
if command -v pi > /dev/null 2>&1; then
  info "PI $(pi --version) installed successfully"
else
  echo "Warning: PI installation failed. Install manually: npm install -g --ignore-scripts @earendil-works/pi-coding-agent"
  exit 1
fi

info "Installing pi-durable runner dependencies..."
npm ci --prefix "$(cd "$(dirname "$0")/.." && pwd)/.pi/durable" --ignore-scripts --no-audit --no-fund

# ~/.pi/agent/AGENTS.md is handled by link.sh — .pi/agent/AGENTS.md is a repo
# symlink to .agents/AGENTS.md, same as .codex/AGENTS.md.
