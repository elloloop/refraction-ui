import { Command, CommanderError, InvalidArgumentError } from 'commander'
import { CliError, type Io, type Result } from './io.js'
import type { Context } from './context.js'
import { CATALOG_FILE, readCatalog } from './catalog/load.js'
import { RULES } from './check/rules.js'
import { layout, screen } from './commands/browse.js'
import { list, search, show, tokens } from './commands/catalog.js'
import { check } from './commands/check.js'
import { create } from './commands/create.js'
import { describe } from './commands/describe.js'
import { doctor } from './commands/doctor.js'
import { guide } from './commands/guide.js'
import { info } from './commands/info.js'
import { init } from './commands/init.js'
import { map } from './commands/map.js'
import { preview } from './commands/preview.js'
import { review } from './commands/review.js'
import { addSkill, listSkills, removeSkill } from './commands/skills.js'
import { buildTheme, importTheme, THEME_FILE } from './commands/theme.js'
import { update } from './commands/update.js'
import { RULES as REVIEW_RULES } from './review/rules.js'
import { join } from 'node:path'

const OK = 0
const USAGE = 2
const OLDEST_NODE = 22

function positive(value: string): number {
  const number = Number(value)
  if (Number.isFinite(number) && number > 0) return number
  throw new InvalidArgumentError('It has to be a number above 0.')
}

function collect(value: string, previous: string[] = []): string[] {
  return [...previous, value]
}

type Answer = (result: Result | Promise<Result>) => Promise<void>

/** Runs one command line and returns the exit code: 0 fine, 1 found problems, 2 could not run. */
export async function run(args: string[], io: Io, assetsDir: string): Promise<number> {
  const context: Context = { io, assetsDir }
  // Read before parsing, because a mistake in the arguments has to be reported as JSON too.
  const json = args.includes('--json')
  let exitCode = OK
  const answer: Answer = async (pending) => {
    const result = await pending
    io.out(json ? JSON.stringify(result.data, null, 2) : result.text)
    exitCode = result.exitCode ?? OK
  }
  const fail = (message: string, hint?: string) => io.err(json ? JSON.stringify({ error: message, hint }, null, 2) : [`error: ${message}`, hint].filter(Boolean).join('\n'))

  if (Number(io.nodeVersion.split('.')[0]) < OLDEST_NODE) {
    fail(`This needs Node ${OLDEST_NODE} or newer, and this is ${io.nodeVersion}.`)
    return USAGE
  }
  const program = buildProgram(context, answer)
  for (const command of everyCommand(program)) {
    command.exitOverride().configureOutput({ writeOut: (text) => io.out(text.trimEnd()), writeErr: (text) => io.err(text.trimEnd()), outputError: (text) => fail(text.trim().replace(/^error: /, '')) })
  }
  try {
    await program.parseAsync(args, { from: 'user' })
    return exitCode
  } catch (error) {
    // Commander has printed its own message by now, or the help that was asked for.
    if (error instanceof CommanderError) return error.exitCode === 0 ? OK : USAGE
    if (!(error instanceof CliError)) throw error
    fail(error.message, error.hint)
    return USAGE
  }
}

function everyCommand(command: Command): Command[] {
  return [command, ...command.commands.flatMap(everyCommand)]
}

function buildProgram(context: Context, answer: Answer): Command {
  const catalog = readCatalog(join(context.assetsDir, CATALOG_FILE))
  const program = new Command('refraction')
    .description('Look up, check and draw Refraction UI components.')
    .version(catalog ? `${catalog.package} ${catalog.version}` : 'unknown', '-V, --version', 'print the version')
    .option('--json', 'print JSON')
    .helpOption('-h, --help', 'print help')
    .addHelpCommand('help [command]', 'print help for a command')
    .showHelpAfterError('Run `refraction help` for the commands.')

  const command = (usage: string, description: string) =>
    program.command(usage).description(description).option('--json', 'print JSON').helpOption('-h, --help', 'print help')

  addLookUp(command, context, answer)
  addProject(command, context, answer)
  addPictures(command, context, answer)
  addSetUp(command, context, answer)
  return program
}

type Define = (usage: string, description: string) => Command

function addLookUp(command: Define, context: Context, answer: Answer): void {
  command('list', 'list every component')
    .option('--category <name>', 'only one category')
    .action((options) => answer(list(context, options)))
  command('search <words...>', 'find a component or a guide by what it is for')
    .option('--limit <number>', 'how many of each to show', positive)
    .action((words, options) => answer(search(context, words, options)))
  command('show <component...>', 'show the imports, props, types and an example of a component').action((names) => answer(show(context, names)))
  command('guide [id]', 'list the screen layouts and design rules, or print one with its code')
    .option('--no-code', 'leave out the code of the layout')
    .action((id, options) => answer(guide(context, id, options)))
  command('tokens [filter]', 'list the theme tokens, or show the values of those that match').action((filter) => answer(tokens(context, filter)))
}

