# phone-agent

A Claude Code agent workspace for an Android phone (Pixel Terminal app / Debian ARM64): front file, one-line setup, and house rules.

## What it is

- `CLAUDE.md` — the front file. Claude Code reads it every session: who it is, how it talks, how it works, and the hard lines.
- `setup.sh` — installs git, the coding tools (Python, Node, build tools, ripgrep, GitHub CLI) and Claude Code, and sets up the agent's space at `~/agent` (projects in `~/agent/code`).

## Requirements

- An Android phone with the **Terminal** app (Linux development environment). Not Termux.
- A paid Claude plan (Pro, Max, Team or Enterprise) to sign in to Claude Code.

## Install (in the phone's Terminal app)

```bash
sudo apt-get update && sudo apt-get install -y git && git clone https://github.com/Milites-Christi/phone-agent ~/phone-agent && bash ~/phone-agent/setup.sh
```

Then:

```bash
cd ~/agent && claude
```

The first time, it shows a sign-in link. Open it, sign in, and come back.

## Code with GitHub (once)

```bash
gh auth login
```

Choose GitHub.com, HTTPS, Yes (authenticate Git), Login with a web browser. You sign in yourself; the agent never sees a token. After that it can clone, branch, push and hand you PR text, the same as on a laptop. It never merges or deploys.

## Update the front file

After `CLAUDE.md` changes on GitHub:

```bash
git -C ~/phone-agent pull && bash ~/phone-agent/setup.sh
```

This refreshes `~/agent/CLAUDE.md` only. Your work and `~/agent/LOG.md` are kept.

## Privacy

This repo is public. Keep names, accounts, keys and wallets out of it. Personal notes go in `~/.claude/CLAUDE.md` on the phone.
