import { RefractionComposer } from '@refraction-ui/react-composer'

/** What the components page shows for Composer: a message on its way, with two files. */
export default function Preview() {
  return (
    <div className="stage-lift w-full rounded-[var(--card-radius,var(--radius))]">
      <RefractionComposer
        defaultValue="Here are the pictures from the coast. Can you check the dates before we print them?"
        initialAttachments={[
          { kind: 'file', name: 'coast-walk.pdf' },
          { kind: 'file', name: 'tides.csv' },
        ]}
        strings={{ composerLabel: 'Example of a composer' }}
      />
    </div>
  )
}
