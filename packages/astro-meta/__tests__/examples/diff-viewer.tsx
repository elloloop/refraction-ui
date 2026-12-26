import { DiffViewer } from '@refraction-ui/react-diff-viewer'

const viewer = (
  <DiffViewer
    files={[
      { path: 'src/greet.ts', status: 'modified', additions: 1, deletions: 1 },
      { path: 'src/wave.ts', status: 'added', additions: 4, deletions: 0 },
    ]}
    original={'function greet(name) {\n  return name\n}'}
    modified={'function greet(name) {\n  return `Hello, ${name}`\n}'}
    theme="light"
    statusBarTitle="Review"
  />
)

/** React draws the lines with an editor from the network. */
export const files = {
  react: viewer,
  astro: viewer,
  except: '.flex-col > .min-h-0.flex-1',
}
