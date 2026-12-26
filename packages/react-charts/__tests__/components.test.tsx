import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import {
  Chart,
  Bars,
  Line,
  Circles,
  XAxis,
  YAxis,
  Gradient,
  Histogram,
  ScatterPlot,
  PieChart,
} from '../src/index.js'

describe('Chart', () => {
  it('renders an SVG element', () => {
    const html = renderToString(React.createElement(Chart, { width: 500, height: 300 }))
    expect(html).toContain('<svg')
    expect(html).toContain('width="500"')
    expect(html).toContain('height="300"')
  })

  it('renders children inside a translated group', () => {
    const child = React.createElement('rect', { width: 10, height: 10 })
    const html = renderToString(React.createElement(Chart, { width: 500, height: 300 }, child))
    expect(html).toContain('<g')
    expect(html).toContain('transform="translate(')
    expect(html).toContain('<rect')
  })

  it('applies custom margins', () => {
    const html = renderToString(
      React.createElement(Chart, {
        width: 500,
        height: 300,
        margin: { top: 10, right: 10, bottom: 10, left: 10 },
      }),
    )
    expect(html).toContain('translate(10,10)')
  })
})

describe('Bars', () => {
  const data = [
    { label: 'A', value: 10 },
    { label: 'B', value: 20 },
    { label: 'C', value: 30 },
  ]

  it('renders rect elements for each data point', () => {
    const html = renderToString(
      React.createElement(Chart, { width: 500, height: 300 },
        React.createElement(Bars, {
          data,
          x: (d: typeof data[0]) => d.label,
          y: (d: typeof data[0]) => d.value,
        }),
      ),
    )
    const rectCount = (html.match(/<rect/g) || []).length
    expect(rectCount).toBe(3)
  })

  it('applies fill color', () => {
    const html = renderToString(
      React.createElement(Chart, { width: 500, height: 300 },
        React.createElement(Bars, {
          data,
          x: (d: typeof data[0]) => d.label,
          y: (d: typeof data[0]) => d.value,
          fill: 'steelblue',
        }),
      ),
    )
    expect(html).toContain('steelblue')
  })
})

describe('Line', () => {
  const data = [
    { x: 0, y: 10 },
    { x: 1, y: 20 },
    { x: 2, y: 15 },
  ]

  it('renders a path element', () => {
    const html = renderToString(
      React.createElement(Chart, { width: 500, height: 300 },
        React.createElement(Line, {
          data,
          x: (d: typeof data[0]) => d.x,
          y: (d: typeof data[0]) => d.y,
        }),
      ),
    )
    expect(html).toContain('<path')
    expect(html).toContain('d="M')
  })

  it('applies stroke color', () => {
    const html = renderToString(
      React.createElement(Chart, { width: 500, height: 300 },
        React.createElement(Line, {
          data,
          x: (d: typeof data[0]) => d.x,
          y: (d: typeof data[0]) => d.y,
          stroke: 'red',
        }),
      ),
    )
    expect(html).toContain('red')
  })
})

describe('Circles', () => {
  const data = [
    { x: 10, y: 20 },
    { x: 30, y: 40 },
  ]

  it('renders circle elements', () => {
    const html = renderToString(
      React.createElement(Chart, { width: 500, height: 300 },
        React.createElement(Circles, {
          data,
          cx: (d: typeof data[0]) => d.x,
          cy: (d: typeof data[0]) => d.y,
        }),
      ),
    )
    const circleCount = (html.match(/<circle/g) || []).length
    expect(circleCount).toBe(2)
  })

  it('applies radius', () => {
    const html = renderToString(
      React.createElement(Chart, { width: 500, height: 300 },
        React.createElement(Circles, {
          data,
          cx: (d: typeof data[0]) => d.x,
          cy: (d: typeof data[0]) => d.y,
          r: 8,
        }),
      ),
    )
    expect(html).toContain('r="8"')
  })
})

describe('XAxis', () => {
  it('renders tick marks', () => {
    const html = renderToString(
      React.createElement(Chart, { width: 500, height: 300 },
        React.createElement(XAxis, {
          ticks: [0, 25, 50, 75, 100],
          scale: (v: number) => v * 4,
          height: 260,
        }),
      ),
    )
    expect(html).toContain('<text')
    expect(html).toContain('<line')
  })
})

