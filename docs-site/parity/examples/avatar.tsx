import { Avatar, AvatarFallback, AvatarImage } from '@refraction-ui/react-avatar'
import type { Examples } from '../main'

const sizes = ['xs', 'sm', 'md', 'lg', 'xl'] as const
const statuses = ['online', 'away', 'busy', 'dnd', 'offline'] as const
const row = 'flex flex-wrap items-center gap-3'
const photo = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAIAAACQkWg2AAAAHUlEQVR42mOQSzlBEmIY1UATDR+2aJCERjXQRAMARpWLEPRSt3AAAAAASUVORK5CYII='

const TeamIcon = () => (
  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
    <path d="M4 21V3h10v18M14 9h6v12M2 21h20" />
  </svg>
)

const examples: Examples = {
  sizes: () => (
    <div className={row}>
      {sizes.map((size) => (
        <Avatar key={size} size={size} aria-label="Ada Lovelace"><AvatarFallback>AL</AvatarFallback></Avatar>
      ))}
      <Avatar aria-label="Grace"><AvatarFallback>G</AvatarFallback></Avatar>
      <Avatar aria-label="Wilma Wong"><AvatarFallback>WW</AvatarFallback></Avatar>
    </div>
  ),
  shapes: () => (
    <div className={row}>
      {sizes.map((size) => (
        <Avatar key={size} size={size} shape="square" aria-label="Analytical Engines"><AvatarFallback>AE</AvatarFallback></Avatar>
      ))}
      <Avatar shape="square" aria-label="Design team"><AvatarFallback><TeamIcon /></AvatarFallback></Avatar>
      <Avatar size="xl" aria-label="Design team"><AvatarFallback><TeamIcon /></AvatarFallback></Avatar>
    </div>
  ),
  presence: () => (
    <div className="flex flex-col gap-4">
      <div className={row}>
        {statuses.map((status) => (
          <Avatar key={status} presence={status} aria-label="Ada Lovelace"><AvatarFallback>AL</AvatarFallback></Avatar>
        ))}
      </div>
      <div className={row}>
        {sizes.map((size) => (
          <Avatar key={size} size={size} presence="online" aria-label="Grace Hopper"><AvatarFallback>GH</AvatarFallback></Avatar>
        ))}
      </div>
      <div className={row}>
        {sizes.map((size) => (
          <Avatar key={size} size={size} shape="square" presence="busy" aria-label="Alan Turing"><AvatarFallback>AT</AvatarFallback></Avatar>
        ))}
      </div>
    </div>
  ),
  images: () => (
    <div className={row}>
      {sizes.map((size) => (
        <Avatar key={size} size={size} aria-label="Ada Lovelace">
          <AvatarImage src={photo} />
          <AvatarFallback>AL</AvatarFallback>
        </Avatar>
      ))}
      <Avatar shape="square" presence="online" aria-label="Grace Hopper">
        <AvatarImage src={photo} />
        <AvatarFallback>GH</AvatarFallback>
      </Avatar>
      <Avatar aria-label="Alan Turing">
        <AvatarImage src="data:image/png;base64,AAAA" />
        <AvatarFallback>AT</AvatarFallback>
      </Avatar>
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={`${row} w-[340px]`}>
      <Avatar presence="online" aria-label="Ada Lovelace"><AvatarFallback>AL</AvatarFallback></Avatar>
      <Avatar shape="square" size="lg" presence="away" aria-label="Grace Hopper"><AvatarFallback>GH</AvatarFallback></Avatar>
    </div>
  ),
}
export default examples
