import type { Meta, StoryObj } from '@storybook/react'
import type { CSSProperties } from 'react'
import { useState } from 'react'
import { Calendar } from '@refraction-ui/react-calendar'

const meta: Meta<typeof Calendar> = {
  title: 'Data Display/Calendar',
  component: Calendar,
}
export default meta
type Story = StoryObj<typeof Calendar>

const today = new Date(2026, 5, 10)
const month = new Date(2026, 5, 1)

export const Default: Story = {
  render: (args) => {
    const [selected, setSelected] = useState<Date | undefined>(undefined)
    return (
      <div className="space-y-4">
        <Calendar {...args} selectedDate={selected} onDateSelected={setSelected} />
        {selected && (
          <p className="text-sm text-muted-foreground mt-2">
            Selected: {selected.toLocaleDateString()}
          </p>
        )}
      </div>
    )
  }
}

/** Every state of a day, the longest month name, and a calendar as wide as its place. */
export const Everything: Story = {
  render: () => (
    <div className="space-y-6">
      <div className="flex flex-wrap items-start gap-6">
        <Calendar today={today} month={month} selectedDate={new Date(2026, 5, 18)} />
        <Calendar
          today={today}
          month={month}
          minDate={new Date(2026, 5, 4)}
          maxDate={new Date(2026, 5, 26)}
          disabledDates={[new Date(2026, 5, 16), new Date(2026, 5, 17)]}
        />
        <Calendar today={today} month={new Date(2026, 8, 1)} selectedDate={new Date(2026, 9, 2)} />
      </div>
      <Calendar className="w-full" today={today} month={month} selectedDate={today} />
    </div>
  ),
}

/** Several days, ranges over weeks and of one day, and a calendar to look at with markers. */
export const Modes: Story = {
  render: () => (
    <div className="flex flex-wrap items-start gap-6">
      <Calendar today={today} selectionMode="multiple" defaultSelectedDates={[9, 10, 18].map((day) => new Date(2026, 5, day))} />
      <Calendar
        today={today}
        selectionMode="range"
        defaultSelectedRange={{ start: new Date(2026, 5, 9), end: new Date(2026, 5, 24) }}
      />
      <Calendar
        today={today}
        selectionMode="range"
        defaultSelectedRange={{ start: new Date(2026, 5, 20), end: new Date(2026, 5, 21) }}
        showOutsideDays={false}
      />
      <Calendar
        today={today}
        selectionMode="none"
        renderEventMarkers={(date) =>
          date.getDate() % 5 === 0 && <span className="size-1 rounded-full bg-primary" />
        }
      />
    </div>
  ),
}

/** The names of a language, the first day of its place, and arrows that turn round from right to left. */
export const Languages: Story = {
  render: () => (
    <div className="flex flex-wrap items-start gap-6">
      <Calendar
        today={today}
        defaultSelectedDate={new Date(2026, 5, 18)}
        locale="de-DE"
        weekStartsOn={1}
        labels={{ previousMonth: 'Voriger Monat', nextMonth: 'Nächster Monat' }}
      />
      <div lang="ar" dir="rtl">
        <Calendar
          today={today}
          defaultSelectedDate={new Date(2026, 5, 18)}
          locale="ar-EG"
          weekStartsOn={6}
          labels={{ previousMonth: 'الشهر السابق', nextMonth: 'الشهر التالي' }}
        />
      </div>
    </div>
  ),
}

/** A brand's own calendar, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      style={{
        '--rfr-calendar-border-width': '0px',
        '--rfr-calendar-shadow': 'var(--shadow-lg)',
        '--rfr-calendar-radius': '1.25rem',
        '--rfr-calendar-padding': '1.25rem',
        '--rfr-calendar-gap': '0.375rem',
        '--rfr-calendar-day-radius': '9999px',
        '--rfr-calendar-title-font-size': '1rem',
        '--rfr-calendar-day-bg-today': 'transparent',
        '--rfr-calendar-day-fg-today': 'hsl(var(--primary-text,var(--primary)))',
        '--rfr-calendar-day-bg-selected': 'hsl(var(--foreground))',
        '--rfr-calendar-day-bg-selected-hover': 'hsl(var(--foreground) / 0.85)',
        '--rfr-calendar-day-fg-selected': 'hsl(var(--background))',
      } as CSSProperties}
    >
      <Calendar today={today} month={month} selectedDate={new Date(2026, 5, 18)} />
    </div>
  ),
}
