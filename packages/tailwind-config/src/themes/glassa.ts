/**
 * Refraction UI Theme System
 *
 * Product-inspired themes drawn from real, successful design systems.
 * Every color is a researched, intentional choice — not arbitrary.
 *
 * All color values are HSL (hue saturation% lightness%) without the hsl()
 * wrapper, because components use them as: hsl(var(--primary))
 *
 * Run `validateThemeContrast(theme.colors)` from contrast.ts to verify
 * WCAG compliance for any theme.
 *
 * Inspirations:
 *   Refraction — Linear.app + Vercel (calm violet, crisp, professional)
 *   Luxe       — Apple.com product pages (premium blue, spacious, precise)
 *   Warm       — Airbnb + Notion (coral, inviting, warm off-white)
 *   Signal     — Slack + Linear (teal, dense, productive)
 *   Pulse      — Spotify + Discord (blurple, bold, playful)
 *   Mono       — Stripe docs + GitHub (slate, technical, code-first)
 *
 * Five more themes, which the Flutter package has too, are in palettes.ts.
 */

import { categoryTokens } from './categories.js'
import { creativeTheme, fintechTheme, minimalTheme, productivityTheme, wellnessTheme } from './palettes.js'

// ---------------------------------------------------------------------------
// Types
// ---------------------------------------------------------------------------

/** How high surfaces stand over the page. */
export interface ThemeShadows {
  sm: string
  md: string
  lg: string
  /** Defaults to `lg`. */
  xl?: string
}

export interface ThemeDefinition {
  name: string
  displayName: string
  description: string

  // ═══════════════════════════════════════════
  // COLORS
  // ═══════════════════════════════════════════
  colors: {
    light: Record<string, string>
    dark: Record<string, string>
  }

  // ═══════════════════════════════════════════
  // TYPOGRAPHY
  // ═══════════════════════════════════════════
  fonts: { sans: string; heading: string; mono: string }
  headingWeight: string
  headingLetterSpacing: string
  headingLineHeight: string
  fontSizeBase: string

  // ═══════════════════════════════════════════
  // SHAPE LANGUAGE
  // ═══════════════════════════════════════════
  radius: string
  avatarRadius: string
  badgeRadius: string
  buttonRadius: string
  cardRadius: string

  // ═══════════════════════════════════════════
  // DEPTH & ELEVATION
  // ═══════════════════════════════════════════
  shadows: ThemeShadows
  cardShadow: string
  buttonShadow: string
  /** Of menus, popovers and pickers. Defaults to `shadows.lg`. */
  dropdownShadow?: string
  /** Of dialogs, sheets and floating panels. Defaults to `shadows.xl`. */
  dialogShadow?: string
  /** What is different in the dark; the rest is as in the light, but for glass, which is then the page's background. */
  dark?: Partial<
    Pick<
      ThemeDefinition,
      'shadows' | 'cardShadow' | 'buttonShadow' | 'dropdownShadow' | 'dialogShadow' | 'overlayOpacity' | 'glassBackground'
    >
  >

  // ═══════════════════════════════════════════
  // TRANSPARENCY & GLASS
  // ═══════════════════════════════════════════
  overlayOpacity: string
  backdropBlur: string
  glassBackground: string

  // ═══════════════════════════════════════════
  // SPACING & DENSITY
  // ═══════════════════════════════════════════
  spacingScale: number
  containerMaxWidth: string
  cardPadding: string
  inputHeight: string

  // ═══════════════════════════════════════════
  // BORDERS
  // ═══════════════════════════════════════════
  borderWidth: string

  // ═══════════════════════════════════════════
  // COMPONENT STYLES
  // ═══════════════════════════════════════════
  inputStyle: 'bordered' | 'filled' | 'underline'
  buttonStyle: 'filled' | 'outline' | 'ghost-default'
  hoverEffect: 'darken' | 'lighten' | 'shadow-lift' | 'scale'
  disabledOpacity: string
  linkStyle: 'underline' | 'color-only' | 'underline-on-hover'
  focusRingStyle: 'ring' | 'outline' | 'shadow'
  iconStyle: 'outlined' | 'filled' | 'duotone'
  iconStrokeWidth: string
  scrollbarStyle: 'thin' | 'hidden' | 'default'
  selectionBackground: string
  selectionForeground: string
  tooltipStyle: 'dark' | 'light' | 'primary'
  tableStyle: 'striped' | 'clean' | 'bordered'
}

// ---------------------------------------------------------------------------
// (No shared helpers needed — standard scales use hardcoded defaults)
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// 1. Refraction — the DEFAULT theme
//    Inspired by Linear.app + Vercel
//
//    Linear: #FCFCFC background, muted violet-blue #5E6AD2 primary,
//            barely-there borders, Inter font, 6px radius, ultra-subtle shadows
//    Vercel: High-contrast black/white, Geist font, minimal whitespace
//
//    Blend: Linear's calm violet with Vercel's crispness.
//    Primary is a muted, sophisticated violet — not bright or screaming.
//
// WCAG 2.1 Contrast Ratios (light, against --background 0 0% 99%):
//   --foreground       (240 10% 10%)  -> ~17.5:1  AAA
//   --primary          (250 50% 50%)  -> ~7.2:1   AAA (muted violet ~#6366F1)
//   --muted-foreground (240 4% 44%)   -> ~5.1:1   AA
//   --destructive-fg on destructive   -> ~4.5:1   AA
//
// Dark mode (against --background 240 10% 4%):
//   --foreground       (0 0% 98%)     -> ~19.0:1  AAA
//   --primary          (250 50% 65%)  -> ~5.4:1   AA
// ---------------------------------------------------------------------------

