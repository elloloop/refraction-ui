import type { Meta, StoryObj } from '@storybook/react'
import { DatePicker, createDefaultDatePresets } from '@refraction-ui/react-date-picker'
import { useId, useState, type CSSProperties, type ReactNode } from 'react'

const meta: Meta<typeof DatePicker> = {
  title: 'Inputs/DatePicker',
  component: DatePicker,
  argTypes: {},
}

export default meta

type Story = StoryObj<typeof DatePicker>

const today = new Date(2026, 5, 10)

/** A label and words under a picker, tied to it. */
function Labelled({ label, hint, error, children }: {
  label: string
  hint?: string
  error?: string
  children: (props: { id: string; 'aria-describedby'?: string; 'aria-invalid'?: boolean }) => ReactNode
}) {
  const id = useId()
  const words = error ?? hint
  return (
    <div>
      <label htmlFor={id} className="mb-1.5 block text-sm font-medium text-foreground">{label}</label>
      {children({ id, 'aria-describedby': words && `${id}-words`, 'aria-invalid': error ? true : undefined })}
      {words && (
        <p
          id={`${id}-words`}
          className={`mt-1.5 text-xs ${error ? 'text-[color:hsl(var(--destructive-text,var(--destructive)))]' : 'text-muted-foreground'}`}
        >
          {words}
        </p>
      )}
    </div>
  )
}

/** Every state, a time, a date in your own format, presets, and one as wide as its place. */
export const Everything: Story = {
  render: () => (
    <div className="grid max-w-3xl gap-x-8 gap-y-6 sm:grid-cols-2">
      <Labelled label="Start date" hint="The first day of the course.">
        {(props) => <DatePicker {...props} />}
      </Labelled>
      <Labelled label="End date">{(props) => <DatePicker {...props} value={new Date(2026, 5, 18)} />}</Labelled>
      <Labelled label="Reminder" hint="In your own time zone.">
        {(props) => <DatePicker {...props} showTime value={new Date(2026, 5, 18, 9, 30)} />}
      </Labelled>
      <Labelled label="Due date" error="Choose a day after the start.">
        {(props) => <DatePicker {...props} value={new Date(2026, 5, 2)} />}
      </Labelled>
      <Labelled label="Enrolled on" hint="Only an administrator can change this.">
        {(props) => <DatePicker {...props} readOnly value={new Date(2026, 4, 28)} />}
      </Labelled>
      <Labelled label="Archived on">
        {(props) => <DatePicker {...props} disabled value={new Date(2026, 4, 28)} />}
      </Labelled>
      <Labelled label="Follow-up">
        {(props) => (
          <DatePicker
            {...props}
            value={today}
            today={today}
            maxDate={new Date(2026, 5, 14)}
            presets={createDefaultDatePresets()}
          />
        )}
      </Labelled>
      <Labelled label="Published">
        {(props) => <DatePicker {...props} className="w-40" value={today} format="DD/MM/YYYY" />}
      </Labelled>
      <div className="sm:col-span-2">
        <Labelled label="As wide as its place">
          {(props) => <DatePicker {...props} className="w-full" value={today} />}
        </Labelled>
      </div>
    </div>
  ),
}

/** A brand's own picker, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="grid gap-6"
      style={{
        '--rfr-date-picker-radius': '9999px',
        '--rfr-date-picker-height': '2.75rem',
        '--rfr-date-picker-padding-x': '1.125rem',
        '--rfr-date-picker-bg': 'hsl(var(--muted))',
        '--rfr-date-picker-placeholder': 'hsl(var(--muted-foreground))',
        '--rfr-date-picker-border': 'transparent',
        '--rfr-date-picker-border-hover': 'hsl(var(--primary) / 0.4)',
        '--rfr-date-picker-shadow': 'none',
        '--rfr-date-picker-icon-fg': 'hsl(var(--primary-text,var(--primary)))',
        '--rfr-button-radius': '9999px',
        '--rfr-popover-radius': '1.5rem',
        '--rfr-popover-border': 'transparent',
        '--rfr-calendar-padding': '1.125rem',
        '--rfr-calendar-day-radius': '9999px',
      } as CSSProperties}
    >
      <Labelled label="Start date">{(props) => <DatePicker {...props} />}</Labelled>
      <Labelled label="Due date">
        {(props) => (
          <DatePicker {...props} value={new Date(2026, 5, 18)} today={today} presets={createDefaultDatePresets()} />
        )}
      </Labelled>
    </div>
  ),
}

/** Its months, days and hours, its order of a date, and its week. */
export const InAnotherLanguage: Story = {
  render: () => (
    <Labelled label="Fecha de entrega">
      {(props) => (
        <DatePicker
          {...props}
          locale="es"
          defaultValue={new Date(2026, 5, 18, 9, 30)}
          today={today}
          showTime
          labels={{ chooseDate: 'Elegir fecha', time: 'Hora', previousMonth: 'Mes anterior', nextMonth: 'Mes siguiente' }}
          presets={createDefaultDatePresets({ labels: { today: 'Hoy', tomorrow: 'Mañana', nextWeek: 'La próxima semana' } })}
          presetsLabel="Atajos de fecha"
        />
      )}
    </Labelled>
  ),
}

/** The browser's own field and calendar. */
export const Native: Story = {
  render: () => (
    <div className="grid gap-6">
      <Labelled label="Start date">{(props) => <DatePicker {...props} native />}</Labelled>
      <Labelled label="Due date">
        {(props) => (
          <DatePicker {...props} native value={new Date(2026, 5, 18)} today={today} presets={createDefaultDatePresets()} />
        )}
      </Labelled>
      <Labelled label="Published">
        {(props) => <DatePicker {...props} native className="w-40" value={today} format="DD/MM/YYYY" />}
      </Labelled>
    </div>
  ),
}

export const Default: Story = {
  render: (args) => {
    const [date, setDate] = useState<Date | undefined>(undefined)
    return (
      <Labelled label="Due date" hint={(args.value ?? date)?.toDateString()}>
        {(props) => (
          <DatePicker {...args} {...props} value={args.value ?? date} onChange={(val) => {
            setDate(val)
            args.onChange?.(val)
          }} />
        )}
      </Labelled>
    )
  },
}

export const WithPresets: Story = {
  args: {
    presets: [
      ...createDefaultDatePresets(),
      { id: 'next-friday', label: 'Next Friday', weekday: 5 },
      { id: 'in-two-weeks', label: 'In two weeks', days: 14 },
    ],
  },
  render: (args) => {
    const [date, setDate] = useState<Date | undefined>(undefined)
    const value = args.value ?? date
    return (
      <Labelled label="Due date" hint={value?.toDateString()}>
        {(props) => (
          <DatePicker {...args} {...props} value={value} onChange={(val) => {
            setDate(val)
            args.onChange?.(val)
          }} />
        )}
      </Labelled>
    )
  },
}

export const TranslatedPresets: Story = {
  ...WithPresets,
  args: {
    presets: createDefaultDatePresets({
      labels: { today: 'Hoy', tomorrow: 'Mañana', nextWeek: 'La próxima semana' },
    }),
    presetsLabel: 'Atajos de fecha',
  },
}
