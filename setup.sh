#!/usr/bin/env bash
# phone-agent setup — for the Android Terminal app (Debian, ARM64).
# Safe to run again: it refreshes ~/agent/CLAUDE.md from this repo and never touches your work or ~/agent/LOG.md.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SPACE="$HOME/agent"

say()  { printf '\n==== %s\n' "$*"; }
stop() { printf '\nSTOPPED: %s\n' "$*" >&2; exit 1; }

# ---- 1/6 the right place
say "1/6 checking this is the Terminal app's Debian on ARM64"
case "${PREFIX:-}" in *com.termux*) stop "this is Termux. Claude Code needs the Terminal app's Debian. Open the Terminal app and run this there." ;; esac
[ -r /etc/debian_version ] || stop "this is not Debian. Use the Android Terminal app."
arch="$(uname -m)"
case "$arch" in aarch64|arm64) echo "  arch: $arch (ok)";; *) stop "architecture is $arch, expected aarch64/arm64.";; esac
[ "$(id -u)" -ne 0 ] || stop "do not run this as root or with sudo. Run: bash ~/phone-agent/setup.sh"
echo "  Debian $(cat /etc/debian_version)"

# ---- 2/6 basic tools
say "2/6 installing git, curl, ca-certificates (asks for sudo)"
sudo apt-get update -y
sudo apt-get install -y git curl ca-certificates

# ---- 3/6 Claude Code (Anthropic's official installer; picks the ARM64 build itself; installs under your home, no sudo)
if command -v claude >/dev/null 2>&1 || [ -x "$HOME/.local/bin/claude" ]; then
  say "3/6 Claude Code already installed; skipping (it updates itself)"
else
  say "3/6 installing Claude Code"
  curl -fsSL https://claude.ai/install.sh | bash
fi

# ---- 4/6 PATH
say "4/6 making sure ~/.local/bin is on PATH"
case ":$PATH:" in *":$HOME/.local/bin:"*) echo "  already on PATH";; *)
  if ! grep -qs 'HOME/.local/bin' "$HOME/.bashrc"; then
    # shellcheck disable=SC2016  # literal $HOME/$PATH must land in .bashrc
    printf '\n# phone-agent: Claude Code lives here\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$HOME/.bashrc"
    echo "  added to ~/.bashrc"
  fi
  export PATH="$HOME/.local/bin:$PATH";;
esac

# ---- 5/6 the agent's space
say "5/6 setting up $SPACE"
mkdir -p "$SPACE"
cp "$REPO_DIR/CLAUDE.md" "$SPACE/CLAUDE.md"
[ -f "$SPACE/LOG.md" ] || printf '# Agent log\n\n' > "$SPACE/LOG.md"
printf -- '- %s: setup.sh ran (repo %s)\n' "$(date -u +%Y-%m-%dT%H:%MZ)" "$(git -C "$REPO_DIR" rev-parse --short HEAD 2>/dev/null || echo unknown)" >> "$SPACE/LOG.md"
echo "  CLAUDE.md refreshed; LOG.md ready (your work is never touched)"

# ---- 6/6 checks
say "6/6 checks"
claude --version || stop "claude did not run. Close the Terminal app, reopen it, and run: claude --version"
mem_kb="$(awk '/MemTotal/ {print $2}' /proc/meminfo)"
mem_gb=$(( mem_kb / 1024 / 1024 ))
echo "  memory for Linux: ~${mem_gb} GB (Claude Code wants 4 GB or more)"
[ "$mem_gb" -ge 4 ] || echo "  NOTE: under 4 GB. It may still run; if it is slow or crashes, raise the Linux memory in the Terminal app's settings."
echo "  free storage: $(df -h "$HOME" | awk 'NR==2 {print $4}')"

cat <<'EOF'

DONE. Next:
  cd ~/agent && claude
First time only: it shows a sign-in link. Open it, sign in with your Claude account, then come back to the Terminal.
EOF
