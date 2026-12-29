import { Carousel } from '@refraction-ui/react-carousel'
import type { Examples } from '../main'

const pages = ['First page', 'Second page', 'Third page']
const Page = ({ name }: { name: string }) => (
  <div className="flex h-[200px] items-center justify-center bg-muted">{name}</div>
)
const slides = (names: string[]) => names.map((name) => <Page key={name} name={name} />)
const box = 'w-[340px]'

const examples: Examples = {
  basic: () => (
    <div className={box}><Carousel type="slides" aria-label="Tour">{slides(pages)}</Carousel></div>
  ),
  bare: () => (
    <div className={box}>
      <Carousel type="slides" aria-label="Tour" showArrows={false} showIndicators={false}>{slides(pages)}</Carousel>
    </div>
  ),
  second: () => (
    <div className={box}>
      <Carousel type="slides" aria-label="Tour" defaultPage={1} indicatorAlignment="top-end">{slides(pages)}</Carousel>
    </div>
  ),
  single: () => (
    <div className={box}><Carousel type="slides" aria-label="Tour">{slides(['Only page'])}</Carousel></div>
  ),
  auto: () => (
    <div className={box}><Carousel type="slides" aria-label="Tour" autoPlay>{slides(pages)}</Carousel></div>
  ),
  rtl: () => (
    <div dir="rtl" className={box}><Carousel type="slides" aria-label="Tour">{slides(pages)}</Carousel></div>
  ),
}
export default examples
