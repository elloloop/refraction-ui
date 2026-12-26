import type { ReactNode } from 'react'
import type { SketchKind } from '@/app/components/catalog'

const line = 'hsl(var(--foreground) / 0.16)'
const strong = 'hsl(var(--foreground) / 0.55)'
const edge = 'hsl(var(--border))'
const surface = 'hsl(var(--card))'
const accent = 'hsl(var(--primary))'
const wash = 'hsl(var(--primary) / 0.16)'

type Box = [x: number, y: number, width: number, height: number]

/** A surface with an outline. */
const Panel = ({ at: [x, y, width, height], r = 6, fill = surface }: { at: Box; r?: number; fill?: string }) => (
  <rect x={x + 0.5} y={y + 0.5} width={width} height={height} rx={r} fill={fill} stroke={edge} />
)

const Fill = ({ at: [x, y, width, height], r, fill = line }: { at: Box; r?: number; fill?: string }) => (
  <rect x={x} y={y} width={width} height={height} rx={r ?? Math.min(width, height) / 2} fill={fill} />
)

const Dot = ({ x, y, r = 6, fill = line }: { x: number; y: number; r?: number; fill?: string }) => (
  <circle cx={x} cy={y} r={r} fill={fill} />
)

const Stroke = ({ d, stroke = strong, width = 1.75 }: { d: string; stroke?: string; width?: number }) => (
  <path d={d} fill="none" stroke={stroke} strokeWidth={width} strokeLinecap="round" strokeLinejoin="round" />
)

const each = (count: number, draw: (i: number) => ReactNode) =>
  Array.from({ length: count }, (_, i) => <g key={i}>{draw(i)}</g>)