describe('YAxis', () => {
  it('renders tick marks', () => {
    const html = renderToString(
      React.createElement(Chart, { width: 500, height: 300 },
        React.createElement(YAxis, {
          ticks: [0, 50, 100],
          scale: (v: number) => 260 - v * 2.6,
        }),
      ),
    )
    expect(html).toContain('<text')
    expect(html).toContain('<line')
  })
})

describe('Gradient', () => {
  it('renders a linearGradient element', () => {
    const html = renderToString(
      React.createElement(Chart, { width: 500, height: 300 },
        React.createElement(Gradient, {
          id: 'myGradient',
          from: '#ff0000',
          to: '#0000ff',
        }),
      ),
    )
    expect(html).toContain('linearGradient')
    expect(html).toContain('myGradient')
    expect(html).toContain('#ff0000')
    expect(html).toContain('#0000ff')
  })
})

describe('Histogram', () => {
  it('renders a complete histogram with axes', () => {
    const data = [1, 2, 2, 3, 3, 3, 4, 4, 5, 6, 7, 8, 9, 10]
    const html = renderToString(
      React.createElement(Histogram, { data, width: 500, height: 300, bins: 5 }),
    )
    expect(html).toContain('<svg')
    expect(html).toContain('<rect')
    expect(html).toContain('<text')
  })
})

describe('ScatterPlot', () => {
  it('renders circles for data points', () => {
    const data = [
      { x: 1, y: 2 },
      { x: 3, y: 4 },
      { x: 5, y: 6 },
    ]
    const html = renderToString(
      React.createElement(ScatterPlot, {
        data,
        x: (d: typeof data[0]) => d.x,
        y: (d: typeof data[0]) => d.y,
        width: 500,
        height: 300,
      }),
    )
    expect(html).toContain('<svg')
    expect(html).toContain('<circle')
  })
})

describe('PieChart', () => {
  it('renders arc paths for data slices', () => {
    const data = [
      { label: 'A', value: 30 },
      { label: 'B', value: 70 },
    ]
    const html = renderToString(
      React.createElement(PieChart, {
        data,
        value: (d: typeof data[0]) => d.value,
        width: 300,
        height: 300,
      }),
    )
    expect(html).toContain('<svg')
    expect(html).toContain('<path')
  })

  it('renders one path per data slice', () => {
    const data = [
      { label: 'A', value: 10 },
      { label: 'B', value: 20 },
      { label: 'C', value: 30 },
    ]
    const html = renderToString(
      React.createElement(PieChart, {
        data,
        value: (d: typeof data[0]) => d.value,
        width: 300,
        height: 300,
      }),
    )
    const pathCount = (html.match(/<path/g) || []).length
    expect(pathCount).toBe(3)
  })
})

