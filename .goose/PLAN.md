# Plan: Tailwind CSS Theme & Color System Refactor

**Created:** January 10, 2026  
**Goal:** Refactor Tailwind CSS implementation to use semantic color system with automatic dark mode

---

## 1. Problem Statement

The current Tailwind implementation suffers from:
- **Repetitive class declarations**: Every element requires explicit `text-[color]-[weight]` and `dark:` variants
- **Poor color visibility**: Custom colors defined in `@theme` (`peachy`, `creamy`) aren't leveraging Tailwind's color system properly
- **Inconsistent theming**: Dark mode requires manual `dark:` prefixes on every element
- **No semantic color system**: Using utility colors (slate, rose, emerald) directly in markup instead of semantic theme tokens
- **Maintenance burden**: Simple color changes require hunting through multiple view files

Examples from current code:
```slim
/ Repetitive dark: prefixes everywhere
.text-slate-900.dark:text-slate-100
.border-slate-200.dark:border-slate-700.dark:bg-slate-800

/ Direct utility colors (not semantic)
.text-rose-900  / for errors
.text-emerald-600  / for success states

/ Custom colors without proper scale
.bg-peachy  / only base color, no peachy-50, peachy-100, etc.
```

The user wants a more maintainable approach where:
- Colors are defined semantically once
- Dark mode "just works" without per-element `dark:` classes
- The theme is visible and manageable from a single source
- Intent is clear from class names (`text-primary` vs `text-slate-900`)

---

## 2. Assumptions & Constraints

