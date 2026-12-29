import { Card, CardContent, CardDescription, CardFooter, CardHeader, CardTitle } from '@refraction-ui/react-card'
import { Button } from '@refraction-ui/react-button'
import type { Examples } from '../main'

const nothing = () => {}
const column = 'flex w-80 flex-col gap-4'

const Parts = ({ title, description, body }: { title: string; description: string; body: string }) => (
  <Card>
    <CardHeader>
      <CardTitle>{title}</CardTitle>
      <CardDescription>{description}</CardDescription>
    </CardHeader>
    <CardContent>{body}</CardContent>
    <CardFooter>
      <Button variant="outline" onClick={nothing}>Cancel</Button>
      <Button onClick={nothing}>Save</Button>
    </CardFooter>
  </Card>
)

const examples: Examples = {
  parts: () => (
    <div className="w-80">
      <Parts title="Account" description="Manage your account settings." body="Your name is shown to everyone." />
    </div>
  ),
  variants: () => (
    <div className={column}>
      {(['default', 'subtle', 'tertiary'] as const).map((variant) => (
        <Card key={variant} variant={variant}>
          <CardHeader>
            <CardTitle>{`The ${variant} card`}</CardTitle>
            <CardDescription>A surface for related content.</CardDescription>
          </CardHeader>
          <CardContent>Twelve files changed.</CardContent>
        </Card>
      ))}
    </div>
  ),
  sizes: () => (
    <div className={column}>
      <Card padding="compact"><CardTitle size="sm">Small, compact</CardTitle></Card>
      <Card padding="default"><CardTitle>Default title</CardTitle></Card>
      <Card padding="default"><CardTitle size="lg">Large title</CardTitle></Card>
    </div>
  ),
  pressable: () => (
    <div className="w-80">
      <Card asChild padding="default">
        <a href="#billing">
          <CardTitle>Billing</CardTitle>
          <CardDescription>Invoices and payment methods.</CardDescription>
        </a>
      </Card>
    </div>
  ),
  partial: () => (
    <div className={column}>
      <Card><CardContent>Only content in this card.</CardContent></Card>
      <Card>
        <CardFooter>
          <Button size="sm" onClick={nothing}>Only a footer</Button>
        </CardFooter>
      </Card>
      <Card><CardHeader><CardTitle>Only a header</CardTitle></CardHeader></Card>
      <Card padding="default">{''}</Card>
    </div>
  ),
  long: () => (
    <div className="w-80">
      <Parts
        title="The quarterly review of every project in the analytical engine workshop"
        description="Ada Lovelace and Grace Hopper wrote these notes together over several long afternoons."
        body="Supercalifragilisticexpialidocious-and-an-unbroken-word-that-is-longer-than-the-card-itself."
      />
    </div>
  ),
  natural: () => (
    <Card padding="default">A card without a width.</Card>
  ),
  rtl: () => (
    <div dir="rtl" className="w-80">
      <Parts title="Account" description="Manage your account settings." body="Your name is shown to everyone." />
    </div>
  ),
}
export default examples
