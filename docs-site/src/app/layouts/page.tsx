import type { Metadata } from 'next'
import { LayoutGallery } from '@/components/layouts/gallery'

export const metadata: Metadata = {
  title: 'Layouts · Refraction UI',
  description: 'Whole screens to copy, live in the theme you choose, and the rules for arranging a product with them.',
}

export default function LayoutsPage() {
  return <LayoutGallery />
}
