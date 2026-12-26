---
name: rata
description: Drive Linear from the terminal with the rata CLI — read and write issues, comments, relations, and wayfinding maps. Use when a repository tracks work in Linear, when its docs/agents/issue-tracker.md names rata, or when the user asks to file, triage, comment on, link, block, claim, or close Linear issues.
---

# rata

`rata` is the Linear CLI for agent workflows. Read
`docs/agents/issue-tracker.md` for the repository's team, labels and conventions.
`reference.md` has every command, flag and JSON shape.

## Start here

```bash
command -v rata      # the binary is installed
rata status          # repo, team, states, labels, cache age, viewer
```

`status` works without a link. It reports the viewer and the team context. Fix a
failed first command before you retry.

## Five roots

| Root     | Use                                                                     |
| -------- | ----------------------------------------------------------------------- |
| `status` | The cached context and the viewer                                       |
| `issue`  | Read the working set and write issues                                   |
| `triage` | Not available yet.                                                      |
| `map`    | Not available yet.                                                      |
| `admin`  | Setup: auth, link, unlink, workspace, config, team, project, label, api |

The setup commands live under `admin`:

- `printf '%s' "$LINEAR_API_KEY" | rata admin auth login --with-token` stores a
  key. The key resolves as `LINEAR_API_KEY`, the repository workspace, then the
  default profile; `rata admin workspace use <name>` selects a profile.
  `rata admin auth logout` removes the default profile, promotes the next
  profile by name and reports it as `defaultProfile`.
- `rata admin link --team <key>` links the repository and sets the team
  timezone. The link stores the team key and team UUID pair. A stale canonical
  key or UUID repairs with a warning, and a warm cache keeps the linked key until
  `--refresh`. Legacy key-only, UUID-in-key and team-name links fail with a
  relink hint. Follow the repair hint when `status` reports a missing or outdated
  team. A link or stale-link repair fails with `conflict` if the stored link
  changes while writing.
- `rata admin config set` patches only the fields named by flags in a
  transaction; a link changed while `--label` resolves fails with `conflict`,
  while updates without labels and `admin config unset` keep a concurrent
  relink. A missing stored config row during a defaults update is `conflict`.
- `rata admin api --query "<graphql>"` is the read-only escape hatch. It rejects
  mutations and subscriptions and never prints the key.

The old root forms (`rata auth`, `rata whoami`, `rata config`, `rata link`,
`rata team`, ...) exit 2. `whoami` is gone; `rata status` or
`rata admin auth status` carries the viewer.

Do not guess a workflow state name. Read it from `rata status`; add `--refresh`
when `cache.ageSeconds` is stale or the context looks wrong.

## One spelling per operation

| Operation       | Canonical form                                              | Rejected form                                                                                    |
| --------------- | ----------------------------------------------------------- | ------------------------------------------------------------------------------------------------ |
| Read an issue   | `rata issue <ref>`                                          | `rata issue show <ref>`                                                                          |
| Read many       | `rata issue <ref> <ref> ...`                                | repeated `issue <ref>` calls                                                                     |
| Apply a write   | `rata issue apply <ref> --file -`                           | `issue update`, `issue label`, `issue section`, `issue assign`, `issue unassign`, `issue reopen` |
| Publish a graph | `rata issue publish --file -`                               | create then link in a loop                                                                       |
| Start           | `rata issue start <ref>`                                    | `issue assign --assignee me`                                                                     |
| Hand off        | `rata issue handoff <ref> --file -`                         |                                                                                                  |
| Close           | `rata issue close <ref> --comment-file -`                   | `issue close --comment`                                                                          |
| Add an edge     | `rata issue relate <ref> --blocked-by <ref>`                | `issue link`, `issue unlink`                                                                     |
| Comment         | `rata issue comment <ref> --body-file - --dedupe-key <key>` | `issue comment create`                                                                           |

## Write loop

```bash
rata issue create --title "<title>" --body-file - --priority <p> --assignee me
printf '%s' "$GRAPH_JSON" | rata issue publish --file -
printf '%s' "$APPLY_JSON" | rata issue apply <ref> --file -
printf '%s' "$APPLY_JSON" | rata issue apply <ref> --file - --dry-run
printf '%s' "$APPLY_JSON" | rata issue apply <ref> --file - --if-unchanged <snapshot>
rata issue start <ref>
printf '%s' "$HANDOFF_JSON" | rata issue handoff <ref> --file -
rata issue relate <ref> --blocked-by <blocker>
printf 'Started work.' | rata issue comment <ref> --body-file - --dedupe-key start-42
printf 'Done in PR #12.' | rata issue close <ref> --comment-file -
```

`issue apply` plans every action first. It touches only the fields and sections in
the document. `--dry-run` returns the plan and writes nothing.
`--if-unchanged <snapshot>` exits 4 when the issue changed. A no-op returns
`skipped`. A partial failure returns the applied actions and the failed action.
The post-write read returns the current issue. When the post-write read fails,
`issue` is `null`, `warning` names the read error, and the write still succeeds.

`--assignee` accepts `me`, a user UUID, or `none`; the apply document also
accepts `null` or `none` to clear it. A malformed assignee is `validation` and an
unknown user UUID is `not_found`; both fail before any write. The same rule
applies to create, publish, list and the repository default assignee.

`--project` on `issue create` and the `project` field on `issue apply` accept a
project name or UUID that resolves to one live project. An ambiguous name is
`ambiguous`, a trashed project is `conflict`, and an unknown UUID is `not_found`;
all fail before any write.

`issue publish` takes one document with `team`, `parent`, `defaults` and `nodes`.
Each node requires `key`, `kind` and `title`; `body`, `priority`, `labels`,
`assignee`, `state`, `parent` and `blockedBy` are optional. Use a unique `key`
per child. The key is the node identity: a retry with the same key reuses the
issue, and a new key creates a new issue. A retry reuses the nodes and skips the
edges that already exist. A reused node reports the stored title, parent,
labels, priority, state and assignee, plus `changed` and the changed field names
in `changes`. The retry keeps the stored values and never updates or rejects the
node; `result.warning` names the changed fields and the next step. A partial
batch response keeps the matched nodes as `created` and fails only the missing
nodes; planned nodes and edges that never execute report `pending` and stay out
of `result.actions`. Linear does not store `kind`, so a reused node reports
`kind: null`.

`issue start` claims an unassigned issue, skips your own claim, and exits 4 with
the holder when another user holds it; `--take` reassigns. `issue handoff`
attaches the PR, applies the state and sections, and posts one deduped comment.
`issue close` refuses open children unless `--force`, closes to the first
completed state, and posts one comment; a retry is skipped.

## Errors

A failed command with JSON output writes one object to stderr and exits with the
code of its class: 2 usage or validation, 3 not found, 4 conflict, 5 auth,
6 retryable, 1 internal. A parse error writes code `usage`; help prints only for
`--help`. Read `hint` and retry once. A partial apply writes one resource
document with the applied actions, the failed action and `result.error` on
stdout, and exits with the failed action's code.

## Pointers

- Commands, flags and shapes: `reference.md`.
- Repo rules: `docs/agents/issue-tracker.md`.
- Labels: `docs/agents/triage-labels.md`.
- Install and admin: `README.md`.
