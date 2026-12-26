import { DEFAULT_CALENDAR_LABELS, type CalendarLabels } from '@refraction-ui/calendar'

/** Words of a date field that are not part of a date, for translation. */
export interface DatePickerLabels extends CalendarLabels {
  /** Name of the calendar button and of the open calendar. */
  chooseDate: string
  /** Before the time under the days. */
  time: string
}

export const DEFAULT_DATE_PICKER_LABELS: Readonly<DatePickerLabels> = Object.freeze({
  ...DEFAULT_CALENDAR_LABELS,
  chooseDate: 'Choose date',
  time: 'Time',
})
