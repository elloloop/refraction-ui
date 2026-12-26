import * as React from 'react'
import {
  createCookieConsent,
  type CookieConsentAPI,
  type CookieConsentConfig,
  type CookieConsentState,
  type CookieStorage,
} from '@refraction-ui/cookie-consent'

/** Default browser persistence (SSR-safe — guards localStorage access). */
const localStorageAdapter: CookieStorage = {
  get(k) {
    try {
      return typeof localStorage !== 'undefined' ? localStorage.getItem(k) : null
    } catch {
      return null
    }
  },
  set(k, v) {
    try {
      localStorage?.setItem(k, v)
    } catch {
      /* ignore */
    }
  },
  remove(k) {
    try {
      localStorage?.removeItem(k)
    } catch {
      /* ignore */
    }
  },
}

export interface UseCookieConsentResult {
  state: CookieConsentState
  api: CookieConsentAPI
  acceptAll: CookieConsentAPI['acceptAll']
  rejectAll: CookieConsentAPI['rejectAll']
  savePreferences: CookieConsentAPI['savePreferences']
  setPreference: CookieConsentAPI['setPreference']
  reset: CookieConsentAPI['reset']
  openSettings: CookieConsentAPI['openSettings']
  close: CookieConsentAPI['close']
}

/**
 * useCookieConsent — binds the headless cookie-consent store to React via
 * `useSyncExternalStore`, defaulting persistence to localStorage.
 *
 * The server cannot read localStorage, so a page it drew asks everybody. The
 * page starts from that in the browser too, and the stored choice is applied
 * right after. A `storage` of yours is read while the page is drawn, on the
 * server as well, and has to give the same answer in both.
 */
export function useCookieConsent(config?: CookieConsentConfig): UseCookieConsentResult {
  const [{ api, serverState }] = React.useState(() => {
    const options: CookieConsentConfig = { storage: localStorageAdapter, ...config }
    const api = createCookieConsent(options)
    const serverState = options.storage === localStorageAdapter
      ? createCookieConsent({ ...options, storage: undefined }).getState()
      : api.getState()
    return { api, serverState }
  })
  const state = React.useSyncExternalStore(api.subscribe, api.getState, () => serverState)
  return {
    state,
    api,
    acceptAll: api.acceptAll,
    rejectAll: api.rejectAll,
    savePreferences: api.savePreferences,
    setPreference: api.setPreference,
    reset: api.reset,
    openSettings: api.openSettings,
    close: api.close,
  }
}
