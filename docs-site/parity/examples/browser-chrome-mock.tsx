import { BrowserChromeMock, type BrowserChromeStatus } from '@refraction-ui/react-browser-chrome-mock'
import type { Examples } from '../main'

const Window = ({ url, status }: { url: string; status?: BrowserChromeStatus }) => (
  <BrowserChromeMock url={url} status={status}>
    <div className="p-6">Welcome back, Ada.</div>
  </BrowserChromeMock>
)
const box = 'w-[340px]'

const examples: Examples = {
  plain: () => <div className={box}><Window url="app.example/home" /></div>,
  live: () => <div className={box}><Window url="https://app.example/room?id=7" status="live" /></div>,
  rec: () => <div className={box}><Window url="app.example" status="rec" /></div>,
  long: () => (
    <div className={box}><Window url="https://workspace.analytical-engines.example/projects/difference/notes/42" status="rec" /></div>
  ),
  wide: () => <Window url="app.example/home" status="live" />,
  rtl: () => <div dir="rtl" className={box}><Window url="app.example/home" status="live" /></div>,
}
export default examples
