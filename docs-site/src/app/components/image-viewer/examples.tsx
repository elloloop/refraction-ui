'use client'

import * as React from 'react'
import { ImageViewer, type ImageViewerImage } from '@refraction-ui/react-image-viewer'
import { IconButton } from '@refraction-ui/react-icon-button'
import { cast, Face } from '../cast'

export type ImageViewerExampleSection = 'basic' | 'gallery' | 'localised'

interface ImageViewerExamplesProps {
  section: ImageViewerExampleSection
}

/* ------------------------------------------------------------------------ */
/* Pictures                                                                  */
/* ------------------------------------------------------------------------ */

// Drawn, so they stay sharp at 8×. Like a photo they have their own fixed
// colours; everything around them follows the theme.
const WIDTH = 1600
const HEIGHT = 1000

const HILLS = {
  far: 'M0 122C40 96 70 92 104 108S170 142 206 116S282 78 320 104V200H0z',
  middle: 'M0 150C36 132 60 118 96 128S160 166 214 146S290 122 320 136V200H0z',
  near: 'M0 176C50 152 92 158 136 170S230 186 320 160V200H0z',
}
const hill = (place: keyof typeof HILLS, fill: string) => `<path d="${HILLS[place]}" fill="${fill}"/>`
const tree = (x: number, foot: number, height: number) =>
  `<path d="M${x - 7} ${foot}l7-${height} 7 ${height}z" fill="#2c5a4c"/>`

interface Picture {
  file: string
  alt: string
  caption: string
  sky: [top: string, bottom: string]
  /** The sun or the moon. */
  light: { x: number; y: number; r: number; fill: string }
  layers: string[]
}

const PICTURES: Picture[] = [
  {
    file: 'sunrise.svg',
    alt: 'A small cabin on a hill at sunrise, with a lamp in its window',
    caption: 'Sunrise from the cabin',
    sky: ['#f28fa6', '#ffdcab'],
    light: { x: 214, y: 74, r: 20, fill: '#fff4d6' },
    layers: [
      hill('far', '#d98a8f'),
      hill('middle', '#8a5a83'),
      '<path d="M86 122 96 113l10 9v11H86z" fill="#3a2440"/>',
      '<path d="M84 123 96 112l12 11" fill="none" stroke="#2a1830" stroke-width="2"/>',
      '<rect x="93" y="122" width="6" height="6" fill="#ffd36e"/>',
      '<path d="M96 122v6M93 125h6" stroke="#3a2440" stroke-width=".6"/>',
      '<path d="M102 112c2-4-2-6 0-10s-1-5 1-8" fill="none" stroke="#fff" stroke-opacity=".6" stroke-width="1.4" stroke-linecap="round"/>',
      hill('near', '#4a2f5c'),
    ],
  },
  {
    file: 'harbour.svg',
    alt: 'A sailing boat named Margaret crossing the bay',
    caption: 'The Margaret crossing the bay',
    sky: ['#6bb8ea', '#dcf2fb'],
    light: { x: 104, y: 52, r: 14, fill: '#fff8e1' },
    layers: [
      '<path d="M176 124C214 98 250 90 320 80v46H176z" fill="#5b8c8d"/>',
      '<path d="M0 120h320v80H0z" fill="#2f7fa6"/>',
      '<path d="M0 152q20-5 40 0t40 0 40 0 40 0 40 0 40 0 40 0 40 0v48H0z" fill="#266d93"/>',
      '<path d="M141 100v44h-24z" fill="#fff6e6"/><path d="M145 108v36h18z" fill="#ff8a5c"/>',
      '<path d="M143 98v50" stroke="#4a3527" stroke-width="1.6"/>',
      '<path d="M116 148h54l-8 12h-38z" fill="#fdfdfd"/>',
      '<text x="143" y="155.5" text-anchor="middle" font-family="Georgia, serif" font-size="5" fill="#1d3b4d">Margaret</text>',
      '<path d="M208 60q4-4 7 0q4-4 7 0M228 70q3-3 5 0q3-3 5 0" fill="none" stroke="#3c5a6b" stroke-width="1.2" stroke-linecap="round"/>',
      '<path d="M0 176q20-5 40 0t40 0 40 0 40 0 40 0 40 0 40 0 40 0v24H0z" fill="#1d5878"/>',
    ],
  },
  {
    file: 'camp.svg',
    alt: 'An orange tent between two wooded hills in the evening',
    caption: 'Our camp, second evening',
    sky: ['#f5a86a', '#fde9c9'],
    light: { x: 236, y: 62, r: 17, fill: '#fff8e6' },
    layers: [
      hill('far', '#9dbca6'),
      tree(25, 146, 30),
      tree(48, 137, 24),
      tree(71, 133, 31),
      tree(249, 142, 25),
      tree(276, 136, 32),
      tree(298, 137, 24),
      hill('middle', '#3f7262'),
      '<path d="M199 153l15-19 15 19z" fill="#ff8a4c"/><path d="M209 153l5-11 5 11z" fill="#7a2e12"/>',
      hill('near', '#1d4a41'),
    ],
  },
  {
    file: 'full-moon.svg',
    alt: 'A full moon over two houses with lit windows',
    caption: 'Full moon over the village',
    sky: ['#20245a', '#7a63ad'],
    light: { x: 92, y: 52, r: 13, fill: '#eef2ff' },
    layers: [
      '<path d="M30 30h.01M58 78h.01M140 24h.01M176 58h.01M204 30h.01M238 52h.01M270 22h.01M298 60h.01" stroke="#fff" stroke-width="1.6" stroke-linecap="round"/>',
      hill('far', '#4f4994'),
      hill('middle', '#2f2d69'),
      '<path d="M60 164v-13l9-7 9 7v13z" fill="#0f1130"/><path d="M82 164v-11l7-6 7 6v11z" fill="#0f1130"/>',
      '<path d="M64 153h4v4h-4zM71 153h4v4h-4zM87 154h4v4h-4z" fill="#ffd36e"/>',
      hill('near', '#171942'),
    ],
  },
]

