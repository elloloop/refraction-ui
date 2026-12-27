/**
 * Lets a few go at a time, in the order they asked. What `take` returns gives
 * the turn back, or takes the request back when the turn has not come yet.
 */
export function createTurns(atOnce: number) {
  const waiting: (() => void)[] = []
  let going = 0

  const next = () => {
    while (going < atOnce && waiting.length) {
      going += 1
      waiting.shift()!()
    }
  }

  return function take(start: () => void) {
    let at: 'waiting' | 'going' | 'over' = 'waiting'
    const begin = () => {
      at = 'going'
      start()
    }
    waiting.push(begin)
    next()

    return () => {
      const was = at
      at = 'over'
      if (was === 'waiting') waiting.splice(waiting.indexOf(begin), 1)
      if (was !== 'going') return
      going -= 1
      next()
    }
  }
}
