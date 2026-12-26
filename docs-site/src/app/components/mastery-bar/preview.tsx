import { MasteryBar } from '@refraction-ui/react-mastery-bar'

/** What the components page shows for MasteryBar. */
export default function Preview() {
  return (
    <div className="grid w-60 gap-4">
      <MasteryBar value={90} leadingLabel="Fractions" label="90%" />
      <MasteryBar value={65} leadingLabel="Decimals" label="65%" />
      <MasteryBar value={30} leadingLabel="Percentages" label="30%" />
    </div>
  )
}
