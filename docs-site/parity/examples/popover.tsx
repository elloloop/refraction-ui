import { Popover, PopoverClose, PopoverContent, PopoverTrigger } from '@refraction-ui/react-popover'
import { Button, buttonVariants } from '@refraction-ui/react-button'
import { Input } from '@refraction-ui/react-input'
import type { Examples } from '../main'

const Note = () => (
  <>
    <p className="text-[0.875rem] leading-5 font-medium">Storage</p>
    <p className="text-[0.875rem] leading-5 text-muted-foreground">12 GB of 15 GB used. Photos take the most room.</p>
  </>
)

const Plain = ({ name, side, align, disabled }: { name: string; side?: 'top' | 'right' | 'bottom' | 'left'; align?: 'start' | 'center' | 'end'; disabled?: boolean }) => (
  <Popover>
    <PopoverTrigger asChild>
      <Button variant="outline" disabled={disabled}>{name}</Button>
    </PopoverTrigger>
    <PopoverContent aria-label={name} side={side} align={align}>
      <Note />
    </PopoverContent>
  </Popover>
)

const Form = ({ sheet }: { sheet?: boolean }) => (
  <Popover>
    <PopoverTrigger asChild>
      <Button variant="outline">Filter</Button>
    </PopoverTrigger>
    <PopoverContent aria-label="Filter" sheetOnPhone={sheet}>
      <div className="flex flex-col items-start gap-3">
        <p className="text-[0.875rem] leading-5 font-medium">Owner</p>
        <Input aria-label="Owner" placeholder="Anyone" />
        <PopoverClose className={buttonVariants({ size: 'sm' })}>Apply</PopoverClose>
      </div>
    </PopoverContent>
  </Popover>
)

const examples: Examples = {
  form: () => (
    <div className="flex justify-center pt-40">
      <Form />
    </div>
  ),
  sheet: () => (
    <div className="flex justify-center pt-40">
      <Form sheet />
    </div>
  ),
  sides: () => (
    <div className="flex flex-col items-center gap-3 pt-60">
      <Plain name="Top" side="top" />
      <Plain name="Right" side="right" />
      <Plain name="Bottom" />
      <Plain name="Left" side="left" />
    </div>
  ),
  aligns: () => (
    <div className="flex flex-col items-center gap-3 pt-40">
      <Plain name="Start" align="start" />
      <Plain name="Centre" />
      <Plain name="End" align="end" />
    </div>
  ),
  edge: () => (
    <div className="flex justify-end" style={{ paddingTop: 680 }}>
      <Plain name="Corner" />
    </div>
  ),
  disabled: () => (
    <div>
      <Plain name="Storage" disabled />
    </div>
  ),
  rtl: () => (
    <div className="flex justify-center pt-40" dir="rtl">
      <Plain name="Storage" align="start" />
    </div>
  ),
}
export default examples
