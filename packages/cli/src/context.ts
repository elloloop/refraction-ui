import type { Io } from './io.js'

/** Where the published package keeps what the CLI ships with, next to the CLI itself. */
export interface Context {
  io: Io
  /** Holds catalog.json, skills/, templates/ and preview/. */
  assetsDir: string
}