function draw({ sky, light, layers }: Picture): string {
  return [
    `<svg xmlns="http://www.w3.org/2000/svg" width="${WIDTH}" height="${HEIGHT}" viewBox="0 0 320 200">`,
    `<defs><linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">`,
    `<stop stop-color="${sky[0]}"/><stop offset=".75" stop-color="${sky[1]}"/></linearGradient></defs>`,
    '<rect width="320" height="200" fill="url(#sky)"/>',
    `<circle cx="${light.x}" cy="${light.y}" r="${light.r * 2}" fill="#fff" fill-opacity=".18"/>`,
    `<circle cx="${light.x}" cy="${light.y}" r="${light.r}" fill="${light.fill}"/>`,
    ...layers,
    '</svg>',
  ].join('')
}

const SVGS = PICTURES.map(draw)

export const IMAGES: ImageViewerImage[] = PICTURES.map(({ alt, caption }, i) => ({
  src: `data:image/svg+xml;charset=utf-8,${encodeURIComponent(SVGS[i])}`,
  alt,
  caption,
  width: WIDTH,
  height: HEIGHT,
}))

/* ------------------------------------------------------------------------ */
/* Action icons + handlers                                                   */
/* ------------------------------------------------------------------------ */

function Glyph({ children }: { children: React.ReactNode }) {
  return (
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round">
      {children}
    </svg>
  )
}
export const DownloadIcon = () => (
  <Glyph>
    <path d="M12 3v12M7 10l5 5 5-5M5 21h14" />
  </Glyph>
)
const ExternalIcon = () => (
  <Glyph>
    <path d="M14 4h6v6M20 4l-9 9M18 14v5a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V7a1 1 0 0 1 1-1h5" />
  </Glyph>
)

function download(index: number) {
  const link = document.createElement('a')
  link.href = IMAGES[index].src
  link.download = PICTURES[index].file
  link.click()
}

function openOriginal(index: number) {
  // Browsers block top-level navigation to data: URLs, so open a blob URL.
  const url = URL.createObjectURL(new Blob([SVGS[index]], { type: 'image/svg+xml' }))
  window.open(url, '_blank', 'noopener,noreferrer')
}

