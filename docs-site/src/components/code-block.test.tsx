import { render, screen } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { describe, expect, it, vi } from 'vitest'
import { CodeBlock } from './code-block'

vi.mock('shiki', () => ({
  createCssVariablesTheme: () => ({}),
  codeToHtml: async (code: string) => `<pre><code>${code}</code></pre>`,
}))

const lines = (count: number) => Array.from({ length: count }, (_, i) => `line ${i + 1}`).join('\n')
const region = () => screen.getByRole('region', { name: 'Code' })

describe('CodeBlock', () => {
  it('shows the first lines of a long code, and the rest when asked', async () => {
    const user = userEvent.setup()
    render(<CodeBlock code={lines(50)} fold={10} />)
    expect(region()).toHaveTextContent('line 10')
    expect(region()).not.toHaveTextContent('line 11')

    await user.click(screen.getByRole('button', { name: 'Show all 50 lines' }))
    expect(region()).toHaveTextContent('line 50')
    await user.click(screen.getByRole('button', { name: 'Show less', expanded: true }))
    expect(region()).not.toHaveTextContent('line 11')
  })

  it('copies all of the code, also when it is folded', async () => {
    const user = userEvent.setup()
    render(<CodeBlock code={lines(50)} fold={10} />)
    await user.click(screen.getByRole('button', { name: 'Copy the code' }))
    expect(await navigator.clipboard.readText()).toBe(lines(50))
  })

  it('has nothing to unfold in a short code', () => {
    render(<CodeBlock code={lines(10)} fold={10} language="dart" />)
    expect(screen.getAllByRole('button')).toHaveLength(1)
    expect(screen.getByText('Dart')).toBeInTheDocument()
  })
})
