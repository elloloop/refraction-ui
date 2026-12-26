import { BrandNetworkCell } from '@refraction-ui/react-brand-network-cell'

/** What the components page shows for BrandNetworkCell. */
export default function Preview() {
  return (
    <BrandNetworkCell
      glyph="S"
      domain="studio.example"
      body="Where your team draws, comments and signs off."
      href="#brand-network-cell"
      current
      className="w-full max-w-[17.5rem]"
    />
  )
}
