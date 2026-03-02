# UI/UX Pro Max - Design Intelligence Skill

UI/UX design intelligence for building professional interfaces across multiple platforms and frameworks.

## When to Use

Apply this skill when:
- Creating/designing UI components (buttons, modals, navbars, sidebars, cards, tables, forms, charts)
- Building projects: websites, landing pages, dashboards, admin panels, e-commerce, SaaS, portfolios, blogs, mobile apps
- Working with files: .html, .tsx, .vue, .svelte
- Implementing styles: glassmorphism, claymorphism, minimalism, brutalism, neumorphism, bento grid, dark mode, responsive, skeuomorphism, flat design
- Choosing: color palettes, typography, font pairings, animations, layouts, spacing, shadows, gradients

## Supported Stacks

html-tailwind (default), react, nextjs, vue, svelte, swiftui, react-native, flutter, shadcn, jetpack-compose

## Priority Rules

### CRITICAL Priority
1. **Accessibility** -- Color contrast 4.5:1 minimum, focus states, alt text, aria-labels, keyboard navigation
2. **Touch & Interaction** -- 44x44px minimum touch targets, hover vs. tap patterns, loading states, error feedback

### HIGH Priority
3. **Performance** -- Image optimization, motion preferences, prevent content jumping
4. **Layout & Responsive** -- Viewport meta tags, readable font sizing, z-index management

### MEDIUM Priority
5. **Typography & Color** -- Line height 1.5-1.75, line length 65-75 characters, proper font pairing
6. **Animation** -- Duration 150-300ms, transform-based for performance, skeleton screens
7. **Style Selection** -- Style consistency, SVG icons (never emojis)

### LOW Priority
8. **Charts & Data** -- Match chart type to data, accessible color palettes

## Design Guidelines

### Color Palettes (21 options)
- **SaaS/Tech:** Blue primary (#3B82F6), Gray neutral
- **E-commerce:** Warm accent colors, trust-building blues
- **Dashboard:** Dark themes with high-contrast data colors
- **Portfolio:** Minimal black/white with single accent
- **Healthcare:** Calming blues and greens
- **Finance:** Navy, gold accents

### Font Pairings (50 options)
```css
/* Modern Tech */
@import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=JetBrains+Mono&display=swap');

/* Elegant Editorial */
@import url('https://fonts.googleapis.com/css2?family=Playfair+Display:wght@400;700&family=Source+Sans+3:wght@400;600&display=swap');

/* Clean Minimal */
@import url('https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;700&family=DM+Mono&display=swap');
```

### UI Styles (50 options)

**Glassmorphism**
```css
.glass {
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 16px;
}
```

**Neumorphism**
```css
.neumorphic {
  background: #e0e5ec;
  box-shadow: 9px 9px 16px #a3b1c6, -9px -9px 16px #ffffff;
  border-radius: 12px;
}
```

**Bento Grid**
```css
.bento-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 16px;
}
.bento-grid > :nth-child(1) { grid-column: span 2; grid-row: span 2; }
```

### Spacing System
```
4px  - xs (tight spacing)
8px  - sm (element padding)
16px - md (card padding)
24px - lg (section spacing)
32px - xl (major sections)
48px - 2xl (page sections)
```

### Shadow System
```css
--shadow-sm: 0 1px 2px rgba(0,0,0,0.05);
--shadow-md: 0 4px 6px -1px rgba(0,0,0,0.1);
--shadow-lg: 0 10px 15px -3px rgba(0,0,0,0.1);
--shadow-xl: 0 20px 25px -5px rgba(0,0,0,0.1);
```

## Pre-Delivery Checklist

- [ ] No emoji icons (use SVG)
- [ ] `cursor-pointer` on all interactive elements
- [ ] Light/dark mode contrast verified
- [ ] Responsive at: 375px, 768px, 1024px, 1440px
- [ ] Focus states visible
- [ ] Alt text on images
- [ ] No layout shift on hover
- [ ] Loading states implemented
- [ ] Error states designed

## React Native Specific

```tsx
// Touch targets
<TouchableOpacity style={{ minHeight: 44, minWidth: 44 }}>

// Safe areas
import { SafeAreaView } from 'react-native-safe-area-context';

// Responsive font
import { Dimensions } from 'react-native';
const { width } = Dimensions.get('window');
const scale = width / 375;
const fontSize = (size: number) => Math.round(size * scale);
```

## Attribution

Based on [ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) by nextlevelbuilder.
