import { SocialAuthButtonExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const socialAuthButtonProps = [
  {
    name: 'provider',
    type: "'google' | 'github' | 'microsoft' | 'apple'",
    description: 'Identity provider this button authenticates against. Determines the brand icon and label.',
  },
  {
    name: 'lastUsed',
    type: 'boolean',
    default: 'false',
    description: 'Renders a floating "Last used" badge marking the provider the user signed in with last.',
  },
  {
    name: 'loading',
    type: 'boolean',
    default: 'false',
    description: 'Shows a spinner in place of the mark. A press does nothing meanwhile, and the button keeps the focus.',
  },
  {
    name: 'loadingLabel',
    type: 'string',
    default: 'the label',
    description: 'Words beside that spinner, such as "Opening Google…". They are the name of the button meanwhile.',
  },
  {
    name: 'size',
    type: "'xs' | 'sm' | 'default' | 'lg'",
    default: "'default'",
    description: 'Height, padding and text size, as of any Button. The mark keeps its size.',
  },
  {
    name: 'disabled',
    type: 'boolean',
    default: 'false',
    description: 'Disables the button.',
  },
  {
    name: 'onClick',
    type: '(e: MouseEvent) => void',
    description: 'Click handler — start the OAuth flow here. Button props pass through.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes applied to the underlying button.',
  },
]

const socialAuthRowProps = [
  {
    name: 'children',
    type: 'ReactNode',
    description: 'SocialAuthButton elements to lay out.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes applied to the grid container.',
  },
]

const usageCode = `import {
  SocialAuthButton,
  SocialAuthRow,
} from '@refraction-ui/react'

export function SignIn() {
  return (
    <SocialAuthRow>
      <SocialAuthButton provider="google" lastUsed onClick={signInWithGoogle} />
      <SocialAuthButton provider="github" onClick={signInWithGitHub} />
      <SocialAuthButton provider="microsoft" onClick={signInWithMicrosoft} />
      <SocialAuthButton provider="apple" onClick={signInWithApple} />
    </SocialAuthRow>
  )
}`

const astroUsageCode = `---
import { SocialAuthButton, SocialAuthRow } from '@refraction-ui/astro'
---

<SocialAuthRow>
  <SocialAuthButton provider="google" lastUsed id="sign-in-google" />
  <SocialAuthButton provider="github" id="sign-in-github" />
  <SocialAuthButton provider="microsoft" id="sign-in-microsoft" />
  <SocialAuthButton provider="apple" id="sign-in-apple" />
</SocialAuthRow>`

const brandCode = `/* Once for the whole app, or on any element around some of the buttons. */
.sign-in {
  --rfr-social-auth-button-icon-size: 1.375rem;
  --rfr-social-auth-button-badge-bg: hsl(var(--foreground));
  --rfr-social-auth-button-badge-fg: hsl(var(--background));
  --rfr-button-height: 3rem;
  --rfr-button-radius: 9999px;
}`

export default function SocialAuthButtonPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Social Auth Button</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Branded social sign-in buttons for Google, GitHub, Microsoft, and Apple,
          with a responsive row layout. Built on the outline{' '}
          <code className="text-sm font-mono bg-muted px-1.5 py-0.5 rounded-md">Button</code>.
        </p>
      </div>

      {/* Basic */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">
          One button per provider, each with its brand icon and a &quot;Continue with …&quot; label.
        </p>
        <SocialAuthButtonExamples section="basic" />
      </section>

      {/* Install */}
      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      {/* Usage */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <div className="h-px bg-border" />

      {/* States */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">States</h2>
        <p className="text-sm text-muted-foreground">
          Loading swaps the brand icon for a spinner of the same size, so the label stays where it is, and a press does nothing.{' '}
          <code className="text-xs bg-muted px-1 rounded">loadingLabel</code> puts other words there meanwhile. Disabled fades the button.
        </p>
        <SocialAuthButtonExamples section="states" />
      </section>

      {/* Last used */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Last used</h2>
        <p className="text-sm text-muted-foreground">
          Highlight the provider the returning user signed in with last using a floating badge.
        </p>
        <SocialAuthButtonExamples section="last-used" />
      </section>

      {/* Row */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Row</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">SocialAuthRow</code> puts two buttons
          beside each other where they fit, and else one below the other. It goes by its own width, so a narrow card on a
          wide screen gets one column; <code className="text-xs bg-muted px-1 rounded">--rfr-social-auth-button-row-min-width</code>{' '}
          is the least a button needs.
        </p>
        <SocialAuthButtonExamples section="row" />
      </section>

      {/* Branding */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The mark&apos;s size, the gaps and the badge are custom properties. Each one left out
          follows the theme; <code className="text-xs bg-muted px-1 rounded">socialAuthButtonTokens</code>{' '}
          lists them all. Fill, outline, corners, height and type are Button&apos;s (
          <code className="text-xs bg-muted px-1 rounded">--rfr-button-*</code>). The marks keep the
          colours of their brands in every theme.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      {/* Props */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">
          <code className="text-base">SocialAuthButton</code> props
        </h2>
        <PropsTable props={socialAuthButtonProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">
          <code className="text-base">SocialAuthRow</code> props
        </h2>
        <PropsTable props={socialAuthRowProps} />
      </section>
    </div>
  )
}
