# Triage labels

The skills speak in terms of three category roles and six state roles. This file maps those roles to the label strings this repo's issue tracker uses. The canonical label is the stable role key; the tracker label is the name shown in the tracker.

| Canonical label | Label in our tracker | Color | Meaning |
| --- | --- | --- | --- |
| `bug` | `Bug` | `#EB5757` | Something is broken |
| `enhancement` | `Improvement` | `#4EA7FC` | Existing behavior or capability can be better |
| `feature` | `Feature` | `#BB87FC` | New capability that does not exist yet |
| `needs-triage` | `Needs Triage` | `#F2C94C` | Needs evaluation |
| `needs-info` | `Needs Info` | `#F2994A` | Waiting on the reporter for more information |
| `ready-for-agent` | `Ready For Agent` | `#4CB782` | Fully specified; an agent can run it unattended |
| `ready-for-human` | `Ready For Human` | `#27AE60` | Requires the owner to implement or decide |
| `wontfix` | `Cancelled` | `#828282` | Closed; will not be addressed |
| `duplicate` | `Duplicated` | `#95A2B3` | Closed; duplicate of an existing item |

Every triaged item carries one category label and one state label. Flow: `Needs Triage` -> `Needs Info`, `Ready For Agent`, `Ready For Human`, `Cancelled`, or `Duplicated`. A reporter reply moves `Needs Info` back to `Needs Triage`.

## Wayfinder labels

Used by `wayfinder`. Create them with the same setup when the skill is installed.

| Label | Color | Meaning |
| --- | --- | --- |
| `Map` | `#5B21B6` | The map issue holding the destination and decisions |
| `Research` | `#7C3AED` | Investigation ticket |
| `Prototype` | `#A855F7` | Prototype ticket |
| `Grilling` | `#C026D3` | Grilling decision ticket |
| `Task` | `#DB2777` | Manual prerequisite ticket |

When a skill names a role, use the corresponding label string from this table.

Edit the "Label in our tracker" and "Color" columns to match the vocabulary this repo uses. Keep related labels in one color family with distinct shades: Needs Triage and Needs Info are warm, Ready For Agent and Ready For Human are green, Cancelled and Duplicated are neutral. Why: a glance at the label tells the reader the role group before the exact state.
