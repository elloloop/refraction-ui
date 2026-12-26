'use client'

import * as React from 'react'
import { Badge } from '@refraction-ui/react-badge'
import { Field } from '@refraction-ui/react-field'
import { Input } from '@refraction-ui/react-input'
import { Switch } from '@refraction-ui/react-switch'
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@refraction-ui/react-tabs'

const notifications = [
  { label: 'Email', desc: 'About activity on your account' },
  { label: 'Push', desc: 'On the devices where you are signed in' },
  { label: 'Weekly digest', desc: 'What happened, every Monday' },
]

function Heading({ title, children }: { title: string; children: string }) {
  return (
    <div className="space-y-1">
      <h3 className="text-base font-semibold text-foreground">{title}</h3>
      <p className="text-sm text-muted-foreground">{children}</p>
    </div>
  )
}

const sections = [
  { value: 'profile', name: 'Profile', text: 'Your picture, your name and what others see of you.' },
  { value: 'security', name: 'Security', text: 'Your password, and the devices where you are signed in.' },
  { value: 'members', name: 'Members', text: 'Who is in the team, and what each of them may do.' },
  { value: 'invoices', name: 'Invoices', text: 'Only the owner of the team sees these.', disabled: true },
]

export function VerticalTabsExample() {
  return (
    <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 sm:p-8">
      <Tabs defaultValue="security" orientation="vertical" className="flex items-start gap-6 sm:gap-8">
        <TabsList className="shrink-0">
          {sections.map(({ value, name, disabled }) => (
            <TabsTrigger key={value} value={value} disabled={disabled}>
              {name}
            </TabsTrigger>
          ))}
        </TabsList>
        {sections.map(({ value, name, text }) => (
          <TabsContent key={value} value={value} className="min-w-0 pt-1">
            <Heading title={name}>{text}</Heading>
          </TabsContent>
        ))}
      </Tabs>
    </div>
  )
}

export function TabsExample({ initial = 'account' }: { initial?: 'account' | 'notifications' | 'billing' }) {
  const [on, setOn] = React.useState<Record<string, boolean>>({ Email: true, 'Weekly digest': true })
  return (
    <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 sm:p-8">
      <Tabs defaultValue={initial} className="w-full">
        <TabsList>
          <TabsTrigger value="account">Account</TabsTrigger>
          <TabsTrigger value="notifications">Notifications</TabsTrigger>
          <TabsTrigger value="billing">Billing</TabsTrigger>
        </TabsList>

        <TabsContent value="account" className="mt-6 max-w-lg space-y-6">
          <Heading title="Account">Your name and how to reach you.</Heading>
          <div className="space-y-4">
            <Field label="Display name">
              <Input defaultValue="Jane Cooper" />
            </Field>
            <Field label="Email">
              <Input type="email" defaultValue="jane@example.com" />
            </Field>
          </div>
        </TabsContent>

        <TabsContent value="notifications" className="mt-6 max-w-lg space-y-6">
          <Heading title="Notifications">Choose what you want to hear about.</Heading>
          <div className="divide-y divide-border">
            {notifications.map((item) => (
              <div key={item.label} className="flex items-center justify-between gap-6 py-3 first:pt-0 last:pb-0">
                <div className="space-y-0.5">
                  <div className="text-sm font-medium text-foreground">{item.label}</div>
                  <div className="text-sm text-muted-foreground">{item.desc}</div>
                </div>
                <Switch
                  checked={on[item.label] ?? false}
                  onCheckedChange={(checked) => setOn({ ...on, [item.label]: checked })}
                  aria-label={item.label}
                />
              </div>
            ))}
          </div>
        </TabsContent>

        <TabsContent value="billing" className="mt-6 max-w-lg space-y-6">
          <Heading title="Billing">Your plan and how you pay for it.</Heading>
          <div className="divide-y divide-border">
            <div className="flex items-center justify-between gap-6 pb-4">
              <div className="space-y-0.5">
                <div className="text-sm font-medium text-foreground">Pro</div>
                <div className="text-sm text-muted-foreground">$29 a month</div>
              </div>
              <Badge variant="success">Active</Badge>
            </div>
            <div className="flex items-center justify-between gap-6 pt-4">
              <div className="space-y-0.5">
                <div className="text-sm font-medium text-foreground">Card ending in 4242</div>
                <div className="text-sm text-muted-foreground">Expires 12/2027</div>
              </div>
              <span className="text-sm text-muted-foreground">Default</span>
            </div>
          </div>
        </TabsContent>
      </Tabs>
    </div>
  )
}
