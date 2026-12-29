import { LinkCard } from '@refraction-ui/react-link-card'
import type { Examples } from '../main'
import { Mail } from '../icons'

const column = 'flex w-80 flex-col gap-4'

const full = () => (
  <LinkCard
    href="#docs"
    title="Documentation"
    description="How to add the components to an app."
    url="docs.example.com"
    icon={<Mail />}
  />
)

const examples: Examples = {
  full: () => <div className="w-80">{full()}</div>,
  plain: () => (
    <div className={column}>
      <LinkCard href="#one" title="Only a title" />
      <LinkCard href="#two" title="Title and words" description="No address and no icon." />
      <LinkCard href="#three" title="Title and address" url="example.com/notes" />
    </div>
  ),
  long: () => (
    <div className="w-72">
      <LinkCard
        href="#long"
        title="Notes on the analytical engine, with every table that Ada Lovelace drew for it"
        description="A long description that goes on to a second and a third line, and says in full what the page holds."
        url="example.com/library/notes/on/the/analytical/engine/volume-one/chapter-seven"
        icon={<Mail />}
      />
    </div>
  ),
  disabled: () => (
    <div className="w-80">
      <LinkCard disabled href="#archive" title="Archive" description="Not open yet." url="example.com/archive" icon={<Mail />} />
    </div>
  ),
  custom: () => (
    <div className="w-80">
      <LinkCard href="#own">Your own content</LinkCard>
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className="w-80">{full()}</div>
  ),
}
export default examples
