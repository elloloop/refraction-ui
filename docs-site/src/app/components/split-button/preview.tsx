import {
  SplitButton,
  SplitButtonAction,
  SplitButtonTrigger,
  type SplitButtonVariant,
} from '@refraction-ui/react-split-button'

const samples: { variant: SplitButtonVariant; label: string; menu: string }[] = [
  { variant: 'default', label: 'Merge', menu: 'More ways to merge' },
  { variant: 'outline', label: 'Export', menu: 'More export options' },
]

/** What the components page shows for Split Button: a main action, and a quieter one. */
export default function Preview() {
  return (
    <div className="flex items-center gap-3">
      {samples.map(({ variant, label, menu }) => (
        <SplitButton key={variant} variant={variant} aria-label={label}>
          <SplitButtonAction>{label}</SplitButtonAction>
          <SplitButtonTrigger label={menu} />
        </SplitButton>
      ))}
    </div>
  )
}
