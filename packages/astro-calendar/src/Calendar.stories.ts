import Component from './Calendar.astro'

const meta = {
  title: 'Astro/Calendar',
  component: Component,
}

export default meta

export const Default = {
  args: {
    today: '2026-06-10T12:00:00',
    selectedDate: '2026-06-18T12:00:00',
    minDate: '2026-06-04T12:00:00',
    maxDate: '2026-08-21T12:00:00',
    disabledDates: ['2026-06-16T12:00:00', '2026-06-17T12:00:00'],
  },
}

export const Range = {
  args: {
    today: '2026-06-10T12:00:00',
    selectionMode: 'range',
    selectedRange: { start: '2026-06-09T12:00:00', end: '2026-06-24T12:00:00' },
  },
}

export const ToLookAt = {
  args: {
    today: '2026-06-10T12:00:00',
    selectionMode: 'none',
    showOutsideDays: false,
  },
}