const drawings: Record<SketchKind, ReactNode> = {
  audio: each(27, (i) => {
    // Rounded, because servers and browsers differ in the last digits of a sine.
    const height = 2 * Math.round(3 + Math.abs(Math.sin(i * 0.9) + Math.sin(i * 0.37)) * 11)
    return <Fill at={[28 + i * 7, 65 - height / 2, 3, height]} fill={i < 11 ? accent : line} />
  }),
  badge: (
    <>
      <Panel at={[42, 53, 62, 24]} r={12} fill={wash} />
      <Dot x={56} y={65} r={3} fill={accent} />
      <Fill at={[65, 63, 28, 4]} fill={accent} />
      <Panel at={[114, 53, 46, 24]} r={12} />
      <Fill at={[126, 63, 23, 4]} fill={strong} />
      <Panel at={[170, 53, 30, 24]} r={12} />
      <Fill at={[180, 63, 11, 4]} />
    </>
  ),
  board: each(3, (i) => (
    <>
      <Panel at={[24 + i * 66, 20, 60, 92]} fill="hsl(var(--muted))" />
      <Fill at={[32 + i * 66, 28, 22, 4]} fill={strong} />
      {each(3 - i, (j) => (
        <>
          <Panel at={[30 + i * 66, 39 + j * 24, 48, 19]} r={4} />
          <Fill at={[36 + i * 66, 46 + j * 24, 28, 4]} fill={i === 0 && j === 0 ? accent : line} />
        </>
      ))}
    </>
  )),
  button: (
    <>
      <Panel at={[48, 49, 62, 32]} r={8} />
      <Fill at={[64, 63, 30, 4]} fill={strong} />
      <Fill at={[120, 49, 74, 32]} r={8} fill={accent} />
      <Fill at={[137, 63, 40, 4]} fill="hsl(var(--primary-foreground))" />
    </>
  ),
  calendar: (
    <>
      <Panel at={[62, 10, 116, 110]} r={8} />
      <Fill at={[74, 21, 34, 5]} fill={strong} />
      <Stroke d="m152 20-3 3.5 3 3.5M163 20l3 3.5-3 3.5" />
      {each(35, (i) => {
        const [x, y] = [80 + (i % 7) * 13.3, 42 + Math.floor(i / 7) * 15]
        return i === 17 ? <Dot x={x} y={y} r={6.5} fill={accent} /> : <Dot x={x} y={y} r={2} />
      })}
    </>
  ),
  call: (
    <>
      {each(4, (i) => (
        <>
          <Panel at={[44 + (i % 2) * 78, 10 + Math.floor(i / 2) * 44, 74, 40]} r={6} fill={i === 1 ? wash : surface} />
          <Dot x={81 + (i % 2) * 78} y={30 + Math.floor(i / 2) * 44} r={8} fill={i === 1 ? accent : line} />
        </>
      ))}
      {each(4, (i) => (
        <Dot x={90 + i * 20} y={112} r={7} fill={i === 3 ? 'hsl(var(--destructive))' : line} />
      ))}
    </>
  ),
  canvas: (
    <>
      <Stroke d="M84 40c26 0 16 24 42 24M84 92c26 0 16-28 42-28M170 64h20" stroke={accent} width={1.5} />
      <Panel at={[34, 26, 50, 28]} />
      <Fill at={[44, 38, 28, 4]} />
      <Panel at={[34, 78, 50, 28]} />
      <Fill at={[44, 90, 20, 4]} />
      <Panel at={[126, 48, 58, 32]} />
      <Fill at={[136, 62, 34, 4]} fill={strong} />
      <Dot x={84.5} y={40} r={3} fill={accent} />
      <Dot x={84.5} y={92} r={3} fill={accent} />
      <Dot x={126.5} y={64} r={3} fill={accent} />
      <Dot x={200} y={64} r={8} fill={wash} />
    </>
  ),
  card: (
    <>
      <Panel at={[60, 14, 120, 102]} r={9} />
      <Fill at={[74, 28, 52, 6]} fill={strong} />
      <Fill at={[74, 44, 92, 4]} />
      <Fill at={[74, 54, 78, 4]} />
      <Fill at={[74, 64, 86, 4]} />
      <Fill at={[74, 86, 40, 18]} r={5} fill={accent} />
      <Fill at={[122, 93, 24, 4]} />
    </>
  ),
  chart: (
    <>
      {each(4, (i) => (
        <Stroke d={`M36 ${26 + i * 26}H204`} stroke={edge} width={1} />
      ))}
      {[34, 52, 44, 66, 58, 78].map((height, i) => (
        <Fill key={i} at={[46 + i * 26, 104 - height, 16, height]} r={3} fill={i === 5 ? accent : wash} />
      ))}
    </>
  ),
  choice: each(3, (i) => (
    <>
      <Panel at={[66, 28 + i * 27, 18, 18]} r={5} fill={i === 1 ? surface : accent} />
      {i !== 1 && <Stroke d={`m71 ${37.5 + i * 27} 3.2 3.2 5.3-6`} stroke="hsl(var(--primary-foreground))" />}
      <Fill at={[96, 35 + i * 27, [70, 52, 62][i], 4.5]} fill={i === 1 ? line : strong} />
    </>
  )),
  code: (
    <>
      <Panel at={[34, 14, 172, 102]} r={8} />
      <Stroke d="M34 34H206" stroke={edge} width={1} />
      <Fill at={[46, 22, 34, 4]} fill={strong} />
      {[
        [0, 26, 40],
        [12, 18, 58],
        [12, 34, 26],
        [24, 22, 44],
        [0, 14, 0],
      ].map(([indent, first, second], i) => (
        <g key={i}>
          <Fill at={[46 + indent, 46 + i * 13, first, 4]} fill={accent} />
          {second > 0 && <Fill at={[52 + indent + first, 46 + i * 13, second, 4]} />}
        </g>
      ))}
    </>
  ),
  dialog: (
    <>
      <Fill at={[30, 8, 180, 114]} r={8} fill="hsl(var(--foreground) / 0.07)" />
      <Panel at={[58, 28, 124, 74]} r={8} />
      <Fill at={[70, 40, 56, 6]} fill={strong} />
      <Fill at={[70, 54, 92, 4]} />
      <Fill at={[70, 63, 70, 4]} />
      <Panel at={[106, 78, 28, 15]} r={4} />
      <Fill at={[140, 78, 31, 16]} r={4} fill={accent} />
    </>
  ),
  field: (
    <>
      <Fill at={[52, 36, 36, 5]} fill={strong} />
      <Panel at={[52, 48, 136, 32]} r={7} />
      <Fill at={[64, 62, 58, 4]} />
      <Fill at={[127, 56, 1.5, 16]} fill={accent} />
      <Fill at={[52, 90, 82, 4]} />
    </>
  ),
  gauge: (
    <>
      <Stroke d="M80 92a42 42 0 1 1 80 0" stroke={line} width={9} />
      <Stroke d="M80 92a42 42 0 0 1 58-53" stroke={accent} width={9} />
      <Fill at={[106, 72, 28, 8]} fill={strong} />
      <Fill at={[100, 88, 40, 4]} />
    </>
  ),
  list: each(4, (i) => (
    <>
      <Panel at={[48, 12 + i * 27, 144, 23]} r={6} fill={i === 1 ? wash : surface} />
      <Dot x={62} y={24 + i * 27} r={5} fill={i === 1 ? accent : line} />
      <Fill at={[76, 21.5 + i * 27, [66, 84, 54, 74][i], 4.5]} fill={i === 1 ? accent : line} />
    </>
  )),
  media: (
    <>
      <Panel at={[42, 14, 156, 102]} r={9} fill={wash} />
      <path d="M42 98l40-34 26 22 34-40 56 48v13a9 9 0 0 1-9 9H51a9 9 0 0 1-9-9z" fill={accent} opacity=".35" />
      <Dot x={78} y={42} r={9} fill={surface} />
    </>
  ),
  menu: (
    <>
      <Panel at={[70, 10, 100, 110]} r={8} />
      <Fill at={[75, 39, 91, 22]} r={5} fill={wash} />
      {each(4, (i) => (
        <>
          <Fill
            at={[84, 24 + i * 24 - (i > 2 ? -5 : 0), [44, 52, 36, 40][i], 4.5]}
            fill={i === 1 ? accent : i === 3 ? 'hsl(var(--destructive))' : line}
          />
          <Fill at={[150, 24 + i * 24 - (i > 2 ? -5 : 0), 8, 4.5]} />
        </>
      ))}
      <Stroke d="M71 90H170" stroke={edge} width={1} />
    </>
  ),
  message: (
    <>
      <Dot x={48} y={42} r={9} />
      <Fill at={[64, 22, 96, 34]} r={10} fill="hsl(var(--foreground) / 0.08)" />
      <Fill at={[76, 33, 70, 4]} fill={strong} />
      <Fill at={[76, 42, 48, 4]} fill={strong} />
      <Fill at={[102, 68, 102, 34]} r={10} fill={accent} />
      <Fill at={[114, 79, 76, 4]} fill="hsl(var(--primary-foreground))" />
      <Fill at={[114, 88, 52, 4]} fill="hsl(var(--primary-foreground))" />
    </>
  ),
  nav: (
    <>
      <Panel at={[26, 47, 188, 36]} r={8} />
      <Dot x={44} y={65} r={6} fill={accent} />
      {each(3, (i) => (
        <Fill at={[62 + i * 34, 63, 24, 4]} fill={i === 0 ? strong : line} />
      ))}
      <Fill at={[176, 57, 28, 16]} r={5} fill={wash} />
    </>
  ),
  note: (
    <>
      <Panel at={[40, 34, 160, 62]} r={8} fill={wash} />
      <Dot x={60} y={54} r={7} fill={accent} />
      <Fill at={[76, 50, 64, 5]} fill={strong} />
      <Fill at={[76, 64, 108, 4]} />
      <Fill at={[76, 74, 84, 4]} />
    </>
  ),
  people: (
    <>
      {each(4, (i) => (
        <circle
          cx={78 + i * 28}
          cy={65}
          r={19}
          fill={`hsl(var(--chart-${i + 1}) / 0.35)`}
          stroke="hsl(var(--background))"
          strokeWidth="3"
        />
      ))}
      {each(4, (i) => (
        <Dot x={78 + i * 28} y={60} r={5} fill={`hsl(var(--chart-${i + 1}))`} />
      ))}
    </>
  ),
  picker: (
    <>
      <Panel at={[56, 14, 128, 28]} r={7} />
      <Fill at={[68, 26, 54, 4]} fill={strong} />
      <Stroke d="m164 26 4 4 4-4" />
      <Panel at={[56, 48, 128, 70]} r={8} />
      <Fill at={[61, 53, 119, 19]} r={5} fill={wash} />
      {each(3, (i) => (
        <Fill at={[70, 61 + i * 20, [58, 44, 66][i], 4]} fill={i === 0 ? accent : line} />
      ))}
      <Stroke d="m164 62 3 3 5-6" stroke={accent} />
    </>
  ),
  shell: (
    <>
      <Panel at={[28, 10, 184, 110]} r={8} />
      <Stroke d="M74 10v110M74 32h138" stroke={edge} width={1} />
      {each(4, (i) => (
        <Fill at={[38, 24 + i * 15, [26, 20, 24, 18][i], 4]} fill={i === 1 ? accent : line} />
      ))}
      <Fill at={[86, 19, 40, 4]} fill={strong} />
      <Panel at={[86, 44, 54, 32]} r={5} />
      <Panel at={[147, 44, 54, 32]} r={5} />
      <Panel at={[86, 83, 115, 26]} r={5} />
    </>
  ),
  steps: (
    <>
      <Stroke d="M62 58H120" stroke={accent} />
      <Stroke d="M120 58h58" stroke={line} />
      <Dot x={62} y={58} r={11} fill={accent} />
      <Stroke d="m57.5 58.5 3 3 5.5-6.5" stroke="hsl(var(--primary-foreground))" />
      <circle cx={120} cy={58} r={11} fill={surface} stroke={accent} strokeWidth="2" />
      <Dot x={120} y={58} r={4} fill={accent} />
      <Panel at={[167, 47, 22, 22]} r={11} />
      {each(3, (i) => (
        <Fill at={[46 + i * 58, 82, 32, 4]} fill={i === 1 ? strong : line} />
      ))}
    </>
  ),
  table: (
    <>
      <Panel at={[32, 16, 176, 98]} r={8} />
      <Fill at={[44, 26, 28, 4]} fill={strong} />
      <Fill at={[112, 26, 22, 4]} fill={strong} />
      <Fill at={[172, 26, 24, 4]} fill={strong} />
      {each(3, (i) => (
        <>
          <Stroke d={`M32 ${41 + i * 24}H208`} stroke={edge} width={1} />
          <Fill at={[44, 51 + i * 24, [48, 38, 52][i], 4]} />
          <Fill at={[112, 48 + i * 24, 30, 10]} fill={i === 1 ? wash : line} />
          <Fill at={[180, 51 + i * 24, 16, 4]} />
        </>
      ))}
    </>
  ),
  text: (
    <>
      <Fill at={[48, 26, 92, 9]} fill={strong} />
      {[144, 132, 140, 96].map((width, i) => (
        <Fill key={i} at={[48, 50 + i * 14, width, 5]} fill={i === 1 ? wash : line} />
      ))}
      <Fill at={[84, 64, 42, 5]} fill={accent} />
    </>
  ),
  toast: (
    <>
      <Panel at={[42, 28, 156, 32]} r={8} />
      <Dot x={58} y={44} r={6} fill="hsl(var(--success))" />
      <Fill at={[72, 42, 78, 4.5]} fill={strong} />
      <Panel at={[42, 68, 156, 32]} r={8} />
      <Dot x={58} y={84} r={6} fill={accent} />
      <Fill at={[72, 82, 56, 4.5]} fill={strong} />
      <Fill at={[166, 82, 22, 4.5]} fill={accent} />
    </>
  ),
  tooltip: (
    <>
      <Fill at={[72, 32, 96, 28]} r={7} fill="hsl(var(--foreground))" />
      <path d="M114 60h12l-6 6z" fill="hsl(var(--foreground))" />
      <Fill at={[88, 44, 64, 4]} fill="hsl(var(--background))" />
      <Panel at={[96, 74, 48, 26]} r={7} />
      <Fill at={[108, 85, 24, 4]} fill={strong} />
    </>
  ),
}

/** The idea of a component in a few lines, for a tile that has no preview yet. */
export function Sketch({ kind, large }: { kind: SketchKind; large?: boolean }) {
  return (
    <svg
      viewBox="0 0 240 130"
      className={`h-auto w-full ${large ? 'max-w-[15rem] lg:max-w-[26rem]' : 'max-w-[15rem]'}`}
      aria-hidden="true"
    >
      {drawings[kind]}
    </svg>
  )
}
