import { InlineEditor } from '@refraction-ui/react-inline-editor'
import type { Pair } from '../to-astro'

const editor = <InlineEditor value={'Team lunch on Friday.\nPick a place by Wednesday.'} />

export default { react: editor, astro: editor, unwrap: '[data-rfr-inline-editor]' } satisfies Pair
