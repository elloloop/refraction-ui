'use client'

import { CopyButton } from './copy-button'
import { useFramework, type Framework } from './framework-context'
import { FrameworkTabs } from './framework-tabs'

interface InstallCommandProps {
  packageName?: string
  basePackage?: string
  frameworkPackages?: Partial<Record<Framework, string>>
}

export function InstallCommand({ packageName, basePackage, frameworkPackages }: InstallCommandProps) {
  const { framework } = useFramework()
  const options = Object.keys(frameworkPackages ?? {}) as Framework[]
  const shown = options.includes(framework) ? framework : (options[0] ?? framework)
  const name =
    frameworkPackages?.[shown] ??
    (basePackage ? `@refraction-ui/${framework}-${basePackage}` : (packageName ?? '@refraction-ui/react'))
  const command = `pnpm add ${name}`

  return (
    <div className="flex min-h-12 flex-wrap items-center gap-x-3 rounded-[var(--card-radius,var(--radius))] border border-border bg-card py-1.5 pl-4 pr-2 text-sm">
      <span aria-hidden="true" className="select-none font-mono text-muted-foreground">
        $
      </span>
      <code className="min-w-0 flex-1 overflow-x-auto max-sm:basis-[calc(100%-2rem)] whitespace-nowrap py-1 text-foreground [scrollbar-width:none]">
        {command}
      </code>
      <span className="ml-auto flex items-center gap-1">
        {options.length > 1 && <FrameworkTabs value={shown} options={options} />}
        <CopyButton text={command} label="Copy the install command" />
      </span>
    </div>
  )
}
