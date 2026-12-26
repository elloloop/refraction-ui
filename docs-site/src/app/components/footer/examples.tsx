'use client'

import { Footer } from '@refraction-ui/react-footer'

interface FooterExamplesProps {
  section: 'basic' | 'icons'
}

export const columns = [
  {
    title: 'Product',
    links: [
      { label: 'Features', href: '#features' },
      { label: 'Pricing', href: '#pricing' },
      { label: 'Changelog', href: '#changelog' },
    ],
  },
  {
    title: 'Resources',
    links: [
      { label: 'Docs', href: '#docs' },
      { label: 'Blog', href: '#blog' },
      { label: 'Support', href: '#support' },
    ],
  },
  {
    title: 'Company',
    links: [
      { label: 'About', href: '#about' },
      { label: 'Careers', href: '#careers' },
      { label: 'Contact', href: '#contact' },
    ],
  },
  {
    title: 'Legal',
    links: [
      { label: 'Privacy', href: '#privacy' },
      { label: 'Terms', href: '#terms' },
      { label: 'Cookies', href: '#cookies' },
    ],
  },
]

export const socialLinks = [
  { label: 'GitHub', href: 'https://github.com' },
  { label: 'YouTube', href: 'https://youtube.com' },
]

function MailIcon() {
  return (
    <svg
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.75"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      <rect x="3" y="5" width="18" height="14" rx="2" />
      <path d="m3.5 7.5 8.5 6 8.5-6" />
    </svg>
  )
}

function FeedIcon() {
  return (
    <svg
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.75"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      <path d="M5 11a8 8 0 0 1 8 8M5 5a14 14 0 0 1 14 14" />
      <circle cx="6" cy="18" r="1" />
    </svg>
  )
}

export const iconLinks = [
  { label: 'Write to us', href: 'mailto:hello@example.com', icon: <MailIcon /> },
  { label: 'News feed', href: '#feed', icon: <FeedIcon /> },
]

export function FooterExamples({ section }: FooterExamplesProps) {
  if (section === 'basic') {
    return (
      <div className="overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border">
        {/* The end of a page, so that the line above the footer has something to divide. */}
        <div className="px-6 py-8">
          <p className="text-lg font-semibold text-foreground">Questions about your order?</p>
          <p className="mt-1 text-sm text-muted-foreground">Write to us. We answer within a day, Monday to Friday.</p>
        </div>
        <Footer
          copyright="© 2026 Acme. All rights reserved."
          columns={columns}
          socialLinks={socialLinks}
          className="[--rfr-footer-padding-x:1.5rem]"
        />
      </div>
    )
  }

  if (section === 'icons') {
    return (
      <div className="overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border">
        <Footer
          copyright="© 2026 Acme"
          socialLinks={iconLinks}
          className="[--rfr-footer-border-width:0px] [--rfr-footer-padding-x:1.5rem] [--rfr-footer-padding-y:1.5rem]"
        />
      </div>
    )
  }

  return null
}
