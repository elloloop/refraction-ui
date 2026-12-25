import { IconSystem } from '@refraction-ui/react-icon-system'
import { astroOnly, type Pair } from '../to-astro'

const AstroIconSystem = astroOnly('IconSystem')

export default { react: <IconSystem />, astro: <AstroIconSystem /> } satisfies Pair
