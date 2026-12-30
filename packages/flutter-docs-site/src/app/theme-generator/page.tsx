'use client'

import { useState, useMemo } from 'react'
import { refractionTheme } from '@refraction-ui/tailwind-config'
import { CodeBlock } from '@/components/code-block'
import { readThemeCSS, type ThemeVariables } from '../../lib/theme-css'
import { REQUIRED_COLORS, dartThemeOf, isColor, pixels } from './dart-theme'

type Mode = 'light' | 'dark'

/** The other colours follow from these until a config names them. */
const requiredOf = (mode: Mode) =>
  Object.fromEntries(REQUIRED_COLORS.map((token) => [`--${token}`, refractionTheme.colors[mode][`--${token}`]]))

const START: ThemeVariables = {
  light: { ...requiredOf('light'), '--radius': '6px', '--font-sans': 'Inter' },
  dark: requiredOf('dark'),
}

export default function ThemeGeneratorPage() {
  const [cssInput, setCssInput] = useState('')
  const [theme, setTheme] = useState(START)
  const [mode, setMode] = useState<Mode>('light')
  const [imported, setImported] = useState<string>()

  const handleImportCss = () => {
    const { light, dark } = readThemeCSS(cssInput)
    const count = Object.keys(light).length + Object.keys(dark).length
    if (count > 0) setTheme({ light: { ...START.light, ...light }, dark: { ...START.dark, ...dark } })
    setImported(
      count === 0
        ? 'No custom properties found. Paste lines such as --primary: 250 50% 50%;'
        : `${count} values read.${Object.keys(dark).length ? '' : ' There is no .dark block, so dark mode keeps the default colors.'}`,
    )
  }

  const change = (of: Mode, name: string, value: string) =>
    setTheme((prev) => ({ ...prev, [of]: { ...prev[of], [name]: value } }))

  const dartCode = useMemo(() => dartThemeOf(theme), [theme])

  return (
    <div className="space-y-12">
      <div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Theme Generator</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Turn a theme of the web into <code className="font-mono text-base">RefractionThemeData</code> for your Flutter app, in
          light and dark. Colors, fonts, radii and sizes are taken over. Shadows keep their defaults.
        </p>
      </div>

      {/* CSS Importer Section */}
      <div className="p-6 rounded-xl border bg-card text-card-foreground shadow-sm space-y-4">
        <h2 className="text-xl font-semibold">1. Import Refraction CSS (Optional)</h2>
        <p className="text-sm text-muted-foreground">
          If you used the LLM Prompt Generator, paste the CSS it gave you here, with both its blocks.
        </p>
        <textarea
          value={cssInput}
          onChange={(e) => setCssInput(e.target.value)}
          placeholder=":root {&#10;  --primary: 250 50% 50%;&#10;  --radius: 8px;&#10;  ...&#10;}"
          className="w-full h-32 rounded-lg border bg-background px-4 py-3 font-mono text-sm text-foreground placeholder:text-muted-foreground/40 focus:outline-none focus:ring-2 focus:ring-ring resize-y"
          spellCheck={false}
        />
        <button 
          onClick={handleImportCss}
          className="px-4 py-2 bg-primary text-primary-foreground rounded-md text-sm font-medium hover:bg-primary/90"
        >
          Parse CSS to Dart
        </button>
        {imported && <p role="status" className="text-sm text-muted-foreground">{imported}</p>}
      </div>

      <div className="grid lg:grid-cols-2 gap-8">
        {/* Editor Section */}
        <div className="space-y-6">
          <div className="p-6 rounded-xl border bg-card text-card-foreground shadow-sm space-y-6">
            <h2 className="text-xl font-semibold">2. Tweak Visual Variables</h2>
            
            <div className="space-y-4">
              <h3 className="font-medium border-b pb-2">Typography & Shape</h3>
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label htmlFor="radius" className="block text-xs font-medium mb-1 text-muted-foreground">Border radius (px)</label>
                  <input
                    id="radius"
                    type="number"
                    min="0"
                    step="0.5"
                    value={pixels(theme.light['--radius']) ?? ''}
                    onChange={(e) => change('light', '--radius', `${e.target.value}px`)}
                    className="w-full border rounded-md px-3 py-1.5 text-sm bg-background"
                  />
                </div>
                <div>
                  <label htmlFor="font" className="block text-xs font-medium mb-1 text-muted-foreground">Font family</label>
                  <input
                    id="font"
                    type="text"
                    value={theme.light['--font-sans']}
                    onChange={(e) => change('light', '--font-sans', e.target.value)}
                    className="w-full border rounded-md px-3 py-1.5 text-sm bg-background"
                  />
                </div>
              </div>
            </div>

            <div className="space-y-4">
              <div className="flex items-center justify-between border-b pb-2">
                <h3 className="font-medium">Colors in HSL</h3>
                <div role="group" aria-label="Mode of the colors" className="flex gap-1">
                  {(['light', 'dark'] as const).map((of) => (
                    <button
                      key={of}
                      type="button"
                      aria-pressed={mode === of}
                      onClick={() => setMode(of)}
                      className="rounded-md px-3 py-1 text-xs font-medium capitalize text-muted-foreground aria-pressed:bg-muted aria-pressed:text-foreground"
                    >
                      {of}
                    </button>
                  ))}
                </div>
              </div>
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                {REQUIRED_COLORS.map((token) => (
                  <div key={token}>
                    <label htmlFor={token} className="block text-xs font-medium mb-1 text-muted-foreground">{token}</label>
                    <input
                      id={token}
                      type="text"
                      value={theme[mode][`--${token}`]}
                      onChange={(e) => change(mode, `--${token}`, e.target.value)}
                      aria-invalid={!isColor(theme[mode][`--${token}`])}
                      className="w-full border rounded-md px-3 py-1.5 text-sm bg-background font-mono aria-invalid:border-destructive"
                      placeholder="e.g. 250 50% 50%"
                    />
                  </div>
                ))}
              </div>
            </div>
          </div>
        </div>

        {/* Dart Output Section */}
        <div className="space-y-6">
          <div className="rounded-xl border bg-card text-card-foreground shadow-sm overflow-hidden sticky top-8">
            <div className="p-4 border-b bg-muted/50 font-semibold flex justify-between items-center">
              <span>3. Exported Dart Theme</span>
            </div>
            <div className="p-4">
              <CodeBlock language="dart" code={dartCode} />
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}
