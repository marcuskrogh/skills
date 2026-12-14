# Backend: linear

Linear issues via the **Linear MCP** when connected, otherwise the Linear GraphQL
API with `LINEAR_API_KEY`.

## Prerequisites

From `WORKSPACE.md` + auth:

| Source | Fields |
|--------|--------|
| WORKSPACE | Team key (required). Project: exact Linear project name, required for delivery Tasks (`list_projects`; use the returned name). Waiting status (optional): the state for work only the user can unblock, e.g. `Waiting For Marcus` |
| Auth | Linear MCP session, or env `LINEAR_API_KEY` |

When more than one Linear workspace is connected, use the workspace whose team
key matches. Leave every other connected workspace unread and unchanged.

If the MCP session is missing and `LINEAR_API_KEY` is unset, stop with setup
instructions. If Linear is unreachable after auth is configured, continue the
work and queue the update (see Rules).

## Type mapping

| Logical | Linear |
|---------|--------|
| Story | Issue with label `story`. When that Story maps a phase, also record a project milestone |
| Task | Standard issue in the project |
| Sub-task | Sub-issue (`parentId`). If the team has no sub-issues, checklist the parent and link the child |

## Status mapping

These names apply when no ticket framework is active
([../../workflow/inject.md](../../workflow/inject.md)).

Read the team's states first (`list_issue_statuses`). Match by name. Use type
only when no state has that name. On team PRO, In Progress and Waiting For
Marcus are both type `started`; the workspace Waiting status name decides.

| Logical | Prefer state named | Notes |
|---------|-------------------|-------|
| To Do | Todo | Backlog when the work is not scheduled |
| In Progress | In Progress | |
| In Review | In Review | If the team has no In Review state: stay **In Progress**, add the PR with `links`, and comment a body that starts with `In review:` |
| Waiting | Workspace Waiting status, if set | One comment: one question, the options, and a recommendation. When the user answers, comment the answer and return to In Progress or Todo |
| Done | Done | On merge or completion, comment the PR URL, merge commit, and result in one sentence |
| Canceled | Canceled | Only when the user says to drop it. Comment the reason |
| Duplicate | Duplicate | Only when the user says this duplicates another issue. Set `duplicateOf` and comment the original key |

Logical **In Review** with no In Review state stays native In Progress. A later
logical **In Progress** comments a body that starts with `In progress:`. The
latest `In review:` or `In progress:` comment is the logical status. **In
Review** has the PR link.

## Operations

Discover the host tool that performs each op. These are the Linear MCP names.

| Op | How |
|----|-----|
| `fetch` | `get_issue` and `list_comments`. `gitBranchName` is the branch name |
| `create` | `save_issue` with `team`, `project`, title, and description. Sub-tasks set `parentId` |
| `update` | `save_issue` with `id`. `patch` for a partial description edit |
| `comment` | `save_comment` with `issueId` |
| `transition` | `save_issue` with `id` and `state` (the mapped name) |
| `link` | `parentId`, `blockedBy`, `blocks`, `relatedTo`, `duplicateOf` |
| `attach_or_link` | `links` for a PR or other URL. Repo path and SHA in a comment. External artifact content follows the tracker contract |
| `project_update` | `save_status_update` with `type` `project`, `project`, `health` (`onTrack`, `atRisk`, or `offTrack`), and `body` |

`project_update` body, at most 120 words: done since the last update (issue
keys), next (issue keys), the waiting status (keys and the one-line question)
or none, and risk if any. Health: `onTrack` means moving and nothing is
blocked; `atRisk` means blocked, late, or waiting on the user for more than 3
days; `offTrack` means stopped or the goal is in doubt.

When MCP is not connected, use the GraphQL API with `LINEAR_API_KEY`. Auth
check:

```bash
curl -s https://api.linear.app/graphql \
  -H "Authorization: $LINEAR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"query":"{ viewer { id } }"}'
```

GraphQL names when MCP is absent: `issue` to fetch, `issueCreate` to create,
`issueUpdate` to update or set state, `commentCreate` to comment,
`projectUpdateCreate` for `project_update` (`projectId`, `body`, `health`).

## Rules

- Create the issue before starting work. Start: **In Progress**, and one comment (who, what, branch).
- Close on merge or completion: **Done**, and one comment (PR URL, merge commit, result in one sentence).
- Blocked by an issue: `blockedBy` and a comment that starts with `Blocked:`. Blocked only by the user: the waiting status and its comment. Blocked by an outage, a limit, or missing access: a `Blocked:` comment with the cause and the retry time, and leave the state.
- Discovered work is a new issue in the same project (`relatedTo` or `parentId`), state Backlog, or Todo when it is next. Mention it on the origin. Leave the open issue's scope as it is.
- Post `project_update` at a milestone (release, phase close, decision, blocker found or cleared, scope change). **ship** posts one when the Task is Done, including when that close is not a separate milestone. One update per event. The weekly update for every active project is the coordinator's, not a pipeline skill's.
- Project states are Backlog, In Progress, Completed, and Canceled. There is no Paused state. A paused project is Backlog, and a status update whose body starts with `Paused:` and says what resumes it. Set project state with `save_project` (`state`) only when the work changes the project. An issue transition leaves the project state as it is. **Completed** when the finish condition holds and no issue is open; the final update says what was delivered.
- Close or complete issues and projects. Do not delete them.
- If Linear is unreachable, continue the work. Append one line (date, key, update) to `docs/agents/linear-pending.md`. When Linear is reachable, apply each line and remove it.
- Issues, comments, status updates, and `linear-pending.md` stay free of passwords, tokens, API keys, and access codes.

## Keys

Use Linear identifiers (`PRO-123`) in handoffs. Include the issue URL in
comments and pull requests.

Branch from `gitBranchName` when the issue has one. Otherwise
`<key-lowercase>-<short-description>` (`pro-123-short-description`). PR title
`PRO-123: <title>`. When the repo also uses its own ticket keys, put both keys
in the PR title. When the host requires a branch prefix, keep that prefix and
still put the Linear key in the PR title.

## Mirror

Recommended **off**. Linear is the status store, and an `ISSUES.md` copy
drifts. When the workspace sets mirror on, upsert `docs/agents/ISSUES.md` on
every create, transition, and handoff.
