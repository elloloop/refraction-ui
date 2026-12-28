---
id: schedule
title: Schedule
kind: layout
summary: A calendar of events by day, week and month, for planning by the hour, seeing what overlaps and finding free time, with a list of the week on a phone.
synonyms: [calendar, event calendar, agenda, week view, day view, month view, timetable, planner, appointments, bookings, meetings, shifts, roster, all-day events, time zone, date grid]
components: [event-calendar, calendar, page-header, button, icon-button, checkbox, native-select, popover, dialog, sheet, field, input, date-picker, time-picker, avatar, badge, status-badge, empty-state, skeleton, snackbar]
related: [board, data-list, record, page-tab-dialog, app-frame, actions, forms, states, words, small-screens]
---

## Use it when

- The day and the hour decide what happens next: meetings, appointments, shifts, bookings.
- People ask "when am I free?" or "what runs at the same time?".
- Things have a start and an end, or fill whole days.
- Several calendars belong together: my own, the team's, the days people are away.

## Use something else when

- Things have a due day but no hour and no length: `data-list`, sorted by that day.
- The stage of the work matters more than its time: `board`.
- Someone from outside picks one free time out of a few: `form-page` with a `SlotPicker` and no grid.
- A form needs one date: a date picker in the form (`forms`).
- There are fewer than about 5 events a month: a short list on the page they belong to.

## Arrangement

1. **Page header.** "Calendar" as the only `h1`. Under it one line with the count, the period and the time zone: "18 events in this week, New York time". The main action is at the end of the line.
2. **The calendar.** It takes all the width that is left. Its own header has Today, back and forward, the name of the period, and Day, Week, Month. It opens on the week of today, scrolled to the present hour.
3. **Side panel,** 256 px wide, before the calendar, in this order:
   - A small month. A press on a day goes to that day and keeps the view.
   - The calendars: one checkbox each, in the colour its events have. At most 7, because people cannot tell more colours apart.
   - The time zone, with its distance: "New York (GMT-4)".

The grid of the day and the week:

- Hours from 7 AM to 8 PM in rows of 30 minutes. When an event lies outside, show more hours. `EventCalendar` leaves out what does not fit `dayStartHour` and `dayEndHour` and does not say so.
- Events of whole days stand in their own row above the hours. One of several days is one bar across them.
- Events are tinted with their calendar's colour, with a strong edge and the usual text colour (`eventAppearance="tint"`). Solid blocks compete with each other.
- Overlapping events step over one another in a week, so each title can be read (`eventOverlap="cascade"`). Events that start within 30 minutes of each other show as the first and "+N more", which opens the day. In the day view they stand side by side.
- A line marks the present time. Pass `now` from a clock that is renewed every minute.

The month shows at most 3 events per day, then "+2 more", which opens that day.

An event shows its title first, then its time. Colour says which calendar it is from, and the details say it in words. Start both calendars on the same weekday, the one the reader's country uses. The small month of the Flutter library always starts on Sunday, so the Flutter screen starts the large one there too.

Store events with a time as instants (UTC) and show them on the clock of the chosen zone. Store whole days as dates without a zone, or a holiday moves to the day before for half of the readers.

## Actions

- **Main action:** "New event" in the page header. It opens the form at the next half hour when today is on screen, else at 9 AM of the chosen day.
- **From an empty time:** a press opens the same form with that day and time filled in, 30 minutes long. A drag fills in the length. A press on a day of the month makes an event of the whole day.
- **The form** is a dialog with title, all day, date, start, end and calendar. Only the calendar and the times are needed; without a title it is "Untitled event". Moving the start keeps the length. An end before the start means the next day, and the field says "Ends the next day."
- **Overlaps are allowed.** The form names them before saving: "Overlaps Pricing page review, 10:00 AM – 11:30 AM, and 2 more."
- **After saving,** go to the day of the event and show its calendar if it was hidden.
- **Event details, first step:** a press on an event opens a popover beside it, 320 px wide: title, day and time, time zone, place, guests, calendar. It has 2 buttons, "Open event" and "Edit". Escape or a press outside closes it and does nothing else; the focus goes back to the event.
- **Event details, second step:** "Open event" leads to a page with the notes and the answers of the guests. "Delete" is only there. "Back to calendar" returns to the same period, view and scroll position. Give the page its own address, so that people can send it.
- **Deleting** happens at once, with "Release rehearsal deleted" and Undo. If guests get mail about it, ask first and say how many: "Tell 4 guests?"

## States

- **Loading:** header, panel and empty grid are real, with "Loading events" over the grid. "New event" is disabled until the events are there. On a phone each day has 2 grey lines.
- **Empty period:** keep the grid, because its empty times are how people begin. The line under the title says "No events in this week. Press an empty time to add one."
- **No results:** all calendars are hidden. The same line says "All calendars are hidden." with "Show all".
- **Error:** in place of the grid "Events could not be loaded" and "Try again". Never show an empty week after an error: people would think that they are free.
- **No permission to change:** the same grid without "New event", without a press on empty times, and without "Edit" and "Delete".
- **No permission to see details:** the event says "Busy" and has its time. Its popover says "Leah Osei shares only the times when they are busy."

## Small screens

- **From 1024 px:** the panel is beside the calendar.
- **768 to 1023 px:** a button "Calendars" in the page header opens the panel as a sheet, with "Done" at its end.
- **Under 768 px:** the button for the calendars moves beside Today, so that "New event" fits beside the title. A list of the week by day takes the place of the grid. Seven columns on a phone are 50 px wide, and no title fits.
  - On top the period with Today, back and forward, then the 7 days of the week. A dot marks a day with events, a press goes to it.
  - Every day has a heading, "Wed, Oct 14", with a button to add an event on it. A free day says "Nothing planned".
  - An event of several days stands under each of them. The present one has the badge "Now".
  - The list opens at today. A press on an event opens its page at once, without the popover.
- Every button and row is at least 44 px high on a phone.

`EventCalendar` has no list view. Copy `Agenda` from the code of this layout.

## Mistakes

- A week of 7 columns squeezed onto a phone → the list by day.
- An event of a whole day saved as midnight in UTC → a date without a zone.
- Times without a zone → "New York time" under the title, in the details and in the form.
- Only colour says whose event it is → the name of the calendar in the details and for screen readers.
- A press on an empty time saves "New event" at once → the form opens, and Cancel leaves nothing behind.
- A press outside the popover also creates an event → the first press only closes.
- "You already have an event at this time" stops the saving → a line that names the overlap.
- The calendar opens at midnight → it opens at the present hour.
- After "Back to calendar" people are in the present week again → they are in the week they left.
- Another person's event shows a lock and an error → "Busy", with its time.
