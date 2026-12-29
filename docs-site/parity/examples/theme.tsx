import { Badge } from '@refraction-ui/react-badge'
import { Button } from '@refraction-ui/react-button'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@refraction-ui/react-card'
import { Input } from '@refraction-ui/react-input'
import {
  creativeTheme,
  fintechTheme,
  generateThemeCSS,
  luxeTheme,
  minimalTheme,
  monoTheme,
  productivityTheme,
  pulseTheme,
  refractionTheme,
  signalTheme,
  warmTheme,
  wellnessTheme,
} from '../../../packages/tailwind-config/src/index'
import type { Examples } from '../main'

const nothing = () => {}

const themes = {
  refraction: refractionTheme,
  luxe: luxeTheme,
  warm: warmTheme,
  signal: signalTheme,
  pulse: pulseTheme,
  mono: monoTheme,
  minimal: minimalTheme,
  fintech: fintechTheme,
  wellness: wellnessTheme,
  creative: creativeTheme,
  productivity: productivityTheme,
}

/** The theme on one box of the page, not on the whole of it. */
const css = (name: keyof typeof themes) =>
  generateThemeCSS(themes[name])
    .replace("[data-theme='light'],\n.light,\n:root {", `.named-${name} {`)
    .replace("[data-theme='dark'],\n.dark {", `.dark .named-${name} {`)

const Sample = ({ name }: { name: keyof typeof themes }) => (
  <div className={`named-${name} w-80 bg-background p-4 text-foreground`}>
    <style>{css(name)}</style>
    <Card>
      <CardHeader>
        <CardTitle>{`The ${name} theme`}</CardTitle>
        <CardDescription>Colors, corners and shadows.</CardDescription>
      </CardHeader>
      <CardContent>
        <div className="flex flex-col gap-3">
          <Input aria-label="Name" placeholder="Your name" />
          <div className="flex gap-2">
            <Button onClick={nothing}>Save</Button>
            <Button variant="secondary" onClick={nothing}>Later</Button>
            <Button variant="outline" onClick={nothing}>Cancel</Button>
          </div>
          <div className="flex gap-2">
            <Badge>New</Badge>
            <Badge variant="secondary">Draft</Badge>
            <Badge variant="destructive">Failed</Badge>
          </div>
        </div>
      </CardContent>
    </Card>
  </div>
)

const examples: Examples = Object.fromEntries(
  (Object.keys(themes) as (keyof typeof themes)[]).map((name) => [name, () => <Sample name={name} />]),
)

export default examples
