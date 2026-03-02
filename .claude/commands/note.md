# Quick Note

Append a quick note with timestamp to the workspace notes file.

## Arguments
$ARGUMENTS - The note text to save

## Instructions

1. Detect workspace name from current directory (alpha/beta/gamma/delta)
2. Get current timestamp in format: YYYY-MM-DD HH:MM
3. Append the note to `/home/alchemister/butler/.claude/memory/short-term/{workspace}/notes.md`
4. If the file doesn't exist, create it with a header

## File Format

```markdown
# Notes - {workspace}

---
**{YYYY-MM-DD HH:MM}**
{note text}

---
**{YYYY-MM-DD HH:MM}**
{another note}
```

## Behavior

- Each note is appended with a separator and timestamp
- Notes are preserved until manually cleared or consolidated into daily summary
- Confirm the note was saved with a brief acknowledgment

Example usage: `/note Remember to update the API endpoint for production`
