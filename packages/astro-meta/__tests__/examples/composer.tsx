import { RefractionComposer } from '@refraction-ui/react-composer'
import { astroOnly, type Pair } from '../to-astro'

const Composer = astroOnly('Composer')
const InteractiveComposer = astroOnly('RefractionInteractiveComposer')

/**
 * The same surface around different fields: that of Astro is dragged to its
 * height instead of growing, and its script fills in the chips and messages.
 */
export default {
  react: <RefractionComposer placeholder="Write a reply" strings={{ composerLabel: 'Reply' }} />,
  astro: <InteractiveComposer placeholder="Write a reply" label="Reply" />,
  except: '[role=alert], [role=status], [aria-live], [data-tray], [data-emoji-mirror], [data-rfr-composer-mirror], textarea',
} satisfies Pair

/** Shows what a composer looks like, and takes no text. */
export const picture: Pair = { react: null, astro: <Composer value="Can you check the dates?" /> }
