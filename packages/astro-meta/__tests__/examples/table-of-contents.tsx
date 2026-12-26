import { TableOfContents } from '@refraction-ui/react-table-of-contents'
import { astroOnly, type Pair } from '../to-astro'

const AstroTableOfContents = astroOnly('TableOfContents')

/** Astro lists the headings in the browser, so `browser_test/content.spec.ts` compares the two. */
export default {
  react: null,
  astro: (
    <div>
      <div id="contents-of" hidden>
        <h2 id="contents-introduction">Introduction</h2>
        <h2 id="contents-start">Getting started</h2>
        <h3 id="contents-install">Installation</h3>
      </div>
      <AstroTableOfContents container="#contents-of" />
    </div>
  ),
} satisfies Pair

export const nothingToList = (
  <div hidden>
    <TableOfContents selectors="h6" />
  </div>
)
