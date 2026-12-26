import { resolveDatePreset, type DatePickerWeekday, type DatePreset } from '@refraction-ui/date-picker'

function optionalNumber(value: string | undefined): number | undefined {
  return value === undefined || value === '' ? undefined : Number(value)
}

/** Read a preset back from the data attributes it was server-rendered with. */
function readPreset(button: HTMLButtonElement): DatePreset {
  return {
    id: button.dataset.rfrDatepickerPreset ?? '',
    label: button.textContent?.trim() ?? '',
    days: optionalNumber(button.dataset.rfrDatepickerPresetDays),
    weekday: optionalNumber(button.dataset.rfrDatepickerPresetWeekday) as DatePickerWeekday | undefined,
  }
}

/** The day a rendered preset stands for today. */
export function dayOfPreset(button: HTMLButtonElement): Date {
  return resolveDatePreset(readPreset(button), new Date())
}
