'use client'

import { useState } from 'react'
import { Button } from '@refraction-ui/react-button'
import { Calendar } from '@refraction-ui/react-calendar'
import { cast, Face } from '../cast'

interface CalendarExamplesProps {
  section: 'basic' | 'limits' | 'languages'
}

const card = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8'

const today = new Date(2026, 5, 10)
const june = (day: number) => new Date(2026, 5, day)

const dayName = new Intl.DateTimeFormat('en-US', { weekday: 'long', month: 'long', day: 'numeric' })
const mornings = ['9:00', '9:45', '11:30', '14:00', '15:15', '16:30']
const afternoons = ['10:15', '13:00', '14:30', '17:00']

/** A call to book: the day in the calendar, its free times beside it. */
function BookACall() {
  const [day, setDay] = useState(june(18))
  const [time, setTime] = useState('14:30')
  const times = day.getDate() % 2 ? mornings : afternoons

  return (
    <div className="flex flex-wrap items-start gap-x-10 gap-y-6">
      <Calendar
        today={today}
        value={day}
        onSelect={(date) => {
          setDay(date)
          setTime('')
        }}
        minDate={today}
      />
      <div className="min-w-0 flex-1 basis-60 space-y-5">
        <div className="flex items-center gap-3">
          <Face who="grace" size="md" />
          <div className="min-w-0">
            <p className="text-sm font-medium text-foreground">Call with {cast.grace}</p>
            <p className="text-sm text-muted-foreground">30 minutes, by video</p>
          </div>
        </div>
        <div className="space-y-3">
          <p className="text-sm font-medium text-foreground" aria-live="polite">
            {dayName.format(day)}
          </p>
          <div className="grid max-w-72 grid-cols-3 gap-2">
            {times.map((free) => (
              <Button
                key={free}
                size="sm"
                variant={free === time ? 'default' : 'outline'}
                aria-pressed={free === time}
                onClick={() => setTime(free)}
              >
                {free}
              </Button>
            ))}
          </div>
        </div>
      </div>
    </div>
  )
}

export function CalendarExamples({ section }: CalendarExamplesProps) {
  if (section === 'basic') {
    return (
      <div className={card}>
        <BookACall />
      </div>
    )
  }

  if (section === 'limits') {
    return (
      <div className={card}>
        <Calendar
          today={today}
          defaultValue={june(18)}
          minDate={june(4)}
          maxDate={new Date(2026, 7, 21)}
          disabledDates={[june(16), june(17), june(25)]}
        />
      </div>
    )
  }

  return (
    <div className={`${card} flex flex-wrap items-start gap-6`}>
      <div lang="de">
        <Calendar
          today={today}
          defaultValue={june(18)}
          locale="de-DE"
          weekStartsOn={1}
          labels={{ previousMonth: 'Voriger Monat', nextMonth: 'Nächster Monat' }}
        />
      </div>
      <div lang="ar" dir="rtl">
        <Calendar
          today={today}
          defaultValue={june(18)}
          locale="ar-EG"
          weekStartsOn={6}
          labels={{ previousMonth: 'الشهر السابق', nextMonth: 'الشهر التالي' }}
        />
      </div>
    </div>
  )
}
