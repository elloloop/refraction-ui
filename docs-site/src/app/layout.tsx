import type { Metadata } from 'next'
import './globals.css'
import { Providers } from './providers'
import { SiteFrame } from '@/components/conditional-layout'
import { beforeFirstPaint } from '@/lib/before-first-paint'

export const metadata: Metadata = {
  title: 'Refraction UI - Component Documentation',
  description: 'Per-component headless UI library for React and Astro',
}

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <html lang="en" suppressHydrationWarning>
      <head>
        <script dangerouslySetInnerHTML={{ __html: beforeFirstPaint }} />
      </head>
      <body className="min-h-dvh font-sans antialiased">
        <Providers>
          <SiteFrame>{children}</SiteFrame>
        </Providers>
      </body>
    </html>
  )
}
