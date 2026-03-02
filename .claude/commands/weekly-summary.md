# Weekly Summary

Consolidate the current week's daily summaries into a weekly summary.

## Instructions

1. Detect workspace name from current directory (alpha/beta/gamma/delta)
2. Get the current week number (ISO week: YYYY-WW format)
3. Read all daily summaries from `/home/alchemister/butler/.claude/memory/long-term/{workspace}/` that fall within the current week
4. If no daily summaries exist for this week, inform user "No daily summaries found for this week"
5. Consolidate into a weekly summary
6. Write to `/home/alchemister/butler/.claude/memory/long-term/{workspace}/week-{YYYY-WW}.md`

## Output Format

```markdown
# Weekly Summary - Week {WW}, {YYYY}
Workspace: {workspace}

## Days Covered
- {DD-MM-YYYY}: Brief summary
- {DD-MM-YYYY}: Brief summary

## Key Accomplishments
- Major achievements across the week

## Patterns & Insights
- Recurring themes or notable patterns

## Carry Forward to Next Week
- Items to continue
```

Confirm completion with the weekly file path.
