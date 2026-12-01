# TODO.DONE — [Project Name]

> **Recording Rules:**  
> 1. **Reverse Chronological:** Always prepend the latest finished item at the **top**.  
> 2. **Repeatable Verification (No Raw Log Dumps):** Record the **repeatable command + short result** (`just verify → 26 passed, exit 0`); do not paste raw terminal logs. Authoritative verification proof lives in **CI/CD**; this line is a concise audit trail.  
> 3. **Sync with `TODO.md`:** Remove the finished item from [`TODO.md`](./TODO.md) (do not leave checked-off clutter behind).  
> 4. **Timestamp:** Use `YYYY-MM-DD HH:MM` in local time; include timezone offset if collaborating across zones (e.g., `2026-11-10 14:30 +03:00`).  
> 5. **Rolling Window:** Keep only the last **10–15 finished items** here so startup token cost stays flat. Once this file exceeds 15 items (or at month boundary), move the oldest entries into `docs/archive/todo.done/YYYY-MM.md` (e.g., `2026-11.md`), keeping newest-first order inside each monthly file.  
> 6. **Archive Read Rule:** Agents **never** read `docs/archive/` on session startup; use `grep` only when investigating historical work.

<!-- Template: https://github.com/Mefamex/mfmx-project-conventions — latest version and other templates live there. -->

---

### [YYYY-MM-DD HH:MM] — [Task title matching TODO.md]
- **Changes:** [What changed: touched file paths and concise summary of each change]
- **Root Cause / Problem:** [Why this work was done: bug fixed, need addressed, or gap closed]
- **Verification:** [Repeatable command → short result (passed count, exit code); live check if applicable]
- **Feature:** [If using `docs/features/`, feature file name (`image-pipeline`); otherwise remove this line]

*Prepend new entries above this one using the same format.*
