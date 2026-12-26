import { Mascot } from '@refraction-ui/react-mascot'

export default <Mascot aria-label="Mascot" />

export const still = <Mascot mood="happy" size="lg" animate={false} />

export const waving = <Mascot mood="wave" animation="float" animateBlinking={false} animateSprout={false} />

export const thinking = <Mascot mood="think" animation="bounce" size="sm" />
