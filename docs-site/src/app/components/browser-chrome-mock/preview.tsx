import { BrowserChromeMock } from '@refraction-ui/react-browser-chrome-mock'
import { Scenery, type Scene } from '../scenery'

const places: { name: string; line: string; scene: Scene }[] = [
  { name: 'Red dunes', line: '2 nights', scene: 'dunes' },
  { name: 'Pine valley', line: '3 nights', scene: 'forest' },
  { name: 'North bay', line: '4 nights', scene: 'sea' },
]

/** What the components page shows for BrowserChromeMock: a small site in its window. */
export default function Preview() {
  return (
    <BrowserChromeMock url="northwind.example/stays" status="live" className="w-full">
      <div className="p-4">
        <p className="text-sm font-semibold text-foreground">Stays for the long weekend</p>
        <div className="mt-3 grid grid-cols-2 gap-3 @md:grid-cols-3">
          {places.map(({ name, line, scene }, index) => (
            <div key={name} className={index === 2 ? 'hidden @md:block' : undefined}>
              <div className="h-[4.25rem] overflow-hidden rounded-[calc(var(--radius)-2px)]">
                <Scenery wide scene={scene} />
              </div>
              <p className="mt-1.5 flex justify-between gap-2 text-xs">
                <span className="font-medium text-foreground">{name}</span>
                <span className="text-muted-foreground">{line}</span>
              </p>
            </div>
          ))}
        </div>
      </div>
    </BrowserChromeMock>
  )
}
