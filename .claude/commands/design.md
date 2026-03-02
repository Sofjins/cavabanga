---
description: Generate design briefs and visual direction before building UI
---

# Design Brief Generator

Generate a comprehensive design brief before building UI. This ensures visual coherence and prevents aimless styling iterations.

---

## When to Use This Skill

**USE /design when:**
- Vague design requests ("make it look nice", "modern dashboard")
- New screens or major features
- No existing design system or mockups
- Creative enhancement needed
- Multi-section layouts, branding work

**SKIP /design when:**
- Minor styling tweaks
- Backend/API work
- User provided detailed mockups or Figma links
- Copying an existing design exactly
- Simple bug fixes

---

## Design Brief Output Format

When invoked, generate a brief with these sections:

### 1. Visual Direction

**Mood & Aesthetic**
- Describe the overall feel (minimal, playful, professional, etc.)
- Reference style (iOS-native, material design, custom)

**Color Palette** (3-5 colors max)
```
Primary:    #XXXXXX - [name] - used for CTAs, key actions
Secondary:  #XXXXXX - [name] - used for accents
Background: #XXXXXX - [name] - main background
Surface:    #XXXXXX - [name] - cards, elevated elements
Text:       #XXXXXX - [name] - primary text
```

Note: For Telegram miniapps, prefer using theme variables:
- `var(--tg-theme-button-color)` for primary
- `var(--tg-theme-bg-color)` for background
- `var(--tg-theme-text-color)` for text

**Typography**
- Heading font: [name] - weight, sizes
- Body font: [name] - weight, line-height
- Hierarchy: h1 → h2 → h3 → body → caption

---

### 2. Layout Strategy

**Component Hierarchy**
- What's the most important element on screen?
- Visual flow: where does the eye go first → second → third?

**Spacing Rhythm**
- Base unit (4px, 8px)
- Section padding
- Component gaps

**Mobile Considerations**
- Touch target sizes (44px min)
- Thumb-friendly placement of key actions
- Bottom sheet vs modal patterns

---

### 3. UI Patterns

**Buttons**
- Primary: style, size, states
- Secondary: style, size, states
- Ghost/text buttons

**Cards**
- Border radius
- Shadow or border treatment
- Padding

**Forms**
- Input style
- Label placement
- Error states
- Focus states

**Navigation**
- Tab bar vs hamburger vs none
- Back button integration (Telegram native)

---

### 4. Telegram Miniapp Considerations

**Theme Adaptation**
- How does the design adapt to Telegram's light/dark themes?
- Which theme variables are primary vs which are custom?

**Platform Integration**
- MainButton usage and text
- BackButton behavior
- Haptic feedback points
- Native feel vs branded experience balance

**Viewport**
- Safe area handling
- Keyboard avoidance
- Scroll behavior

---

## Example Design Brief

**Request**: "Create a campaign management dashboard"

**Brief**:

### Visual Direction

**Mood**: Professional, data-focused, clean
**Style**: iOS-native with subtle brand touches

**Colors**:
```
Primary:    var(--tg-theme-button-color) - CTAs
Surface:    var(--tg-theme-secondary-bg-color) - cards
Background: var(--tg-theme-bg-color) - page bg
Text:       var(--tg-theme-text-color) - primary text
Accent:     #10B981 - success states (green)
Warning:    #F59E0B - budget alerts (amber)
```

**Typography**:
- System font (SF Pro on iOS, Roboto on Android)
- Headings: semibold, 20/18/16px
- Body: regular, 15px, leading-relaxed
- Captions: 13px, hint color

### Layout Strategy

**Hierarchy**:
1. Campaign status cards (primary focus)
2. Quick stats bar (secondary)
3. Action buttons (tertiary)

**Spacing**:
- Section gaps: 24px
- Card padding: 16px
- Element gaps: 12px

### UI Patterns

**Campaign Cards**:
- `rounded-xl` corners
- Subtle border using `border-[var(--tg-theme-hint-color)]/10`
- Status indicator dot (left edge)
- Budget progress bar

**Stats Display**:
- Large numbers with labels below
- Horizontal scroll for multiple metrics

### Telegram Integration

- MainButton: "Create Campaign" on list view
- BackButton: navigate to previous screen
- Haptic: light impact on card tap, success on action complete
- Pull-to-refresh for campaign list

---

## After Generating Brief

Once the design brief is complete:
1. User can approve or request changes
2. Use `/frontend` skill to implement with the brief as reference
3. Brief serves as the design spec for consistent implementation

---

## Current Request

$ARGUMENTS
