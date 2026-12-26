export {
  Calendar,
  CalendarHeader,
  type CalendarProps,
  type CalendarHeaderProps,
} from './calendar.js'

// Re-export headless types for convenience
export {
  type CalendarProps as CoreCalendarProps,
  type CalendarAPI,
  type CalendarDay,
  type CalendarDayState,
  type CalendarDayBand,
  type CalendarSelectionMode,
  type CalendarRange,
  type CalendarState,
  type CalendarLabels,
  type CalendarWeekday,
  resolveWeekStart,
  calendarTokens,
  calendarVariants,
  dayVariants,
  dayCellVariants,
} from '@refraction-ui/calendar'