export const refractionTheme: ThemeDefinition = {
  name: 'refraction',
  displayName: 'Refraction',
  description: 'Calm, professional, no visual noise. Inspired by Linear and Vercel.',
  colors: {
    light: {
      '--background': '0 0% 99%',
      '--foreground': '240 10% 10%',
      '--card': '0 0% 99%',
      '--card-foreground': '240 10% 10%',
      '--popover': '0 0% 100%',
      '--popover-foreground': '240 10% 10%',

      '--primary': '250 50% 50%',
      '--primary-foreground': '0 0% 100%',
      '--primary-text': '250 50% 50%',
      '--secondary': '240 5% 96%',
      '--secondary-foreground': '240 4% 22%',
      '--accent': '250 30% 95%',
      '--accent-foreground': '250 50% 40%',

      '--muted': '240 5% 96%',
      '--muted-foreground': '240 4% 44%',
      '--destructive': '0 84% 50%',
      '--destructive-foreground': '0 0% 100%',
      '--destructive-text': '0 84% 42%',

      '--success': '142 71% 31%',
      '--success-foreground': '0 0% 100%',
      '--success-text': '142 71% 27%',
      '--warning': '38 92% 50%',
      '--warning-foreground': '240 10% 10%',
      '--warning-text': '38 92% 30%',
      '--info': '217 91% 53%',
      '--info-foreground': '0 0% 100%',
      '--info-text': '217 91% 46%',
      '--pending': '25 95% 53%',
      '--pending-foreground': '240 10% 10%',
      '--pending-text': '25 95% 35%',
      '--neutral': '220 9% 64%',
      '--neutral-foreground': '240 10% 10%',

      '--border': '240 6% 92%',
      '--input': '240 6% 92%',
      '--ring': '250 50% 50%',

      // Brand depth (issue #485) — hover/active steps + soft tinted fill
      '--primary-hover': '250 50% 44%',
      '--primary-active': '250 50% 38%',
      '--primary-soft': '250 30% 95%',
      '--primary-soft-foreground': '250 50% 40%',
      // Second brand accent
      '--tertiary': '173 75% 29%',
      '--tertiary-foreground': '0 0% 100%',
      '--tertiary-soft': '173 35% 92%',
      '--tertiary-soft-foreground': '173 60% 26%',
      // Ink / surface
      '--placeholder': '240 4% 47%',
      '--surface-subtle': '240 5% 97%',
      '--border-subtle': '240 6% 95%',
      '--overlay': '240 10% 10%',
      // Extended status roles
      '--positive': '142 71% 31%',
      '--positive-foreground': '0 0% 100%',
      '--caution': '38 92% 50%',
      '--caution-foreground': '240 10% 10%',
      '--done': '217 91% 53%',

      '--radius': '0.375rem',

      // Charts — colorblind-safe: any two are apart in hue or lightness, and all are 3:1 on the card,
      // as __tests__/colorblind.test.ts measures in every theme
      '--chart-1': '250 50% 50%',
      '--chart-2': '171 88% 34%',
      '--chart-3': '33 87% 44%',
      '--chart-4': '331 65% 46%',
      '--chart-5': '202 96% 42%',

      // Categorical palette (shared by all themes; see categories.ts)
      ...categoryTokens.light,

      // Sidebar
      '--sidebar-background': '0 0% 98%',
      '--sidebar-foreground': '240 10% 10%',
      '--sidebar-primary': '250 50% 50%',
      '--sidebar-primary-foreground': '0 0% 100%',
      '--sidebar-accent': '250 30% 95%',
      '--sidebar-accent-foreground': '250 50% 40%',
      '--sidebar-border': '240 6% 92%',
      '--sidebar-ring': '250 50% 50%',
    },
    dark: {
      '--background': '240 10% 4%',
      '--foreground': '0 0% 98%',
      '--card': '240 10% 8%',
      '--card-foreground': '0 0% 98%',
      '--popover': '240 10% 8%',
      '--popover-foreground': '0 0% 98%',

      '--primary': '250 50% 65%',
      '--primary-foreground': '240 10% 4%',
      '--primary-text': '250 50% 68%',
      '--secondary': '240 5% 16%',
      '--secondary-foreground': '240 5% 88%',
      '--accent': '250 30% 20%',
      '--accent-foreground': '250 60% 80%',

      '--muted': '240 5% 16%',
      '--muted-foreground': '240 5% 65%',
      '--destructive': '0 63% 31%',
      '--destructive-foreground': '0 0% 98%',
      '--destructive-text': '0 63% 65%',

      '--success': '142 71% 45%',
      '--success-foreground': '240 10% 10%',
      '--success-text': '142 71% 45%',
      '--warning': '38 92% 50%',
      '--warning-foreground': '240 10% 4%',
      '--warning-text': '38 92% 50%',
      '--info': '217 91% 65%',
      '--info-foreground': '240 10% 10%',
      '--info-text': '217 91% 65%',
      '--pending': '25 95% 53%',
      '--pending-foreground': '240 10% 10%',
      '--pending-text': '25 95% 53%',
      '--neutral': '220 9% 64%',
      '--neutral-foreground': '240 10% 4%',

      '--border': '240 5% 16%',
      '--input': '240 5% 16%',
      '--ring': '250 50% 65%',

      // Brand depth (issue #485) — hover/active steps + soft tinted fill
      '--primary-hover': '250 50% 71%',
      '--primary-active': '250 50% 77%',
      '--primary-soft': '250 30% 20%',
      '--primary-soft-foreground': '250 60% 80%',
      // Second brand accent
      '--tertiary': '173 60% 55%',
      '--tertiary-foreground': '240 10% 4%',
      '--tertiary-soft': '173 30% 18%',
      '--tertiary-soft-foreground': '173 55% 70%',
      // Ink / surface
      '--placeholder': '240 5% 51%',
      '--surface-subtle': '240 10% 6%',
      '--border-subtle': '240 5% 13%',
      '--overlay': '240 10% 4%',
      // Extended status roles
      '--positive': '142 71% 45%',
      '--positive-foreground': '240 10% 10%',
      '--caution': '38 92% 50%',
      '--caution-foreground': '240 10% 4%',
      '--done': '217 91% 65%',

      '--radius': '0.375rem',

      '--chart-1': '250 50% 65%',
      '--chart-2': '173 70% 50%',
      '--chart-3': '38 92% 60%',
      '--chart-4': '331 60% 65%',
      '--chart-5': '201 94% 56%',

      // Categorical palette (shared by all themes; see categories.ts)
      ...categoryTokens.dark,

      '--sidebar-background': '240 10% 4%',
      '--sidebar-foreground': '0 0% 98%',
      '--sidebar-primary': '250 50% 65%',
      '--sidebar-primary-foreground': '240 10% 4%',
      '--sidebar-accent': '250 30% 20%',
      '--sidebar-accent-foreground': '250 60% 80%',
      '--sidebar-border': '240 5% 16%',
      '--sidebar-ring': '250 50% 65%',
    },
  },
  fonts: {
    sans: "'Inter', system-ui, -apple-system, 'Segoe UI', sans-serif",
    heading: "'Inter', system-ui, -apple-system, 'Segoe UI', sans-serif",
    mono: "'JetBrains Mono', ui-monospace, SFMono-Regular, Menlo, monospace",
  },
  headingWeight: '600',
  headingLetterSpacing: '-0.02em',
  headingLineHeight: '1.2',
  fontSizeBase: '1rem',

  radius: '0.375rem',
  avatarRadius: '9999px',
  badgeRadius: '9999px',
  buttonRadius: '0.375rem',
  cardRadius: '0.5rem',

  shadows: {
    sm: '0 1px 2px 0 rgb(0 0 0 / 0.03)',
    md: '0 2px 4px -1px rgb(0 0 0 / 0.04), 0 1px 2px -1px rgb(0 0 0 / 0.03)',
    lg: '0 6px 10px -2px rgb(0 0 0 / 0.05), 0 2px 4px -2px rgb(0 0 0 / 0.03)',
    xl: '0 12px 20px -4px rgb(0 0 0 / 0.06), 0 4px 6px -4px rgb(0 0 0 / 0.03)',
  },
  cardShadow: '0 1px 2px 0 rgb(0 0 0 / 0.03)',
  buttonShadow: 'none',

  overlayOpacity: '0.5',
  dark: { overlayOpacity: '0.65', glassBackground: 'rgba(20, 20, 24, 0.7)' },
  backdropBlur: '8px',
  glassBackground: 'rgba(252, 252, 253, 0.8)',

  spacingScale: 1.0,
  containerMaxWidth: '1280px',
  cardPadding: '1.5rem',
  inputHeight: '2.5rem',

  borderWidth: '1px',

  inputStyle: 'bordered',
  buttonStyle: 'filled',
  hoverEffect: 'darken',
  disabledOpacity: '0.5',
  linkStyle: 'color-only',
  focusRingStyle: 'ring',
  iconStyle: 'outlined',
  iconStrokeWidth: '1.5',
  scrollbarStyle: 'thin',
  selectionBackground: '250 50% 50%',
  selectionForeground: '0 0% 100%',
  tooltipStyle: 'dark',
  tableStyle: 'clean',
}

// ---------------------------------------------------------------------------
// 2. Luxe — inspired by Apple.com product pages
//
//    Apple: #1d1d1f warm black text, #0071E3 blue primary,
//           SF Pro Display font, 12-18px radius, no visible borders,
//           shadows + background shifts, generous spacing, premium feel.
//
// WCAG 2.1 Contrast Ratios (light, against --background 0 0% 100%):
//   --foreground       (0 0% 12%)     -> ~16.6:1  AAA
//   --primary          (220 90% 45%)  -> ~6.6:1   AA (Apple blue #0071E3)
//   --muted-foreground (220 5% 40%)   -> ~5.9:1   AA
//
// Dark mode (against --background 0 0% 7%):
//   --foreground       (0 0% 98%)     -> ~18.0:1  AAA
//   --primary          (220 85% 60%)  -> ~4.8:1   AA
// ---------------------------------------------------------------------------

