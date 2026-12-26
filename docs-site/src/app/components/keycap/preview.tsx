import type * as React from 'react'
import { Keycap } from '@refraction-ui/react-keycap'

const lit = ['K', 'Cmd']

function Row({ keys, className = '', children }: { keys: string; className?: string; children?: React.ReactNode }) {
  return (
    <div className={`flex gap-1.5 ${className}`}>
      {[...keys].map((key) => (
        <Keycap key={key} size="lg" legend={key} minWidth="2.375rem" highlighted={lit.includes(key)} />
      ))}
      {children}
    </div>
  )
}

/** What the components page shows for Keycap: most of a keyboard, with one shortcut held down. */
export default function Preview() {
  return (
    <div className="flex flex-col gap-1.5" style={{ '--rfr-keycap-height-lg': '2.375rem' } as React.CSSProperties}>
      <Row keys="QWERTYUIOP" className="hidden @md:flex" />
      <Row keys="YUIOP" className="ps-10 @md:hidden" />
      <Row keys="ASDFGHJKL" className="hidden ps-3 @md:flex" />
      <Row keys="GHJKL" className="ps-5 @md:hidden" />
      <Row keys="ZXCVBNM" className="hidden ps-8 @md:flex" />
      <div className="flex gap-1.5">
        <Keycap size="lg" legend="Option" platform="mac" minWidth="4.5rem" />
        <Keycap size="lg" legend="Cmd" platform="mac" minWidth="4.5rem" highlighted />
        <Keycap size="lg" legend=" " semanticLabel="Space" className="flex-1" />
      </div>
    </div>
  )
}
