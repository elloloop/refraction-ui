/**
 * The simulator or emulator that native.mjs looks at. One that is made here has a name of its own and
 * is the only one that is removed; one that was given is left as it was.
 */
import { execFileSync, spawn } from 'node:child_process'
import fs from 'node:fs'
import os from 'node:os'
import path from 'node:path'
import { newestImage, newestPhone } from './checks.mjs'

const APP = 'com.example.example'
const BOOT = 5 * 60_000

const run = (command, args, options = {}) => execFileSync(command, args, { encoding: 'utf8', maxBuffer: 64 * 1024 * 1024, ...options })
export const wait = (ms) => new Promise((resolve) => setTimeout(resolve, ms))

/** Waits without giving up the thread: removing a device has to be done before the process ends. */
const pause = (ms) => Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, ms)

export const deviceName = `refraction-parity-${process.pid}`

function simulator(udid, own) {
  const simctl = (...args) => run('xcrun', ['simctl', ...args])
  return {
    id: udid,
    own,
    forward() {},
    unforward() {},
    capture: (file) => simctl('io', udid, 'screenshot', file),
    /** The size of text the user has chosen in the settings: the usual one, or about twice that. */
    textSize: (percent) => simctl('ui', udid, 'content_size', percent === 100 ? 'large' : 'accessibility-extra-large'),
    remove() {
      if (!own) return
      try {
        simctl('shutdown', udid)
      } catch (error) {
        console.warn(`The simulator did not shut down: ${error.message}`)
      }
      simctl('delete', udid)
    },
  }
}

export async function iosDevice(given) {
  if (given) return simulator(given, false)
  const { runtimes } = JSON.parse(run('xcrun', ['simctl', 'list', 'runtimes', '-j']))
  const { runtime, type } = newestPhone(runtimes)
  const udid = run('xcrun', ['simctl', 'create', deviceName, type, runtime]).trim()
  const device = simulator(udid, true)
  try {
    run('xcrun', ['simctl', 'bootstatus', udid, '-b'], { timeout: BOOT })
  } catch (error) {
    device.remove()
    throw error
  }
  return device
}

function sdkFolder() {
  const set = process.env.ANDROID_HOME ?? process.env.ANDROID_SDK_ROOT
  return set ?? path.dirname(path.dirname(run('which', ['adb']).trim()))
}

function imagesIn(folder) {
  const inside = (...at) => fs.readdirSync(path.join(folder, ...at)).filter((name) => !name.startsWith('.'))
  return inside().flatMap((platform) => inside(platform).flatMap((tag) => inside(platform, tag).map((abi) => ({ platform, tag, abi }))))
}

export async function androidDevice(given) {
  const sdk = sdkFolder()
  const adbPath = path.join(sdk, 'platform-tools', 'adb')
  let serial = given
  const adb = (...args) => run(adbPath, ['-s', serial, ...args])
  const handle = (own, remove) => ({
    get id() {
      return serial
    },
    own,
    forward: (port) => adb('forward', `tcp:${port}`, `tcp:${port}`),
    unforward: (port) => adb('forward', '--remove', `tcp:${port}`),
    capture: (file) => fs.writeFileSync(file, execFileSync(adbPath, ['-s', serial, 'exec-out', 'screencap', '-p'], { maxBuffer: 64 * 1024 * 1024 })),
    textSize: (percent) => adb('shell', 'settings', 'put', 'system', 'font_scale', String(percent / 100)),
    back: () => adb('shell', 'input', 'keyevent', 'KEYCODE_BACK'),
    /** A finger from the left edge towards the middle, which Android takes as back. */
    backSwipe: (screen) => {
      const [width, height] = [screen.width * screen.ratio, screen.height * screen.ratio]
      adb('shell', 'input', 'swipe', '1', String(Math.round(height / 2)), String(Math.round(width * 0.7)), String(Math.round(height / 2)), '200')
    },
    isInFront: () => adb('shell', 'dumpsys', 'activity', 'activities').split('\n').some((line) => /ResumedActivity/.test(line) && line.includes(APP)),
    bringToFront: () => adb('shell', 'am', 'start', '-n', `${APP}/.MainActivity`),
    remove,
  })
  if (given) return handle(false, () => {})

  const avdmanager = path.join(sdk, 'cmdline-tools', 'latest', 'bin', 'avdmanager')
  const image = newestImage(imagesIn(path.join(sdk, 'system-images')), os.arch() === 'arm64' ? 'arm64-v8a' : 'x86_64')
  const taken = run(adbPath, ['devices'])
  let port = 5580
  while (taken.includes(`emulator-${port}\t`)) port += 2
  run(avdmanager, ['create', 'avd', '--name', deviceName, '--package', image, '--device', 'pixel_7'], { input: 'no\n' })

  let emulator
  const isOurs = () => {
    try {
      return adb('emu', 'avd', 'name').split(/\r?\n/)[0] === deviceName
    } catch {
      // Nothing answers on this port: the emulator is not up.
      return false
    }
  }
  const remove = () => {
    if (serial && isOurs()) {
      adb('emu', 'kill')
      // The device cannot be deleted while it still runs.
      for (let tries = 0; tries < 60 && isOurs(); tries++) pause(500)
    } else emulator?.kill()
    run(avdmanager, ['delete', 'avd', '--name', deviceName])
  }
  try {
    // Without a hardware keyboard the one on the screen comes up, as on a phone.
    const config = path.join(process.env.ANDROID_AVD_HOME ?? path.join(os.homedir(), '.android', 'avd'), `${deviceName}.avd`, 'config.ini')
    const lines = fs.readFileSync(config, 'utf8').split('\n').filter((line) => !line.startsWith('hw.keyboard=') && line)
    fs.writeFileSync(config, [...lines, 'hw.keyboard=no', ''].join('\n'))
    const zone = Intl.DateTimeFormat().resolvedOptions().timeZone
    emulator = spawn(path.join(sdk, 'emulator', 'emulator'), ['-avd', deviceName, '-port', String(port), '-no-window', '-no-snapshot', '-no-audio', '-no-boot-anim', '-timezone', zone], { stdio: 'ignore' })
    serial = `emulator-${port}`
    const until = Date.now() + BOOT
    for (;;) {
      if (emulator.exitCode !== null) throw new Error(`The emulator stopped with code ${emulator.exitCode}.`)
      if (isOurs() && adb('shell', 'getprop', 'sys.boot_completed').trim() === '1') break
      if (Date.now() > until) throw new Error('The emulator did not start in time.')
      await wait(2000)
    }
    // Back by swiping from the edge needs navigation by gestures.
    adb('shell', 'cmd', 'overlay', 'enable', 'com.android.internal.systemui.navbar.gestural')
  } catch (error) {
    remove()
    throw error
  }
  return handle(true, remove)
}