export const luxeTheme: ThemeDefinition = {
  name: 'luxe',
  displayName: 'Luxe',
  description: 'Premium, spacious, every pixel matters. Inspired by Apple product pages.',
  colors: {
    light: {
      '--background': '0 0% 100%',
      '--foreground': '0 0% 12%',
      '--card': '0 0% 100%',
      '--card-foreground': '0 0% 12%',
      '--popover': '0 0% 100%',
      '--popover-foreground': '0 0% 12%',

      '--primary': '220 90% 45%',
      '--primary-foreground': '0 0% 100%',
      '--primary-text': '220 90% 45%',
      '--secondary': '220 5% 96%',
      '--secondary-foreground': '220 5% 22%',
      '--accent': '220 30% 95%',
      '--accent-foreground': '220 60% 35%',

      '--muted': '220 5% 96%',
      '--muted-foreground': '220 5% 40%',
      '--destructive': '0 72% 45%',
      '--destructive-foreground': '0 0% 100%',
      '--destructive-text': '0 72% 45%',

      '--success': '142 71% 31%',
      '--success-foreground': '0 0% 100%',
      '--success-text': '142 71% 27%',
      '--warning': '38 92% 50%',
      '--warning-foreground': '0 0% 12%',
      '--warning-text': '38 92% 31%',
      '--info': '217 91% 53%',
      '--info-foreground': '0 0% 100%',
      '--info-text': '217 91% 47%',
      '--pending': '25 95% 53%',
      '--pending-foreground': '240 10% 10%',
      '--pending-text': '25 95% 36%',
      '--neutral': '220 9% 64%',
      '--neutral-foreground': '240 10% 10%',

      '--border': '220 6% 93%',
      '--input': '220 6% 93%',
      '--ring': '220 90% 45%',

      // Brand depth (issue #485) — hover/active steps + soft tinted fill
      '--primary-hover': '220 90% 39%',
      '--primary-active': '220 90% 33%',
      '--primary-soft': '220 30% 95%',
      '--primary-soft-foreground': '220 60% 35%',
      // Second brand accent
      '--tertiary': '160 65% 29%',
      '--tertiary-foreground': '0 0% 100%',
      '--tertiary-soft': '160 35% 92%',
      '--tertiary-soft-foreground': '160 55% 26%',
      // Ink / surface
      '--placeholder': '220 5% 47%',
      '--surface-subtle': '220 5% 97%',
      '--border-subtle': '220 6% 96%',
      '--overlay': '0 0% 12%',
      // Extended status roles
      '--positive': '142 71% 31%',
      '--positive-foreground': '0 0% 100%',
      '--caution': '38 92% 50%',
      '--caution-foreground': '0 0% 12%',
      '--done': '217 91% 53%',

      '--radius': '0.75rem',

      '--chart-1': '220 90% 45%',
      '--chart-2': '160 67% 39%',
      '--chart-3': '37 81% 44%',
      '--chart-4': '280 48% 45%',
      '--chart-5': '350 60% 50%',

      // Categorical palette (shared by all themes; see categories.ts)
      ...categoryTokens.light,

      '--sidebar-background': '0 0% 98%',
      '--sidebar-foreground': '0 0% 12%',
      '--sidebar-primary': '220 90% 45%',
      '--sidebar-primary-foreground': '0 0% 100%',
      '--sidebar-accent': '220 30% 95%',
      '--sidebar-accent-foreground': '220 60% 35%',
      '--sidebar-border': '220 6% 93%',
      '--sidebar-ring': '220 90% 45%',
    },
    dark: {
      '--background': '0 0% 7%',
      '--foreground': '0 0% 98%',
      '--card': '0 0% 10%',
      '--card-foreground': '0 0% 98%',
      '--popover': '0 0% 10%',
      '--popover-foreground': '0 0% 98%',

      '--primary': '220 85% 60%',
      '--primary-foreground': '0 0% 7%',
      '--primary-text': '220 85% 65%',
      '--secondary': '220 5% 16%',
      '--secondary-foreground': '220 5% 88%',
      '--accent': '220 25% 18%',
      '--accent-foreground': '220 60% 75%',

      '--muted': '220 5% 16%',
      '--muted-foreground': '220 5% 60%',
      '--destructive': '0 63% 31%',
      '--destructive-foreground': '0 0% 98%',
      '--destructive-text': '0 63% 65%',

      '--success': '142 71% 45%',
      '--success-foreground': '240 10% 10%',
      '--success-text': '142 71% 45%',
      '--warning': '38 92% 50%',
      '--warning-foreground': '0 0% 7%',
      '--warning-text': '38 92% 50%',
      '--info': '217 91% 65%',
      '--info-foreground': '240 10% 10%',
      '--info-text': '217 91% 65%',
      '--pending': '25 95% 53%',
      '--pending-foreground': '240 10% 10%',
      '--pending-text': '25 95% 53%',
      '--neutral': '220 9% 64%',
      '--neutral-foreground': '240 10% 4%',

      '--border': '220 5% 16%',
      '--input': '220 5% 16%',
      '--ring': '220 85% 60%',

      // Brand depth (issue #485) — hover/active steps + soft tinted fill
      '--primary-hover': '220 85% 66%',
      '--primary-active': '220 85% 72%',
      '--primary-soft': '220 25% 18%',
      '--primary-soft-foreground': '220 60% 75%',
      // Second brand accent
      '--tertiary': '160 50% 55%',
      '--tertiary-foreground': '0 0% 7%',
      '--tertiary-soft': '160 30% 18%',
      '--tertiary-soft-foreground': '160 50% 70%',
      // Ink / surface
      '--placeholder': '220 5% 52%',
      '--surface-subtle': '0 0% 9%',
      '--border-subtle': '220 5% 13%',
      '--overlay': '0 0% 7%',
      // Extended status roles
      '--positive': '142 71% 45%',
      '--positive-foreground': '240 10% 10%',
      '--caution': '38 92% 50%',
      '--caution-foreground': '0 0% 7%',
      '--done': '217 91% 65%',

      '--radius': '0.75rem',

      '--chart-1': '220 85% 60%',
      '--chart-2': '160 55% 48%',
      '--chart-3': '38 85% 58%',
      '--chart-4': '280 45% 55%',
      '--chart-5': '350 55% 59%',

      // Categorical palette (shared by all themes; see categories.ts)
      ...categoryTokens.dark,

      '--sidebar-background': '0 0% 5%',
      '--sidebar-foreground': '0 0% 98%',
      '--sidebar-primary': '220 85% 60%',
      '--sidebar-primary-foreground': '0 0% 7%',
      '--sidebar-accent': '220 25% 18%',
      '--sidebar-accent-foreground': '220 60% 75%',
      '--sidebar-border': '220 5% 16%',
      '--sidebar-ring': '220 85% 60%',
    },
  },
  fonts: {
    sans: "system-ui, -apple-system, 'Segoe UI', sans-serif",
    heading: "system-ui, -apple-system, 'Segoe UI', sans-serif",
    mono: "'SF Mono', ui-monospace, monospace",
  },
  headingWeight: '300',
  headingLetterSpacing: '-0.03em',
  headingLineHeight: '1.1',
  fontSizeBase: '1rem',

  radius: '0.75rem',
  avatarRadius: '9999px',
  badgeRadius: '9999px',
  buttonRadius: '9999px',
  cardRadius: '1rem',

  shadows: {
    sm: '0 1px 3px 0 rgb(0 0 0 / 0.04)',
    md: '0 4px 8px -2px rgb(0 0 0 / 0.06), 0 2px 4px -2px rgb(0 0 0 / 0.04)',
    lg: '0 8px 16px -4px rgb(0 0 0 / 0.08), 0 4px 6px -4px rgb(0 0 0 / 0.04)',
  },
  cardShadow: '0 4px 8px -2px rgb(0 0 0 / 0.06), 0 2px 4px -2px rgb(0 0 0 / 0.04)',
  buttonShadow: '0 1px 3px 0 rgb(0 0 0 / 0.04)',

  overlayOpacity: '0.35',
  dark: { overlayOpacity: '0.5' },
  backdropBlur: '20px',
  glassBackground: 'rgba(255, 255, 255, 0.85)',

  spacingScale: 1.15,
  containerMaxWidth: '1200px',
  cardPadding: '2rem',
  inputHeight: '2.75rem',

  borderWidth: '0px',

  inputStyle: 'filled',
  buttonStyle: 'filled',
  hoverEffect: 'shadow-lift',
  disabledOpacity: '0.4',
  linkStyle: 'underline-on-hover',
  focusRingStyle: 'shadow',
  iconStyle: 'filled',
  iconStrokeWidth: '1.5',
  scrollbarStyle: 'hidden',
  selectionBackground: '220 90% 45%',
  selectionForeground: '0 0% 100%',
  tooltipStyle: 'light',
  tableStyle: 'clean',
}

// ---------------------------------------------------------------------------
// 3. Warm — inspired by Airbnb + Notion
//
//    Airbnb: #FF385C Rausch coral-pink primary, 12px radius,
//            Cereal/Circular font, warm and inviting
//    Notion: Very warm off-white #FFFEFA, sepia-tinted, minimal borders,
//            Charter/serif content font
//
//    Blend: Airbnb's coral warmth with Notion's cozy off-white.
//
// WCAG 2.1 Contrast Ratios (light, against --background 35 40% 99%):
//   --foreground       (15 20% 12%)   -> ~16.4:1  AAA
//   --primary          (350 85% 46%)  -> ~5.1:1   AA (warm coral)
//   --muted-foreground (25 10% 40%)   -> ~5.6:1   AA
//
// Dark mode (against --background 15 15% 5%):
//   --foreground       (30 20% 95%)   -> ~17.5:1  AAA
//   --primary          (350 80% 65%)  -> ~6.0:1   AA
// ---------------------------------------------------------------------------

