# Tracker sync matrix

Every pipeline skill updates the configured tracker (and markdown mirror when
enabled). Load when creating issues, transitioning status, commenting, or closing.

## Status chain

```text
To Do / Backlog  →  In Progress  →  In Review  →  Done
  explore/define      implement         harden         ship
  research/model      iterate           review
  sandbox             test              review-fix
  bug / tweak / refine / rework / adopt
```

Logical **In Review** in this matrix stays. A backend without that state follows [../tracker/reference.md](../tracker/reference.md) and its backend file.

## Matrix

| Skill | Create / update | Status | Comments / links | Close |
|-------|-----------------|--------|------------------|-------|
| **explore** | Story (map) + typed route Tasks; Blocked by; prefer one define-typed delivery Task | Leave **To Do** | Story: child keys + deps + **Next**; ISSUES; no map-only PR | Mis-scoped; any explore-only open PR at handoff |
| **bug** | Task (+ optional Sub-tasks); link BUG.md; start delivery branch/PR | Leave **To Do** | Task: BUG.md + branch/PR + **Next**; ISSUES | — |
| **tweak** | Task (+ optional Sub-tasks); link TWEAK.md; start delivery branch/PR | Leave **To Do** | Task: TWEAK.md + branch/PR + **Next**; ISSUES | — |
| **refine** | Task (+ optional Sub-tasks); link REFINE.md; start delivery branch/PR | Leave **To Do** | Task: REFINE.md + branch/PR + **Next**; ISSUES | — |
| **adopt** | Task (or Story + area Tasks); link ADOPT.md; start current area delivery branch/PR; walk unit chain (implement delegates packages) | Current area **In Progress** then ship **Done**; non-frontier Tasks stay **To Do** until the walk reaches them; Story **Done** when the route is empty | Task/Story: ADOPT.md + current branch/PR + inventory + **Next**; ISSUES | Story when route empty (area Tasks via ship) |
| **rework** | Task (+ optional Sub-tasks); link REWORK.md; start delivery branch/PR | Leave **To Do** | Task: REWORK.md + branch/PR + **Next**; ISSUES | — |
| **iterate** | **New** Task; link ITERATE.md; Relates → prior | In Progress once the workflow continues into implement; **In Review** after restructure | Prior + new Task comments; workflow **Next**; ISSUES | — (ship closes) |
| **research** | Enrich **delivery** Task; commit `RESEARCH.md` on delivery branch (**no PR**) | Unchanged on delivery Task; **Done** when supportive-only route Task completes | RESEARCH.md path + branch + **Next**; ROADMAP/PLAN/ISSUES | Supportive-only Task after docs are on the delivery branch |
| **model** | Enrich **delivery** Task; commit `MODEL.md` on delivery branch (**no PR**) | Leave **To Do** on delivery Task unless further along; **Done** when supportive-only route Task completes | MODEL.md path + branch + **Next**; links + ISSUES | Supportive-only Task after docs are on the delivery branch |
| **sandbox** | Enrich **delivery** Task; commit `SANDBOX.md` + isolation tree on delivery branch (**no PR**) | Unchanged on delivery Task; **Done** when supportive-only route Task completes | SANDBOX.md path + isolation path + branch + **Next**; PLAN/ISSUES | Supportive-only Task after the isolation tree is on the delivery branch |
| **sandbox** (post-merge) | **New** Task; link SANDBOX.md; Relates → prior; branch from base (**no PR**) | Leave **To Do** until the iterate workflow continues | Prior + new Task comments; workflow **Next**; ISSUES | — (ship closes after the chain) |
| **define** | Enrich Task; Sub-tasks per package; start/reuse delivery + draft PR; record Classification + Workflow binding. After `ready`, shape the ticket with the active ticket framework ([inject.md](inject.md)) before the next skill | Stay **To Do** | PLAN.md, class, template/params/chain, branch, PR, Sub-task keys, **Next**; ISSUES | — |
| **architect** | Enrich Task; commit `ARCHITECTURE.md` on delivery branch (**no extra PR** unless define already opened one) | Unchanged (usually **To Do**) | ARCHITECTURE.md path + workflow **Next**; ISSUES | — |
| **implement** | May add missing Sub-tasks (incl. Testing); **reuse** delivery | Task → In Progress; Sub-tasks → Done as finished; stay **In Progress** after Build | Session + packages + **same** PR + workflow **Next**; ISSUES | Sub-tasks only — not parent |
| **implement** (fix-forward) | — | In Progress if needed → **In Review** | Threads addressed + **Next**; ISSUES | — |
| **test** | May add Testing Sub-tasks | Stay **In Progress** | Testing outcome + workflow **Next**; ISSUES | — |
| **restructure** / **harden** | May add Restructure Sub-tasks | **In Review** when the structure pass completes (or skip) | Restructure outcome + workflow **Next**; ISSUES | — |
| **review** | — | Must already be **In Review**; do not Done | Depth + lasers + summary + **Next**; ISSUES | — |
| **review-fix** | — | Laser + code-review publish + fix-forward status | After lasers, after code review, and after fix-forward; ISSUES | — (ship closes) |
| **ship** | May compose sandbox / implement / test / harden / review-fix / human review / fix-forward first | See [ship.md](ship.md) | Task + Story; pre-merge continuity on delivery branch | **Yes** after the pre-merge gate — automatic shipping after CLEAN agent review; human review after fix-forward CLEAN. Merge **that** PR; close Task / Sub-tasks / Story when complete |
| **summarise** | — | Read-only (may fix stale mirror **Next** text) | — | — |
| **guide** | — | — | Chat Next only (resume in-flight) | — |
| **explain** | — | — | Chat Next only (resume in-flight) | — |

## Rules

1. **Always** comment (or markdown Comments) with the workflow **Next** when a skill finishes — except **guide** and **explain** (chat only) and a standalone skill with no bound workflow (Next none).
2. **Always** upsert `docs/agents/ISSUES.md` when mirror is enabled — same status as the tracker.
3. Provider backends implement `transition` / close natively.
4. **Delivery** Tasks reach **Done** only via **ship**. **Supportive-only** explore
   route Tasks (research/model/sandbox/task that advance a different key) reach **Done**
   at their skill handoff once finding docs (or the isolation tree) are on the
   downstream delivery branch (research/model/sandbox never open a PR).
5. Leave no Sub-tasks open after **ship**.
6. Research / model / sandbox / explore charting leave **no** open PRs of their own
   ([delivery.md](delivery.md#charting-vs-delivery)).
7. **Current ticket.** When a key is known, fetch before acting and leave the
   ticket matching the work just done, including a standalone skill with no
   bound workflow. Map logical states through [inject.md](inject.md). Scope
   changes and notable findings go on the ticket.
8. **Project update.** When the provider is linear, post one `project_update` at a
   milestone: a release, a phase close, a decision, a blocker found or cleared,
   or a scope change. **ship** also posts one after the Task is **Done**,
   including when that close is not a separate milestone. One update per event.
   The weekly update for every active project is the coordinator's, not a
   pipeline skill's.
9. **Waiting.** When the backend maps a **Waiting** status, a skill that stops
   because only the user can unblock the issue (a decision, approval,
   measurement, or sign-in) moves it to that status and comments one question,
   the options, and a recommendation. An alignment question in chat leaves the
   status unchanged. When the user answers on the issue, comment the answer and
   return the issue to **In Progress** or **To Do**. A backend with no waiting
   status keeps the current status and comments the question.
