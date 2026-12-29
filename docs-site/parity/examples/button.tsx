import { Button } from '@refraction-ui/react-button'
import type { Examples } from '../main'
import { Plus } from '../icons'

const nothing = () => {}
const row = 'flex flex-wrap items-center gap-3'

const looks = [
  ['primary', 'Publish'],
  ['secondary', 'Preview'],
  ['outline', 'Save a draft'],
  ['soft', 'Invite'],
  ['tertiary', 'Explore'],
  ['ghost', 'Cancel'],
  ['destructive', 'Delete'],
  ['link', 'Read the guide'],
] as const

const examples: Examples = {
  variants: () => (
    <div className={row}>
      {looks.map(([variant, label]) => (
        <Button key={variant} variant={variant} onClick={nothing}>{label}</Button>
      ))}
    </div>
  ),
  sizes: () => (
    <div className={row}>
      <Button size="xs" onClick={nothing}>Extra small</Button>
      <Button size="sm" onClick={nothing}>Small</Button>
      <Button onClick={nothing}>Default</Button>
      <Button size="lg" onClick={nothing}>Large</Button>
      <Button size="icon-xs" variant="outline" aria-label="Add a line" onClick={nothing}><Plus /></Button>
      <Button size="icon-sm" variant="outline" aria-label="Add a row" onClick={nothing}><Plus /></Button>
      <Button size="icon" variant="outline" aria-label="Add a page" onClick={nothing}><Plus /></Button>
    </div>
  ),
  loading: () => (
    <div className={row}>
      <Button loading onClick={nothing}>Save changes</Button>
      <Button loading loadingLabel="Saving…" variant="outline" onClick={nothing}>Save changes</Button>
    </div>
  ),
  disabled: () => (
    <div className={row}>
      {looks.map(([variant, label]) => (
        <Button key={variant} variant={variant} disabled>{label}</Button>
      ))}
    </div>
  ),
  icons: () => (
    <div className={row}>
      <Button onClick={nothing}><Plus />New page</Button>
      <Button variant="outline" size="sm" onClick={nothing}><Plus />Add a row</Button>
    </div>
  ),
  long: () => (
    <div className="flex w-60 flex-col gap-3">
      <Button onClick={nothing}>Move the documents and ask everyone to confirm</Button>
      <Button variant="outline" loading loadingLabel="Moving the documents and asking everyone…" onClick={nothing}>Move</Button>
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={`${row} w-max`}>
      <Button onClick={nothing}><Plus />New page</Button>
      <Button variant="outline" loading loadingLabel="Saving…" onClick={nothing}>Save changes</Button>
    </div>
  ),
}
export default examples
