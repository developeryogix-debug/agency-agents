# AI Dev Tools wired into this repo

This repo ships a small set of Claude Code tools as **committed project config**, so
they load automatically in every Claude Code session opened on the repo — including
every [Conductor](https://conductor.build) worktree — with **no per-workspace
reinstall**. Anything that needs a machine binary is handled by one script:

```bash
./scripts/install-ai-tools.sh      # run once per machine
```

Everything here maps to a real, upstream GitHub project — nothing is hand-rolled.

---

## What's installed

| Tool | What it does | Form | Real source | Loads via |
|------|--------------|------|-------------|-----------|
| **GSD** | "Get Shit Done" spec-driven lifecycle (state, phases, milestones) as MCP tools | MCP server | [`gsd-build/get-shit-done`](https://github.com/gsd-build/get-shit-done) · npm `gsd-mcp-server` | `.mcp.json` → `npx -y gsd-mcp-server` |
| **NotebookLM** | Full programmatic Google NotebookLM (create notebooks, add sources, podcasts/videos/quizzes) | MCP server **+** skill | [`teng-lin/notebooklm-py`](https://github.com/teng-lin/notebooklm-py) | `.mcp.json` → `notebooklm mcp` · skill at `.claude/skills/notebooklm/` |
| **taste** | Anti-slop frontend "good taste" for landing pages / portfolios / redesigns | Skill | [`Leonxlnx/taste-skill`](https://github.com/Leonxlnx/taste-skill) | `.claude/skills/design-taste-frontend/` |
| **ponytail** | Lazy-senior-dev mode: YAGNI, stdlib first, simplest solution that works | Skill (plugin optional) | [`DietrichGebert/ponytail`](https://github.com/DietrichGebert/ponytail) | `.claude/skills/ponytail/` |
| **guardrails** | Deny-rules + secret/commit scanners + destructive-command blocks | Hooks + settings | [`dwarvesf/claude-guardrails`](https://github.com/dwarvesf/claude-guardrails) (lite) | `.claude/settings.json` + `.claude/hooks/` |

### Files added

```
.mcp.json                                    # GSD + NotebookLM MCP servers
.claude/settings.json                        # guardrails: deny-rules + hooks (project-scoped)
.claude/hooks/patterns/secrets.json          # shared secret-pattern list
.claude/hooks/patterns/bip39-english.txt     # BIP39 wordlist (seed-phrase detection)
.claude/hooks/scan-secrets/scan-secrets.sh   # UserPromptSubmit: blocks pasted secrets
.claude/hooks/scan-commit/scan-commit.sh     # PreToolUse(Bash): blocks committing secrets
.claude/skills/design-taste-frontend/SKILL.md
.claude/skills/ponytail/SKILL.md
.claude/skills/notebooklm/SKILL.md
scripts/install-ai-tools.sh                  # per-machine binaries + activation hints
```

The guardrails hook paths use `$CLAUDE_PROJECT_DIR`, so they resolve correctly inside
any Conductor worktree without editing.

---

## First-run / activation

- **Skills** (taste, ponytail, notebooklm): active immediately — Claude picks them up by
  description, or invoke `/design-taste-frontend`, `/ponytail`, `/notebooklm`.
- **GSD MCP**: launches on demand via `npx`. On first use Claude Code asks you to approve
  the project MCP server (`enableAllProjectMcpServers` is intentionally left `false`).
- **NotebookLM MCP**: needs the CLI on PATH first — `./scripts/install-ai-tools.sh`
  runs `uv tool install "notebooklm-py[browser]"`; then authenticate once with
  `notebooklm login`.
- **guardrails**: the scanners require `jq`. The script checks for it; install with
  `brew install jq` / `apt install jq` if missing.
- **ponytail plugin** (optional, adds `-review`/`-audit`/`-debt` commands) — inside Claude Code:
  ```
  /plugin marketplace add DietrichGebert/ponytail
  /plugin install ponytail@ponytail        (send as two separate prompts)
  ```

---

## Conductor: same account? reinstall per workspace?

[Conductor](https://conductor.build) runs several Claude Code agents in parallel, each in
its **own git worktree of this repo, on your Mac**. Practical answers:

- **Same account — no separate login.** Conductor reuses the Claude Code / Claude
  subscription you're already signed into on that machine. You do **not** create or
  "reinstall" a second account for it.
- **No per-workspace reinstall of these tools.** Because GSD, NotebookLM (MCP), the three
  skills, and guardrails are committed **in the repo**, every Conductor worktree checks
  them out and loads them automatically. That's the reason they're project-scoped rather
  than dropped into your global `~/.claude`.
- **Per-machine binaries: install once, not per worktree.** The `notebooklm` CLI and `jq`
  live on the machine's PATH and are shared by all worktrees on that Mac — run
  `./scripts/install-ai-tools.sh` **once per machine**, not once per Conductor workspace.
- **Global `~/.claude` tools are shared within a machine, not across machines.** All
  Conductor worktrees on the same Mac share one `$HOME/.claude` (so a global skill/plugin
  or `notebooklm login` you set up once is visible to all of them). A *different* computer
  is a fresh machine: re-run the script and `notebooklm login` there. Nothing in this repo
  needs re-cloning — `git pull` brings the config with it.

**TL;DR:** commit-in-repo config → zero reinstall across worktrees and machines; the only
per-machine step is `./scripts/install-ai-tools.sh` (+ `notebooklm login`), and Conductor
uses your existing account, not a new one.

---

## Attribution & licenses

The skill and guardrails files under `.claude/` are vendored verbatim from their upstream
projects (linked in the table above). Each remains under its own license — see the source
repos for full terms (taste-skill, ponytail, notebooklm-py and claude-guardrails are all
MIT-licensed). To refresh a vendored copy, re-run the relevant step in
`scripts/install-ai-tools.sh` or re-copy from upstream.
