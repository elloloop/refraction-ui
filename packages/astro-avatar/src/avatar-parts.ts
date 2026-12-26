import { avatarFallbackVariants, type AvatarSize } from '@refraction-ui/avatar'

const attribute = (text: string) => text.replace(/&/g, '&amp;').replace(/"/g, '&quot;')

const FALLBACK = '<span data-rfr-avatar-fallback="auto" class="'

/** Gives a fallback without a size of its own the size of the avatar around it. */
export function sizeFallback(html: string, size: AvatarSize): string {
  return html.replaceAll(
    FALLBACK + attribute(avatarFallbackVariants({ size: 'md' })),
    () => FALLBACK + attribute(avatarFallbackVariants({ size })),
  )
}