export const warmTheme: ThemeDefinition = {
  name: 'warm',
  displayName: 'Warm',
  description: 'Inviting, hospitable, cozy. Inspired by Airbnb and Notion.',
  colors: {
    light: {
      '--background': '35 40% 99%',
      '--foreground': '15 20% 12%',
      '--card': '35 30% 99%',
      '--card-foreground': '15 20% 12%',
      '--popover': '35 30% 99%',
      '--popover-foreground': '15 20% 12%',

      '--primary': '350 85% 46%',
      '--primary-foreground': '0 0% 100%',
      '--primary-text': '350 85% 42%',
      '--secondary': '30 15% 95%',
      '--secondary-foreground': '25 10% 22%',
      '--accent': '350 30% 94%',
      '--accent-foreground': '350 60% 38%',

      '--muted': '30 15% 95%',
      '--muted-foreground': '25 10% 40%',
      '--destructive': '0 72% 45%',
      '--destructive-foreground': '0 0% 100%',
      '--destructive-text': '0 72% 44%',

      '--success': '142 71% 31%',
      '--success-foreground': '0 0% 100%',
      '--success-text': '142 71% 27%',
      '--warning': '38 92% 50%',
      '--warning-foreground': '15 20% 12%',
      '--warning-text': '38 92% 30%',
      '--info': '217 91% 53%',
      '--info-foreground': '0 0% 100%',
      '--info-text': '217 91% 46%',
      '--pending': '25 95% 53%',
      '--pending-foreground': '240 10% 10%',
      '--pending-text': '25 95% 35%',
      '--neutral': '220 9% 64%',
      '--neutral-foreground': '240 10% 10%',

      '--border': '30 12% 90%',
      '--input': '30 12% 90%',
      '--ring': '350 85% 46%',

      // Brand depth (issue #485) — hover/active steps + soft tinted fill
      '--primary-hover': '350 85% 40%',
      '--primary-active': '350 85% 34%',
      '--primary-soft': '350 30% 94%',
      '--primary-soft-foreground': '350 60% 38%',
      // Second brand accent
      '--tertiary': '195 70% 36%',
      '--tertiary-foreground': '0 0% 100%',
      '--tertiary-soft': '195 40% 92%',
      '--tertiary-soft-foreground': '195 60% 28%',
      // Ink / surface
      '--placeholder': '25 8% 45%',
      '--surface-subtle': '33 24% 97%',
      '--border-subtle': '30 12% 93%',
      '--overlay': '15 20% 12%',
      // Extended status roles
      '--positive': '142 71% 31%',
      '--positive-foreground': '0 0% 100%',
      '--caution': '38 92% 50%',
      '--caution-foreground': '15 20% 12%',
      '--done': '217 91% 53%',

      '--radius': '0.75rem',

      '--chart-1': '350 85% 46%',
      '--chart-2': '199 70% 42%',
      '--chart-3': '155 60% 40%',
      '--chart-4': '269 55% 54%',
      '--chart-5': '34 83% 45%',

      // Categorical palette (shared by all themes; see categories.ts)
      ...categoryTokens.light,

      '--sidebar-background': '35 25% 97%',
      '--sidebar-foreground': '15 20% 12%',
      '--sidebar-primary': '350 85% 46%',
      '--sidebar-primary-foreground': '0 0% 100%',
      '--sidebar-accent': '350 30% 94%',
      '--sidebar-accent-foreground': '350 60% 38%',
      '--sidebar-border': '30 12% 90%',
      '--sidebar-ring': '350 85% 46%',
    },
    dark: {
      '--background': '15 15% 5%',
      '--foreground': '30 20% 95%',
      '--card': '15 15% 9%',
      '--card-foreground': '30 20% 95%',
      '--popover': '15 15% 9%',
      '--popover-foreground': '30 20% 95%',

      '--primary': '350 80% 65%',
      '--primary-foreground': '15 15% 5%',
      '--primary-text': '350 80% 65%',
      '--secondary': '20 10% 16%',
      '--secondary-foreground': '25 10% 88%',
      '--accent': '350 25% 18%',
      '--accent-foreground': '350 50% 70%',

      '--muted': '20 10% 16%',
      '--muted-foreground': '30 10% 60%',
      '--destructive': '0 63% 31%',
      '--destructive-foreground': '0 0% 98%',
      '--destructive-text': '0 63% 65%',

      '--success': '142 71% 45%',
      '--success-foreground': '240 10% 10%',
      '--success-text': '142 71% 45%',
      '--warning': '38 92% 50%',
      '--warning-foreground': '15 15% 5%',
      '--warning-text': '38 92% 50%',
      '--info': '217 91% 65%',
      '--info-foreground': '240 10% 10%',
      '--info-text': '217 91% 65%',
      '--pending': '25 95% 53%',
      '--pending-foreground': '240 10% 10%',
      '--pending-text': '25 95% 53%',
      '--neutral': '220 9% 64%',
      '--neutral-foreground': '240 10% 4%',

      '--border': '20 10% 16%',
      '--input': '20 10% 16%',
      '--ring': '350 80% 65%',

      // Brand depth (issue #485) — hover/active steps + soft tinted fill
      '--primary-hover': '350 80% 71%',
      '--primary-active': '350 80% 77%',
      '--primary-soft': '350 25% 18%',
      '--primary-soft-foreground': '350 50% 70%',
      // Second brand accent
      '--tertiary': '195 60% 55%',
      '--tertiary-foreground': '15 15% 5%',
      '--tertiary-soft': '195 30% 18%',
      '--tertiary-soft-foreground': '195 55% 70%',
      // Ink / surface
      '--placeholder': '30 8% 50%',
      '--surface-subtle': '15 15% 7%',
      '--border-subtle': '20 10% 13%',
      '--overlay': '15 15% 5%',
      // Extended status roles
      '--positive': '142 71% 45%',
      '--positive-foreground': '240 10% 10%',
      '--caution': '38 92% 50%',
      '--caution-foreground': '15 15% 5%',
      '--done': '217 91% 65%',

      '--radius': '0.75rem',

      '--chart-1': '350 80% 65%',
      '--chart-2': '194 65% 53%',
      '--chart-3': '155 64% 50%',
      '--chart-4': '268 45% 62%',
      '--chart-5': '45 80% 58%',

      // Categorical palette (shared by all themes; see categories.ts)
      ...categoryTokens.dark,

      '--sidebar-background': '15 15% 5%',
      '--sidebar-foreground': '30 20% 95%',
      '--sidebar-primary': '350 80% 65%',
      '--sidebar-primary-foreground': '15 15% 5%',
      '--sidebar-accent': '350 25% 18%',
      '--sidebar-accent-foreground': '350 50% 70%',
      '--sidebar-border': '20 10% 16%',
      '--sidebar-ring': '350 80% 65%',
    },
  },
  fonts: {
    sans: "system-ui, -apple-system, 'Segoe UI', sans-serif",
    heading: "system-ui, -apple-system, 'Segoe UI', sans-serif",
    mono: "'JetBrains Mono', ui-monospace, monospace",
  },
  headingWeight: '600',
  headingLetterSpacing: '-0.01em',
  headingLineHeight: '1.25',
  fontSizeBase: '1rem',

  radius: '0.75rem',
  avatarRadius: '9999px',
  badgeRadius: '9999px',
  buttonRadius: '0.75rem',
  cardRadius: '1rem',

  shadows: {
    sm: '0 1px 3px 0 rgb(120 80 40 / 0.06)',
    md: '0 4px 6px -1px rgb(120 80 40 / 0.08), 0 2px 4px -2px rgb(120 80 40 / 0.06)',
    lg: '0 10px 15px -3px rgb(120 80 40 / 0.08), 0 4px 6px -4px rgb(120 80 40 / 0.06)',
  },
  cardShadow: '0 1px 3px 0 rgb(120 80 40 / 0.06)',
  buttonShadow: 'none',

  overlayOpacity: '0.45',
  dark: { overlayOpacity: '0.6' },
  backdropBlur: '12px',
  glassBackground: 'rgba(255, 252, 248, 0.85)',

  spacingScale: 1.05,
  containerMaxWidth: '1280px',
  cardPadding: '1.5rem',
  inputHeight: '2.5rem',

  borderWidth: '1px',

  inputStyle: 'bordered',
  buttonStyle: 'filled',
  hoverEffect: 'darken',
  disabledOpacity: '0.5',
  linkStyle: 'underline',
  focusRingStyle: 'ring',
  iconStyle: 'outlined',
  iconStrokeWidth: '2',
  scrollbarStyle: 'default',
  selectionBackground: '350 85% 46%',
  selectionForeground: '0 0% 100%',
  tooltipStyle: 'dark',
  tableStyle: 'clean',
}

