# Status All

Display a compact cross-workspace status overview.

## Instructions

1. Read the most recent summary file from each workspace's long-term memory:
   - `/home/alchemister/butler/.claude/memory/long-term/alpha/`
   - `/home/alchemister/butler/.claude/memory/long-term/beta/`
   - `/home/alchemister/butler/.claude/memory/long-term/gamma/`
   - `/home/alchemister/butler/.claude/memory/long-term/delta/`

2. Also check short-term memory for any unsaved sessions:
   - `/home/alchemister/butler/.claude/memory/short-term/{workspace}/`

3. Display a compact overview

## Output Format

```
=== Cross-Workspace Status ===

ALPHA (Commander)
  Last: {date}
  Status: {1-2 sentence summary of latest work}
  Pending: {any carry-forward items}

BETA (Intelligence)
  Last: {date}
  Status: {1-2 sentence summary}
  Pending: {carry-forward items}

GAMMA (Administration)
  Last: {date}
  Status: {1-2 sentence summary}
  Pending: {carry-forward items}

DELTA (Combat)
  Last: {date}
  Status: {1-2 sentence summary}
  Pending: {carry-forward items}

[Unsaved sessions: {count if any}]
```

If a workspace has no summaries, show "No activity recorded".
