import { gunzipSync } from 'node:zlib'
import { CliError, type Io } from '../io.js'
import { isPub } from './pub.js'

const NPM = 'https://registry.npmjs.org'
const TIMEOUT_MS = 10_000

const PUB = 'https://pub.dev'

export interface Release {
  version: string
  tarball: string
  /** The folder the package's files are in, inside the archive. */
  root: string
}

async function request(io: Io, url: string): Promise<Response> {
  let response: Response
  try {
    response = await io.fetch(url, { signal: AbortSignal.timeout(TIMEOUT_MS) })
  } catch (error) {
    throw new CliError(`Could not reach ${new URL(url).host}: ${(error as Error).message}.`, 'Check the network and try again.')
  }
  if (!response.ok) throw new CliError(`${url} answered ${response.status}.`)
  return response
}

/** A package's place in a registry: a scope keeps its `@`, and everything else is escaped. */
const packagePath = (name: string) => encodeURIComponent(name).replace(/^%40/, '@')

const LATEST = 'latest'

/** A published version, by number or by tag. */
export async function findRelease(io: Io, name: string, version = LATEST): Promise<Release> {
  if (isPub(name)) return findPubRelease(io, name, version)
  const registry = (io.env.npm_config_registry ?? NPM).replace(/\/$/, '')
  // What a person typed as the version stays one part of the path.
  const response = await request(io, `${registry}/${packagePath(name)}/${encodeURIComponent(version)}`)
  const manifest = (await response.json()) as { version: string; dist: { tarball: string } }
  return { version: manifest.version, tarball: manifest.dist.tarball, root: 'package/' }
}

/** pub.dev's latest is its newest stable version; a pre-release has to be asked for by number. */
async function findPubRelease(io: Io, name: string, version: string): Promise<Release> {
  const registry = (io.env.PUB_HOSTED_URL ?? PUB).replace(/\/$/, '')
  const path = version === LATEST ? '' : `/versions/${encodeURIComponent(version)}`
  const response = await request(io, `${registry}/api/packages/${encodeURIComponent(name)}${path}`)
  const answer = (await response.json()) as PubVersion | { latest: PubVersion }
  const found = 'latest' in answer ? answer.latest : answer
  return { version: found.version, tarball: found.archive_url, root: '' }
}

interface PubVersion {
  version: string
  archive_url: string
}

/** One file of a published package, or `undefined` when it has none there. */
export async function readPublishedFile(io: Io, release: Release, path: string): Promise<string | undefined> {
  const response = await request(io, release.tarball)
  return readTarFile(gunzipSync(Buffer.from(await response.arrayBuffer())), `${release.root}${path}`)
}

const BLOCK = 512

/** npm's archives are tar files: a 512-byte header, then the contents padded to 512 bytes. */
export function readTarFile(tar: Buffer, wanted: string): string | undefined {
  const field = (start: number, length: number) => tar.toString('utf8', start, start + length).split('\0')[0]
  let longName: string | undefined
  for (let offset = 0; offset + BLOCK <= tar.length && tar[offset] !== 0; ) {
    const size = parseInt(field(offset + 124, 12), 8) || 0
    const type = field(offset + 156, 1)
    const prefix = field(offset + 345, 155)
    const name = longName ?? (prefix ? `${prefix}/${field(offset, 100)}` : field(offset, 100))
    const body = tar.subarray(offset + BLOCK, offset + BLOCK + size)
    // A path too long for the header is in a record of its own, before the file.
    longName = type === 'x' ? /\d+ path=([^\n]+)\n/.exec(body.toString('utf8'))?.[1] : undefined
    if (type !== 'x' && name === wanted) return body.toString('utf8')
    offset += BLOCK + Math.ceil(size / BLOCK) * BLOCK
  }
  return undefined
}

/** Negative when `a` is older than `b`. A pre-release is older than its release. */
export function compareVersions(a: string, b: string): number {
  const parse = (version: string) => {
    const [core, pre] = version.split('+')[0].split(/-(.*)/)
    return { numbers: core.split('.').map(Number), pre }
  }
  const left = parse(a)
  const right = parse(b)
  for (let i = 0; i < 3; i++) {
    const difference = (left.numbers[i] ?? 0) - (right.numbers[i] ?? 0)
    if (difference) return difference
  }
  if (left.pre === right.pre) return 0
  if (!left.pre) return 1
  if (!right.pre) return -1
  return left.pre.localeCompare(right.pre, 'en', { numeric: true })
}