// ---------------------------------------------------------------------------
// 4. Signal — inspired by Slack + Linear
//
//    Slack: #611F69 aubergine / #36C5F0 teal, Lato font,
//           dense functional UI, clear hierarchy, lots of small text
//    Linear: Clean teal accents, tight spacing, productive feel
//
//    Blend: Professional teal primary, dense layout, crisp borders.
//
// WCAG 2.1 Contrast Ratios (light, against --background 0 0% 100%):
//   --foreground       (210 15% 12%)  -> ~16.7:1  AAA
//   --primary          (190 80% 32%)  -> ~4.8:1   AA (professional teal)
//   --muted-foreground (210 8% 40%)   -> ~5.8:1   AA
//
// Dark mode (against --background 210 15% 5%):
//   --foreground       (190 10% 95%)  -> ~17.5:1  AAA
//   --primary          (190 70% 50%)  -> ~8.5:1   AAA
// ---------------------------------------------------------------------------

export const signalTheme: ThemeDefinition = {
  name: 'signal',
  displayName: 'Signal',
  description: 'Focused, dense, productive. Inspired by Slack and Linear.',
  colors: {
    light: {
      '--background': '0 0% 100%',
      '--foreground': '210 15% 12%',
      '--card': '0 0% 100%',
      '--card-foreground': '210 15% 12%',
      '--popover': '0 0% 100%',
      '--popover-foreground': '210 15% 12%',

      '--primary': '190 80% 32%',
      '--primary-foreground': '0 0% 100%',
      '--primary-text': '190 80% 29%',
      '--secondary': '200 8% 95%',
      '--secondary-foreground': '210 8% 22%',
      '--accent': '190 25% 93%',
      '--accent-foreground': '190 60% 28%',

      '--muted': '200 8% 95%',
      '--muted-foreground': '210 8% 40%',
      '--destructive': '0 72% 45%',
      '--destructive-foreground': '0 0% 100%',
      '--destructive-text': '0 72% 45%',

      '--success': '142 71% 31%',
      '--success-foreground': '0 0% 100%',
      '--success-text': '142 71% 27%',
      '--warning': '38 92% 50%',
      '--warning-foreground': '210 15% 12%',
      '--warning-text': '38 92% 31%',
      '--info': '217 91% 53%',
      '--info-foreground': '0 0% 100%',
      '--info-text': '217 91% 47%',
      '--pending': '25 95% 53%',
      '--pending-foreground': '240 10% 10%',
      '--pending-text': '25 95% 36%',
      '--neutral': '220 9% 64%',
      '--neutral-foreground': '240 10% 10%',

      '--border': '210 10% 90%',
      '--input': '210 10% 90%',
      '--ring': '190 80% 32%',

      // Brand depth (issue #485) — hover/active steps + soft tinted fill
      '--primary-hover': '190 80% 26%',
      '--primary-active': '190 80% 20%',
      '--primary-soft': '190 25% 93%',
      '--primary-soft-foreground': '190 60% 28%',
      // Second brand accent
      '--tertiary': '252 60% 52%',
      '--tertiary-foreground': '0 0% 100%',
      '--tertiary-soft': '252 40% 94%',
      '--tertiary-soft-foreground': '252 55% 40%',
      // Ink / surface
      '--placeholder': '210 8% 47%',
      '--surface-subtle': '200 8% 97%',
      '--border-subtle': '210 10% 93%',
      '--overlay': '210 15% 12%',
      // Extended status roles
      '--positive': '142 71% 31%',
      '--positive-foreground': '0 0% 100%',
      '--caution': '38 92% 50%',
      '--caution-foreground': '210 15% 12%',
      '--done': '217 91% 53%',

      '--radius': '0.375rem',

      '--chart-1': '190 80% 32%',
      '--chart-2': '33 83% 46%',
      '--chart-3': '252 65% 55%',
      '--chart-4': '340 60% 48%',
      '--chart-5': '159 74% 38%',

      // Categorical palette (shared by all themes; see categories.ts)
      ...categoryTokens.light,

      '--sidebar-background': '200 8% 97%',
      '--sidebar-foreground': '210 15% 12%',
      '--sidebar-primary': '190 80% 32%',
      '--sidebar-primary-foreground': '0 0% 100%',
      '--sidebar-accent': '190 25% 93%',
      '--sidebar-accent-foreground': '190 60% 28%',
      '--sidebar-border': '210 10% 90%',
      '--sidebar-ring': '190 80% 32%',
    },
    dark: {
      '--background': '210 15% 5%',
      '--foreground': '190 10% 95%',
      '--card': '210 13% 9%',
      '--card-foreground': '190 10% 95%',
      '--popover': '210 13% 9%',
      '--popover-foreground': '190 10% 95%',

      '--primary': '190 70% 50%',
      '--primary-foreground': '210 15% 5%',
      '--primary-text': '190 70% 50%',
      '--secondary': '210 8% 16%',
      '--secondary-foreground': '210 8% 88%',
      '--accent': '190 20% 18%',
      '--accent-foreground': '190 50% 65%',

      '--muted': '210 8% 16%',
      '--muted-foreground': '210 8% 60%',
      '--destructive': '0 63% 31%',
      '--destructive-foreground': '0 0% 98%',
      '--destructive-text': '0 63% 65%',

      '--success': '142 71% 45%',
      '--success-foreground': '240 10% 10%',
      '--success-text': '142 71% 45%',
      '--warning': '38 92% 50%',
      '--warning-foreground': '210 15% 5%',
      '--warning-text': '38 92% 50%',
      '--info': '217 91% 65%',
      '--info-foreground': '240 10% 10%',
      '--info-text': '217 91% 65%',
      '--pending': '25 95% 53%',
      '--pending-foreground': '240 10% 10%',
      '--pending-text': '25 95% 53%',
      '--neutral': '220 9% 64%',
      '--neutral-foreground': '240 10% 4%',

      '--border': '210 10% 16%',
      '--input': '210 10% 16%',
      '--ring': '190 70% 50%',

      // Brand depth (issue #485) — hover/active steps + soft tinted fill
      '--primary-hover': '190 70% 56%',
      '--primary-active': '190 70% 62%',
      '--primary-soft': '190 20% 18%',
      '--primary-soft-foreground': '190 50% 65%',
      // Second brand accent
      '--tertiary': '252 55% 66%',
      '--tertiary-foreground': '210 15% 5%',
      '--tertiary-soft': '252 30% 20%',
      '--tertiary-soft-foreground': '252 55% 76%',
      // Ink / surface
      '--placeholder': '210 8% 51%',
      '--surface-subtle': '210 14% 7%',
      '--border-subtle': '210 10% 13%',
      '--overlay': '210 15% 5%',
      // Extended status roles
      '--positive': '142 71% 45%',
      '--positive-foreground': '240 10% 10%',
      '--caution': '38 92% 50%',
      '--caution-foreground': '210 15% 5%',
      '--done': '217 91% 65%',

      '--radius': '0.375rem',

      '--chart-1': '190 70% 50%',
      '--chart-2': '35 80% 58%',
      '--chart-3': '252 55% 65%',
      '--chart-4': '340 55% 60%',
      '--chart-5': '159 74% 50%',

      // Categorical palette (shared by all themes; see categories.ts)
      ...categoryTokens.dark,

      '--sidebar-background': '210 15% 5%',
      '--sidebar-foreground': '190 10% 95%',
      '--sidebar-primary': '190 70% 50%',
      '--sidebar-primary-foreground': '210 15% 5%',
      '--sidebar-accent': '190 20% 18%',
      '--sidebar-accent-foreground': '190 50% 65%',
      '--sidebar-border': '210 10% 16%',
      '--sidebar-ring': '190 70% 50%',
    },
  },
  fonts: {
    sans: "system-ui, -apple-system, 'Segoe UI', sans-serif",
    heading: "system-ui, -apple-system, 'Segoe UI', sans-serif",
    mono: "'JetBrains Mono', ui-monospace, monospace",
  },
  headingWeight: '600',
  headingLetterSpacing: '-0.02em',
  headingLineHeight: '1.2',
  fontSizeBase: '1rem',

  radius: '0.375rem',
  avatarRadius: '0.25rem',
  badgeRadius: '0.25rem',
  buttonRadius: '0.25rem',
  cardRadius: '0.375rem',

  shadows: {
    sm: '0 1px 2px 0 rgb(0 0 0 / 0.06)',
    md: '0 4px 6px -1px rgb(0 0 0 / 0.1), 0 2px 4px -2px rgb(0 0 0 / 0.08)',
    lg: '0 10px 15px -3px rgb(0 0 0 / 0.1), 0 4px 6px -4px rgb(0 0 0 / 0.08)',
  },
  cardShadow: '0 1px 2px 0 rgb(0 0 0 / 0.06)',
  buttonShadow: 'none',

  overlayOpacity: '0.6',
  dark: { overlayOpacity: '0.75' },
  backdropBlur: '0px',
  glassBackground: 'rgba(255, 255, 255, 0.95)',

  spacingScale: 0.85,
  containerMaxWidth: '1400px',
  cardPadding: '1rem',
  inputHeight: '2rem',

  borderWidth: '1px',

  inputStyle: 'bordered',
  buttonStyle: 'filled',
  hoverEffect: 'darken',
  disabledOpacity: '0.4',
  linkStyle: 'color-only',
  focusRingStyle: 'ring',
  iconStyle: 'outlined',
  iconStrokeWidth: '1.5',
  scrollbarStyle: 'thin',
  selectionBackground: '190 80% 32%',
  selectionForeground: '0 0% 100%',
  tooltipStyle: 'dark',
  tableStyle: 'bordered',
}

