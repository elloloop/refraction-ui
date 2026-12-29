import * as React from 'react'
import { ImageViewer, type ImageViewerProps } from '@refraction-ui/react-image-viewer'
import { Button } from '@refraction-ui/react-button'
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

const wide = { src: picture(640, 400), alt: 'Four colour fields', caption: 'A wide picture' }
const tall = { src: picture(200, 500), alt: 'Tall fields', caption: 'A tall picture' }
const small = { src: picture(120, 80), alt: 'Small fields' }

const viewer = (props: Omit<ImageViewerProps, 'trigger'>) => (
  <ImageViewer {...props} trigger={<Button>Open viewer</Button>} />
)

function RightToLeft() {
  React.useLayoutEffect(() => {
    document.documentElement.dir = 'rtl'
    return () => document.documentElement.removeAttribute('dir')
  }, [])
  return <ImageViewer defaultOpen images={[wide, tall, small]} defaultIndex={1} />
}

const examples: Examples = {
  single: () => viewer({ images: [wide] }),
  gallery: () => viewer({ images: [wide, tall, small] }),
  'loop-and-actions': () =>
    viewer({
      images: [wide, tall],
      loop: true,
      actions: (
        <>
          <Button variant="ghost" size="sm">Share</Button>
          <Button variant="ghost" size="sm">Download</Button>
        </>
      ),
    }),
  broken: () => viewer({ images: [{ src: 'data:image/png;base64,AAAA', alt: 'A picture that is gone' }] }),
  'long-caption': () =>
    viewer({
      images: [
        {
          ...small,
          caption:
            'A caption that goes on for a long time about four fields of colour and the white line that runs through them from one corner to the other. '.repeat(4),
        },
      ],
    }),
  'right-to-left': () => <RightToLeft />,
}

export default examples
