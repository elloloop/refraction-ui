import type * as React from 'react';
import type { Meta, StoryObj } from '@storybook/react';
import {
  Sheet,
  SheetTrigger,
  SheetOverlay,
  SheetContent,
  SheetHeader,
  SheetFooter,
  SheetTitle,
  SheetDescription,
  SheetClose,
  sheetContentVariants,
  sheetHandleBarStyles,
  sheetHandleVariants,
  type SheetSide,
} from '@refraction-ui/react-sheet';
import { buttonVariants } from '@refraction-ui/react-button';
import { Input } from '@refraction-ui/react-input';

const meta: Meta<typeof Sheet> = {
  title: 'Overlays/Sheet',
  component: Sheet,
  parameters: {
    layout: 'centered',
  },
  tags: ['autodocs'],
};

export default meta;
type Story = StoryObj<typeof Sheet>;

const field = 'flex flex-col gap-1.5 text-sm font-medium text-foreground';

const Actions = ({ main = 'Save changes' }: { main?: string }) => (
  <SheetFooter>
    <SheetClose className={buttonVariants({ variant: 'outline' })}>Cancel</SheetClose>
    <SheetClose className={buttonVariants()}>{main}</SheetClose>
  </SheetFooter>
);

const Confirm = () => (
  <>
    <SheetHeader>
      <SheetTitle>Delete this project?</SheetTitle>
      <SheetDescription>Its 12 files and all of their comments are removed for everyone.</SheetDescription>
    </SheetHeader>
    <SheetFooter>
      <SheetClose className={buttonVariants({ variant: 'outline' })}>Cancel</SheetClose>
      <SheetClose className={buttonVariants({ variant: 'destructive' })}>Delete project</SheetClose>
    </SheetFooter>
  </>
);

const Form = () => (
  <>
    <SheetHeader>
      <SheetTitle>Edit profile</SheetTitle>
      <SheetDescription>Everyone in the workspace can see this.</SheetDescription>
    </SheetHeader>
    <div className="flex flex-col gap-4">
      <label className={field}>
        Name
        <Input defaultValue="Design team" />
      </label>
      <label className={field}>
        Email
        <Input type="email" placeholder="name@example.com" />
      </label>
    </div>
    <Actions />
  </>
);

export const Default: Story = {
  render: (args) => (
    <Sheet {...args}>
      <SheetTrigger className={buttonVariants({ variant: 'outline' })}>Delete project</SheetTrigger>
      <SheetContent>
        <Confirm />
      </SheetContent>
    </Sheet>
  ),
};

export const Variants: Story = {
  render: () => (
    <div className="flex flex-wrap gap-3">
      {(['top', 'right', 'bottom', 'left'] as const).map((side) => (
        <Sheet key={side} side={side}>
          <SheetTrigger className={buttonVariants({ variant: 'outline' })}>From the {side}</SheetTrigger>
          <SheetContent showDragHandle={side === 'top' || side === 'bottom'}>
            <Form />
          </SheetContent>
        </Sheet>
      ))}
    </div>
  ),
};

/** An open sheet, laid against its edge of the box around it instead of the page. */
function Panel({
  name,
  side,
  className = '',
  handle = false,
  children,
}: {
  name: string;
  side: SheetSide;
  className?: string;
  handle?: boolean;
  children: React.ReactNode;
}) {
  const bar = handle && (
    <div aria-hidden="true" className={sheetHandleVariants({ side })}>
      <span className={sheetHandleBarStyles} />
    </div>
  );
  return (
    <div role="dialog" aria-label={name} className={sheetContentVariants({ side, className: `absolute! ${className}` })}>
      {side !== 'top' && bar}
      {children}
      {side === 'top' && bar}
    </div>
  );
}

/** A small page with a sheet over it. */
function Page({ className, children }: { className: string; children: React.ReactNode }) {
  return (
    <Sheet open modal={false}>
      <div className={`relative overflow-hidden rounded-lg border border-border ${className}`}>
        <div className="absolute inset-0 space-y-3 p-6 text-sm text-foreground" aria-hidden="true">
          <p className="text-lg font-semibold">Projects</p>
          {['Website', 'Handbook', 'Research', 'Launch plan', 'Archive', 'Templates', 'Meetings'].map((name) => (
            <p key={name} className="border-b border-border pb-3">
              {name}
            </p>
          ))}
        </div>
        {children}
      </div>
    </Sheet>
  );
}

/** From each edge, with a form, with long words, longer than its room, and on a narrow page. */
export const Everything: Story = {
  parameters: { layout: 'padded' },
  render: () => (
    <div className="w-full max-w-4xl space-y-8">
      <Page className="h-96">
        <SheetOverlay className="absolute!" />
        <Panel name="From the right" side="right">
          <Form />
        </Panel>
      </Page>

      <Page className="h-72">
        <Panel name="From the left" side="left">
          <SheetHeader>
            <SheetTitle>What changed</SheetTitle>
          </SheetHeader>
          <div className="space-y-3 text-sm">
            {[
              'Files open where you left them.',
              'Search looks inside attachments.',
              'Comments can be resolved in bulk.',
              'Exports keep their page numbers.',
              'Links show who can open them.',
              'Tables sort by any column.',
            ].map((line) => (
              <p key={line}>{line}</p>
            ))}
          </div>
          <Actions main="Got it" />
        </Panel>
      </Page>

      <Page className="h-80">
        <SheetOverlay className="absolute!" />
        <Panel name="From the bottom" side="bottom" handle>
          <SheetHeader>
            <SheetTitle>Move the quarterly planning documents and everything linked from them?</SheetTitle>
            <SheetDescription>
              People who can open them today keep their access until the end of the month. After that they need to be
              added at https://example.com/workspaces/quarterly-planning-documents-and-everything-linked-from-them.
            </SheetDescription>
          </SheetHeader>
          <Actions main="Move documents" />
        </Panel>
      </Page>

      <Page className="h-72">
        <Panel name="From the top" side="top" handle>
          <Confirm />
        </Panel>
      </Page>

      <Page className="h-96 w-72">
        <SheetOverlay className="absolute!" />
        <Panel name="On a narrow page" side="right">
          <Confirm />
        </Panel>
      </Page>
    </div>
  ),
};

/** A brand's own sheet, from custom properties alone. */
export const Branded: Story = {
  parameters: { layout: 'padded' },
  render: () => (
    <div
      className="w-full max-w-4xl"
      style={
        {
          '--rfr-sheet-overlay-bg': 'hsl(var(--primary) / 0.35)',
          '--rfr-sheet-border': 'hsl(var(--primary))',
          '--rfr-sheet-border-width': '4px',
          '--rfr-sheet-radius-side': '2rem',
          '--rfr-sheet-shadow': 'none',
          '--rfr-sheet-width': '22rem',
          '--rfr-sheet-padding-x': '2rem',
          '--rfr-sheet-padding-y': '2rem',
          '--rfr-sheet-gap': '2rem',
          '--rfr-sheet-title-font-size': '1.5rem',
          '--rfr-sheet-title-font-weight': '800',
          '--rfr-sheet-description-fg': 'hsl(var(--popover-foreground))',
          '--rfr-sheet-footer-gap': '1rem',
          '--rfr-button-radius': '9999px',
        } as React.CSSProperties
      }
    >
      <Page className="h-[26rem]">
        <SheetOverlay className="absolute!" />
        <Panel name="Branded" side="right">
          <Form />
        </Panel>
      </Page>
    </div>
  ),
};
