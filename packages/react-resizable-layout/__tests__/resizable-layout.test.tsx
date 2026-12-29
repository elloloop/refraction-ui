import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import {
  ResizableLayout,
  ResizablePane,
  ResizableDivider,
} from '../src/resizable-layout.js'

describe('ResizableLayout (React)', () => {
  it('renders a div with flex layout classes', () => {
    const html = renderToString(
      React.createElement(ResizableLayout, null, 'content'),
    )
    expect(html).toContain('flex')
    expect(html).toContain('content')
  })

  it('applies horizontal orientation by default', () => {
    const html = renderToString(
      React.createElement(ResizableLayout, null, 'content'),
    )
    expect(html).toContain('flex-row')
    expect(html).toContain('data-orientation="horizontal"')
  })

  it('applies vertical orientation', () => {
    const html = renderToString(
      React.createElement(
        ResizableLayout,
        { orientation: 'vertical' },
        'content',
      ),
    )
    expect(html).toContain('flex-col')
    expect(html).toContain('data-orientation="vertical"')
  })

  it('applies custom className', () => {
    const html = renderToString(
      React.createElement(
        ResizableLayout,
        { className: 'my-layout' },
        'content',
      ),
    )
    expect(html).toContain('my-layout')
  })

  it('sets CSS custom properties for pane sizes', () => {
    const html = renderToString(
      React.createElement(
        ResizableLayout,
        { defaultSizes: [30, 70] },
        'content',
      ),
    )
    expect(html).toContain('--rfr-pane-0-size:30%')
    expect(html).toContain('--rfr-pane-1-size:70%')
  })
})

describe('ResizablePane (React)', () => {
  it('renders a pane with flex-basis from size', () => {
    const html = renderToString(
      React.createElement(
        ResizableLayout,
        { defaultSizes: [40, 60] },
        React.createElement(ResizablePane, { index: 0 }, 'Left'),
        React.createElement(ResizablePane, { index: 1 }, 'Right'),
      ),
    )
    expect(html).toContain('Left')
    expect(html).toContain('Right')
    expect(html).toContain('flex-basis:40%')
    expect(html).toContain('flex-basis:60%')
  })

  it('comes from the server in px, and closed', () => {
    const html = renderToString(
      React.createElement(
        ResizableLayout,
        {
          panes: [{ defaultSize: '280px', minSize: '200px' }, {}, { defaultSize: '320px', collapsible: true }],
          defaultCollapsed: [false, false, true],
        },
        [0, 1, 2].map((index) => React.createElement(ResizablePane, { index, key: index })),
      ),
    )
    expect(html).toContain('flex-basis:280px;flex-grow:0;flex-shrink:1;min-width:200px')
    expect(html).toContain('flex-basis:0px;flex-grow:100;flex-shrink:1')
    expect(html).toContain('flex-basis:0%;flex-grow:0;flex-shrink:0;visibility:hidden')
    expect(html).toContain('data-collapsed="true"')
  })

  it('sets data-pane-index', () => {
    const html = renderToString(
      React.createElement(
        ResizableLayout,
        null,
        React.createElement(ResizablePane, { index: 0 }, 'Pane'),
      ),
    )
    expect(html).toContain('data-pane-index="0"')
  })
})

describe('ResizableDivider (React)', () => {
  it('renders a divider with role=separator', () => {
    const html = renderToString(
      React.createElement(
        ResizableLayout,
        null,
        React.createElement(ResizablePane, { index: 0 }, 'Left'),
        React.createElement(ResizableDivider, { index: 0 }),
        React.createElement(ResizablePane, { index: 1 }, 'Right'),
      ),
    )
    expect(html).toContain('role="separator"')
    expect(html).toContain('data-divider-index="0"')
  })

  it('has col-resize cursor for horizontal orientation', () => {
    const html = renderToString(
      React.createElement(
        ResizableLayout,
        { orientation: 'horizontal' },
        React.createElement(ResizableDivider, { index: 0 }),
      ),
    )
    expect(html).toContain('cursor-col-resize')
  })

  it('has row-resize cursor for vertical orientation', () => {
    const html = renderToString(
      React.createElement(
        ResizableLayout,
        { orientation: 'vertical' },
        React.createElement(ResizableDivider, { index: 0 }),
      ),
    )
    expect(html).toContain('cursor-row-resize')
  })

  it('has a name, which the layout or the divider itself can change', () => {
    const show = (layout: object, divider: object) =>
      renderToString(
        React.createElement(ResizableLayout, layout, React.createElement(ResizableDivider, { index: 0, ...divider })),
      )
    expect(show({}, {})).toContain('aria-label="Resize"')
    expect(show({ dividerLabel: 'Move the line' }, {})).toContain('aria-label="Move the line"')
    expect(show({}, { 'aria-label': 'Width of the list' })).toContain('aria-label="Width of the list"')
  })

  it('is keyboard focusable', () => {
    const html = renderToString(
      React.createElement(
        ResizableLayout,
        null,
        React.createElement(ResizableDivider, { index: 0 }),
      ),
    )
    expect(html).toContain('tabindex="0"')
  })

  it('shares the room between as many panes as there are', () => {
    const show = (layout: object) =>
      renderToString(
        React.createElement(
          ResizableLayout,
          layout,
          [0, 1, 2].map((index) => React.createElement(ResizablePane, { key: index, index }, 'pane')),
        ),
      )
    for (const html of [show({}), show({ defaultSizes: [50, 50] })]) {
      const bases = [...html.matchAll(/--rfr-pane-\d+-size:([\d.]+)/g)].map((match) => Number(match[1]))
      expect(bases).toHaveLength(3)
      for (const size of bases) expect(size).toBeCloseTo(100 / 3)
    }
  })

  it('keeps the sizes where a part of its own draws a pane', () => {
    const Side = () => React.createElement(ResizablePane, { index: 1 }, 'side')
    const html = renderToString(
      React.createElement(
        ResizableLayout,
        { defaultSizes: [30, 70] },
        React.createElement(ResizablePane, { index: 0 }, 'list'),
        React.createElement(Side),
      ),
    )
    const bases = [...html.matchAll(/--rfr-pane-\d+-size:([\d.]+)/g)].map((match) => Number(match[1]))
    expect(bases).toEqual([30, 70])
  })
})