// ---------------------------------------------------------------------------
// 5. Pulse — inspired by Spotify + Discord
//
//    Spotify: #1DB954 green, dark-leaning even in light mode,
//             Circular font, bold high-contrast, 8px radius, pill buttons
//    Discord: #5865F2 blurple, rounded/playful, gg sans font
//
//    Blend: Vibrant Discord-ish blurple, very rounded, bold shadows.
//
// WCAG 2.1 Contrast Ratios (light, against --background 240 10% 97%):
//   --foreground       (240 10% 10%)  -> ~16.6:1  AAA
//   --primary          (265 80% 55%)  -> ~5.6:1   AA (blurple)
//   --muted-foreground (240 6% 40%)   -> ~5.8:1   AA
//
// Dark mode (against --background 260 15% 5%):
//   --foreground       (260 10% 96%)  -> ~17.9:1  AAA
//   --primary          (265 75% 65%)  -> ~5.0:1   AA
// ---------------------------------------------------------------------------

export const pulseTheme: ThemeDefinition = {
  name: 'pulse',
  displayName: 'Pulse',
  description: 'Energetic, bold, playful. Inspired by Spotify and Discord.',
  colors: {
    light: {
      '--background': '240 10% 97%',
      '--foreground': '240 10% 10%',
      '--card': '240 8% 99%',
      '--card-foreground': '240 10% 10%',
      '--popover': '240 8% 99%',
      '--popover-foreground': '240 10% 10%',

      '--primary': '265 80% 55%',
      '--primary-foreground': '0 0% 100%',
      '--primary-text': '265 80% 54%',
      '--secondary': '240 8% 93%',
      '--secondary-foreground': '240 6% 22%',
      '--accent': '265 30% 94%',
      '--accent-foreground': '265 60% 40%',

      '--muted': '240 8% 93%',
      '--muted-foreground': '240 6% 40%',
      '--destructive': '0 72% 45%',
      '--destructive-foreground': '0 0% 100%',
      '--destructive-text': '0 72% 43%',

      '--success': '142 71% 31%',
      '--success-foreground': '0 0% 100%',
      '--success-text': '142 71% 26%',
      '--warning': '38 92% 50%',
      '--warning-foreground': '240 10% 10%',
      '--warning-text': '38 92% 30%',
      '--info': '217 91% 53%',
      '--info-foreground': '0 0% 100%',
      '--info-text': '217 91% 45%',
      '--pending': '25 95% 53%',
      '--pending-foreground': '240 10% 10%',
      '--pending-text': '25 95% 34%',
      '--neutral': '220 9% 64%',
      '--neutral-foreground': '240 10% 10%',

      '--border': '240 8% 90%',
      '--input': '240 8% 90%',
      '--ring': '265 80% 55%',

      // Brand depth (issue #485) — hover/active steps + soft tinted fill
      '--primary-hover': '265 80% 49%',
      '--primary-active': '265 80% 43%',
      '--primary-soft': '265 30% 94%',
      '--primary-soft-foreground': '265 60% 40%',
      // Second brand accent
      '--tertiary': '190 80% 30%',
      '--tertiary-foreground': '0 0% 100%',
      '--tertiary-soft': '190 40% 92%',
      '--tertiary-soft-foreground': '190 65% 28%',
      // Ink / surface
      '--placeholder': '240 6% 46%',
      '--surface-subtle': '240 9% 95%',
      '--border-subtle': '240 8% 93%',
      '--overlay': '240 10% 10%',
      // Extended status roles
      '--positive': '142 71% 31%',
      '--positive-foreground': '0 0% 100%',
      '--caution': '38 92% 50%',
      '--caution-foreground': '240 10% 10%',
      '--done': '217 91% 53%',

      '--radius': '1rem',

      '--chart-1': '265 80% 55%',
      '--chart-2': '190 80% 40%',
      '--chart-3': '54 76% 36%',
      '--chart-4': '340 65% 52%',
      '--chart-5': '140 60% 30%',

      // Categorical palette (shared by all themes; see categories.ts)
      ...categoryTokens.light,

      '--sidebar-background': '240 8% 96%',
      '--sidebar-foreground': '240 10% 10%',
      '--sidebar-primary': '265 80% 55%',
      '--sidebar-primary-foreground': '0 0% 100%',
      '--sidebar-accent': '265 30% 94%',
      '--sidebar-accent-foreground': '265 60% 40%',
      '--sidebar-border': '240 8% 90%',
      '--sidebar-ring': '265 80% 55%',
    },
    dark: {
      '--background': '260 15% 5%',
      '--foreground': '260 10% 96%',
      '--card': '260 12% 8%',
      '--card-foreground': '260 10% 96%',
      '--popover': '260 12% 8%',
      '--popover-foreground': '260 10% 96%',

      '--primary': '265 75% 65%',
      '--primary-foreground': '260 15% 5%',
      '--primary-text': '265 75% 69%',
      '--secondary': '260 6% 16%',
      '--secondary-foreground': '260 6% 88%',
      '--accent': '265 25% 18%',
      '--accent-foreground': '265 55% 75%',

      '--muted': '260 6% 16%',
      '--muted-foreground': '260 6% 60%',
      '--destructive': '0 63% 31%',
      '--destructive-foreground': '0 0% 98%',
      '--destructive-text': '0 63% 65%',

      '--success': '142 71% 45%',
      '--success-foreground': '240 10% 10%',
      '--success-text': '142 71% 45%',
      '--warning': '38 92% 50%',
      '--warning-foreground': '260 15% 5%',
      '--warning-text': '38 92% 50%',
      '--info': '217 91% 65%',
      '--info-foreground': '240 10% 10%',
      '--info-text': '217 91% 65%',
      '--pending': '25 95% 53%',
      '--pending-foreground': '240 10% 10%',
      '--pending-text': '25 95% 53%',
      '--neutral': '220 9% 64%',
      '--neutral-foreground': '240 10% 4%',

      '--border': '260 6% 16%',
      '--input': '260 6% 16%',
      '--ring': '265 75% 65%',

      // Brand depth (issue #485) — hover/active steps + soft tinted fill
      '--primary-hover': '265 75% 71%',
      '--primary-active': '265 75% 77%',
      '--primary-soft': '265 25% 18%',
      '--primary-soft-foreground': '265 55% 75%',
      // Second brand accent
      '--tertiary': '190 70% 55%',
      '--tertiary-foreground': '260 15% 5%',
      '--tertiary-soft': '190 30% 18%',
      '--tertiary-soft-foreground': '190 60% 68%',
      // Ink / surface
      '--placeholder': '260 6% 51%',
      '--surface-subtle': '260 13% 7%',
      '--border-subtle': '260 6% 13%',
      '--overlay': '260 15% 5%',
      // Extended status roles
      '--positive': '142 71% 45%',
      '--positive-foreground': '240 10% 10%',
      '--caution': '38 92% 50%',
      '--caution-foreground': '260 15% 5%',
      '--done': '217 91% 65%',

      '--radius': '1rem',

      '--chart-1': '265 75% 65%',
      '--chart-2': '190 75% 52%',
      '--chart-3': '55 75% 58%',
      '--chart-4': '340 55% 60%',
      '--chart-5': '140 50% 50%',

      // Categorical palette (shared by all themes; see categories.ts)
      ...categoryTokens.dark,

      '--sidebar-background': '260 15% 5%',
      '--sidebar-foreground': '260 10% 96%',
      '--sidebar-primary': '265 75% 65%',
      '--sidebar-primary-foreground': '260 15% 5%',
      '--sidebar-accent': '265 25% 18%',
      '--sidebar-accent-foreground': '265 55% 75%',
      '--sidebar-border': '260 6% 16%',
      '--sidebar-ring': '265 75% 65%',
    },
  },
  fonts: {
    sans: "system-ui, -apple-system, 'Segoe UI', sans-serif",
    heading: "system-ui, -apple-system, 'Segoe UI', sans-serif",
    mono: "'JetBrains Mono', ui-monospace, monospace",
  },
  headingWeight: '700',
  headingLetterSpacing: '-0.01em',
  headingLineHeight: '1.15',
  fontSizeBase: '1rem',

  radius: '1rem',
  avatarRadius: '9999px',
  badgeRadius: '9999px',
  buttonRadius: '9999px',
  cardRadius: '1.25rem',

  shadows: {
    sm: '0 2px 4px 0 rgb(0 0 0 / 0.08)',
    md: '0 6px 10px -2px rgb(0 0 0 / 0.12), 0 3px 5px -2px rgb(0 0 0 / 0.08)',
    lg: '0 14px 20px -4px rgb(0 0 0 / 0.14), 0 6px 8px -4px rgb(0 0 0 / 0.1)',
  },
  cardShadow: '0 2px 4px 0 rgb(0 0 0 / 0.08)',
  buttonShadow: '0 2px 4px 0 rgb(0 0 0 / 0.08)',

  overlayOpacity: '0.5',
  dark: { overlayOpacity: '0.65' },
  backdropBlur: '16px',
  glassBackground: 'rgba(248, 247, 252, 0.8)',

  spacingScale: 1.0,
  containerMaxWidth: '1280px',
  cardPadding: '1.5rem',
  inputHeight: '2.5rem',

  borderWidth: '1px',

  inputStyle: 'filled',
  buttonStyle: 'filled',
  hoverEffect: 'lighten',
  disabledOpacity: '0.4',
  linkStyle: 'color-only',
  focusRingStyle: 'ring',
  iconStyle: 'filled',
  iconStrokeWidth: '1.5',
  scrollbarStyle: 'thin',
  selectionBackground: '265 80% 55%',
  selectionForeground: '0 0% 100%',
  tooltipStyle: 'primary',
  tableStyle: 'striped',
}

