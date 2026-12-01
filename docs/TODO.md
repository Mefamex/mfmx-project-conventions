# TODO — [Project Name]

> **Context Anchor:**
> [Core purpose of the project, final deliverable, and current focus in 2–3 clear sentences. Agents read this first in every session.]

<!-- Template: https://github.com/Mefamex/mfmx-project-conventions — latest version and other templates live there. -->

---

## Agent and Developer Rules

- **Sequential Execution:** Follow the Active Sprint top-to-bottom; do not branch off into out-of-scope side quests.
- **No Guessing:** Never code on unverified assumptions; route open decisions to `ASK.md` or constraints to `NOTES.md`.
- **Private Notes:** If `docs/NOTES.local.md` exists, read it by full path at session startup (search tools hide gitignored files). When working on a feature, also read `docs/features/<feature>.local.md` by full path if present. Never copy or summarize their contents into tracked files, commits, PRs, or CHANGELOG.
- **Red Lines:** Never run `sudo`, destructive `rm`, unrequested refactors, or `git push` without explicit approval. Use the task runner's `clean` / `remove` targets for cleanup.
- **Archiving Rule:** Remove finished items from `TODO.md` and prepend them to [`docs/TODO.DONE.md`](./TODO.DONE.md) with timestamp and verification summary. Once `TODO.DONE.md` exceeds 15 items, move the oldest entries to `docs/archive/todo.done/YYYY-MM.md` (agents do not read `docs/archive/` on startup; use `grep` only when needed).
- **Verification Rule:** No task is done without running a repeatable `build`, `test`, or `lint` command (exit code 0). In team/PR workflows, **CI is the authoritative proof**; record only the command + short result (not raw log dumps) in `TODO.DONE.md`.
- **Process Inbox First:** If "Developer Quick Inbox" is non-empty at session startup, triage every item before starting other work:
  1. Estimate Urgency and Importance if left blank; if uncertain, open a question in `ASK.md` and leave the item pending.
  2. Move the item to the right section:
     - High Urgency + High Importance → Active Sprint
     - High Urgency + Medium/Low Importance → Bottom of Active Sprint (quick win)
     - High Importance + Medium/Low Urgency → High Priority
     - Both Medium → Backlog
     - One Low, other at most Medium → Future Roadmap (or ask developer before Rejected)
     - Not a task → decision question to `ASK.md`, learned constraint/note to `NOTES.md` (or `docs/features/<feature>.md` if single-feature), private note to `docs/NOTES.local.md` (or `docs/features/<feature>.local.md`)
  3. Delete the triaged item from the Inbox. This section stays **empty** normally.

---

## 1. Developer Quick Inbox
*Unplanned ideas or quick thoughts captured on the fly. The agent triages them into the right sections at session startup. Normally empty.*

- **[Short idea title]:** [Raw thought in as few words as needed]
  - Urgency: [High / Medium / Low — optional, agent evaluates]
  - Importance: [High / Medium / Low — optional, agent evaluates]

---

## 2. Active Sprint
*Immediate tasks currently being worked on:*

- [ ] **1. [Task Title]:**
  - [ ] Sub-step / technical requirement 1
  - [ ] Sub-step / technical requirement 2
  - Target output / acceptance criteria: `...`

- [ ] **2. [Task Title]:**
  - [ ] Sub-step / technical requirement
  - Target output / acceptance criteria: `...`

---

## 3. High Priority
*Critical items queued right after the Active Sprint:*

- [ ] **[Critical Feature / Fix]:** Description and relevant file paths.
- [ ] **[Architecture / Performance]:** Bottleneck to resolve.

---

## 4. Backlog (Medium & Low Priority)
*Non-urgent improvements and polish:*

- [ ] **[Feature Title]:** Details.
- [ ] **[Refactor / Docs]:** Cleanup or guide updates.

---

## 5. Future Roadmap
*Longer-term ideas and extensions:*

- [ ] **[Integration / Idea 1]:** External service or tooling to evaluate later.
- [ ] **[Advanced Feature 2]:** Long-term architectural ideas.

---

## 6. Rejected / Out of Scope
*Ideas discussed and intentionally dropped for simplicity, cost, or architecture (kept with rationale so they are not re-proposed):*

- ~~**[Dropped Feature Name]:**~~ [Rejection rationale — e.g., added unnecessary complexity or runtime overhead.]
