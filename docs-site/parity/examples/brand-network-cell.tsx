import { BrandNetworkCell } from '@refraction-ui/react-brand-network-cell'
import type { Examples } from '../main'

const box = 'w-[280px]'
const about = 'Notes that keep themselves in order.'

const examples: Examples = {
  single: () => (
    <div className={box}><BrandNetworkCell glyph="N" domain="notes.example" body={about} href="#x" /></div>
  ),
  current: () => (
    <div className={box}><BrandNetworkCell glyph="N" domain="notes.example" body={about} href="#x" current /></div>
  ),
  pair: () => (
    <div className="grid w-[340px] grid-cols-2 gap-3">
      <BrandNetworkCell glyph="Ad" glyphBg="#1d4ed8" glyphColor="#ffffff" domain="ada.example" body="Sums." href="#x" linkLabel="Open" />
      <BrandNetworkCell glyph="G" domain="grace.example" body="A compiler for everyday words, and more." href="#x" current />
    </div>
  ),
  long: () => (
    <div className={box}>
      <BrandNetworkCell
        glyph="ENGINE"
        domain="the-analytical-engine-society.example"
        body="A long description that runs over several lines, to see how the text wraps inside the cell and how far apart the lines stand."
        href="#x"
        linkLabel="Read all about the society"
        current
      />
    </div>
  ),
  plain: () => (
    <div className={box}><BrandNetworkCell glyph="P" domain="plain.example" body="A cell that leads nowhere." /></div>
  ),
  rtl: () => (
    <div dir="rtl" className={box}><BrandNetworkCell glyph="N" domain="notes.example" body={about} href="#x" current /></div>
  ),
}
export default examples
