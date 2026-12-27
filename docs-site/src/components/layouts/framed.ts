/** Next puts the base path before its own links, and not before the address of a frame. */
export const framed = (href: string) => `${process.env.NEXT_PUBLIC_BASE_PATH ?? ''}${href}`