// ---------------------------------------------------------------------------
// 6. Mono — inspired by Stripe docs + GitHub
//
//    Stripe docs: #F6F9FC light blue-gray background, #425466 text,
//                 Inter body, monospace code, code-focused, technical
//    GitHub: Clean, technical, functional design
//
//    Blend: Dark slate primary, subtle blue-gray tint, technical feel.
//
// WCAG 2.1 Contrast Ratios (light, against --background 210 20% 98%):
//   --foreground       (210 15% 20%)  -> ~12.2:1  AAA
//   --primary          (210 10% 23%)  -> ~10.9:1  AAA (dark slate)
//   --muted-foreground (210 10% 40%)  -> ~5.6:1   AA
//
// Dark mode (against --background 210 15% 5%):
//   --foreground       (210 15% 93%)  -> ~16.6:1  AAA
//   --primary          (210 10% 80%)  -> ~12.1:1  AAA
// ---------------------------------------------------------------------------

export const monoTheme: ThemeDefinition = {
  name: 'mono',
  displayName: 'Mono',
  description: 'Technical, precise, code-first. Inspired by Stripe docs and GitHub.',
  colors: {
    light: {
      '--background': '210 20% 98%',
      '--foreground': '210 15% 20%',
      '--card': '210 20% 98%',
      '--card-foreground': '210 15% 20%',
      '--popover': '0 0% 100%',
      '--popover-foreground': '210 15% 20%',

      '--primary': '210 10% 23%',
      '--primary-foreground': '0 0% 100%',
      '--primary-text': '210 10% 23%',
      '--secondary': '210 12% 94%',
      '--secondary-foreground': '210 10% 22%',
      '--accent': '210 15% 93%',
      '--accent-foreground': '210 10% 20%',

      '--muted': '210 12% 94%',
      '--muted-foreground': '210 10% 40%',
      '--destructive': '0 72% 45%',
      '--destructive-foreground': '0 0% 100%',
      '--destructive-text': '0 72% 44%',

      '--success': '142 71% 31%',
      '--success-foreground': '0 0% 100%',
      '--success-text': '142 71% 27%',
      '--warning': '38 92% 50%',
      '--warning-foreground': '210 15% 20%',
      '--warning-text': '38 92% 30%',
      '--info': '217 91% 53%',
      '--info-foreground': '0 0% 100%',
      '--info-text': '217 91% 46%',
      '--pending': '25 95% 53%',
      '--pending-foreground': '240 10% 10%',
      '--pending-text': '25 95% 35%',
      '--neutral': '220 9% 64%',
      '--neutral-foreground': '240 10% 10%',

      '--border': '210 14% 89%',
      '--input': '210 14% 89%',
      '--ring': '210 10% 23%',

      // Brand depth (issue #485) — hover/active steps + soft tinted fill
      '--primary-hover': '210 10% 17%',
      '--primary-active': '210 10% 11%',
      '--primary-soft': '210 15% 93%',
      '--primary-soft-foreground': '210 10% 20%',
      // Second brand accent
      '--tertiary': '210 45% 42%',
      '--tertiary-foreground': '0 0% 100%',
      '--tertiary-soft': '210 25% 92%',
      '--tertiary-soft-foreground': '210 30% 30%',
      // Ink / surface
      '--placeholder': '210 10% 45%',
      '--surface-subtle': '210 16% 96%',
      '--border-subtle': '210 14% 93%',
      '--overlay': '210 15% 20%',
      // Extended status roles
      '--positive': '142 71% 31%',
      '--positive-foreground': '0 0% 100%',
      '--caution': '38 92% 50%',
      '--caution-foreground': '210 15% 20%',
      '--done': '217 91% 53%',

      '--radius': '0.25rem',

      // Charts — grays, not in order of lightness: neighbors have to be further apart
      '--chart-1': '210 10% 23%',
      '--chart-2': '210 10% 39%',
      '--chart-3': '210 10% 57%',
      '--chart-4': '210 10% 31%',
      '--chart-5': '210 10% 48%',

      // Categorical palette (shared by all themes; see categories.ts)
      ...categoryTokens.light,

      '--sidebar-background': '210 18% 96%',
      '--sidebar-foreground': '210 15% 20%',
      '--sidebar-primary': '210 10% 23%',
      '--sidebar-primary-foreground': '0 0% 100%',
      '--sidebar-accent': '210 15% 93%',
      '--sidebar-accent-foreground': '210 10% 20%',
      '--sidebar-border': '210 14% 89%',
      '--sidebar-ring': '210 10% 23%',
    },
    dark: {
      '--background': '210 15% 5%',
      '--foreground': '210 15% 93%',
      '--card': '210 13% 8%',
      '--card-foreground': '210 15% 93%',
      '--popover': '210 13% 8%',
      '--popover-foreground': '210 15% 93%',

      '--primary': '210 10% 80%',
      '--primary-foreground': '210 15% 5%',
      '--primary-text': '210 10% 80%',
      '--secondary': '210 8% 14%',
      '--secondary-foreground': '210 8% 88%',
      '--accent': '210 10% 18%',
      '--accent-foreground': '210 10% 80%',

      '--muted': '210 8% 14%',
      '--muted-foreground': '210 8% 60%',
      '--destructive': '0 63% 31%',
      '--destructive-foreground': '0 0% 98%',
      '--destructive-text': '0 63% 63%',

      '--success': '142 71% 45%',
      '--success-foreground': '240 10% 10%',
      '--success-text': '142 71% 45%',
      '--warning': '38 92% 50%',
      '--warning-foreground': '210 15% 5%',
      '--warning-text': '38 92% 50%',
      '--info': '217 91% 65%',
      '--info-foreground': '240 10% 10%',
      '--info-text': '217 91% 65%',
      '--pending': '25 95% 53%',
      '--pending-foreground': '240 10% 10%',
      '--pending-text': '25 95% 53%',
      '--neutral': '220 9% 64%',
      '--neutral-foreground': '240 10% 4%',

      '--border': '210 8% 16%',
      '--input': '210 8% 16%',
      '--ring': '210 10% 80%',

      // Brand depth (issue #485) — hover/active steps + soft tinted fill
      '--primary-hover': '210 10% 86%',
      '--primary-active': '210 10% 92%',
      '--primary-soft': '210 10% 18%',
      '--primary-soft-foreground': '210 10% 80%',
      // Second brand accent
      '--tertiary': '210 45% 62%',
      '--tertiary-foreground': '210 15% 5%',
      '--tertiary-soft': '210 20% 18%',
      '--tertiary-soft-foreground': '210 25% 74%',
      // Ink / surface
      '--placeholder': '210 8% 50%',
      '--surface-subtle': '210 14% 7%',
      '--border-subtle': '210 8% 13%',
      '--overlay': '210 15% 5%',
      // Extended status roles
      '--positive': '142 71% 45%',
      '--positive-foreground': '240 10% 10%',
      '--caution': '38 92% 50%',
      '--caution-foreground': '210 15% 5%',
      '--done': '217 91% 65%',

      '--radius': '0.25rem',

      '--chart-1': '210 10% 80%',
      '--chart-2': '210 10% 60%',
      '--chart-3': '210 10% 40%',
      '--chart-4': '210 10% 70%',
      '--chart-5': '210 10% 50%',

      // Categorical palette (shared by all themes; see categories.ts)
      ...categoryTokens.dark,

      '--sidebar-background': '210 15% 5%',
      '--sidebar-foreground': '210 15% 93%',
      '--sidebar-primary': '210 10% 80%',
      '--sidebar-primary-foreground': '210 15% 5%',
      '--sidebar-accent': '210 10% 18%',
      '--sidebar-accent-foreground': '210 10% 80%',
      '--sidebar-border': '210 8% 16%',
      '--sidebar-ring': '210 10% 80%',
    },
  },
  fonts: {
    sans: "system-ui, -apple-system, 'Segoe UI', sans-serif",
    heading: "'JetBrains Mono', ui-monospace, monospace",
    mono: "'JetBrains Mono', ui-monospace, monospace",
  },
  headingWeight: '500',
  headingLetterSpacing: '-0.02em',
  headingLineHeight: '1.25',
  fontSizeBase: '1rem',

  radius: '0.25rem',
  avatarRadius: '0.25rem',
  badgeRadius: '0.125rem',
  buttonRadius: '0.25rem',
  cardRadius: '0.25rem',

  shadows: {
    sm: 'none',
    md: 'none',
    lg: 'none',
  },
  cardShadow: 'none',
  buttonShadow: 'none',

  overlayOpacity: '0.65',
  dark: { overlayOpacity: '0.8' },
  backdropBlur: '0px',
  glassBackground: 'rgba(246, 249, 252, 0.95)',

  spacingScale: 1.0,
  containerMaxWidth: '1200px',
  cardPadding: '1.5rem',
  inputHeight: '2.25rem',

  borderWidth: '1px',

  inputStyle: 'bordered',
  buttonStyle: 'filled',
  hoverEffect: 'darken',
  disabledOpacity: '0.5',
  linkStyle: 'underline-on-hover',
  focusRingStyle: 'outline',
  iconStyle: 'outlined',
  iconStrokeWidth: '1.5',
  scrollbarStyle: 'default',
  selectionBackground: '210 10% 23%',
  selectionForeground: '0 0% 100%',
  tooltipStyle: 'dark',
  tableStyle: 'bordered',
}

