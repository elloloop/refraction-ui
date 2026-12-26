import { mergeConfig } from 'vitest/config'
import sources from '../../vitest.sources'

// Reads every package from its sources, so no test here can pass on a stale build.
export default mergeConfig(sources, {
  test: {
    environment: 'node',
    passWithNoTests: true,
  },
})
