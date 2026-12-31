import { buttonVariants } from '@refraction-ui/button'
import { cva, type TokenContract } from '@refraction-ui/shared'

/** What a brand can set of a file upload, on any element around it. */
export const fileUploadTokens = {
  name: 'file-upload',
  tokens: {
    bg: { variable: '--rfr-file-upload-bg', fallback: 'transparent', description: 'Fill of the drop zone' },
    bgHover: { variable: '--rfr-file-upload-bg-hover', fallback: 'hsl(var(--muted)/0.5)', description: 'Fill under the pointer' },
    bgActive: { variable: '--rfr-file-upload-bg-active', fallback: 'hsl(var(--muted))', description: 'Fill while pressed' },
    bgDragging: { variable: '--rfr-file-upload-bg-dragging', fallback: 'hsl(var(--primary)/0.06)', description: 'Fill while files are held over it' },
    fg: { variable: '--rfr-file-upload-fg', fallback: 'hsl(var(--foreground))', description: 'What to do, and file names' },
    fontSize: { variable: '--rfr-file-upload-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Size of that text' },
    fontWeight: { variable: '--rfr-file-upload-font-weight', fallback: '500', description: 'Weight of that text' },
    border: { variable: '--rfr-file-upload-border', fallback: 'hsl(var(--muted-foreground)/0.4)', description: 'Dashed line around the drop zone' },
    borderHover: { variable: '--rfr-file-upload-border-hover', fallback: 'hsl(var(--muted-foreground)/0.7)', description: 'That line under the pointer' },
    borderDragging: { variable: '--rfr-file-upload-border-dragging', fallback: 'hsl(var(--primary))', description: 'That line while files are held over it' },
    borderWidth: { variable: '--rfr-file-upload-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of that line' },
    radius: { variable: '--rfr-file-upload-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners of the drop zone' },
    paddingX: { variable: '--rfr-file-upload-padding-x', fallback: '1.5rem', description: 'Room left and right in the drop zone' },
    paddingY: { variable: '--rfr-file-upload-padding-y', fallback: '2rem', description: 'Room above and below in the drop zone' },
    ring: { variable: '--rfr-file-upload-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    'ring-width': { variable: '--rfr-file-upload-ring-width', fallback: '2px', description: 'Width of that ring' },
    disabledOpacity: { variable: '--rfr-file-upload-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Drop zone that takes no files' },
    duration: { variable: '--rfr-file-upload-duration', fallback: 'var(--transition-duration,150ms)', description: 'Hover and drag changes' },
    hintFg: { variable: '--rfr-file-upload-hint-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Accepted types, greatest size, file sizes' },
    hintFontSize: { variable: '--rfr-file-upload-hint-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Size of that text' },
    iconBg: { variable: '--rfr-file-upload-icon-bg', fallback: 'hsl(var(--muted))', description: 'Tile behind the upload and file icons' },
    iconFg: { variable: '--rfr-file-upload-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Upload and file icons' },
    iconRadius: { variable: '--rfr-file-upload-icon-radius', fallback: 'calc(var(--radius) - 2px)', description: 'Corners of that tile' },
    iconSize: { variable: '--rfr-file-upload-icon-size', fallback: '1.25rem', description: 'Size of the upload icon' },
    itemBg: { variable: '--rfr-file-upload-item-bg', fallback: 'hsl(var(--card))', description: 'Fill of a chosen file' },
    itemBorder: { variable: '--rfr-file-upload-item-border', fallback: 'hsl(var(--border))', description: 'Line around a chosen file' },
    itemRadius: { variable: '--rfr-file-upload-item-radius', fallback: 'var(--radius)', description: 'Corners of a chosen file' },
    itemPaddingX: { variable: '--rfr-file-upload-item-padding-x', fallback: '0.75rem', description: 'Room left and right in a chosen file' },
    itemPaddingY: { variable: '--rfr-file-upload-item-padding-y', fallback: '0.625rem', description: 'Room above and below in a chosen file' },
    itemGap: { variable: '--rfr-file-upload-item-gap', fallback: '0.75rem', description: 'Room between icon, name and button' },
    successFg: { variable: '--rfr-file-upload-success-fg', fallback: 'hsl(var(--success-text,var(--foreground)))', description: 'Tick of a file that is up' },
    errorFg: { variable: '--rfr-file-upload-error-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Icon and message of a file that failed' },
    progressBg: { variable: '--rfr-file-upload-progress-bg', fallback: 'hsl(var(--muted-foreground)/0.2)', description: 'Track of the progress bar' },
    progressFg: { variable: '--rfr-file-upload-progress-fg', fallback: 'hsl(var(--primary))', description: 'Filled part of the progress bar' },
    progressHeight: { variable: '--rfr-file-upload-progress-height', fallback: '0.25rem', description: 'Height of the progress bar' },
    removeFg: { variable: '--rfr-file-upload-remove-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Buttons of a file: try again, and take it off the list' },
    removeFgHover: { variable: '--rfr-file-upload-remove-fg-hover', fallback: 'hsl(var(--foreground))', description: 'Such a button under the pointer' },
    removeBgHover: { variable: '--rfr-file-upload-remove-bg-hover', fallback: 'hsl(var(--muted))', description: 'Fill of such a button under the pointer' },
    removeRadius: { variable: '--rfr-file-upload-remove-radius', fallback: 'var(--button-radius,calc(var(--radius) - 2px))', description: 'Corners of such a button' },
    removeSize: { variable: '--rfr-file-upload-remove-size', fallback: '1.75rem', description: 'Width and height of such a button' },
  },
} satisfies TokenContract

const motion =
  'duration-[var(--rfr-file-upload-duration,var(--transition-duration,150ms))] motion-reduce:transition-none'

const focus =
  'outline-none focus-visible:[outline:var(--rfr-file-upload-ring-width,2px)_solid_var(--rfr-file-upload-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]'

export const fileUploadDropZoneVariants = cva({
  base: [
    'flex flex-col items-center justify-center gap-3 text-center',
    'px-[var(--rfr-file-upload-padding-x,1.5rem)] py-[var(--rfr-file-upload-padding-y,2rem)]',
    'rounded-[var(--rfr-file-upload-radius,var(--card-radius,var(--radius)))]',
    'border-[length:var(--rfr-file-upload-border-width,max(1px,var(--border-width,1px)))] border-dashed',
    'transition-[background-color,border-color]',
    motion,
    focus,
  ].join(' '),
  variants: {
    state: {
      idle: [
        'cursor-pointer bg-[var(--rfr-file-upload-bg,transparent)] border-[color:var(--rfr-file-upload-border,hsl(var(--muted-foreground)/0.4))]',
        'hover:bg-[var(--rfr-file-upload-bg-hover,hsl(var(--muted)/0.5))] hover:border-[color:var(--rfr-file-upload-border-hover,hsl(var(--muted-foreground)/0.7))]',
        'active:bg-[var(--rfr-file-upload-bg-active,hsl(var(--muted)))]',
      ].join(' '),
      dragging:
        'cursor-copy bg-[var(--rfr-file-upload-bg-dragging,hsl(var(--primary)/0.06))] border-[color:var(--rfr-file-upload-border-dragging,hsl(var(--primary)))]',
      disabled:
        'cursor-not-allowed bg-[var(--rfr-file-upload-bg,transparent)] border-[color:var(--rfr-file-upload-border,hsl(var(--muted-foreground)/0.4))] opacity-[var(--rfr-file-upload-disabled-opacity,var(--disabled-opacity,0.5))]',
    },
  },
  defaultVariants: {
    state: 'idle',
  },
})

/** The tile with the upload icon. */
export const fileUploadIconStyles = [
  'flex h-10 w-10 shrink-0 items-center justify-center',
  'rounded-[var(--rfr-file-upload-icon-radius,calc(var(--radius)-2px))] bg-[var(--rfr-file-upload-icon-bg,hsl(var(--muted)))] text-[color:var(--rfr-file-upload-icon-fg,hsl(var(--muted-foreground)))]',
  '[&>svg]:h-[var(--rfr-file-upload-icon-size,1.25rem)] [&>svg]:w-[var(--rfr-file-upload-icon-size,1.25rem)]',
].join(' ')

/** What to do. */
export const fileUploadTitleStyles =
  'text-balance text-[length:var(--rfr-file-upload-font-size,var(--font-size-sm,0.875rem))] leading-snug [font-weight:var(--rfr-file-upload-font-weight,500)] text-[color:var(--rfr-file-upload-fg,hsl(var(--foreground)))]'

const hint =
  'text-[length:var(--rfr-file-upload-hint-font-size,var(--font-size-xs,0.75rem))] leading-normal text-[color:var(--rfr-file-upload-hint-fg,hsl(var(--muted-foreground)))]'

/** The limits below it: each a `span`, side by side while there is room. */
export const fileUploadHintStyles = `mt-1 flex flex-wrap justify-center gap-x-4 [overflow-wrap:anywhere] ${hint}`

export const fileUploadFileListStyles =
  'mt-4 flex list-none flex-col gap-2 p-0'

export const fileUploadFileItemStyles = [
  'flex items-center gap-[var(--rfr-file-upload-item-gap,0.75rem)]',
  'px-[var(--rfr-file-upload-item-padding-x,0.75rem)] py-[var(--rfr-file-upload-item-padding-y,0.625rem)]',
  'rounded-[var(--rfr-file-upload-item-radius,var(--radius))] border-[length:max(1px,var(--border-width,1px))] border-solid border-[color:var(--rfr-file-upload-item-border,hsl(var(--border)))]',
  'bg-[var(--rfr-file-upload-item-bg,hsl(var(--card)))]',
  // The keyboard goes on from here when the button it was on goes away.
  focus,
].join(' ')

/** The icon of a chosen file: a page, a tick once it is up, a warning when it failed. */
export const fileUploadFileIconVariants = cva({
  base: 'flex h-8 w-8 shrink-0 items-center justify-center rounded-[var(--rfr-file-upload-icon-radius,calc(var(--radius)-2px))] bg-[var(--rfr-file-upload-icon-bg,hsl(var(--muted)))] [&>svg]:h-4 [&>svg]:w-4',
  variants: {
    status: {
      pending: 'text-[color:var(--rfr-file-upload-icon-fg,hsl(var(--muted-foreground)))]',
      uploading: 'text-[color:var(--rfr-file-upload-icon-fg,hsl(var(--muted-foreground)))]',
      complete: 'text-[color:var(--rfr-file-upload-success-fg,hsl(var(--success-text,var(--foreground))))]',
      error: 'text-[color:var(--rfr-file-upload-error-fg,hsl(var(--destructive-text,var(--destructive))))]',
    },
  },
  defaultVariants: {
    status: 'pending',
  },
})

/** The file's name, cut with an ellipsis when it is too long. */
export const fileUploadFileNameStyles =
  'truncate text-[length:var(--rfr-file-upload-font-size,var(--font-size-sm,0.875rem))] leading-snug [font-weight:var(--rfr-file-upload-font-weight,500)] text-[color:var(--rfr-file-upload-fg,hsl(var(--foreground)))]'

/** Its size, and how far the upload is. */
export const fileUploadFileMetaStyles = `flex justify-between gap-2 tabular-nums ${hint}`

/** Why it failed. */
export const fileUploadFileErrorStyles =
  'mt-0.5 [overflow-wrap:anywhere] text-[length:var(--rfr-file-upload-hint-font-size,var(--font-size-xs,0.75rem))] leading-normal text-[color:var(--rfr-file-upload-error-fg,hsl(var(--destructive-text,var(--destructive))))]'

export const fileUploadProgressStyles =
  'mt-1.5 h-[var(--rfr-file-upload-progress-height,0.25rem)] w-full overflow-hidden rounded-full bg-[var(--rfr-file-upload-progress-bg,hsl(var(--muted-foreground)/0.2))]'

export const fileUploadProgressBarStyles =
  'h-full rounded-full bg-[var(--rfr-file-upload-progress-fg,hsl(var(--primary)))] transition-[width] duration-[calc(var(--transition-duration,150ms)*2)] motion-reduce:transition-none'

// Button's quiet variant with an icon alone.
const itemButton = [
  buttonVariants({ variant: 'ghost', size: 'icon-xs' }),
  'ms-auto shrink-0 cursor-pointer self-center [&>svg]:h-4 [&>svg]:w-4 duration-[var(--rfr-file-upload-duration,var(--transition-duration,150ms))]',
  '[--rfr-button-height-xs:var(--rfr-file-upload-remove-size,1.75rem)] [--rfr-button-radius:var(--rfr-file-upload-remove-radius,var(--button-radius,calc(var(--radius)-2px)))] [--rfr-button-ring:var(--rfr-file-upload-ring,hsl(var(--ring)))]',
  '[--rfr-button-ghost-fg:var(--rfr-file-upload-remove-fg,hsl(var(--muted-foreground)))] [--rfr-button-ghost-bg-hover:var(--rfr-file-upload-remove-bg-hover,hsl(var(--muted)))] [--rfr-button-ghost-fg-hover:var(--rfr-file-upload-remove-fg-hover,hsl(var(--foreground)))]',
].join(' ')

/** Uploads a failed file again. Sits close to the button that removes it. */
export const fileUploadRetryButtonStyles = `me-[calc(0.25rem-var(--rfr-file-upload-item-gap,0.75rem))] last:-me-1 ${itemButton}`

export const fileUploadRemoveButtonStyles = `-me-1 ${itemButton}`

/** The icons, each the paths of a 24 × 24 drawing in 1.75 wide strokes. */
export const fileUploadIconPaths = {
  upload: ['M12 15.5V4', 'm7.5 8.5 4.5-4.5 4.5 4.5', 'M4 15v3a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-3'],
  file: ['M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8z', 'M14 3v5h5'],
  complete: ['m5 12.5 4.5 4.5L19 7.5'],
  error: ['M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18z', 'M12 7.75v5', 'M12 16.25h.01'],
  retry: ['M4 12a8 8 0 0 1 13.4-5.9L20 8.5', 'M20 4v4.5h-4.5', 'M20 12a8 8 0 0 1-13.4 5.9L4 15.5', 'M4 20v-4.5h4.5'],
  remove: ['M6.5 6.5l11 11', 'M17.5 6.5l-11 11'],
} as const
