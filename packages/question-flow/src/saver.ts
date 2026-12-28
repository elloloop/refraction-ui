/** Saves the latest of what it is given, after a pause, one save at a time. */
export interface DraftSaver<T> {
  push(draft: T): void
  /** Drops what waits and resolves when the save under way has ended. */
  stop(): Promise<void>
  /** Sends what waits at once. */
  flush(): void
}

export function createDraftSaver<T>(
  save: (draft: T, signal: AbortSignal) => Promise<unknown>,
  onResult: (saved: boolean) => void,
  delayMs = 600,
): DraftSaver<T> {
  let waiting: { draft: T } | undefined
  let timer: ReturnType<typeof setTimeout> | undefined
  let running: Promise<void> | undefined

  const send = () => {
    clearTimeout(timer)
    timer = undefined
    if (!waiting || running) return
    const { draft } = waiting
    waiting = undefined
    running = Promise.resolve()
      .then(() => save(draft, new AbortController().signal))
      .then(
        () => onResult(true),
        () => onResult(false),
      )
      .then(() => {
        running = undefined
        if (!timer) send()
      })
  }

  return {
    push(draft) {
      waiting = { draft }
      clearTimeout(timer)
      timer = setTimeout(send, delayMs)
    },
    async stop() {
      waiting = undefined
      clearTimeout(timer)
      timer = undefined
      await running
    },
    flush: send,
  }
}
