import { InstructionList } from '@refraction-ui/react-step-card'
import type { Examples } from '../main'

const column = 'flex w-80 flex-col gap-4'

const steps = ['Open **System Settings**.', 'Choose **Privacy & Security**, then **Microphone**.', 'Turn the switch on for your browser.']

const examples: Examples = {
  basic: () => (
    <div className={column}>
      <InstructionList title="On your computer" steps={steps} />
      <InstructionList steps={['Reload the page.', 'Press `Allow` when the browser asks.']} />
    </div>
  ),
  long: () => (
    <div className={column}>
      <InstructionList
        title="A title that is long enough that it has to go on to a second line"
        steps={[
          'This step says a great deal more than there is room for on one line, so it wraps under its own first word.',
          'Supercalifragilisticexpialidocious-and-a-very-long-unbroken-address-that-cannot-wrap-anywhere-at-all',
        ]}
      />
    </div>
  ),
  many: () => (
    <div className={column}>
      <InstructionList steps={Array.from({ length: 11 }, (_, i) => `Do the thing number ${i + 1}.`)} />
    </div>
  ),
  inline: () => (
    <div className={column}>
      <InstructionList
        title="Save the file"
        steps={['Press {keys} to save.', 'Close the window.']}
        inline={{ keys: <strong>Control S</strong> }}
      />
    </div>
  ),
  blank: () => (
    <div className={column}>
      <InstructionList title="Blank steps are left out" steps={['', 'Only this step shows.', '   ']} />
      <InstructionList title="No steps at all" steps={[]} />
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={column}>
      <InstructionList title="On your computer" steps={steps} />
    </div>
  ),
}

export default examples
