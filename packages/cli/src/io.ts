/** Everything a command needs from the machine, so commands run the same in a test. */
export interface Io {
  cwd: string
  env: Record<string, string | undefined>
  nodeVersion: string
  platform: NodeJS.Platform
  out(text: string): void
  err(text: string): void
  fetch: typeof fetch
}

/** What a command returns. `text` is for people, `data` is what `--json` prints. */
export interface Result {
  data: unknown
  text: string
  /** 0 when omitted. 1 means the command worked and found problems. */
  exitCode?: number
}

/** A failure the person can act on: printed as a message and a hint, never as a stack trace. */
export class CliError extends Error {
  constructor(
    message: string,
    readonly hint?: string,
  ) {
    super(message)
    this.name = 'CliError'
  }
}

export function nodeIo(): Io {
  return {
    cwd: process.cwd(),
    env: process.env,
    nodeVersion: process.versions.node,
    platform: process.platform,
    out: (text) => void process.stdout.write(`${text}\n`),
    err: (text) => void process.stderr.write(`${text}\n`),
    fetch: globalThis.fetch,
  }
}
