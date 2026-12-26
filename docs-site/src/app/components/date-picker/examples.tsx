'use client'
import { useId, useState } from 'react'
import { DatePicker, createDefaultDatePresets, type DatePreset } from '@refraction-ui/react-date-picker'

interface DatePickerExamplesProps { section: 'basic' | 'presets' | 'native' }

const defaultPresets = createDefaultDatePresets()

const ownPresets: DatePreset[] = [
  ...defaultPresets,
  { id: 'next-friday', label: 'Next Friday', weekday: 5 },
  { id: 'in-two-weeks', label: 'In two weeks', days: 14 },
]

// Labels come from the caller's translations; weeks start on Monday in Spain.
const spanishPresets = createDefaultDatePresets({
  labels: { today: 'Hoy', tomorrow: 'Mañana', nextWeek: 'La próxima semana' },
  weekStartsOn: 1,
})

const spanishLabels = { chooseDate: 'Elegir fecha', previousMonth: 'Mes anterior', nextMonth: 'Mes siguiente' }

const dayFormat: Intl.DateTimeFormatOptions = { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' }

function PresetExample({ title, presets, presetsLabel, locale, native, testId }: {
  title: string
  presets: readonly DatePreset[]
  presetsLabel?: string
  locale?: string
  native?: boolean
  testId?: string
}) {
  const [date, setDate] = useState<Date | undefined>(undefined)
  const inputId = useId()
  return (
    <div lang={locale} data-testid={testId}>
      <label htmlFor={inputId} className="mb-1.5 block text-sm font-medium text-foreground">{title}</label>
      <DatePicker
        id={inputId}
        value={date}
        onChange={setDate}
        presets={presets}
        presetsLabel={presetsLabel}
        locale={locale}
        labels={locale === 'es' ? spanishLabels : undefined}
        native={native}
      />
      {date && (
        <p className="mt-2 text-sm text-muted-foreground" data-testid={testId && `${testId}-selected`}>
          {date.toLocaleDateString(locale, dayFormat)}
        </p>
      )}
    </div>
  )
}

/** A date, a time with it, and the states a field has in a form. */
function BasicExample() {
  const [start, setStart] = useState<Date | undefined>(new Date(2026, 5, 18))
  const [reminder, setReminder] = useState<Date | undefined>(new Date(2026, 5, 17, 9, 30))
  const [due, setDue] = useState<Date | undefined>(new Date(2026, 5, 12))
  const id = useId()
  const isEarly = !!start && !!due && due < start
  const label = 'mb-1.5 block text-sm font-medium text-foreground'
  const words = 'mt-1.5 text-xs text-muted-foreground'
  return (
    <div className="grid gap-x-8 gap-y-6 rounded-xl border border-border bg-card p-8 sm:grid-cols-2">
      <div>
        <label htmlFor={`${id}-start`} className={label}>Start date</label>
        <DatePicker id={`${id}-start`} value={start} onChange={setStart} onClear={() => setStart(undefined)} />
        <p className={words}>{start ? start.toLocaleDateString('en-US', dayFormat) : 'The first day of the course.'}</p>
      </div>
      <div>
        <label htmlFor={`${id}-reminder`} className={label}>Reminder</label>
        <DatePicker id={`${id}-reminder`} showTime value={reminder} onChange={setReminder} onClear={() => setReminder(undefined)} />
        <p className={words}>A day and a time.</p>
      </div>
      <div>
        <label htmlFor={`${id}-due`} className={label}>Due date</label>
        <DatePicker
          id={`${id}-due`}
          value={due}
          onChange={setDue}
          onClear={() => setDue(undefined)}
          aria-invalid={isEarly || undefined}
          aria-describedby={`${id}-due-words`}
        />
        <p
          id={`${id}-due-words`}
          className={isEarly ? 'mt-1.5 text-xs text-[color:hsl(var(--destructive-text,var(--destructive)))]' : words}
        >
          {isEarly ? 'Choose a day after the start.' : 'When the work is handed in.'}
        </p>
      </div>
      <div>
        <label htmlFor={`${id}-enrolled`} className={label}>Enrolled on</label>
        <DatePicker id={`${id}-enrolled`} readOnly value={new Date(2026, 4, 28)} />
        <p className={words}>Only an administrator can change this.</p>
      </div>
    </div>
  )
}

export function DatePickerExamples({ section }: DatePickerExamplesProps) {
  if (section === 'basic') return <BasicExample />
  const isNative = section === 'native'
  const testId = (name: string) => (isNative ? `date-picker-presets-${name}` : undefined)
  return (
    <div className={`grid gap-8 rounded-xl border border-border bg-card p-8 ${isNative ? '' : 'sm:grid-cols-2'}`}>
      <PresetExample title="Due date" presets={defaultPresets} native={isNative} testId={testId('default')} />
      <PresetExample title="Follow-up date" presets={ownPresets} native={isNative} testId={testId('own')} />
      <PresetExample
        title="Fecha de entrega"
        presets={spanishPresets}
        presetsLabel="Atajos de fecha"
        locale="es"
        native={isNative}
        testId={testId('es')}
      />
    </div>
  )
}