// ---------------------------------------------------------------------------
// Theme registry
// ---------------------------------------------------------------------------

export const THEMES: Record<string, ThemeDefinition> = {
  refraction: refractionTheme,
  luxe: luxeTheme,
  warm: warmTheme,
  signal: signalTheme,
  pulse: pulseTheme,
  mono: monoTheme,
  minimal: minimalTheme,
  fintech: fintechTheme,
  wellness: wellnessTheme,
  creative: creativeTheme,
  productivity: productivityTheme,
}

export const DEFAULT_THEME = 'refraction'

// ---------------------------------------------------------------------------
// Backward compat — glassaTheme alias
// ---------------------------------------------------------------------------

/** @deprecated Use `refractionTheme` or `THEMES.refraction` instead */
export const glassaTheme = {
  name: refractionTheme.name,
  light: refractionTheme.colors.light,
  dark: refractionTheme.colors.dark,
} as const

// ---------------------------------------------------------------------------
// CSS generation
// ---------------------------------------------------------------------------

/**
 * The shadows of a theme and the opacity of the shade behind a dialog, as CSS
 * variables. They can be stronger in the dark.
 */
export function getDepthVariables(theme: ThemeDefinition, mode: 'light' | 'dark'): Record<string, string> {
  const depth = mode === 'dark' ? { ...theme, ...theme.dark } : theme
  const { shadows } = depth
  const xl = shadows.xl ?? shadows.lg
  return {
    '--shadow-sm': shadows.sm,
    '--shadow-md': shadows.md,
    '--shadow-lg': shadows.lg,
    '--shadow-xl': xl,
    '--card-shadow': depth.cardShadow,
    '--button-shadow': depth.buttonShadow,
    '--dropdown-shadow': depth.dropdownShadow ?? shadows.lg,
    '--dialog-shadow': depth.dialogShadow ?? xl,
    '--overlay-opacity': depth.overlayOpacity,
  }
}

/**
 * Generate a full CSS string from a ThemeDefinition for injection into a
 * <style> tag or CSS file. Covers colors, typography, layout, shadows,
 * and all branding tokens.
 */
export function generateThemeCSS(theme: ThemeDefinition = refractionTheme): string {
  const declare = (variables: Record<string, string>) =>
    Object.entries(variables)
      .map(([key, value]) => `  ${key}: ${value};`)
      .join('\n')

  const typographyVars = [
    `  --font-sans: ${theme.fonts.sans};`,
    `  --font-heading: ${theme.fonts.heading};`,
    `  --font-mono: ${theme.fonts.mono};`,
    '',
    `  --heading-weight: ${theme.headingWeight};`,
    `  --heading-letter-spacing: ${theme.headingLetterSpacing};`,
    `  --heading-line-height: ${theme.headingLineHeight};`,
    `  --font-size-base: ${theme.fontSizeBase};`,
  ].join('\n')

  const layoutVars = [
    `  --radius: ${theme.radius};`,
    `  --avatar-radius: ${theme.avatarRadius};`,
    `  --badge-radius: ${theme.badgeRadius};`,
    `  --button-radius: ${theme.buttonRadius};`,
    `  --card-radius: ${theme.cardRadius};`,
  ].join('\n')

  const brandingVars = [
    // Glass
    `  --backdrop-blur: ${theme.backdropBlur};`,
    `  --glass-bg: ${theme.glassBackground};`,
    // Spacing & density
    `  --spacing-scale: ${theme.spacingScale};`,
    `  --container-max-width: ${theme.containerMaxWidth};`,
    `  --card-padding: ${theme.cardPadding};`,
    `  --input-height: ${theme.inputHeight};`,
    // Borders
    `  --border-width: ${theme.borderWidth};`,
    // Component styles
    `  --input-style: ${theme.inputStyle};`,
    `  --button-style: ${theme.buttonStyle};`,
    `  --hover-effect: ${theme.hoverEffect};`,
    `  --disabled-opacity: ${theme.disabledOpacity};`,
    `  --link-style: ${theme.linkStyle};`,
    `  --focus-ring-style: ${theme.focusRingStyle};`,
    `  --icon-style: ${theme.iconStyle};`,
    `  --icon-stroke-width: ${theme.iconStrokeWidth};`,
    `  --scrollbar-style: ${theme.scrollbarStyle};`,
    `  --tooltip-style: ${theme.tooltipStyle};`,
    `  --table-style: ${theme.tableStyle};`,
    // Selection
    `  --selection-background: ${theme.selectionBackground};`,
    `  --selection-foreground: ${theme.selectionForeground};`,
  ].join('\n')

  return [
    "[data-theme='light'],",
    '.light,',
    ':root {',
    '  color-scheme: light;',
    '  /* Colors */',
    declare(theme.colors.light),
    '',
    '  /* Typography */',
    typographyVars,
    '',
    '  /* Layout */',
    layoutVars,
    '',
    '  /* Shadows & overlay */',
    declare(getDepthVariables(theme, 'light')),
    '',
    '  /* Branding */',
    brandingVars,
    '}',
    '',
    "[data-theme='dark'],",
    '.dark {',
    '  color-scheme: dark;',
    declare(theme.colors.dark),
    // The glass of the light would be a pale pane in the dark.
    declare({ '--glass-bg': theme.dark?.glassBackground ?? 'hsl(var(--background) / 0.8)' }),
    ...(theme.dark ? ['', '  /* Shadows & overlay */', declare(getDepthVariables(theme, 'dark'))] : []),
    '}',
    '',
  ].join('\n')
}

/** Get all CSS variable names from the default theme (useful for validation) */
export function getThemeVariableNames(): string[] {
  return Object.keys(refractionTheme.colors.light)
}
