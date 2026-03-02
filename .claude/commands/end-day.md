# End of Day Summary

Consolidate today's session summaries into long-term memory.

## Instructions

1. Detect workspace name from current directory
2. Read all files from `/home/alchemister/butler/.claude/memory/short-term/{workspace}/`
3. If no files exist, inform user "No session summaries to consolidate"
4. Analyze and consolidate into key accomplishments for the day
5. Write to `/home/alchemister/butler/.claude/memory/long-term/{workspace}/{DD-MM-YYYY}.md`
6. After successful write, delete the processed short-term files

## Output Format
```markdown
# Daily Summary - {DD-MM-YYYY}
Workspace: {workspace}

## Sessions
### Session 1 ({time})
- Summary of first session

### Session 2 ({time})
- Summary of second session

## Key Accomplishments
- Bullet points of main achievements

## Carry Forward
- Items to continue tomorrow
```

Confirm completion with the long-term file path.
