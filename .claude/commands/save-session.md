# Save Session Summary

Save a summary of the current session to short-term memory.

## Instructions

Detect the workspace name from the current directory (alpha/beta/gamma/delta).

Generate a structured summary of this session including:
1. **Work Accomplished**: What tasks were completed or progressed
2. **Key Decisions**: Important choices made and their rationale
3. **Files Modified**: List of files created/edited with brief descriptions
4. **Blockers/Next Steps**: Any issues encountered or work to continue

Write the summary to:
`/home/alchemister/butler/.claude/memory/short-term/{workspace}/session-{YYYY-MM-DD-HH-MM}.md`

Format:
```
# Session Summary - {timestamp}
Workspace: {workspace}

## Work Accomplished
- ...

## Key Decisions
- ...

## Files Modified
- ...

## Next Steps / Blockers
- ...
```

Confirm when saved with the file path.
