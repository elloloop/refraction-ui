import type * as React from 'react'
import { Avatar, AvatarFallback } from '@refraction-ui/react-avatar'
import { Badge } from '@refraction-ui/react-badge'
import {
  Dialog,
  DialogClose,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  dialogContentVariants,
} from '@refraction-ui/react-dialog'
import { buttonVariants } from '@refraction-ui/react-button'
import { cast, Face, Glyph, type CastMember } from '../cast'

const projects = [
  { name: 'Harbor website', files: '48 files', team: ['ada', 'grace'], hue: 'bg-category-2-wash text-category-2-foreground' },
  { name: 'Autumn campaign', files: '12 files', team: ['edsger', 'margaret'], hue: 'bg-category-7-wash text-category-7-foreground' },
  { name: 'Brand guide', files: '31 files', team: ['katherine'], hue: 'bg-category-8-wash text-category-8-foreground' },
  { name: 'Mobile app', files: '104 files', team: ['alan', 'barbara'], hue: 'bg-category-5-wash text-category-5-foreground' },
  { name: 'Annual report', files: '9 files', team: ['grace'], hue: 'bg-category-3-wash text-category-3-foreground' },
  { name: 'Photo archive', files: '620 files', team: ['ada', 'alan'], hue: 'bg-category-6-wash text-category-6-foreground' },
] satisfies { name: string; files: string; team: CastMember[]; hue: string }[]

/** What the components page shows for Dialog: its parts in place, over the page they were opened from. */
export default function Preview() {
  return (
    <div className="relative h-[13.5rem] w-full overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background @md:h-[25rem]">
      <div aria-hidden="true" className="p-4 @md:p-5">
        <div className="flex items-center justify-between">
          <p className="text-lg font-semibold text-foreground">Projects</p>
          <Badge variant="secondary">6 open</Badge>
        </div>
        <ul className="mt-3 grid gap-3 @md:mt-4 @md:grid-cols-2">
          {projects.map(({ name, files, team, hue }) => (
            <li key={name} className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4">
              <span className={`flex size-8 items-center justify-center rounded-[var(--radius)] ${hue}`}>
                <Glyph name="folder" />
              </span>
              <p className="mt-2.5 text-sm font-medium text-foreground">{name}</p>
              <div className="mt-1 flex items-center justify-between text-xs text-muted-foreground">
                {files}
                <span className="flex -space-x-1.5">
                  {team.map((who) => (
                    <Face key={who} who={who} />
                  ))}
                </span>
              </div>
            </li>
          ))}
        </ul>
      </div>
      <div aria-hidden="true" className="absolute inset-0 bg-[var(--rfr-dialog-overlay-bg,hsl(var(--overlay,var(--neutral-foreground,0_0%_0%))/var(--overlay-opacity,0.5)))]" />
      <div className="absolute inset-0 flex items-end justify-center p-5 @md:items-center">
        <Dialog open modal={false}>
          <div
            className={dialogContentVariants({ className: 'static! w-full! max-w-[22.5rem]! translate-none!' })}
            style={{ '--rfr-dialog-padding-x': '1.25rem', '--rfr-dialog-padding-y': '1.25rem' } as React.CSSProperties}
          >
            <DialogHeader className="text-start!">
              <DialogTitle>Delete Autumn campaign?</DialogTitle>
              <DialogDescription>Its 12 files are removed for everyone.</DialogDescription>
            </DialogHeader>
            <div className="hidden items-center gap-3 rounded-[var(--radius)] border border-border p-3 text-sm @md:flex">
              <Avatar size="sm" shape="square" className="bg-category-7-wash">
                <AvatarFallback className="bg-category-7-wash text-category-7-foreground">AC</AvatarFallback>
              </Avatar>
              <span className="min-w-0 flex-1">
                <span className="block font-medium">Autumn campaign</span>
                <span className="block text-xs text-muted-foreground">Changed by {cast.edsger}, 2 h ago</span>
              </span>
            </div>
            <DialogFooter className="flex-row! justify-end">
              <DialogClose className={buttonVariants({ variant: 'outline', size: 'sm' })}>Cancel</DialogClose>
              <DialogClose className={buttonVariants({ variant: 'destructive', size: 'sm' })}>Delete project</DialogClose>
            </DialogFooter>
          </div>
        </Dialog>
      </div>
    </div>
  )
}
