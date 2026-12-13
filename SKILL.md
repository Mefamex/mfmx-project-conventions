---
name: mfmx-project-conventions
description: Lightweight, modular disk-memory protocol and engineering conventions for long-running projects developed with AI coding agents (TODO/DONE, NOTES, STRUCTURE, ASK/ASKED, features, Git/PR standards, hooks, and task runners). Use when setting up or following Mefamex project conventions.
---

# MFMX Project Conventions (Agent Skill)

> **Core Principle:** *"Pin memory to disk, not to chat."*  
> **Best Fit:** Solo developers and small teams (1–3 people) running multi-week or multi-month projects with AI coding agents (Claude Code, OpenCode, Antigravity, Cursor, etc.).  
> **Not For:** 2-day hackathons, tiny one-off scripts (use plain code + README), or 15+ person teams already running Jira/Linear + mature CI/CD workflows.

- **Source repository:** `https://github.com/Mefamex/mfmx-project-conventions`
- **Version and changes:** tracked in [`CHANGELOG.md`](./CHANGELOG.md), not pinned here, so this file cannot go stale.
- **Templates and rule documents:** live alongside this `SKILL.md` when the repository is cloned as the skill. If only `SKILL.md` was copied, read them from the source repository or from the user's local clone.
- Keeping rules in a global Skill avoids overwriting project-level `AGENTS.md` / `CLAUDE.md` files (e.g. when `/init` runs) and lets you update conventions across all projects cleanly.

---

## 0. Offline-Safe Sync Rule

- **Never run automatic `git pull` or network checks at the start of every session.** Offline environments, slow networks, or dirty local clones must never block work.
- Check for template updates **only** when setting up a new project or when the user explicitly asks to sync/update conventions. Then run `scripts/check-update.sh` (or `just skill-check-update`); it is read-only and never pulls.
- If an update exists, show the version, the `CHANGELOG.md` link and the manual command, then ask. Never run `git pull --ff-only` without approval; an updated skill only takes effect in a new session.
- Global install (only when the user asks): clone this repository into the agent's skills directory (for example `~/.agents/skills/mfmx-project-conventions`) or run `scripts/install-skill.sh` / `just skill-install`. See README section 4.1.

---

## 1. Modular Structure (Core + Optional Modules)

Do **not** dump every file into a small project. Start with the **Core**, and enable optional modules only when the project genuinely needs them.

### Core (Start here — 5 files + `.gitattributes`)
| File | Purpose | Key Rule |
| :--- | :--- | :--- |
| `docs/TODO.md` | Context Anchor + Inbox + Active Sprint | Top 2–3 sentences anchor the project goal. Process Inbox first if non-empty. |
| `docs/TODO.DONE.md` | Recent finished work (newest first) | **Rolling window (last 10–15 items).** Older entries move to `docs/archive/todo.done/YYYY-MM.md`. Agent never reads `docs/archive/` on startup (uses `grep` only when needed). Record repeatable command + short result (not raw log dumps); authoritative proof lives in CI. |
| `docs/NOTES.md` | Engineering memory ("why") | Trade-offs, **rejected approaches / dead ends**, measured limits, platform quirks. Never delete old decisions; append `Revision:` if changed. Once > ~250–300 lines, move obsolete entries to `docs/archive/notes/YYYY.md`. Read before refactoring or proposing new libraries. |
| `docs/STRUCTURE.md` | Cold-start map (anti-rot) | **Two-part rule:** Keep Section 1 (top-level folders & key entry points, max 10–15 lines) by hand. Do not manually maintain full file lists in growing repos (`git ls-files` on demand). Update only when folders or key entry points change. |
| `.gitignore` + `.gitattributes` | Hygiene & cross-platform EOL | Ignore secrets (`*.local`, `.env`, `config.yaml`). `.gitattributes` enforces `* text=auto eol=lf` (CRLF for `*.bat`/`*.cmd`/`*.ps1`), binary protection, and `docs/TODO.DONE.md merge=union` (local merge/rebase only; verify order/spacing after merge). |

