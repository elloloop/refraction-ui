import type { TokenContract } from '@refraction-ui/shared'
import { nativeSelectIconClass, nativeSelectVariants } from '@refraction-ui/native-select'

/**
 * Every custom property a location selector reads.
 * Each falls back to the theme's tokens.
 */
export const locationSelectorTokens: TokenContract = {
  name: 'location-selector',
  tokens: {
    gap: { variable: '--rfr-location-selector-gap', fallback: '1rem', description: 'Room between the two fields' },
    bg: { variable: '--rfr-location-selector-bg', fallback: 'hsl(var(--background))', description: 'Fill' },
    fg: { variable: '--rfr-location-selector-fg', fallback: 'hsl(var(--foreground))', description: 'Text' },
    placeholder: { variable: '--rfr-location-selector-placeholder', fallback: 'hsl(var(--placeholder,var(--muted-foreground)))', description: 'Text while nothing is picked' },
    border: { variable: '--rfr-location-selector-border', fallback: 'hsl(var(--input))', description: 'Outline' },
    'border-hover': { variable: '--rfr-location-selector-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline under the pointer' },
    'border-invalid': { variable: '--rfr-location-selector-border-invalid', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Outline and focus ring while invalid' },
    'border-width': { variable: '--rfr-location-selector-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    ring: { variable: '--rfr-location-selector-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    radius: { variable: '--rfr-location-selector-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners' },
    shadow: { variable: '--rfr-location-selector-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow' },
    'padding-x': { variable: '--rfr-location-selector-padding-x', fallback: '0.75rem', description: 'Room left and right' },
    'icon-fg': { variable: '--rfr-location-selector-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Chevron' },
    'disabled-opacity': { variable: '--rfr-location-selector-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled' },
    height: { variable: '--rfr-location-selector-height', fallback: 'var(--input-height,2.5rem)', description: 'Height' },
    'font-size': { variable: '--rfr-location-selector-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size' },
    'label-fg': { variable: '--rfr-location-selector-label-fg', fallback: 'hsl(var(--foreground))', description: 'Label' },
    'label-font-size': { variable: '--rfr-location-selector-label-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the label' },
    'label-font-weight': { variable: '--rfr-location-selector-label-font-weight', fallback: '500', description: 'Weight of the label' },
  },
}

/** Country and language, side by side where each has room for a name, else one above the other. */
export const locationSelectorClass = 'flex flex-wrap gap-[var(--rfr-location-selector-gap,1rem)]'

/** One of the two, with its label above it. */
export const locationSelectorFieldClass = 'flex min-w-[min(100%,12rem)] flex-1 flex-col gap-1.5'

export const locationSelectorLabelClass =
  'text-[length:var(--rfr-location-selector-label-font-size,var(--font-size-sm,0.875rem))] leading-5 text-[color:var(--rfr-location-selector-label-fg,hsl(var(--foreground)))] [font-weight:var(--rfr-location-selector-label-font-weight,500)]'

/** Holds a select and the chevron over it: those of NativeSelect, in the selector's own properties. */
export const locationSelectorControlClass =
  'relative [--rfr-native-select-bg:var(--rfr-location-selector-bg,hsl(var(--background)))] [--rfr-native-select-fg:var(--rfr-location-selector-fg,hsl(var(--foreground)))] [--rfr-native-select-placeholder:var(--rfr-location-selector-placeholder,hsl(var(--placeholder,var(--muted-foreground))))] [--rfr-native-select-border:var(--rfr-location-selector-border,hsl(var(--input)))] [--rfr-native-select-border-hover:var(--rfr-location-selector-border-hover,hsl(var(--foreground)/0.25))] [--rfr-native-select-border-invalid:var(--rfr-location-selector-border-invalid,hsl(var(--destructive-text,var(--destructive))))] [--rfr-native-select-border-width:var(--rfr-location-selector-border-width,max(1px,var(--border-width,1px)))] [--rfr-native-select-ring:var(--rfr-location-selector-ring,hsl(var(--ring)))] [--rfr-native-select-radius:var(--rfr-location-selector-radius,calc(var(--radius)-2px))] [--rfr-native-select-shadow:var(--rfr-location-selector-shadow,var(--shadow-sm))] [--rfr-native-select-padding-x:var(--rfr-location-selector-padding-x,0.75rem)] [--rfr-native-select-icon-fg:var(--rfr-location-selector-icon-fg,hsl(var(--muted-foreground)))] [--rfr-native-select-disabled-opacity:var(--rfr-location-selector-disabled-opacity,var(--disabled-opacity,0.5))] [--rfr-native-select-height:var(--rfr-location-selector-height,var(--input-height,2.5rem))] [--rfr-native-select-font-size:var(--rfr-location-selector-font-size,var(--font-size-sm,0.875rem))]'

export const locationSelectorSelectClass = nativeSelectVariants()

export const locationSelectorIconClass = nativeSelectIconClass
