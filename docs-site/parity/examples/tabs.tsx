import { Tabs, TabsContent, TabsList, TabsTrigger } from '@refraction-ui/react-tabs'
import type { Examples } from '../main'
import { Mail, Plus } from '../icons'

const account = [
  ['account', 'Account', 'Your name and your address.'],
  ['password', 'Password', 'Change your password here.'],
  ['sessions', 'Sessions', 'Where you are signed in.'],
] as const

const team = [
  ['general', 'General', 'The name of the team.'],
  ['members', 'Members', 'Who is in the team.'],
  ['billing', 'Billing', 'What the team pays for.'],
] as const

const many = ['Overview', 'Analytics', 'Reports', 'Notifications', 'Integrations', 'Permissions']

const Sections = ({ sections, orientation }: { sections: typeof account | typeof team; orientation?: 'vertical' }) => (
  <Tabs defaultValue={sections[0][0]} orientation={orientation} className={orientation ? 'flex' : undefined}>
    <TabsList>
      {sections.map(([value, name]) => (
        <TabsTrigger key={value} value={value}>{name}</TabsTrigger>
      ))}
    </TabsList>
    {sections.map(([value, , text]) => (
      <TabsContent key={value} value={value}>{text}</TabsContent>
    ))}
  </Tabs>
)

const examples: Examples = {
  basic: () => <Sections sections={account} />,
  icons: () => (
    <Tabs defaultValue="inbox">
      <TabsList>
        <TabsTrigger value="inbox"><span className="size-4"><Mail /></span>Inbox</TabsTrigger>
        <TabsTrigger value="drafts"><span className="size-4"><Plus /></span>Drafts</TabsTrigger>
        <TabsTrigger value="archive" disabled>Archive</TabsTrigger>
        <TabsTrigger value="sent">Sent</TabsTrigger>
      </TabsList>
      <TabsContent value="inbox">Two new letters.</TabsContent>
      <TabsContent value="drafts">Nothing begun.</TabsContent>
      <TabsContent value="sent">Nothing sent.</TabsContent>
    </Tabs>
  ),
  vertical: () => <Sections sections={team} orientation="vertical" />,
  many: () => (
    <Tabs defaultValue="Overview">
      <TabsList>
        {many.map((name) => (
          <TabsTrigger key={name} value={name}>{name}</TabsTrigger>
        ))}
      </TabsList>
      {many.map((name) => (
        <TabsContent key={name} value={name}>{`The ${name} panel.`}</TabsContent>
      ))}
    </Tabs>
  ),
  rtl: () => (
    <div dir="rtl">
      <Sections sections={account} />
    </div>
  ),
}
export default examples
