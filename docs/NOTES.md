# NOTES — Engineering Memory and Technical Constraints

> **Core Philosophy:**  
> Code explains **"how"**; git history explains **"when"**; `NOTES.md` explains **"why"** it was built that way and **"which alternatives were tried and rejected"**.  
> Instead of burying paragraphs inside code comments, pin invisible system limits and hard-won lessons to disk here.

<!-- Template: https://github.com/Mefamex/mfmx-project-conventions — latest version and other templates live there. -->

---

## Purpose and Scope

1. **Document Invisible Constraints:** Hardware ceilings, API quotas, protocol traps, and platform quirks that cannot be inferred by reading code alone.
2. **Record Dead Ends:** Stop future sessions (human or AI) from wasting hours retrying an approach that was already tested and failed.
3. **Preserve Rationale:** Record the trade-offs accepted when making key architectural choices.

### Boundary Between `docs/ASKED/`, `docs/NOTES.md`, `docs/NOTES.local.md`, and `docs/features/`

- **Developer decided** (answered question or approved "My Own Decision"): belongs in `docs/ASKED/<topic>.md`, not duplicated here.
- **System taught us** (measured limit, rejected approach, platform quirk): belongs here.
- **Must stay private** (people/client names, internal addresses, machine-specific paths, confidential context): belongs in gitignored `docs/NOTES.local.md`. If a general lesson emerges, strip private details and move the lesson here.
- **Single-feature scope** (when using `docs/features/`): feature-specific behavior, settings, limits, and traps live in `docs/features/<feature>.md`; keep only cross-cutting architecture/platform notes here.
- Link across files instead of duplicating content; duplicates drift apart.

---

## Update Triggers

Update this file whenever:
1. **An alternative is rejected** after testing (add immediately under "Discarded Approaches" with reason).
2. **An undocumented bug/quirk is worked around** (OS, library, or network gotcha).
3. **A critical threshold is measured** (rate limit, VRAM ceiling, timeout, concurrency limit).
4. **A core architectural trade-off is settled.**

---

## AI Agent Protocol

- **Read Before Touching:** Always read this file before major refactors, proposing new dependencies, or performance rewrites. Never re-suggest an approach listed under "Discarded Approaches".
- **Pin Learned Constraints:** When the user teaches you a project/system rule or hardware limit, write it here immediately instead of leaving it in chat history.
- **Never Erase History:** Do not delete old decisions; append `Revision: Now using Y instead of X because...` underneath.
- **Prevent Bloat (Archive Rule):** Once this file exceeds **~250–300 lines**, move obsolete entries (revised or belonging to removed components) to `docs/archive/notes/YYYY.md`. Keep active `NOTES.md` focused on still-valid constraints and dead ends. Agents never read `docs/archive/` on startup (`grep` only when needed).

---

## Adaptable Note Sections

### 1. Architecture Decisions and Trade-offs
*Core structural choices, why they were made, and what trade-off was accepted.*

### 2. Discarded Approaches (Dead Ends)
*Libraries, algorithms, or designs actually tested and abandoned due to failure, deadlock, memory cost, or API limits.*

### 3. Verified Constraints and Thresholds
*Measured (not guessed) parameters: safe req/s limits, hardware ceilings, timeouts, payload limits.*

### 4. Platform Quirks and Gotchas
*Undocumented OS, third-party service, compiler, or library behaviors and the safeguards around them.*

### 5. Lessons Learned and Heuristics
*Short, durable engineering rules distilled from building and running the project.*
