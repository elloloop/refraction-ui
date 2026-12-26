import type { ChatAttachment } from '@refraction-ui/react-chat-bubble'

/** Small drawings in place of photographs, so that the page loads nothing for them. */
const drawing = (sky: string, sun: string, back: string, front: string) =>
  `data:image/svg+xml,${encodeURIComponent(
    `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 320 240" width="320" height="240"><path fill="${sky}" d="M0 0h320v240H0z"/><circle cx="230" cy="80" r="30" fill="${sun}"/><path fill="${back}" d="M0 170 90 90l70 60 50-40 110 80v50H0z"/><path fill="${front}" d="M0 200q80-40 160-10t160-10v60H0z"/></svg>`,
  )}`

const drawings = {
  morning: drawing('#fcd9b8', '#fff3dc', '#e08e6d', '#8a4a4f'),
  noon: drawing('#bfe3f5', '#fff7d6', '#6fa8a0', '#2f6b5e'),
  evening: drawing('#5b4b8a', '#ffc9a3', '#3d3467', '#241f45'),
  night: drawing('#16213e', '#f2f2e6', '#0f3460', '#0b1b33'),
  autumn: drawing('#f3e3c3', '#f7b267', '#c8553d', '#7a2e1d'),
  winter: drawing('#e6eef5', '#ffffff', '#a9bfd1', '#6d8299'),
}

/** The same morning whenever the page is read. */
export const at = (hours: number, minutes: number) => new Date(2026, 0, 12, hours, minutes)

export const picture = (name: keyof typeof drawings): ChatAttachment => ({
  id: name,
  name: `${name}.jpg`,
  url: drawings[name],
  type: 'image/jpeg',
  size: 482113,
})

export const plan: ChatAttachment = {
  id: 'plan',
  name: 'Plan for the spring release.pdf',
  url: '#plan',
  type: 'application/pdf',
  size: 1843200,
}

export const sheet: ChatAttachment = {
  id: 'sheet',
  name: 'Guests.xlsx',
  url: '#guests',
  type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  size: 24576,
}

export const film: ChatAttachment = {
  id: 'film',
  name: 'Walk through the hall.mp4',
  url: '#film',
  type: 'video/mp4',
  size: 7340032,
}

export const sound: ChatAttachment = {
  id: 'sound',
  name: 'Interview.m4a',
  url: '#sound',
  type: 'audio/mp4',
  size: 965120,
}
