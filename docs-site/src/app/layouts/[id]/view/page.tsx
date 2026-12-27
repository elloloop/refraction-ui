import type { Metadata } from 'next'
import { ScreenView } from '@/components/layouts/screen-view'
import { layouts } from '../../guides'

interface Props {
  params: Promise<{ id: string }>
}

export const dynamicParams = false

export const generateStaticParams = () => layouts.map(({ id }) => ({ id }))

const layoutOf = async ({ params }: Props) => {
  const { id } = await params
  return layouts.find((layout) => layout.id === id)!
}

export async function generateMetadata(props: Props): Promise<Metadata> {
  const { title } = await layoutOf(props)
  // The page of the guide is the one to find.
  return { title: `${title} · Refraction UI`, robots: { index: false } }
}

/**
 * Runs before the first paint. The page is written in its ready state, and one
 * that is asked for in another state would show that for a moment. The screen
 * shows the page again when it is drawn.
 */
const hideUntilDrawn = `if (new URLSearchParams(location.search).has('state')) document.documentElement.style.visibility = 'hidden'`

/** The screen of a layout and nothing around it. */
export default async function ScreenPage(props: Props) {
  const { id, states } = await layoutOf(props)
  return (
    <>
      <script dangerouslySetInnerHTML={{ __html: hideUntilDrawn }} />
      <ScreenView id={id} states={states} />
    </>
  )
}
