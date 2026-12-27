import { describe, expect, it } from 'vitest'
import { BAR, EDGE, devices, fit } from './fit'

/** The widths a stage has on a phone, a tablet and a desktop. */
const rooms = [320, 390, 640, 720, 1080, 1240, 1600]

describe('fit', () => {
  it.each(rooms)('keeps both windows inside a stage of %i px', (room) => {
    for (const device of ['desktop', 'phone'] as const) {
      const { width, height, scale, stage } = fit(device, room)
      const phone = device === 'phone'
      expect(width * scale + (phone ? EDGE * 2 : 0)).toBeLessThanOrEqual(room)
      expect(height * scale + (phone ? EDGE * 2 : BAR)).toBeLessThanOrEqual(stage)
      expect(scale).toBeGreaterThan(0)
      expect(scale).toBeLessThanOrEqual(1)
    }
  })

  it('never lays a screen out in another width than its device has', () => {
    for (const room of rooms) {
      expect(fit('desktop', room).width).toBe(devices.desktop.width)
      expect(fit('phone', room).width).toBe(devices.phone.width)
    }
  })

  it('shows a screen in its own size where there is room, and no larger', () => {
    expect(fit('desktop', 1600).scale).toBe(1)
    expect(fit('phone', 1600).scale).toBe(1)
  })

  it('keeps the height of the stage when the device changes on a desktop', () => {
    expect(fit('phone', 1240).stage).toBeCloseTo(fit('desktop', 1240).stage)
  })
})