function addProject(command: Define, context: Context, answer: Answer): void {
  command('doctor', 'check that Refraction is set up and works here')
    .option('--offline', 'do not look up the latest version')
    .action((options) => answer(doctor(context, options)))
  command('check [paths...]', 'find imports that do not work, hand-made controls and fixed colours')
    .option('--since <ref>', 'only the lines changed since a branch or commit')
    .option('--rule <name>', `only this rule; repeat for more (${Object.keys(RULES).join(', ')})`, collect)
    .option('--summary', 'only the totals')
    .option('--all', 'list every finding, however many there are')
    .option('--strict', 'exit with 1 for a warning too')
    .action((paths, options) => answer(check(context, paths, options)))
  command('map [file]', 'check the screen map of a product, screen-map.md by default')
    .option('--strict', 'exit with 1 for a warning too')
    .action((file, options) => answer(map(context, file, options)))
  command('describe', 'list what this project uses and where').action(() => answer(describe(context)))
  command('info [field]', 'print versions and paths').action((field) => answer(info(context, field)))
  command('update', 'show what a newer version changes for this project')
    .option('--to <version>', 'the version to compare with', 'latest')
    .action((options) => answer(update(context, options)))
}

function addPictures(command: Define, context: Context, answer: Answer): void {
  const withView = (target: Command) =>
    target
      .option('--theme <name>', 'light or dark', 'light')
      .option('--size <size>', 'the window, such as 1280x800')
      .option('--scale <number>', 'image pixels for each CSS pixel', positive)
      .option('--click <name>', 'click this first; repeat for more', collect)
  const withPage = (target: Command) =>
    withView(target).option('--device <name>', 'desktop, tablet or phone').option('--wait <selector>', 'wait until this is on the page')

  withView(command('preview <component>', 'draw a component to a PNG'))
    .option('--example <name>', 'one of its examples; `refraction show` lists them')
    .option('--props <json>', 'draw it with these props')
    .option('--text <text>', 'draw it with this text inside')
    .option('--no-project-theme', "use Refraction's theme, not this project's")
    .option('-o, --output <file>', 'where to write it')
    .action((name, options) => answer(preview(context, name, options)))
  withPage(command('screen <url>', 'take a picture of a running app'))
    .option('--annotate', 'number and list what a person can use')
    .option('--full-page', 'the whole page, not just the window')
    .option('-o, --output <file>', 'where to write it')
    .action((url, options) => answer(screen(context, url, options)))
  withPage(command('layout <url>', 'print what is on a page, with roles, names and positions'))
    .option('--flat', 'a list, not a tree')
    .option('--full', 'keep containers that only hold other things')
    .action((url, options) => answer(layout(context, url, options)))
  withPage(command('review <url>', 'measure a running page and list what is arranged badly'))
    .option('--rule <name>', `only this rule; repeat for more (${Object.keys(REVIEW_RULES).join(', ')})`, collect)
    .option('--all', 'list every finding, also those that are alike')
    .option('--strict', 'exit with 1 for a warning too')
    .action((url, options) => answer(review(context, url, options)))
}

function addSetUp(command: Define, context: Context, answer: Answer): void {
  command('create <folder>', 'start a new app that uses Refraction')
    .option('--name <name>', 'the package name; the folder name by default')
    .option('--force', 'write into a folder that is not empty')
    .option('--dry-run', 'only list the files')
    .action((folder, options) => answer(create(context, folder, options)))
  command('init', 'set up Refraction in this app')
    .option('--no-skills', 'do not add the skill for coding agents')
    .action((options) => answer(init(context, options)))
  const theme = command('theme', 'keep one theme for the web and for Flutter')
  theme
    .command('build [file]')
    .description(`write the CSS and the Dart of a theme file, ${THEME_FILE} by default`)
    .option('--check', 'write nothing, and exit with 1 when a file is out of date')
    .option('--strict', 'exit with 1 for text that is hard to read too')
    .option('--force', 'replace a file that this command did not write')
    .option('--json', 'print JSON')
    .action((file, options) => answer(buildTheme(context, file, options)))
  theme
    .command('import <css...>')
    .description('make a theme file from the CSS you have')
    .option('-o, --output <file>', `where to write it, ${THEME_FILE} by default`)
    .option('--name <name>', 'what to call the theme of the whole page', 'brand')
    .option('--css <path>', 'where a build writes the CSS, from the theme file')
    .option('--dart <path>', 'where a build writes the Dart, from the theme file')
    .option('--force', 'replace a theme file that is there')
    .option('--json', 'print JSON')
    .action((sheets, options) => answer(importTheme(context, sheets, options)))
  const skills = command('skills', 'manage the Refraction skill for coding agents')
  const withAgent = (target: Command) =>
    target.option('--agent <name>', 'claude or agents; repeat for more', collect).option('--force', 'replace or remove a file that was edited').option('--json', 'print JSON')
  skills.command('list').description('list the skills and where they are installed').option('--json', 'print JSON').action(() => answer(listSkills(context)))
  withAgent(skills.command('add [names...]').description('add or update skills')).action((names, options) => answer(addSkill(context, names, options)))
  withAgent(skills.command('remove [names...]').description('remove skills')).action((names, options) => answer(removeSkill(context, names, options)))
}