interface ThumbnailProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  image: ImageViewerImage
  label: string
}

// Forwards its ref and props so it can be the viewer's `trigger` (Dialog
// clones the trigger to add `onClick`, `aria-expanded` and `aria-haspopup`).
const Thumbnail = React.forwardRef<HTMLButtonElement, ThumbnailProps>(function Thumbnail(
  { image, label, className = '', ...props },
  ref,
) {
  return (
    <button
      ref={ref}
      {...props}
      type="button"
      aria-label={label}
      className={`block cursor-pointer overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-muted transition-opacity hover:opacity-90 focus-visible:[outline:2px_solid_hsl(var(--ring))] focus-visible:[outline-offset:2px] motion-reduce:transition-none ${className}`}
    >
      <img src={image.src} alt="" className="block aspect-[8/5] w-full object-cover" />
    </button>
  )
})

/* ------------------------------------------------------------------------ */
/* Sections                                                                  */
/* ------------------------------------------------------------------------ */

export function ImageViewerExamples({ section }: ImageViewerExamplesProps) {
  if (section === 'basic') return <MessageExample />
  if (section === 'gallery') return <GalleryExample />
  if (section === 'localised') return <LocalisedExample />
  return null
}

const frame = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8'

function MessageExample() {
  return (
    <div className={`${frame} flex gap-3`}>
      <Face who="grace" size="sm" />
      <div className="min-w-0 flex-1 text-sm">
        <p className="leading-5">
          <span className="font-semibold text-foreground">{cast.grace}</span>
          <span className="ml-2 text-xs text-muted-foreground">6:12</span>
        </p>
        <p className="mb-3 mt-0.5 text-foreground">Good morning! Zoom in on the window: the lamp is still on.</p>
        <ImageViewer
          images={[IMAGES[0]]}
          trigger={<Thumbnail image={IMAGES[0]} label={`Open picture: ${IMAGES[0].alt}`} className="w-full max-w-80" />}
        />
      </div>
    </div>
  )
}

function GalleryExample() {
  const [open, setOpen] = React.useState(false)
  const [index, setIndex] = React.useState(0)

  return (
    <div className={frame}>
      <div className="grid grid-cols-2 gap-3 sm:grid-cols-4">
        {IMAGES.map((image, i) => (
          <Thumbnail
            key={image.src}
            image={image}
            label={`Open picture ${i + 1} of ${IMAGES.length}: ${image.alt}`}
            onClick={() => {
              setIndex(i)
              setOpen(true)
            }}
          />
        ))}
      </div>
      <ImageViewer
        images={IMAGES}
        open={open}
        onOpenChange={setOpen}
        index={index}
        onIndexChange={setIndex}
        actions={(_, i) => (
          <>
            <IconButton icon={<DownloadIcon />} label="Download" onClick={() => download(i)} />
            <IconButton icon={<ExternalIcon />} label="Open original" onClick={() => openOriginal(i)} />
          </>
        )}
      />
    </div>
  )
}

const FRENCH = [
  { alt: 'Un voilier nommé Margaret traverse la baie', caption: 'Le Margaret traverse la baie' },
  { alt: 'Une tente orange entre deux collines boisées, le soir', caption: 'Notre camp, le deuxième soir' },
  { alt: 'La pleine lune au-dessus de deux maisons aux fenêtres éclairées', caption: 'Pleine lune sur le village' },
]

function LocalisedExample() {
  const images = FRENCH.map((words, i) => ({ ...IMAGES[i + 1], ...words }))
  return (
    <div className={frame} lang="fr">
      <ImageViewer
        images={images}
        loop
        labels={{
          dialog: 'Visionneuse d’images',
          close: 'Fermer',
          zoomIn: 'Zoom avant',
          zoomOut: 'Zoom arrière',
          resetZoom: 'Réinitialiser le zoom',
          previous: 'Image précédente',
          next: 'Image suivante',
          position: (i, n) => `Image ${i} sur ${n}`,
          zoom: (percent) => `Zoom ${percent} %`,
        }}
        trigger={<Thumbnail image={images[0]} label="Ouvrir les trois images" className="w-full max-w-80" />}
      />
    </div>
  )
}
