# ASK — Open Questions and Decision Queue

> **Core Principle:** *"Never code on an unverified assumption."*  
> Collects open questions awaiting developer input on architectural trade-offs, authority boundaries, or ambiguity.  
> Answered questions move into per-topic decision files (`docs/ASKED/<topic>.md`) and get a one-line entry in the **Decided Gate** below; follow-up work moves to [`TODO.md`](./TODO.md).

<!-- Template: https://github.com/Mefamex/mfmx-project-conventions — latest version and other templates live there. -->

---

## Agent Rules

1. **No Guesswork:** When two viable paths exist and the choice matters, stop and log the options here instead of guessing.
2. **My Own Decision (Autonomy Principle):** When the developer delegates autonomy ("you decide and continue"), apply the choice and log it with rationale in Section 2 until explicitly approved or rejected.
3. **Check the Gate First:** Before touching code, scan the **Decided Gate** at the bottom. If the topic is listed, follow the active decision in its `docs/ASKED/` file.
4. **Never Silently Override a Decision:** If new requirements conflict with an active decision, open a new question here instead of silently breaking it.

---

## Answer Processing Workflow (Fixed 6 Steps)

When a question is answered (inline below or in chat), execute in order:

1. **Record the Raw Answer:** If answered in chat, paste the exact answer in quotes with date under the question first before coding.
2. **Select or Create Topic File:** Reuse the file listed in the Decided Gate if it exists; otherwise copy [`docs/ASKED/_TEMPLATE.md`](./ASKED/_TEMPLATE.md) to `docs/ASKED/<topic>.md`.
   - Filename: max 4 words, ASCII kebab-case (`token-ttl.md`, `log-format.md`).
   - If the name contains `and` (`auth-and-logging`), split into two files: one file = one decision domain.
3. **Prepend History Entry:** Add the new record at the **top** of History, update "Active Decision", and mark the previous active entry `Superseded — changed by YYYY-MM-DD decision`. **Never delete history.**
4. **Update the Gate:** Add or update the topic's one-line summary in Section 4 below.
5. **Move Action Items:** Add any resulting work to [`TODO.md`](./TODO.md).
6. **Clean the Queue:** Remove the resolved question (or approved/rejected autonomous decision) from Sections 1–2.

**Autonomous Decisions ("My Own Decision")** follow the same workflow:
- **Approved:** Decided by = `Agent (developer approved)`.
- **Rejected:** Log the rejection too (`Agent (developer rejected)`) so the idea is not re-proposed; add rollback work to `TODO.md`.

---

## 1. Blocking Questions (Awaiting Developer Input)
*Do not touch code on these topics until answered:*

### Question 1: [Topic / Module Title]
- **Context / Dilemma:** [Current state or architectural trade-off]
- **Option A:** [Option 1 — Pros / Cons]
- **Option B:** [Option 2 — Pros / Cons]
- **Agent Recommendation:** [Recommended path with technical rationale]
- **Developer Answer:** *(Pending)*

---

## 2. My Own Decision (Autonomous Choices — Pending Approval)
*Justified choices taken while the developer was away; remain here until approved or rejected:*

### [YYYY-MM-DD HH:MM] — [Decision Topic]

| Parameter / Area | Chosen Decision | Rationale / Why This Path? |
| :--- | :--- | :--- |
| **[Parameter / area]** | `[Chosen value or approach]` | [Benefit over alternative and accepted trade-off] |
| **[Second area if needed]** | `[Chosen value]` | [Rationale] |

- **Developer Approval:** *(Pending — Approved / Rejected)*

---

## 3. Deferred (Revisit After Real Usage)
*Non-blocking choices left at safe defaults for now:*

- **[Deferred topic]:** [Why deferred] — [Current default and trigger to revisit]

---

## 4. Decided Gate
*Check this list before coding. If a topic appears here, follow its Active Decision. Format: topic, one-sentence decision, file path.*

- **[topic-name] :** [One-sentence active decision] → `docs/ASKED/[topic-name].md`