### Optional Modules (Enable as needed)
- **Decision Tracking (`docs/ASK.md` + `docs/ASKED/<topic>.md`):** Open blocking questions, auditable "My Own Decision" table, and immutable per-topic decision logs (`_TEMPLATE.md`) with a quick-read Decided Gate at the bottom of `docs/ASK.md`.
- **Configuration & Private Notes (`config.example.yaml`, `.env.example`, `docs/NOTES.local.example.md`):** 12-Factor precedence (`ENV > config.yaml > default`), units in field names (`timeout_sec`, `delay_ms`, `max_size_mb`), zero secrets in tracked files. Read `docs/NOTES.local.md` by full path if present; never copy its content into tracked files, commits, PRs, or CHANGELOG.
- **Feature Docs (`docs/features/`, when 4+ features exist):** One ~100-line "current state" file per feature (`_TEMPLATE.md`), indexed in `docs/features/README.md`. Agent reads only the feature it is working on.
- **Task Runner (choose ONE):** `justfile` (recommended cross-platform, Windows without WSL), `Makefile` (Linux/macOS), or the stack's native runner (`package.json`, `pyproject.toml`). Standard 6 lifecycle targets: `install`, `reinstall`, `update`, `run`, `clean`, `remove` + `lint`, `test`, `verify`, `build`.
- **Versioned Git Hooks (`.githooks/` + `CHANGELOG.md`):** Activated via `git config core.hooksPath .githooks` (automatic in `install`). Two-layer secret scanning: local `gitleaks` (explicit warning if falling back to regex) + server-side CI mirror (cannot be bypassed with `--no-verify`).
- **Rule Reference (`docs/standards/`):** Optional to copy into projects when agents already load this Skill.

---

## 2. Session Startup Read Order

1. `docs/TODO.md` (Context Anchor, Inbox, Active Sprint)
2. `docs/ASK.md` (if present — check the Decided Gate before touching code)
3. `docs/NOTES.md` (constraints and rejected paths)
4. `docs/STRUCTURE.md` (cold-start layout)
5. Only if working on a specific feature: that single file from `docs/features/README.md`
6. If present: `docs/NOTES.local.md` (by full path; gitignored so search tools hide it)

---

## 3. Git & Verification Rules (Non-Negotiable)

- **Commit freely, push only with explicit approval.** Never run `git push --force` (`--force-with-lease` only on a personal branch with explicit instruction).
- **Conventional Commits v1.0.0 (`@commitlint/config-conventional`):** `<type>(<scope>): <description>`. Accepted 11 types: `feat`, `fix`, `perf`, `revert`, `docs`, `style`, `refactor`, `test`, `build`, `ci`, `chore`. Do **not** use non-standard `add` / `update`. Imperative mood, lowercase, no trailing period, max 72 chars.
- **Atomic commits:** Separate refactors from features/fixes. Never blindly run `git add .`; inspect `git diff --staged`.
- **No verification theater:** Run a real, repeatable command (`verify`, `test`, `lint`, `build`) before claiming done. Record the command + short result in `docs/TODO.DONE.md`; treat CI as the authoritative gate.
- **Zero guesses, zero leaks, zero leftovers:** Ask or log in `docs/ASK.md` when uncertain; never commit secrets or `*.local` files; clean temp files when done.

---

## 4. Applying to a Project

1. Inspect the project stack, OS/CI environment, and existing docs/task runner.
2. Propose the **Core** files plus only the **Optional** modules that fit the project's size; get user approval before creating files.
3. Adapt templates from this repository (or the local clone the user points to) to the project's language and stack (never leave empty template targets pretending to pass).
4. Run the task runner's help and `verify` commands and show real output.
5. Make atomic commits; ask for approval before pushing.
