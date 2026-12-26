import { Avatar, AvatarFallback, AvatarImage } from '@refraction-ui/react-avatar'
import { portraits } from './portraits'

/** What the components page shows for Avatar. */
export default function Preview() {
  return (
    <div className="flex items-center gap-4">
      <Avatar size="md" presence="away" aria-label="Alan Turing">
        <AvatarImage src={portraits.alan} alt="" />
        <AvatarFallback>AT</AvatarFallback>
      </Avatar>
      <Avatar size="xl" presence="online" aria-label="Katherine Johnson">
        <AvatarImage src={portraits.katherine} alt="" />
        <AvatarFallback>KJ</AvatarFallback>
      </Avatar>
      <Avatar size="lg">
        <AvatarFallback>GH</AvatarFallback>
      </Avatar>
      <Avatar size="md" shape="square" aria-label="Design team">
        <AvatarFallback>DT</AvatarFallback>
      </Avatar>
    </div>
  )
}