**Assumptions:**
- Using Tailwind CSS v4 (based on `@import "tailwindcss"` syntax in application.css)
- Slim template engine for views
- Current brand colors: peachy (#ed426419), creamy (#ffedbc70), plus Tailwind defaults
- Dark mode already implemented with manual `dark:` prefixes throughout
- No major ViewComponent refactor planned (will update existing Slim templates)
- Team familiar with utility-first CSS approach

**Constraints:**
- Must maintain existing visual design and color scheme
- Should work with existing Slim templates
- Must preserve dark mode functionality (but make it automatic)
- Cannot introduce new build tools or CSS preprocessors beyond what's already in place (dartsass-rails, tailwindcss-rails)
- Performance: CSS file size should not significantly increase
- Browser support: Must work in modern browsers (CSS custom properties supported)

**Current State:**
- `app/assets/tailwind/application.css` has basic `@theme` with peachy/creamy colors
- Custom variant for dark mode: `@custom-variant dark (&:where(.dark, .dark *))`
- Views scattered with `text-[color]-[weight]` and `dark:text-[color]-[weight]` patterns
- No semantic color naming convention

**Open Questions:**
- Should we use CSS custom properties (CSS variables) or Tailwind's theme config?
  - **Recommendation:** CSS custom properties for runtime flexibility
- Do we want to support user-selectable themes beyond light/dark?
  - **Recommendation:** Start with light/dark only, architecture supports more themes later
- Should error/success states use semantic naming?
  - **Recommendation:** Yes (`text-success`, `text-error`) for consistency
- How granular should semantic tokens be? (e.g., `text-primary` vs `text-primary-on-surface`)
  - **Recommendation:** Start simple with one level, add context-specific tokens only if needed
- Should peachy opacity values be baked into semantic tokens?
  - **Recommendation:** Yes, create tokens like `bg-primary-subtle` with opacity built-in

---

## 3. High-Level Approach / Architecture Options

### Option A: CSS Custom Properties with Semantic Layer (RECOMMENDED)

**Approach:**
- Define semantic CSS variables in `application.css` (e.g., `--color-text-primary`, `--color-surface-elevated`)
- Map these to light/dark values using the existing custom `dark` variant
- Use Tailwind's `@theme` to expose variables as utilities
- Apply semantic colors via utility classes (`text-primary`, `bg-surface-elevated`)

**Pros:**
- Single source of truth for colors - all theme values in one place
- Dark mode automatic (no per-element `dark:` classes needed)
- Easy to see and modify entire theme at a glance
- Semantic naming makes intent clear in templates
- Can easily add more themes later (just add new variant classes)
- Better for design system scalability
- Leverages Tailwind v4's native CSS variable support

**Cons:**
- Requires refactoring all existing view files
- Need to establish semantic naming conventions
- Team needs to learn new color token names

**Implementation Example:**
```css
@theme {
  /* Light mode colors */
  --color-text-primary: oklch(20% 0.02 280);
  --color-text-secondary: oklch(45% 0.01 280);
  --color-surface-base: oklch(98% 0.01 280);
  --color-surface-elevated: oklch(100% 0 0);
  --color-primary: #ed4264;
}

@custom-variant dark (&:where(.dark, .dark *)) {
  --color-text-primary: oklch(95% 0.01 280);
  --color-text-secondary: oklch(70% 0.01 280);
  --color-surface-base: oklch(15% 0.01 280);
  --color-surface-elevated: oklch(20% 0.01 280);
  --color-primary: #ed4264;
}
```

**Usage in templates:**
```slim
/ Before (repetitive)
.text-slate-900.dark:text-slate-100.bg-white.dark:bg-slate-800

/ After (semantic, automatic dark mode)
.text-primary.bg-surface-elevated
```

---

### Option B: Enhanced Tailwind Theme Config with Explicit Dark Classes

**Approach:**
- Define full color scales for custom colors (peachy-50 through peachy-950)
- Use Tailwind config to extend theme with proper color scales
- Create custom utility classes for common patterns
- Still requires `dark:` prefixes but with better color system

**Pros:**
- More aligned with standard Tailwind patterns
- Easier for developers familiar with Tailwind
- Better tooling support (autocomplete, IntelliSense)
- No learning curve for existing Tailwind users

**Cons:**
- **Still requires `dark:` prefixes everywhere** - doesn't solve core complaint
- More verbose markup continues to be issue
- Harder to see full theme at a glance
- Less semantic - still using color names like "peachy-700" instead of "text-primary"
- More difficult to change entire theme

---

### Option C: Component Layer with CSS Modules

**Approach:**
- Create reusable component classes (`.card`, `.btn-primary`, etc.)
- Define these in CSS with semantic color references
- Reduce utility usage in markup

**Pros:**
- Minimal markup changes
- Traditional CSS approach
- Familiar to developers from non-utility-first backgrounds

**Cons:**
- **Goes against Tailwind philosophy** - defeats purpose of using Tailwind
- Loses utility-first benefits (flexibility, no naming things)
- Not what user seems to want (they want better utilities, not components)
- Creates two systems: utility classes AND component classes
- Makes it harder to customize individual instances

---

### RECOMMENDATION: Option A (CSS Custom Properties with Semantic Layer)

**Justification:**
- Directly addresses user's core complaints:
  - ✅ No more repetitive `dark:` prefixes on every element
  - ✅ Theme visible in one place (application.css)
  - ✅ Semantic naming makes intent clear
- Works with Tailwind v4's native CSS variable support
- Maintains utility-first philosophy while adding semantic layer
- Future-proof: easy to add more themes or adjust colors
- One-time refactor pain for long-term maintainability gain

---

## 4. Major Workstreams / Epics

### Epic 1: Define Semantic Color System
**Description:** Establish a semantic color vocabulary for the chess app  
**Outcome:** Document mapping of semantic tokens to visual colors  
**Dependencies:** None

**Key Activities:**
1. Audit current color usage across all views
2. Identify color usage patterns:
   - Text levels (primary, secondary, tertiary, inverse, link)
   - Surface levels (base, elevated, overlay)
   - Brand colors (primary = peachy, accent)
   - Feedback colors (success, warning, error, info)
   - Interactive states (hover, focus, active, disabled)
   - Border/divider colors
3. Define semantic token naming convention
4. Map semantic tokens to actual color values (light & dark)
5. Document in `.goose/THEME_TOKENS.md` for reference

**Example Token Structure:**
```
Text Colors:
- text-primary: Main body text
- text-secondary: Supporting text, captions
- text-tertiary: Disabled, placeholder text
- text-inverse: Text on dark backgrounds
- text-link: Hyperlinks
- text-success: Success messages
- text-error: Error messages
- text-warning: Warning messages

Surface Colors:
- bg-surface-base: Main page background
- bg-surface-elevated: Cards, modals
- bg-surface-overlay: Tooltips, dropdowns
- bg-primary: Brand primary color
- bg-primary-subtle: Faded primary for highlights

Border Colors:
- border-default: Standard borders
- border-subtle: Lighter borders
- border-focus: Focus rings
```

**Deliverables:**
- `.goose/THEME_TOKENS.md` documentation
- Color audit spreadsheet/notes
- Consensus on naming conventions

---

### Epic 2: Implement CSS Variable Architecture
**Description:** Set up CSS custom properties with light/dark variants in `application.css`  
**Outcome:** Working CSS variable system with automatic theme switching  
**Dependencies:** Epic 1

**Key Activities:**
1. Update `app/assets/tailwind/application.css`:
   - Define CSS variables for each semantic token (light theme)
   - Define dark variants using existing `@custom-variant dark`
   - Expose variables through Tailwind `@theme`
2. Generate proper color scales for peachy/creamy:
   - Create peachy-50 through peachy-950 scale
   - Use OKLCH color space for better dark mode variants
3. Test CSS variable fallback chains
4. Verify dark mode switching works
5. Test in multiple browsers

**Implementation Pattern:**
```css
@theme {
  --color-scheme: light dark;
  
  /* Semantic tokens - Light theme */
  --color-text-primary: oklch(20% 0.02 280);
  --color-text-secondary: oklch(45% 0.01 280);
  --color-text-tertiary: oklch(60% 0.01 280);
  --color-text-inverse: oklch(98% 0.01 280);
  --color-text-link: oklch(45% 0.15 250);
  --color-text-success: oklch(35% 0.15 145);
  --color-text-error: oklch(40% 0.20 15);
  --color-text-warning: oklch(45% 0.18 75);
  
  --color-surface-base: oklch(98% 0.01 280);
  --color-surface-elevated: oklch(100% 0 0);
  --color-surface-overlay: oklch(100% 0 0);
  
  --color-primary: #ed4264;
  --color-primary-subtle: #ed426419;
  
  --color-border-default: oklch(85% 0.01 280);
  --color-border-subtle: oklch(92% 0.01 280);
  --color-border-focus: oklch(55% 0.15 250);
}

@custom-variant dark (&:where(.dark, .dark *)) {
  /* Semantic tokens - Dark theme */
  --color-text-primary: oklch(95% 0.01 280);
  --color-text-secondary: oklch(70% 0.01 280);
  --color-text-tertiary: oklch(55% 0.01 280);
  --color-text-inverse: oklch(20% 0.02 280);
  --color-text-link: oklch(70% 0.15 250);
  --color-text-success: oklch(65% 0.15 145);
  --color-text-error: oklch(75% 0.18 15);
  --color-text-warning: oklch(75% 0.16 75);
  
  --color-surface-base: oklch(15% 0.01 280);
  --color-surface-elevated: oklch(20% 0.01 280);
  --color-surface-overlay: oklch(25% 0.01 280);
  
  --color-primary: #ed4264;
  --color-primary-subtle: #ed426440;
  
  --color-border-default: oklch(35% 0.01 280);
  --color-border-subtle: oklch(25% 0.01 280);
  --color-border-focus: oklch(65% 0.15 250);
}
```

**Deliverables:**
- Updated `app/assets/tailwind/application.css` with full theme system
- Test page demonstrating all tokens in light & dark mode
- Browser compatibility verification

---

### Epic 3: Create Utility Class Mapping
**Description:** Ensure Tailwind generates utilities for semantic tokens  
**Outcome:** Can use `text-primary`, `bg-surface-elevated`, etc. in templates  
**Dependencies:** Epic 2

**Key Activities:**
1. Verify Tailwind v4 generates utilities from `@theme` variables
2. Test that all semantic tokens work:
   - `text-{semantic}` for text colors
   - `bg-{semantic}` for backgrounds
   - `border-{semantic}` for borders
   - `ring-{semantic}` for focus states
3. Create test page with all utilities
4. Document any limitations or quirks
5. Add custom utilities if needed for edge cases

**Testing Checklist:**
```slim
/ Text colors
.text-primary Some text
.text-secondary Some text
.text-tertiary Some text
.text-success Success message
.text-error Error message

/ Backgrounds
.bg-surface-base Base background
.bg-surface-elevated Elevated surface (card)
.bg-primary Primary brand background

/ Borders
.border.border-default Default border
.border.border-subtle Subtle border
.border-2.border-focus Focus border

/ Combinations
.bg-surface-elevated.text-primary.border.border-default
  | Card with semantic colors
```

**Deliverables:**
- Comprehensive test page: `app/views/styleguide/colors.html.slim`
- Documentation of available utilities
- Any custom utility definitions needed

---

### Epic 4: Refactor Layout and Shared Components
**Description:** Update application layout, header, flash messages  
**Outcome:** Core layout using semantic colors  
**Dependencies:** Epic 3

**Priority Files:**
1. `app/views/layouts/application.html.slim` - main layout
2. Flash messages (notice/alert)
3. Header navigation
4. Any shared partials

**Refactoring Pattern:**
```slim
/ Before
header.bg-transparent.dark:bg-slate-800.dark:border-slate-700
  .text-peachy-800.dark:text-slate-300

/ After  
header.bg-surface-elevated.border-b.border-subtle
  .text-primary
```

**Key Activities:**
1. Refactor `application.html.slim`:
   - Body background: `bg-surface-base`
   - Header: `bg-surface-elevated`
   - Text colors: `text-primary`, `text-secondary`
   - Links: maintain peachy brand color or use `text-link`
2. Refactor flash messages:
   - Notice: `bg-success-subtle`, `text-success`
   - Alert: `bg-error-subtle`, `text-error`
3. Test in both light and dark modes
4. Visual comparison with before/after screenshots
5. Fix any regressions

**Deliverables:**
- Refactored layout files
- Before/after screenshots for visual QA
- Manual test checklist completed

---

### Epic 5: Refactor Game Views
**Description:** Update game show, index, and related partials  
**Outcome:** Game views using semantic system  
**Dependencies:** Epic 4 (to validate approach)

**Priority Files:**
1. `app/views/games/index.html.slim`
2. `app/views/games/show.html.slim`
3. `app/views/games/_game_card.html.slim`
4. `app/views/games/_turn_indicator.html.slim`
5. `app/views/games/_options_menu.html.slim`

**Refactoring Patterns:**
```slim
/ Card backgrounds
/ Before: .bg-white.dark:bg-slate-800.border-slate-200.dark:border-slate-700
/ After: .bg-surface-elevated.border-default

/ Primary text
/ Before: .text-slate-900.dark:text-slate-100
/ After: .text-primary

/ Secondary text
/ Before: .text-slate-600.dark:text-slate-400
/ After: .text-secondary

/ Status badges - keep utility colors or create semantic tokens
/ Before: .bg-emerald-100.text-emerald-800.dark:bg-emerald-900.dark:text-emerald-200
/ After: .bg-success-subtle.text-success (if we create success-subtle token)
```

**Key Activities:**
1. Refactor game index page
2. Refactor game show page
3. Refactor game card partial
4. Refactor turn indicator
5. Handle state-specific colors (check, checkmate, stalemate)
6. Test all game states in both light and dark modes
7. Visual regression testing

**Deliverables:**
- All game views refactored
- Test matrix covering all game states
- Screenshots for visual QA

---

### Epic 6: Refactor Forms and Auth Views
**Description:** Update sign-in, sign-up, user forms  
**Outcome:** All auth flows using semantic colors  
**Dependencies:** Epic 3

**Priority Files:**
1. `app/views/sessions/new.html.slim`
2. `app/views/users/new.html.slim`
3. Any form partials

**Form-Specific Tokens Needed:**
- Input backgrounds
- Input borders (default, focus, error)
- Label text colors
- Error message styling
- Button states

**Refactoring Pattern:**
```slim
/ Error messages
/ Before: .border-rose-200.bg-rose-50.text-rose-900.dark:border-rose-800.dark:bg-rose-950.dark:text-rose-100
/ After: .border-error.bg-error-subtle.text-error
```

**Key Activities:**
1. Identify form-specific color needs
2. Add form tokens to theme if needed
3. Refactor sign-in page
4. Refactor sign-up page
5. Test validation error states
6. Test both light and dark modes

**Deliverables:**
- Refactored auth views
- Form error state testing completed

---

### Epic 7: Documentation and Guidelines
**Description:** Document the semantic color system and usage patterns  
**Outcome:** Team can understand and extend the system  
**Dependencies:** Epic 6 (after system is validated)

**Key Activities:**
1. Create comprehensive theme documentation:
   - `.goose/THEME_GUIDE.md`: How to use the theme system
   - Token reference table
   - When to use each semantic token
   - When it's okay to use utility colors as escape hatch
2. Add usage examples for common patterns
3. Document how to add new tokens
4. Document how to add new themes (beyond light/dark)
5. Add troubleshooting section
6. Update any existing project documentation

**Documentation Structure:**
```markdown
# Theme System Guide

## Overview
- Why we use semantic tokens
- How it works (CSS variables + Tailwind)

## Available Tokens
- Text colors: text-primary, text-secondary, etc.
- Surface colors: bg-surface-base, bg-surface-elevated, etc.
- Border colors: border-default, border-subtle, etc.

## Usage Guidelines
- When to use semantic tokens vs utility colors
- Common patterns
- Do's and don'ts

## Extending the System
- Adding new tokens
- Adding new themes
- Modifying existing tokens

## Troubleshooting
- Dark mode not working
- Token not generating utility class
- Color looks wrong in dark mode
```

**Deliverables:**
- `.goose/THEME_GUIDE.md`
- Updated project README if needed
- Code review checklist for theme-related changes

---

## 5. Risks & Open Questions

### Technical Risks

| Risk | Impact | Likelihood | Mitigation |
|------|--------|------------|------------|
| **Visual regression** | Colors don't match exactly | Medium | Side-by-side comparison during development; screenshot testing |
| **Incomplete token coverage** | Some edge cases need direct utilities | Medium | Keep ability to use utility colors as escape hatch; document exceptions |
| **CSS variable browser support** | Older browsers might not work | Low | Modern browser support only (acceptable for most projects) |
| **Dark mode edge cases** | Some combinations look bad | Medium | Thorough testing; adjust tokens as needed |
| **Team resistance** | Developers don't adopt new system | Medium | Clear documentation; benefits must be obvious; lead by example |
| **Build performance** | CSS file size increases | Low | Tailwind purges unused utilities; monitor build output |
| **Token naming confusion** | Hard to remember which token to use | Medium | Clear documentation; consistent naming; examples |

### Operational Risks

| Risk | Impact | Likelihood | Mitigation |
|------|--------|------------|------------|
| **Refactor takes longer than expected** | Many files to update | High | Start with high-priority pages; can be incremental |
| **Breaking changes** | Forgot to update some file | Medium | Thorough grep search before finishing; systematic approach |
| **Design inconsistencies discovered** | Current design isn't consistent | Medium | Opportunity to fix during refactor; document decisions |

### Open Questions for User

1. **Color accuracy:** Do we need pixel-perfect color matching, or is "close enough" acceptable as long as design intent is preserved?
   - Affects whether we can adjust colors for better dark mode contrast

2. **Priority pages:** Which pages are most important to refactor first?
   - Game views? Auth pages? Home page?

3. **Status badge colors:** Should we create semantic tokens for success/warning/error badges, or keep using Tailwind's emerald/amber/rose utilities?
   - Semantic: `bg-success-subtle`, `text-success`
   - Utility: `bg-emerald-100`, `text-emerald-800`
   - Recommendation: Semantic for consistency

4. **Brand color flexibility:** Can we adjust the peachy color slightly for better contrast in dark mode, or must it be exactly #ed4264?

5. **Timeline:** Is this a "do it all at once" refactor, or can we roll it out incrementally (new system alongside old for a while)?
   - Recommendation: Incremental - start with layout, then game views, then everything else

6. **Team review:** Do you want to review the theme system (Epic 2) before we proceed with mass refactoring?
   - Recommendation: Yes - validate approach with one component first

---

## 6. Recommendations for Next Steps

### For the Implement Agent:

1. **Start with Epic 1** (Define Semantic Color System)
   - This is pure research/planning - no code changes yet
   - Creates foundation for all implementation work
   - Document findings in `.goose/THEME_TOKENS.md`
   - Get user approval on token naming before proceeding

2. **Build and validate Epic 2-3** (CSS Variables + Utilities)
   - Implement theme system in `application.css`
   - Create test page to demo all tokens
   - Get user approval on visual appearance in both modes
   - **Checkpoint:** Don't proceed to mass refactoring until this is approved

3. **Incremental rollout starting with Epic 4**
   - Start with layout (most visible)
   - Then game views (core functionality)
   - Then auth pages
   - Then everything else
   - Each epic can be a separate PR/commit for easier review

4. **Testing strategy**
   - After each epic, manually test both light and dark modes
   - Take before/after screenshots for visual comparison
   - Test all interactive states (hover, focus, disabled)
   - Run visual regression tests if available

5. **Documentation as you go**
   - Document decisions and rationale
   - Note any deviations from plan
   - Update `.goose/THEME_GUIDE.md` as patterns emerge

### For User Clarification:

1. **Color preservation:**
   - Must colors match exactly, or can we adjust for better contrast/accessibility?
   - Is peachy #ed4264 sacred, or can we tweak it?

2. **Status colors:**
   - Create semantic tokens (`bg-success-subtle`) or keep utilities (`bg-emerald-100`)?
   - Recommendation: Semantic for consistency

3. **Priority:**
   - Which pages must be perfect vs. good enough?
   - Which pages do you use most / are most visible to users?

4. **Rollout strategy:**
   - All at once (big-bang refactor)?
   - Incremental (new system coexists with old)?
   - Recommendation: Incremental with checkpoint after Epic 3

5. **Review gates:**
   - Want to review theme system before mass refactoring?
   - Want to review each epic individually?
   - Recommendation: Yes - review after Epic 3 before proceeding

### Technical Recommendations:

1. **Use OKLCH color space** for defining theme colors
   - Better perceptual uniformity
   - Easier to generate dark mode variants
   - More predictable lightness adjustments

2. **Start simple, add complexity as needed**
   - Don't create 50 tokens upfront
   - Start with essential tokens (primary, secondary, surface-base, surface-elevated)
   - Add more as patterns emerge

3. **Keep escape hatches**
   - Some edge cases might still need direct utility colors
   - Document when it's acceptable to use utilities vs semantic tokens

4. **Test in real browsers**
   - CSS variables work differently across browsers
   - Dark mode may have quirks
   - Test in Chrome, Safari, Firefox at minimum

5. **Monitor CSS file size**
   - Adding many custom tokens shouldn't bloat CSS significantly
   - Tailwind purges unused utilities
   - Check build output after implementation

---

## Success Criteria

This refactor is successful when:

### Functional Requirements:
- [ ] All pages render correctly in light mode
- [ ] All pages render correctly in dark mode
- [ ] Dark mode switching works automatically (no manual `dark:` classes in templates)
- [ ] All interactive states work (hover, focus, active, disabled)
- [ ] No visual regressions (design looks the same or better)
- [ ] All text is readable (sufficient contrast)

### Code Quality:
- [ ] No more `dark:` prefixes scattered throughout templates
- [ ] Semantic class names used (`text-primary` not `text-slate-900`)
- [ ] Theme defined in single location (`application.css`)
- [ ] Easy to change colors globally (update one file, affects all pages)
- [ ] Code is more maintainable than before

### Documentation:
- [ ] Theme system documented in `.goose/THEME_GUIDE.md`
- [ ] Available tokens listed and explained
- [ ] Usage guidelines documented
- [ ] Examples provided

### Developer Experience:
- [ ] Team understands new system
- [ ] Clear when to use semantic tokens vs utilities
- [ ] Easy to add new tokens if needed
- [ ] Faster to build new UI with semantic tokens

### Performance:
- [ ] CSS file size hasn't increased significantly
- [ ] Build time hasn't increased significantly
- [ ] No runtime performance issues

### User Experience:
- [ ] Dark mode looks intentional, not like "inverted light mode"
- [ ] Brand colors (peachy) maintained appropriately
- [ ] Status colors (success, error) remain clear and distinct
- [ ] Overall visual design is cohesive

---

## Appendix: Semantic Token Reference (Draft)

This will be finalized in Epic 1, but here's a starting point:

### Text Colors

| Token | Purpose | Example Usage |
|-------|---------|---------------|
| `text-primary` | Primary body text | Paragraphs, headings |
| `text-secondary` | Supporting text | Captions, helper text |
| `text-tertiary` | De-emphasized text | Placeholders, disabled text |
| `text-inverse` | Text on dark backgrounds | Text on primary brand color |
| `text-link` | Hyperlinks | Navigation links, inline links |
| `text-success` | Success messages | "Game saved" notification |
| `text-error` | Error messages | Form validation errors |
| `text-warning` | Warning messages | "Opponent disconnected" |
| `text-info` | Informational messages | Tips, explanations |

### Surface Colors

| Token | Purpose | Example Usage |
|-------|---------|---------------|
| `bg-surface-base` | Main page background | Body background |
| `bg-surface-elevated` | Elevated surfaces | Cards, panels |
| `bg-surface-overlay` | Overlays | Modals, tooltips, dropdowns |
| `bg-primary` | Primary brand color | Primary buttons, accents |
| `bg-primary-subtle` | Subtle primary highlight | Selected states, highlights |
| `bg-success-subtle` | Success background | Success notifications |
| `bg-error-subtle` | Error background | Error notifications |
| `bg-warning-subtle` | Warning background | Warning notifications |

### Border Colors

| Token | Purpose | Example Usage |
|-------|---------|---------------|
| `border-default` | Standard borders | Card borders, dividers |
| `border-subtle` | Lighter borders | Less prominent dividers |
| `border-focus` | Focus indicators | Focus rings on inputs |
| `border-error` | Error borders | Invalid input borders |

### Interactive States

Interactive states (hover, focus) generally use the same tokens with Tailwind's state variants:
- `hover:bg-surface-elevated`
- `focus:border-focus`
- `active:bg-primary`

Special considerations:
- Primary button hover might need `hover:bg-primary-hover` token
- Link hover might brighten text-link color

---

## Appendix: OKLCH Color Examples

For reference, here are some OKLCH colors for inspiration:

```css
/* Light mode grays */
--gray-950: oklch(20% 0.01 280);  /* Almost black */
--gray-700: oklch(45% 0.01 280);  /* Medium gray */
--gray-500: oklch(65% 0.01 280);  /* Light gray */
--gray-200: oklch(92% 0.01 280);  /* Very light gray */
--gray-50: oklch(98% 0.01 280);   /* Almost white */

/* Dark mode grays */
--gray-950-dark: oklch(95% 0.01 280);  /* Almost white */
--gray-700-dark: oklch(70% 0.01 280);  /* Light gray */
--gray-500-dark: oklch(55% 0.01 280);  /* Medium gray */
--gray-200-dark: oklch(25% 0.01 280);  /* Dark gray */
--gray-50-dark: oklch(15% 0.01 280);   /* Almost black */

/* Peachy variations */
--peachy: oklch(60% 0.20 15);         /* Base peachy */
--peachy-light: oklch(85% 0.15 15);   /* Light peachy for backgrounds */
--peachy-dark: oklch(45% 0.22 15);    /* Dark peachy for text */

/* Success (green) */
--success: oklch(60% 0.15 145);       /* Base success green */
--success-light: oklch(90% 0.10 145); /* Light background */
--success-dark: oklch(35% 0.15 145);  /* Dark text */

/* Error (red) */
--error: oklch(60% 0.20 15);          /* Base error red */
--error-light: oklch(90% 0.15 15);    /* Light background */
--error-dark: oklch(40% 0.22 15);     /* Dark text */
```

OKLCH format: `oklch(lightness% chroma hue)`
- Lightness: 0-100% (0 = black, 100 = white)
- Chroma: saturation intensity (0 = gray, 0.4 = very saturated)
- Hue: 0-360 degrees (color wheel)
