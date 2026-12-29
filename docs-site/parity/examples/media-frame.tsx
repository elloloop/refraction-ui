import * as React from 'react'
import { MediaFrame } from '@refraction-ui/react-media-frame'
import type { Examples } from '../main'

/** A 24-bit bitmap of four colour fields and a white diagonal, the same bytes on both sides. */
function picture(width: number, height: number) {
  const row = Math.ceil((width * 3) / 4) * 4
  const bytes = new Uint8Array(54 + row * height)
  const view = new DataView(bytes.buffer)
  bytes.set([66, 77])
  view.setUint32(2, bytes.length, true)
  view.setUint32(10, 54, true)
  view.setUint32(14, 40, true)
  view.setInt32(18, width, true)
  view.setInt32(22, height, true)
  view.setUint16(26, 1, true)
  view.setUint16(28, 24, true)
  for (let y = 0; y < height; y++) {
    for (let x = 0; x < width; x++) {
      const line = Math.abs(x * height - y * width) < width * 3
      const colour = line
        ? [255, 255, 255]
        : x < width / 2
          ? y < height / 2 ? [180, 90, 40] : [70, 150, 60]
          : y < height / 2 ? [50, 160, 220] : [120, 60, 170]
      bytes.set(colour, 54 + y * row + x * 3)
    }
  }
  return URL.createObjectURL(new Blob([bytes], { type: 'image/bmp' }))
}
const photo = picture(320, 200)

const column = (children: React.ReactNode, width = 320) => (
  <div style={{ width, display: 'flex', flexDirection: 'column', gap: 12 }}>{children}</div>
)

const examples: Examples = {
  ratios: () =>
    column(
      <>
        <MediaFrame aspectRatio={16 / 9} label="16:9" />
        <div style={{ width: 160 }}><MediaFrame label="Square" /></div>
        <div style={{ width: 120 }}><MediaFrame aspectRatio={9 / 16} label="9:16" /></div>
      </>,
    ),
  labels: () =>
    column(
      <>
        <MediaFrame aspectRatio={2} label="Top start" />
        <MediaFrame aspectRatio={2} label="Top end" labelAlignment="top-end" />
        <MediaFrame aspectRatio={2} label="Bottom start" labelAlignment="bottom-start" />
        <MediaFrame aspectRatio={2} label="Bottom end" labelAlignment="bottom-end" tone="tertiary" />
      </>,
      280,
    ),
  media: () =>
    column(
      <MediaFrame aspectRatio={4 / 3} label="1080×1080 · PNG">
        <img src={photo} alt="Four colour fields" className="absolute inset-0 h-full w-full object-cover" />
      </MediaFrame>,
    ),
  long: () =>
    column(
      <MediaFrame aspectRatio={16 / 9} label="A very long caption that names the format, size and date of the render" />,
      200,
    ),
  content: () =>
    column(
      <MediaFrame aspectRatio={16 / 9} tone="tertiary" label="00:42">
        <div className="absolute inset-0 flex items-center justify-center">Preview</div>
      </MediaFrame>,
    ),
  'right-to-left': () => (
    <div dir="rtl" style={{ width: 320 }}>
      {column(
        <>
          <MediaFrame aspectRatio={2} label="Top start" />
          <MediaFrame aspectRatio={2} label="Bottom end" labelAlignment="bottom-end" />
        </>,
      )}
    </div>
  ),
}

export default examples
