#!/usr/bin/env bash
# install-ai-tools.sh
#
# One-shot setup for the AI dev tools wired into this repo. Most of the tooling
# is already committed as project config (.mcp.json + .claude/), so it loads
# automatically in every Claude Code session opened on this repo — including
# every Conductor worktree. This script only installs the pieces that need a
# per-machine binary on your PATH, and prints the commands that must be run
# inside Claude Code itself.
#
# Safe to re-run; every step is idempotent or a no-op when already satisfied.
#
# Tools covered:
#   - GSD (gsd-mcp-server) ............. MCP, .mcp.json ....... zero-install (npx)
#   - NotebookLM (notebooklm-py) ....... MCP + skill .......... needs `uv tool install`
#   - taste (design-taste-frontend) .... skill ................ vendored (+ optional update)
#   - ponytail ......................... skill (+ MCP option) . vendored (+ optional plugin)
#   - guardrails (dwarvesf) ............ hooks/deny-rules ..... vendored project-scoped
set -euo pipefail

BOLD=$'\033[1m'; DIM=$'\033[2m'; GREEN=$'\033[32m'; YELLOW=$'\033[33m'; RESET=$'\033[0m'
say()  { printf '%s\n' "$*"; }
head() { printf '\n%s== %s ==%s\n' "$BOLD" "$*" "$RESET"; }
ok()   { printf '  %s✓%s %s\n' "$GREEN" "$RESET" "$*"; }
note() { printf '  %s%s%s\n' "$DIM" "$*" "$RESET"; }
warn() { printf '  %s!%s %s\n' "$YELLOW" "$RESET" "$*"; }

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

# ---------------------------------------------------------------------------
head "GSD  —  MCP server (get-shit-done lifecycle)"
if command -v npx >/dev/null 2>&1; then
  ok "npx present — GSD runs on demand via .mcp.json (npx -y gsd-mcp-server); nothing to install."
else
  warn "npx not found. Install Node.js 18+ so Claude Code can launch the GSD MCP server."
fi

# ---------------------------------------------------------------------------
head "NotebookLM  —  notebooklm-py (MCP + skill)"
if command -v notebooklm >/dev/null 2>&1; then
  ok "notebooklm CLI already on PATH."
elif command -v uv >/dev/null 2>&1; then
  say "  Installing notebooklm-py (with browser extra) via uv…"
  uv tool install "notebooklm-py[browser]"
  ok "notebooklm-py installed."
else
  warn "uv not found. Install uv (https://docs.astral.sh/uv/) then re-run, or: pipx install \"notebooklm-py[browser]\""
fi
note "One-time auth (opens a browser):  notebooklm login"
note "The .mcp.json 'notebooklm' server calls 'notebooklm mcp' — it needs the login above."

# ---------------------------------------------------------------------------
head "taste  —  design-taste-frontend skill"
ok "Vendored at .claude/skills/design-taste-frontend/ (loads automatically)."
note "To pull the latest upstream version instead of the vendored copy:"
note "  npx skills add https://github.com/Leonxlnx/taste-skill --skill design-taste-frontend"

# ---------------------------------------------------------------------------
head "ponytail  —  lazy-senior-dev skill"
ok "Vendored at .claude/skills/ponytail/ (loads automatically)."
note "Prefer the full plugin (adds ponytail-review / -audit / -debt commands)? Run inside Claude Code:"
note "  /plugin marketplace add DietrichGebert/ponytail"
note "  /plugin install ponytail@ponytail        (send as two separate prompts)"

# ---------------------------------------------------------------------------
head "guardrails  —  dwarvesf/claude-guardrails (lite)"
ok "Vendored project-scoped: .claude/settings.json deny-rules + .claude/hooks/ scanners."
if command -v jq >/dev/null 2>&1; then
  ok "jq present — the scan-commit / scan-secrets hooks will run."
else
  warn "jq NOT found. The guardrails hooks require jq. Install it:  brew install jq  |  apt install jq"
fi
note "Want the guardrails applied to EVERY repo (global ~/.claude), not just this one?"
note "  git clone https://github.com/dwarvesf/claude-guardrails && cd claude-guardrails && ./install.sh full"

# ---------------------------------------------------------------------------
head "Done"
say "Project-scoped tools (GSD, NotebookLM MCP, all 3 skills, guardrails) load automatically"
say "the next time you open this repo in Claude Code. First use of an MCP server will ask"
say "for your approval (enableAllProjectMcpServers is intentionally left false)."
say ""
say "See ${BOLD}AI-TOOLS.md${RESET} for what each tool does and the Conductor / multi-machine notes."
