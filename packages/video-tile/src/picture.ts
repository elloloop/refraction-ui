const INITIALIZED = 'data-rfr-video-tile-picture-init'

/**
 * Browser behaviour of the tiles that a server draws: a picture under `scope`
 * that fails to load gives its place to the initials, which wait in the
 * `<template>` after it. Safe to call again: a picture is wired once.
 */
export function initVideoTilePictures(scope: ParentNode): void {
  scope.querySelectorAll<HTMLImageElement>('img[data-rfr-video-tile-picture]').forEach((picture) => {
    if (picture.hasAttribute(INITIALIZED)) return
    picture.setAttribute(INITIALIZED, '')
    const showInitials = () => {
      const initials = picture.nextElementSibling
      if (initials instanceof HTMLTemplateElement) picture.replaceWith(initials.content)
    }
    // It may have failed before this ran.
    if (picture.complete && picture.naturalWidth === 0) showInitials()
    else picture.addEventListener('error', showInitials, { once: true })
  })
}
