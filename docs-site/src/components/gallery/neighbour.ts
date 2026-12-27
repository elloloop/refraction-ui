/** The tile an arrow key leads to: the closest one that way, by where they are on the screen. */
export function neighbour(from: HTMLElement, key: string, tiles: HTMLElement[]) {
  const box = (tile: HTMLElement) => tile.closest('li')!.getBoundingClientRect()
  const here = box(from)
  let best: HTMLElement | undefined
  let least = Infinity
  for (const tile of tiles) {
    if (tile === from) continue
    const there = box(tile)
    const dx = there.left + there.width / 2 - (here.left + here.width / 2)
    const dy = there.top + there.height / 2 - (here.top + here.height / 2)
    const overlapsRow = there.top < here.bottom && there.bottom > here.top
    const ahead = {
      ArrowRight: overlapsRow && there.left >= here.right - 1,
      ArrowLeft: overlapsRow && there.right <= here.left + 1,
      ArrowDown: there.top >= here.bottom - 1,
      ArrowUp: there.bottom <= here.top + 1,
    }[key]
    if (!ahead) continue
    const sideways = key === 'ArrowLeft' || key === 'ArrowRight'
    const distance = sideways ? Math.abs(dx) + Math.abs(dy) * 2 : Math.abs(dy) * 3 + Math.abs(dx)
    if (distance < least) [best, least] = [tile, distance]
  }
  return best
}
