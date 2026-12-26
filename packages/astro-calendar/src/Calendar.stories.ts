import Component from './Calendar.astro'

const meta = {
  title: 'Astro/Calendar',
  component: Component,
}

export default meta

export const Default = {
  args: {
    today: '2026-06-10T12:00:00',
    value: '2026-06-18T12:00:00',
    minDate: '2026-06-04T12:00:00',
    maxDate: '2026-08-21T12:00:00',
    disabledDates: ['2026-06-16T12:00:00', '2026-06-17T12:00:00'],
  },
}
