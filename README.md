# mfmx-project-conventions

**🇬🇧 English** · **🇹🇷 [Türkçe](./README.tr.md)**

<p align="center"><img src="./assets/social-preview.png" alt="mfmx-project-conventions: Pin memory to disk, not to chat" width="100%"></p>

|              |                                                                |
| ------------ | -------------------------------------------------------------- |
| **Author**   | [Mefamex](https://github.com/Mefamex)                          |
| **Website**  | [https://mefamex.com](https://mefamex.com)                     |
| **License**  | MIT                                                            |
| **Created**  | 2026-11-07                                                     |
| **Updated**  | 2026-12-12                                                     |
| **Stack**    | Markdown, YAML, just / GNU Make, Bash (Git hooks)              |
| **Platform** | Linux, macOS, Windows (native via `just`, no WSL); any Git repo|
| **Status**   | Active Development                                             |

A lightweight, modular disk-memory protocol and engineering conventions kit for **solo developers and small teams (1–3 people)** running multi-week or multi-month projects with AI coding agents (Claude Code, OpenCode, Antigravity, Cursor, etc.).  
Core principle: **"Pin memory to disk, not to chat."** Start with the 5-file Core, turn on optional modules only as the project grows, or install the whole repo directly as a global Agent Skill ([`SKILL.md`](./SKILL.md)).  
This README itself follows the rules in [`docs/standards/README.STANDARDS.md`](./docs/standards/README.STANDARDS.md), so you can use it as an example for your own.

> **When to use / when NOT to use:** Ideal for long-running projects with AI agents where losing context or repeating dead ends costs hours. **Skip it** for 2-day hackathons, tiny one-off scripts (overhead > benefit), or 15+ person enterprise teams already running Jira/Linear + mature CI/CD workflows.

> **Language note:** All templates, rulebooks, [`SKILL.md`](./SKILL.md), and this README are written in **English** for LLM token efficiency and global use. A Turkish showcase README is available in [`README.tr.md`](./README.tr.md). AI agents naturally adapt the generated project files into whatever language you use.

> **Starting a session (developer or AI agent):** All working documents live under `docs/`. Every session reads [`docs/TODO.md`](./docs/TODO.md) first (Context Anchor, Quick Start, active sprint), then [`docs/ASK.md`](./docs/ASK.md) (open questions and the Decided gate), then [`docs/NOTES.md`](./docs/NOTES.md). When working on a single feature, open only that feature's file from [`docs/features/README.md`](./docs/features/README.md). If present, private notes in [`docs/NOTES.local.md`](./docs/NOTES.local.example.md) and the feature's `.local.md` file are read by full path too (they never enter the repo, search tools don't show them, and their content is never copied out). Rules live under [`docs/standards/`](./docs/standards/).

---

## Why?

AI coding agents forget everything when a session ends or the context window fills up. The usual result: the same question gets asked twice, a rejected approach gets tried again, and "done" is claimed without anything being run.

This repo moves that memory out of the chat and into a handful of plain Markdown files that live next to your code. Any agent (or human) can pick up the project cold by reading three files, in the same order, every time.

---

## 1. Architecture and Flow

How the files connect inside one work cycle (when a task is done, go back to `docs/TODO.md` for the next one):

```text
[ docs/TODO.md ] ──> [ Coding ] ──┬──> Uncertainty ──> [ docs/ASK.md ] ──answer──> [ docs/ASKED/<topic>.md ]
                                  ├──> Learned constraint / rejected path ──> [ docs/NOTES.md ]
                                  ├──> Current state of a feature ──> [ docs/features/<feature>.md ]
                                  ├──> Private context ──> [ docs/NOTES.local.md ] (not in repo)
                                  └──> [ make verify ] ──> [ docs/TODO.DONE.md ] ──> commit ──> approval ──> push
```

---

## 2. Key Capabilities

* **Prevents context drift:** The project's purpose sits in the Context Anchor at the top of `docs/TODO.md`, and the reasons behind decisions live in `docs/NOTES.md`. Even after a session reset, nobody starts from zero.
* **Stops guess-driven coding:** Critical dilemmas go into `docs/ASK.md` with their options. Decisions an agent makes on its own are logged in a "My Own Decision" table and stay auditable until approved.
* **Never forgets a decision:** Answered questions are kept in `docs/ASKED/<topic>.md` files and never deleted. The gate list at the end of `docs/ASK.md` is read every session, so no decision slips by; a changed decision is marked "Invalid".
* **Describes each feature in one file:** In the optional `docs/features/` folder, each feature's current state (how it works, settings, pitfalls, how to test it) is in a single file. The agent reads only the file of the feature it is working on.
* **Shuts down unverified claims:** A task is not done until a repeatable verification command and its short result are recorded in `docs/TODO.DONE.md`; authoritative proof lives in CI.
* **Catches leaks early (two-layer):** Versioned `.githooks/pre-commit` scans added lines (`gitleaks`, or warns clearly when falling back to regex); CI mirrors the scan so `--no-verify` cannot bypass it.
* **Same commands on every stack:** `make install`, `make run` and `make verify` mean the same thing in every project.

---

## 3. Tech Stack and Requirements

- **Required:** Git.
- **Task runner (pick ONE):** [`just`](https://just.systems) (`justfile` — recommended for cross-platform / Windows without WSL), GNU Make (`Makefile` — Linux/macOS), or your stack's native runner (`package.json`, `pyproject.toml`).
- **Optional:** [gitleaks](https://github.com/gitleaks/gitleaks) (secret scanning), your project's own linters / formatters.
- **Built on these standards:**
  - Conventional Commits v1.0.0 (`@commitlint/config-conventional` compatible)
  - Atomic commits: refactors are committed separately from features / fixes
  - Keep a Changelog, plus repeatable verification commands (with CI as the authoritative gate)
  - Self-documenting task runner: plain `just` or `make` prints an aligned help menu
  - 12-Factor App: configuration can be overridden with environment variables

---

## 4. Installation and Quick Start

### 4.1. Install as a Global Agent Skill (Recommended)

Cloning this repo into your agent's global skills folder exposes [`SKILL.md`](./SKILL.md) and all templates across every project—without copy-pasting rules into each repo and without `/init` overwriting your conventions.

The canonical location is `~/.agents/skills/mfmx-project-conventions`; agents that only read their own folder get a symlink:

```bash
git clone https://github.com/Mefamex/mfmx-project-conventions.git ~/.agents/skills/mfmx-project-conventions
ln -sfn ~/.agents/skills/mfmx-project-conventions ~/.claude/skills/mfmx-project-conventions
# repeat for existing folders: ~/.gemini/config/skills, ~/.codex/skills,
# ~/.copilot/skills, ~/.cline/skills, ~/.pi/agent/skills, ~/.qwen/skills,
# ~/.config/opencode/skills
```

Or let the helper do it (it links only agent folders that already exist and never overwrites):

```bash
scripts/install-skill.sh --dry-run   # show the plan first
scripts/install-skill.sh             # clone + link
just skill-install                  # same via the task runner
```

Check for a newer release at bootstrap or on demand (read-only, never pulls):

```bash
scripts/check-update.sh              # or: just skill-check-update
```

If an update exists, apply it manually and start a new agent session (the loaded skill is not reloaded mid-session):

```bash
git -C ~/.agents/skills/mfmx-project-conventions pull --ff-only
```

> **Windows:** `just skill-install` and `just skill-check-update` run native PowerShell recipes (no WSL or Git Bash) and use directory junctions instead of symlinks.

### 4.2. Modular Manual Setup (Core First, Optional as Needed)

```bash
# 1. Clone the repo
git clone https://github.com/Mefamex/mfmx-project-conventions.git

# 2. Core (start here — 5 files + .gitattributes)
mkdir -p ./myproject/docs
cp mfmx-project-conventions/{.gitignore,.gitattributes} ./myproject/
cp mfmx-project-conventions/docs/{TODO.md,TODO.DONE.md,NOTES.md,STRUCTURE.md} ./myproject/docs/

# 3. Optional modules — copy ONLY what your project actually needs:
#   a) Task runner (pick ONE: justfile for cross-platform/Windows, or Makefile for Unix)
cp mfmx-project-conventions/justfile ./myproject/        # or Makefile
#   b) Decision queue & per-topic archive
mkdir -p ./myproject/docs/ASKED
cp mfmx-project-conventions/docs/ASK.md ./myproject/docs/
cp mfmx-project-conventions/docs/ASKED/_TEMPLATE.md ./myproject/docs/ASKED/
#   c) Config templates, private notes, changelog & versioned Git hooks
cp mfmx-project-conventions/{CHANGELOG.md,config.example.yaml,.env.example} ./myproject/
cp mfmx-project-conventions/docs/NOTES.local.example.md ./myproject/docs/
cp -r mfmx-project-conventions/.githooks ./myproject/
#   d) Feature docs (once the project has 4+ features)
mkdir -p ./myproject/docs/features
cp mfmx-project-conventions/docs/features/{README.md,_TEMPLATE.md} ./myproject/docs/features/

# 4. Fill in your task runner and initialize local files + Git hooks
cd myproject && just install    # or make install
```

Then:

1. Fill in the Context and Purpose section at the top of `docs/TODO.md` and order your tasks. Keep `docs/STRUCTURE.md` focused on top-level folders and key entry points.
2. Replace the `# [...]` lines in your `justfile` / `Makefile` with real commands.
3. Log rejected paths and measured constraints in `docs/NOTES.md`. If using `docs/ASK.md` or `docs/features/`, follow their inline rules.
4. Move finished tasks to the top of `docs/TODO.DONE.md` (rolling window of 10–15 items; older entries go to `docs/archive/todo.done/YYYY-MM.md`).
5. Make atomic commits following `docs/standards/GIT_STANDARDS.md`; never push without approval.

### 4.3. Setup with an AI Agent (Without Installing the Skill)

Open your project in your AI agent and give it this prompt. Because no skill is installed, step 5 writes the rules to disk so they survive into the next session:

```text
Set up the MFMX project conventions in this project.
Source: https://github.com/Mefamex/mfmx-project-conventions

1. READ: Clone the source into a temporary folder outside this project (if you cannot clone, read the raw files). Read SKILL.md first, then docs/standards/GIT_STANDARDS.md. Use the real template files; do not recreate them from memory.

2. ANALYZE (change nothing yet): Check this project's size, stack, OS, CI, existing docs, task runner and Git hooks. If it is a tiny script or a short-lived project, say so and recommend skipping the setup.

3. PROPOSE AND WAIT: Show me a table with file, action (create / merge / skip) and a one-line reason, then wait for my approval.
   - Core: .gitignore, .gitattributes, docs/TODO.md, docs/TODO.DONE.md, docs/NOTES.md, docs/STRUCTURE.md
   - Optional, ONLY if this project needs it: one task runner (justfile, Makefile or the stack's own), .githooks/, docs/ASK.md + docs/ASKED/, config.example.yaml + .env.example, docs/NOTES.local.example.md, CHANGELOG.md, docs/features/ (4+ features)

4. APPLY only what I approved:
   - Never overwrite or delete existing files; merge into them and keep my content.
   - Fill the templates with real facts from this project. Remove placeholders and sample entries, and do not copy the source repo's own CHANGELOG history. Ask me when you are unsure; do not guess.
   - Write in English, or in the language I use with you.

5. MAKE IT PERMANENT: Copy GIT_STANDARDS.md, PRE_COMMIT_CHECKLIST.md and PRE_PUSH_CHECKLIST.md from docs/standards/ into the same folder of this project, and fix links to files you skipped. Add a short "Project conventions" section to the instruction file you load at startup (AGENTS.md, CLAUDE.md, GEMINI.md, etc.) with the session read order (docs/TODO.md, docs/ASK.md if present, docs/NOTES.md, docs/STRUCTURE.md), a link to docs/standards/GIT_STANDARDS.md, and the rule "never push without my approval".

6. VERIFY: Run the task runner's help and verify commands (or the project's own test/lint commands) and show the real output. Then show git status, list what you created, merged and skipped, and delete the temporary clone. Do not commit until I approve; never push without my explicit approval.
```

---

## 5. Configuration

- Only the template `config.example.yaml` is tracked in the repo. Real settings live in `config.yaml`, which is in `.gitignore`; `make install` copies it from the example if it is missing.
- Precedence: **Environment variable (ENV) > `config.yaml` > in-code default.**
- ENV name: `<PREFIX>_<SECTION>_<KEY>` (e.g. `system.timeout_sec` → `APP_SYSTEM_TIMEOUT_SEC`).
- Duration and size fields carry their unit in the name: `timeout_sec`, `delay_ms`, `max_size_mb`.
- API keys, passwords and tokens are **never** written to `config.yaml`; they are read from environment variables or from a `.env` file that never enters the repo.

---

## 6. Usage and Commands

```bash
# Help menu (default target)
make

# Setup on a fresh clone / run / full verification before commit and push
make install
make run
make verify

# Activate versioned Git hooks (make install runs this automatically)
git config core.hooksPath .githooks

# This repo's own integrity test (CI also runs it on every PR)
bash scripts/check.sh
```

---

## 7. Safety and Red Lines

1. **No guessing:** Where something is uncertain, nobody codes on an assumption; ask, or write it into `docs/ASK.md`.
2. **Push needs permission:** Local commits are free; `git push` runs only with explicit user approval. `--force` is forbidden.
3. **Evidence rule:** No task is done without running a repeatable `build`, `test` or `lint` command (exit code 0) and recording the command + short result (not raw log dumps) in `docs/TODO.DONE.md`. Authoritative proof lives in CI; the `make verify` output of an empty template Makefile is not evidence.
4. **Zero leftovers:** When work ends, temp files, processes and log leftovers are cleaned up (`make clean`).
5. **Zero leaks:** Secrets and personal data (phone numbers, IPs, SSIDs, passwords, tokens) never enter working files or Git history. Private context goes into `docs/NOTES.local.md`, which never enters the repo, and feature-specific private items go into `docs/features/<feature>.local.md`; their content is never moved into tracked files, commit / PR text or the CHANGELOG.

---

## 8. Project Structure (Root)

Files and folders in the root directory. For a map of all folders and important files: [`docs/STRUCTURE.md`](./docs/STRUCTURE.md).

- [`SKILL.md`](./SKILL.md) — Global AI Agent Skill definition (offline-safe, single-command install).
- [`CHANGELOG.md`](./CHANGELOG.md) — Reader-facing summary of changes.
- [`config.example.yaml`](./config.example.yaml) — Configuration template; the real `config.yaml` is copied from it and never enters the repo.
- [`.env.example`](./.env.example) — Environment variable template; the real `.env` never enters the repo.
- [`justfile`](./justfile) — Cross-platform task runner (Windows without WSL, macOS, Linux); plain `just` lists commands.
- [`Makefile`](./Makefile) — Unix task runner; plain `make` prints the help menu (pick either `justfile` or `Makefile`).
- [`.gitignore`](./.gitignore) — Secrets, local settings, caches, build output and OS leftovers.
- [`.gitattributes`](./.gitattributes) — Cross-platform EOL (`eol=lf` baseline, CRLF for Windows scripts), binary protection and `merge=union` for append-only logs.
- [`.githooks/`](./.githooks/) — Versioned Git hooks (`pre-commit`, `pre-push`), activated via `core.hooksPath` in `make install`.
- [`LICENSE`](./LICENSE) — MIT license.
- [`README.tr.md`](./README.tr.md) — Turkish version of this README.
- [`assets/`](./assets/) — Images used by the README and the repository's social preview.
- [`scripts/`](./scripts/) — This repo's own tools and optional global-skill helpers; not templates, not copied into target projects.
    - [`check.sh`](./scripts/check.sh) — Integrity test; run it with `bash scripts/check.sh`.
    - [`install-skill.sh`](./scripts/install-skill.sh) / [`install-skill.ps1`](./scripts/install-skill.ps1) — Clone this repo as a global agent skill and link existing agent folders.
    - [`check-update.sh`](./scripts/check-update.sh) / [`check-update.ps1`](./scripts/check-update.ps1) — Read-only release check; never pulls.
- [`.github/`](./.github/) — GitHub settings.
    - [`workflows/check.yml`](./.github/workflows/check.yml) — CI: `scripts/check.sh` on Linux plus PowerShell smoke tests on Windows for every PR and push to `main`.
    - [`scripts/windows-smoke.ps1`](./.github/scripts/windows-smoke.ps1) — Windows smoke test for the skill helper scripts (parser, junction, offline update check).
- [`docs/`](./docs/) — All working documents and rules.
    - [`TODO.md`](./docs/TODO.md) — Entry gate: Context Anchor, Quick Start, active sprint and backlog.
    - [`ASK.md`](./docs/ASK.md) — Open questions, "My Own Decision" records awaiting approval, and the Decided gate at the end.
    - [`NOTES.md`](./docs/NOTES.md) — Technical memory: why decisions were made, rejected paths, measured limits.
    - [`NOTES.local.example.md`](./docs/NOTES.local.example.md) — Private notes template; the real `docs/NOTES.local.md` never enters the repo.
    - [`STRUCTURE.md`](./docs/STRUCTURE.md) — Map of top-level folders and key entry points (kept short so it does not rot).
    - [`TODO.DONE.md`](./docs/TODO.DONE.md) — Evidence-backed map of recent finished work (rolling window of last 10–15 items; older entries archived in `docs/archive/todo.done/YYYY-MM.md`).
    - [`ASKED/`](./docs/ASKED/) — Permanent, per-topic decision records of answered questions; template: [`_TEMPLATE.md`](./docs/ASKED/_TEMPLATE.md).
    - [`features/`](./docs/features/) — (Optional) Per-feature current-state documents; index: [`README.md`](./docs/features/README.md), template: [`_TEMPLATE.md`](./docs/features/_TEMPLATE.md).
    - [`standards/`](./docs/standards/) — How to work: Git standards, commit / push checklists, README standard.

---

## 9. License

[MIT](./LICENSE) — [Mefamex](https://github.com/Mefamex)
