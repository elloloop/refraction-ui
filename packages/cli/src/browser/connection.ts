import { spawn, type ChildProcess } from 'node:child_process'
import { mkdtempSync, rmSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import type { Readable, Writable } from 'node:stream'
import { CliError, type Io } from '../io.js'
import { requireBrowser } from './chrome.js'

type Params = Record<string, unknown>
type Listener = (params: Params) => void

interface Message {
  id?: number
  sessionId?: string
  method?: string
  params?: Params
  result?: Params
  error?: { message: string }
}

const ARGS = [
  '--headless=new',
  // A pipe only this process can write to; a debugging port is open to the whole machine.
  '--remote-debugging-pipe',
  '--no-first-run',
  '--no-default-browser-check',
  '--disable-extensions',
  '--disable-background-networking',
  '--hide-scrollbars',
  '--mute-audio',
]
const STDERR_KEPT = 2000
const CLOSE_TIMEOUT_MS = 3000

/** A browser of our own with an empty profile, so nothing of the person's is in a picture. */
export class Browser {
  private nextId = 1
  private readonly pending = new Map<number, { resolve: (result: Params) => void; reject: (error: Error) => void }>()
  private readonly listeners = new Map<string, Set<Listener>>()
  private buffered = ''
  private stderr = ''
  private ended?: Error

  private constructor(
    private readonly child: ChildProcess,
    private readonly profile: string,
  ) {
    const output = child.stdio[4] as Readable
    output.setEncoding('utf8')
    output.on('data', (chunk: string) => this.read(chunk))
    child.stderr!.setEncoding('utf8').on('data', (chunk: string) => (this.stderr = (this.stderr + chunk).slice(-STDERR_KEPT)))
    child.on('error', (error) => this.end(error.message))
    child.on('exit', (code, signal) => this.end(`it stopped with ${signal ?? `code ${code}`}`))
    // Writing to a browser that has gone raises an error here as well as on the process.
    ;(child.stdio[3] as Writable).on('error', (error) => this.end(error.message))
  }

  static async launch(io: Io): Promise<Browser> {
    const path = requireBrowser(io)
    const profile = mkdtempSync(join(tmpdir(), 'refraction-browser-'))
    const extra = (io.env.REFRACTION_CHROME_ARGS ?? '').split(/\s+/).filter(Boolean)
    const child = spawn(path, [...ARGS, `--user-data-dir=${profile}`, ...extra, 'about:blank'], { stdio: ['ignore', 'ignore', 'pipe', 'pipe', 'pipe'] })
    const browser = new Browser(child, profile)
    try {
      await browser.send('Browser.getVersion')
    } catch (error) {
      await browser.close()
      throw error
    }
    return browser
  }

  private end(reason: string): void {
    if (this.ended) return
    const said = this.stderr.trim().split('\n').slice(-3).join('\n')
    this.ended = new CliError(
      `The browser did not stay open: ${reason}.${said ? `\n${said}` : ''}`,
      'In a container or CI, Chrome may need REFRACTION_CHROME_ARGS=--no-sandbox.',
    )
    for (const { reject } of this.pending.values()) reject(this.ended)
    this.pending.clear()
  }

  private read(chunk: string): void {
    const messages = (this.buffered + chunk).split('\0')
    this.buffered = messages.pop()!
    for (const text of messages) {
      const message = JSON.parse(text) as Message
      if (message.id === undefined) {
        this.listeners.get(`${message.sessionId ?? ''}:${message.method}`)?.forEach((listener) => listener(message.params ?? {}))
        continue
      }
      const call = this.pending.get(message.id)
      this.pending.delete(message.id)
      if (message.error) call?.reject(new Error(message.error.message))
      else call?.resolve(message.result ?? {})
    }
  }

  send<T = Params>(method: string, params: Params = {}, sessionId?: string): Promise<T> {
    if (this.ended) return Promise.reject(this.ended)
    const id = this.nextId++
    return new Promise<T>((resolve, reject) => {
      this.pending.set(id, { resolve: resolve as (result: Params) => void, reject })
      ;(this.child.stdio[3] as Writable).write(`${JSON.stringify({ id, method, params, sessionId })}\0`)
    })
  }

  on(method: string, sessionId: string, listener: Listener): () => void {
    const key = `${sessionId}:${method}`
    const listeners = this.listeners.get(key) ?? new Set()
    this.listeners.set(key, listeners.add(listener))
    return () => listeners.delete(listener)
  }

  async close(): Promise<void> {
    if (this.child.exitCode === null && this.child.signalCode === null && this.child.pid !== undefined) {
      const exited = new Promise<void>((resolve) => this.child.once('exit', () => resolve()))
      const timer = setTimeout(() => this.child.kill('SIGKILL'), CLOSE_TIMEOUT_MS)
      this.send('Browser.close').catch(() => this.child.kill('SIGKILL'))
      await exited
      clearTimeout(timer)
    }
    rmSync(this.profile, { recursive: true, force: true, maxRetries: 5, retryDelay: 100 })
  }
}
