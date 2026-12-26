import { OtpInputExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const otpProps = [
  { name: 'length', type: 'number', default: '6', description: 'Number of boxes.' },
  { name: 'value', type: 'string', default: "''", description: 'The code so far.' },
  { name: 'onChange', type: '(value: string) => void', description: 'Called with the whole code after every change.' },
  { name: 'onComplete', type: '(value: string) => void', description: 'Called with the code when every box is filled, after onChange. In Astro it is the event rfr-otp-complete.' },
  { name: 'type', type: "'number' | 'text'", default: "'number'", description: 'Digits only, or letters and digits. It also chooses the keyboard on a phone.' },
  { name: 'autoFocus', type: 'boolean', default: 'false', description: 'Puts the focus in the first box.' },
  { name: 'disabled', type: 'boolean', default: 'false', description: 'Disables every box.' },
  { name: 'aria-invalid', type: 'boolean', default: 'false', description: 'Marks every box, for a code that was not accepted.' },
  { name: 'size', type: "'sm' | 'default' | 'lg'", default: "'default'", description: 'Size of the boxes. On a touch screen a character is never under 16px, or a phone would zoom in; `--input-touch-font-size` sets another least size.' },
  { name: 'ref', type: 'React.Ref<HTMLDivElement>', description: 'The row. Its focus() goes to the first empty box, or to the last one when the code is whole, for example after a code was refused. React only.' },
]

const usageCode = `import { useRef, useState } from 'react'
import { OtpInput } from '@refraction-ui/react'

export function SignInCode() {
  const [code, setCode] = useState('')
  const [refused, setRefused] = useState(false)
  const boxes = useRef<HTMLDivElement>(null)

  function change(next: string) {
    setCode(next)
    setRefused(false)
  }

  async function check(whole: string) {
    // isRightCode asks your server.
    setRefused(!(await isRightCode(whole)))
  }

  function startAgain() {
    setCode('')
    setRefused(false)
    // Goes to the box to type in next.
    boxes.current?.focus()
  }

  return (
    <>
      <OtpInput
        ref={boxes}
        length={6}
        value={code}
        onChange={change}
        onComplete={check}
        aria-invalid={refused}
        autoFocus
      />
      {refused && <button onClick={startAgain}>Start again</button>}
    </>
  )
}`

const astroCode = `---
import { OtpInput } from '@refraction-ui/astro'
---

<OtpInput length={6} name="code" id="code" autoFocus />

<script>
  document.querySelector('#code')?.addEventListener('rfr-otp-complete', (event) => {
    console.log(event.detail.value)
  })
</script>`

const brandCode = `:root {
  --rfr-otp-input-bg: hsl(var(--muted));
  --rfr-otp-input-border: transparent;
  --rfr-otp-input-border-filled: transparent;
  --rfr-otp-input-height: 3.5rem;
  --rfr-otp-input-width: 2.75rem;
  --rfr-otp-input-radius: 0.875rem;
  --rfr-otp-input-font-family: inherit;
}`

export default function OtpInputPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">OTP Input</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A row of boxes for a one-time code, one for each character. Typing moves on to the next box, Backspace
          moves back, and a pasted code fills them all.
        </p>
      </div>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Lengths</h2>
        <p className="text-sm text-muted-foreground">Four boxes for a PIN, six for most codes, or any other number.</p>
        <OtpInputExamples section="lengths" />
      </section>

      {/* Install */}
      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Digits or letters</h2>
        <p className="text-sm text-muted-foreground">Digits only, or letters and digits.</p>
        <OtpInputExamples section="types" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">States</h2>
        <p className="text-sm text-muted-foreground">A code that was not accepted, and one that is being checked.</p>
        <OtpInputExamples section="states" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes</h2>
        <p className="text-sm text-muted-foreground">The heights of the other fields, so that a code fits beside them.</p>
        <OtpInputExamples section="sizes" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A whole code at once</h2>
        <p className="text-sm text-muted-foreground">
          A code that is pasted into any box goes into all of them, without its spaces. So does the one that a phone
          offers from a text message: the first box is marked{' '}
          <code className="text-xs bg-muted px-1 rounded">autocomplete=&quot;one-time-code&quot;</code> and hands the
          code on. It arrives as one change. Copy{' '}
          <code className="text-xs bg-muted px-1 rounded">604 318</code> and paste it here.
        </p>
        <OtpInputExamples section="paste" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Every colour and size is a custom property. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded">otpInputTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={otpProps} />
      </section>
    </div>
  )
}
