# Visuals

Pick the smallest visual that makes the PR's change obvious. Keep only the calls, files, props, states, and boundaries that carry the diff's point. Use the fewest shapes needed; never include every shape below.

## Shapes

**Logic or algorithm (pseudocode):**
```text
on(save)
  if content is unchanged
    return cached result
  write new content
  return fresh result
```

**Runtime control flow (call tree):**
```text
submitForm
  createSession
    persistPrompt
    launchAgent
  navigateToSession
```

**UI structure (component tree with key state and boundaries):**
```text
<SessionPage> (apps/example/src/routes/session.tsx)
  useSessionEvents()
  <SessionToolbar>
    <RunSkillButton> (packages/ui)
```

**Broad refactor or ownership (shallow file tree):**
```text
src/
├── commands/       # parses user actions
├── sessions/       # owns session state
└── transport/      # sends API requests
```

**Multi-party interaction or data flow (Mermaid):**
```mermaid
sequenceDiagram
    participant User
    participant UI
    participant Daemon
    User->>UI: choose command
    UI->>Daemon: send expanded prompt
    Daemon-->>UI: stream result
```

**Targeted change on an existing shape (`diff`):** match the diff format to the structure being changed (component tree, file tree, call tree, or pseudocode):
```diff
 on(save)
-  write content
+  if content is unchanged
+    return cached result
+  write new content
+  invalidate cache
```

**Whole block:** show a short complete block only when most of the code is new and omitting context would hide ownership or order.
