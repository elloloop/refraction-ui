import { dirname } from 'node:path'
import { fileURLToPath } from 'node:url'
import { nodeIo } from './io.js'
import { run } from './program.js'

process.exitCode = await run(process.argv.slice(2), nodeIo(), dirname(fileURLToPath(import.meta.url)))