describe('Looks and edge cases', () => {
  const inChart = (child: React.ReactNode) => renderToString(<Chart width={500} height={300}>{child}</Chart>)
  const point = [{ x: 3, y: 7 }]

  it('uses the first chart colour of the theme unless it is given one', () => {
    expect(inChart(<Bars data={[1]} x={String} y={(d) => d} />)).toContain('fill="hsl(var(--chart-1))"')
    expect(inChart(<Line data={point} x={(d) => d.x} y={(d) => d.y} />)).toContain('stroke="hsl(var(--chart-1))"')
    expect(inChart(<Circles data={point} cx={(d) => d.x} cy={(d) => d.y} />)).toContain('fill="hsl(var(--chart-1))"')
    expect(renderToString(<Histogram data={[1, 2]} />)).toContain('fill="hsl(var(--chart-1))"')
    expect(renderToString(<ScatterPlot data={point} x={(d) => d.x} y={(d) => d.y} />)).toContain('fill="hsl(var(--chart-1))"')
    expect(renderToString(<PieChart data={[1, 2]} value={(d) => d} />)).toContain('fill="hsl(var(--chart-2))"')
  })

  it('shrinks with its container and keeps its shape', () => {
    const html = inChart(null)
    expect(html).toContain('viewBox="0 0 500 300"')
    expect(html).toContain('max-w-full')
  })

  it('is one image to a screen reader once it has a name', () => {
    expect(renderToString(<Chart aria-label="Revenue by month" />)).toMatch(/role="img".*aria-label="Revenue by month"/)
    expect(renderToString(<PieChart data={[1]} value={(d) => d} aria-label="Visits" />)).toContain('role="img"')
    expect(renderToString(<Chart />)).not.toContain('role=')
  })

  it('rounds the free end of a bar, which is below for a negative one', () => {
    const html = inChart(<Bars data={[3, -2]} x={String} y={(d) => d} />)
    expect(html).toContain('[clip-path:inset(0_round_var(--rfr-charts-bar-radius')
    expect(html).toContain('[clip-path:inset(0_round_0_0_var(--rfr-charts-bar-radius')
  })

  it('lets a brand set the thickness of a line, and a prop decide', () => {
    expect(inChart(<Line data={point} x={(d) => d.x} y={(d) => d.y} />)).toContain('--rfr-charts-line-width')
    const own = inChart(<Line data={point} x={(d) => d.x} y={(d) => d.y} strokeWidth={5} />)
    expect(own).toContain('stroke-width="5"')
    expect(own).not.toContain('--rfr-charts-line-width')
  })

  it('draws every series on the domain it is given, not each on its own', () => {
    const half = (min: number) => [{ x: 0, y: min }, { x: 1, y: 50 }]
    const heights = (html: string) => [...html.matchAll(/ cy="([\d.]+)"/g)].map((match) => Number(match[1]))
    const drawn = (min: number, yDomain?: [number, number]) =>
      heights(inChart(<Circles data={half(min)} cx={(d) => d.x} cy={(d) => d.y} yDomain={yDomain} />))
    // Chart height 300 less the margins leaves 220.
    expect(drawn(0)).toEqual([220, 0])
    expect(drawn(0, [0, 100])).toEqual([220, 110])
    expect(drawn(25, [0, 100])).toEqual([165, 110])
    expect(inChart(<Line data={half(0)} x={(d) => d.x} y={(d) => d.y} yDomain={[0, 100]} />)).toMatch(/ d="M ?0[ ,]220 ?L ?395[ ,]110"/)
    expect(inChart(<Bars data={[50]} x={String} y={(d) => d} yDomain={[0, 100]} />)).toContain('height="110"')
  })

  it('starts and ends a line across the plot where it is told to', () => {
    const data = [{ x: 1, y: 0 }, { x: 3, y: 50 }]
    // Chart width 500 less the margins leaves 395.
    expect(inChart(<Line data={data} x={(d) => d.x} y={(d) => d.y} xDomain={[0, 4]} />)).toContain(' d="M98.75,220L296.25,0"')
    const circles = inChart(<Circles data={data} cx={(d) => d.x} cy={(d) => d.y} xDomain={[0, 4]} />)
    expect([...circles.matchAll(/ cx="([\d.]+)"/g)].map((match) => match[1])).toEqual(['98.75', '296.25'])
  })

  it('washes the area between a line and zero in the colour of the line', () => {
    const data = [{ x: 0, y: -50 }, { x: 1, y: 150 }]
    const drawn = (area?: boolean) =>
      inChart(<Line data={data} x={(d) => d.x} y={(d) => d.y} stroke="teal" className="own" area={area} />)
    expect(drawn()).not.toContain('linearGradient')
    const html = drawn(true)
    // Zero is three quarters down a plot of 220.
    expect(html).toContain('d="M0,220L395,0L395,165L0,165Z"')
    expect(html.match(/ offset="\d+%"/g)).toEqual([' offset="0%"', ' offset="75%"', ' offset="100%"'])
    expect(html.match(/stop-color="teal"/g)).toHaveLength(3)
    expect(html.match(/--rfr-charts-area-opacity/g)).toHaveLength(2)
    expect(html.match(/stop-opacity="0"/g)).toHaveLength(1)
    const [, id] = /<linearGradient id="([^":]+)"/.exec(html)!
    expect(html).toContain(`fill="url(#${id})"`)
    // The line is over its wash, and the class is on the line.
    expect(html).toMatch(/fill="url\(#.*<path class="[^"]*\bown"[^>]* stroke="teal"/)
    expect(html.match(/\bown"/g)).toHaveLength(1)
  })

  it('leaves the room between bars that it is given', () => {
    const html = inChart(<Bars data={Array(12).fill(1)} x={String} y={(d) => d} barSpacing={6} />)
    const [first, second] = [...html.matchAll(/ x="([\d.]+)"[^>]*? width="([\d.]+)"/g)].map(([, x, width]) => ({ x: Number(x), width: Number(width) }))
    expect(first.width).toBeCloseTo((395 - 11 * 6) / 12)
    expect(second.x - first.x - first.width).toBeCloseTo(6)
  })

  it('gives a mark its own colour, and that of the theme where it has none', () => {
    const data = [{ x: 1, y: 2, color: 'teal' }, { x: 3, y: 4, color: undefined }]
    const fills = (html: string) => [...html.matchAll(/ fill="([^"]*)"/g)].map((match) => match[1])
    const expected = ['teal', 'hsl(var(--chart-1))']
    expect(fills(inChart(<Bars data={data} x={(d) => String(d.x)} y={(d) => d.y} fill={(d) => d.color} />))).toEqual(expected)
    expect(fills(inChart(<Circles data={data} cx={(d) => d.x} cy={(d) => d.y} fill={(d) => d.color} />))).toEqual(expected)
    expect(fills(renderToString(<ScatterPlot data={data} x={(d) => d.x} y={(d) => d.y} fill={(d) => d.color} />))).toEqual(expected)
    const byPlace = <Circles data={data} cx={(d) => d.x} cy={(d) => d.y} fill={(_, index) => ['teal', 'navy'][index]} />
    expect(fills(inChart(byPlace))).toEqual(['teal', 'navy'])
  })

  it('draws gridlines for a tick size below zero, with the text outside the plot', () => {
    const x = renderToString(<svg><XAxis ticks={['A']} scale={() => 0} height={100} tickSize={-100} /></svg>)
    expect(x).toContain('y2="-100"')
    expect(x).toContain('--rfr-charts-grid-border')
    expect(x).toContain('y="6"')
    const y = renderToString(<svg><YAxis ticks={[1]} scale={() => 0} tickSize={-300} /></svg>)
    expect(y).toContain('x2="300"')
    expect(y).toContain('x="-6"')
  })

  it('draws charts without data', () => {
    for (const html of [
      inChart(<Bars data={[]} x={String} y={Number} />),
      inChart(<Bars data={[]} x={String} y={Number} barSpacing={8} />),
      inChart(<Line data={[]} x={Number} y={Number} />),
      inChart(<Line data={[]} x={Number} y={Number} area />),
      renderToString(<Histogram data={[]} />),
      renderToString(<ScatterPlot data={[]} x={Number} y={Number} />),
      renderToString(<PieChart data={[]} value={Number} />),
      renderToString(<PieChart data={[]} value={Number} holeRadius={60} />),
    ]) {
      expect(html).toContain('<svg')
      expect(html).not.toMatch(/NaN|Infinity/)
    }
  })

  it('shows a muted disc instead of a pie with nothing in it', () => {
    expect(renderToString(<PieChart data={[0, 0]} value={(d) => d} />)).toContain('--rfr-charts-empty-bg')
    expect(renderToString(<PieChart data={[1]} value={(d) => d} />)).not.toContain('--rfr-charts-empty-bg')
  })

  it('makes a ring of a pie, also of one with nothing in it', () => {
    const arcs = (data: number[], holeRadius?: number) =>
      renderToString(<PieChart data={data} value={(d) => d} holeRadius={holeRadius} />).match(/A[\d.]+,/g)
    // The pie has a radius of 140px.
    expect(arcs([1])).toEqual(['A140,', 'A140,'])
    expect(arcs([1], 60)).toEqual(['A140,', 'A140,', 'A60,', 'A60,'])
    expect(arcs([], 60)).toEqual(['A140,', 'A140,', 'A60,', 'A60,'])
    expect(arcs([1, 2], 140)).toBeNull()
  })
})
