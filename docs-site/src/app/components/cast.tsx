import type { ComponentProps } from 'react'
import { Avatar, AvatarFallback, AvatarImage } from '@refraction-ui/react-avatar'
import { portraits } from './avatar/portraits'

/** The people in the pictures of the components page, the same ones in every tile. */
export const cast = {
  ada: 'Ada Lovelace',
  alan: 'Alan Turing',
  katherine: 'Katherine Johnson',
  barbara: 'Barbara Liskov',
  grace: 'Grace Hopper',
  edsger: 'Edsger Dijkstra',
  margaret: 'Margaret Hamilton',
} satisfies Record<keyof typeof portraits, string>

export type CastMember = keyof typeof cast

export { portraits }

/** A face, for beside a name: it says nothing itself. */
export function Face({ who, ...props }: { who: CastMember } & Omit<ComponentProps<typeof Avatar>, 'children'>) {
  return (
    <Avatar size="xs" {...props}>
      <AvatarImage src={portraits[who]} alt="" />
      <AvatarFallback>
        {cast[who]
          .split(' ')
          .map((word) => word[0])
          .join('')}
      </AvatarFallback>
    </Avatar>
  )
}

/** A message in a list, as content for the frames that need some. */
export function Letter({ who, line, meta }: { who: CastMember; line: string; meta?: string }) {
  return (
    <div className="flex items-center gap-2.5 py-1.5 text-xs">
      <Face who={who} />
      <span className="min-w-0 flex-1">
        <span className="block truncate font-medium leading-4 text-foreground">{cast[who]}</span>
        <span className="block truncate leading-4 text-muted-foreground">{line}</span>
      </span>
      {meta && <span className="shrink-0 self-start tabular-nums text-muted-foreground">{meta}</span>}
    </div>
  )
}

/** Line icons, all drawn in a square of 24. */
const paths = {
  home: 'M3 10.5 12 3l9 7.5V20a1 1 0 0 1-1 1h-5v-6h-6v6H4a1 1 0 0 1-1-1z',
  inbox: 'M3 13h5l1.500 3h5L16 13h5M5 5h14l2 8v6a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1v-6z',
  calendar: 'M4 6h16v14H4zM4 10h16M8 3v4M16 3v4',
  folder: 'M3 6a1 1 0 0 1 1-1h5l2 2.500h9a1 1 0 0 1 1 1V18a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1z',
  chart: 'M4 20V10M10 20V4M16 20v-8M21 20H3',
  people: 'M9 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM2 21a7 7 0 0 1 14 0M16 3.500a4 4 0 0 1 0 7.500M18 14.500a7 7 0 0 1 4 6.500',
  settings: 'M4 7h10M18 7h2M4 17h2M10 17h10M16 9.500a2.500 2.500 0 1 0 0-5 2.500 2.500 0 0 0 0 5zM8 19.500a2.500 2.500 0 1 0 0-5 2.500 2.500 0 0 0 0 5z',
  search: 'M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14zM20 20l-4-4',
  plus: 'M12 5v14M5 12h14',
  check: 'M5 12.500 10 17.500 19.500 7',
  arrow: 'M5 12h14M13 6l6 6-6 6',
  download: 'M12 4v11M7 11l5 5 5-5M4 20h16',
  trash: 'M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13',
  heart: 'M12 20S4 15 4 9.500A4.500 4.500 0 0 1 12 7a4.500 4.500 0 0 1 8 2.500C20 15 12 20 12 20z',
  bell: 'M6 16V11a6 6 0 0 1 12 0v5l1.500 2h-15zM10 21h4',
  file: 'M6 3h8l4 4v14H6zM14 3v4h4',
  phone: 'M5 4h4l2 5-2.500 1.500a11 11 0 0 0 5 5L15 13l5 2v4a1 1 0 0 1-1 1A15 15 0 0 1 4 5a1 1 0 0 1 1-1z',
  mic: 'M12 15a3 3 0 0 0 3-3V6a3 3 0 0 0-6 0v6a3 3 0 0 0 3 3zM5.500 12a6.500 6.500 0 0 0 13 0M12 18.500V21',
  video: 'M3 7h12v10H3zM15 11l6-3.500v9L15 13z',
  more: 'M5 12h.01M12 12h.01M19 12h.01',
  star: 'm12 3.500 2.600 5.400 5.900.8-4.300 4.100 1 5.900L12 16.900l-5.200 2.800 1-5.900-4.300-4.100 5.900-.8z',
  gift: 'M4 11h16v9H4zM3 7h18v4H3zM12 7v13M12 7c-5 0-5-4-2.500-4C11.500 3 12 7 12 7zm0 0c5 0 5-4 2.500-4C12.500 3 12 7 12 7z',
  bolt: 'M13 3 5 14h6l-1 7 8-11h-6z',
} as const

export type GlyphName = keyof typeof paths

export function Glyph({ name, className = 'size-4' }: { name: GlyphName; className?: string }) {
  return (
    <svg
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth={name === 'more' ? 3 : 1.75}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      className={className}
    >
      <path d={paths[name]} />
    </svg>
  )
}
