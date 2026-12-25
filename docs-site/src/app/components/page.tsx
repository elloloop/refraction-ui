import type { Metadata } from 'next'
import { Gallery } from '@/components/gallery/gallery'

export const metadata: Metadata = {
  title: 'Components · Refraction UI',
  description: 'Every Refraction component, live, in the theme you choose.',
}

export default function ComponentsPage() {
  return <Gallery />
}
