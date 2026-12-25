import { GifPicker, type GifPickerItem } from '@refraction-ui/react-gif-picker'

/** A first frame, drawn: the moods people search for. */
function mood(id: string, alt: string, face: string, from: string, to: string, height: number): GifPickerItem {
  const url = `data:image/svg+xml;charset=utf-8,${encodeURIComponent(
    `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 ${height}"><defs><linearGradient id="g" x2="1" y2="1"><stop stop-color="${from}"/><stop offset="1" stop-color="${to}"/></linearGradient></defs><rect width="120" height="${height}" fill="url(#g)"/><text x="60" y="${height / 2 + 20}" font-size="56" text-anchor="middle">${face}</text></svg>`,
  )}`
  return { id, alt, width: 120, height, previewUrl: url, animatedUrl: url }
}

const moods = [
  mood('party', 'Party', '🥳', 'gold', 'deeppink', 96),
  mood('wave', 'Hello', '👋', 'deepskyblue', 'royalblue', 80),
  mood('cat', 'Cat', '😹', 'violet', 'rebeccapurple', 104),
  mood('coffee', 'Coffee', '☕', 'sandybrown', 'sienna', 80),
  mood('ship', 'Ship it', '🚀', 'slateblue', 'midnightblue', 104),
  mood('clap', 'Bravo', '👏', 'mediumspringgreen', 'teal', 80),
]

/** What the components page shows for GifPicker: a small one, with pictures that stand still. */
export default function Preview() {
  return (
    <GifPicker
      results={moods}
      columns={3}
      reducedMotion
      tabs={['popular', 'recent']}
      onSelect={() => {}}
      className="w-72 [--rfr-gif-picker-max-height:9.5rem] [--rfr-gif-picker-min-height:8rem]"
    />
  )
}
