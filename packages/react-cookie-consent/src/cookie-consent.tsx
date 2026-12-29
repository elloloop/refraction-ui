import * as React from 'react'
import { cn } from '@refraction-ui/shared'
import {
  COOKIE_CONSENT_DEFAULT_LABELS,
  cookieConsentBackButtonClass,
  cookieConsentBadgeClass,
  cookieConsentCategoryClass,
  cookieConsentClass,
  cookieConsentDescriptionClass,
  cookieConsentDetailClass,
  cookieConsentHeaderClass,
  cookieConsentIconClass,
  cookieConsentLabelClass,
  cookieConsentLinkClass,
  cookieConsentListClass,
  cookieConsentOutlineButtonClass,
  cookieConsentPanelClass,
  cookieConsentPositionClass,
  cookieConsentPrimaryButtonClass,
  cookieConsentPromptActionsClass,
  cookieConsentPromptClass,
  cookieConsentQuietButtonClass,
  cookieConsentSettingsActionsClass,
  cookieConsentSettingsClass,
  cookieConsentSwitchClass,
  cookieConsentSwitchThumbClass,
  cookieConsentTextClass,
  cookieConsentTitleClass,
  type CookieConsentLabels,
} from '@refraction-ui/cookie-consent'
import type { UseCookieConsentResult } from './use-cookie-consent.js'

const h = React.createElement

export interface CookieConsentProps {
  /** Result of `useCookieConsent()` */
  consent: UseCookieConsentResult
  /** Banner position (default 'bottom') */
  position?: 'bottom' | 'top'
  title?: string
  description?: React.ReactNode
  /** Link to the full cookie/privacy policy */
  policyUrl?: string
  policyLabel?: string
  /** The other words of the banner. What is left out stays English. */
  labels?: Partial<CookieConsentLabels>
  className?: string
}

/** A compact switch toggle. A required category has a badge that says it is always on. */
function Toggle({
  checked,
  disabled,
  onChange,
  label,
  alwaysOn,
  describedBy,
}: {
  checked: boolean
  disabled?: boolean
  onChange: (v: boolean) => void
  label: string
  alwaysOn: string
  describedBy?: string
}) {
  if (disabled) return h('span', { className: cookieConsentBadgeClass }, alwaysOn)
  const way = checked ? 'on' : 'off'
  return h(
    'button',
    {
      type: 'button',
      role: 'switch',
      'aria-checked': checked,
      'aria-label': label,
      'aria-describedby': describedBy,
      onClick: () => onChange(!checked),
      className: cookieConsentSwitchClass[way],
    },
    h('span', { className: cookieConsentSwitchThumbClass[way] }),
  )
}

function CookieIcon() {
  return h('div', { className: cookieConsentIconClass, 'aria-hidden': true }, '🍪')
}

/**
 * CookieConsent — batteries-included consent banner over `useCookieConsent()`.
 * Renders nothing once the user has consented.
 */
export const CookieConsent = React.forwardRef<HTMLDivElement, CookieConsentProps>(
  function CookieConsent({
    consent,
    position = 'bottom',
    title = 'We use cookies',
    description = 'We use cookies to run the site, remember your preferences, and measure traffic. Choose which to allow.',
    policyUrl,
    policyLabel = 'Cookie policy',
    labels,
    className,
  }: CookieConsentProps, ref) {
  const { state, acceptAll, rejectAll, savePreferences, setPreference } = consent
  const [settings, setSettings] = React.useState(false)
  const words = { ...COOKIE_CONSENT_DEFAULT_LABELS, ...labels }
  const id = React.useId()
  const customizeRef = React.useRef<HTMLButtonElement>(null)
  const settingsTitleRef = React.useRef<HTMLHeadingElement>(null)

  // The button that was pressed goes away with its view, so the focus moves
  // into the other one instead of falling back to the page.
  const turned = React.useRef(false)
  const turnTo = (view: boolean) => {
    turned.current = true
    setSettings(view)
  }
  React.useEffect(() => {
    if (!turned.current) return
    turned.current = false
    ;(settings ? settingsTitleRef.current : customizeRef.current)?.focus()
  }, [settings])

  if (!state.open) return null

  const policy = policyUrl
    ? h('a', { href: policyUrl, target: '_blank', rel: 'noreferrer', className: cookieConsentLinkClass }, policyLabel)
    : null

  // — compact prompt —
  const promptView = h(
    'div',
    { className: cookieConsentPromptClass },
    h(CookieIcon),
    h(
      'div',
      { className: cookieConsentTextClass },
      h('h2', { className: cookieConsentTitleClass }, title),
      h(
        'p',
        { className: cookieConsentDescriptionClass },
        description,
        policy ? h(React.Fragment, null, ' ', policy) : null,
      ),
    ),
    h(
      'div',
      { className: cookieConsentPromptActionsClass },
      h('button', { ref: customizeRef, type: 'button', className: cookieConsentQuietButtonClass, onClick: () => turnTo(true) }, words.customize),
      h('button', { type: 'button', className: cookieConsentOutlineButtonClass, onClick: () => rejectAll() }, words.rejectAll),
      h('button', { type: 'button', className: cookieConsentPrimaryButtonClass, onClick: () => acceptAll() }, words.acceptAll),
    ),
  )

  // — settings —
  const settingsView = h(
    'div',
    { className: cookieConsentSettingsClass },
    h(
      'div',
      { className: cookieConsentHeaderClass },
      h(CookieIcon),
      h(
        'div',
        { className: cookieConsentTextClass },
        h('h2', { ref: settingsTitleRef, tabIndex: -1, className: cookieConsentTitleClass }, words.settingsTitle),
        h('p', { className: cookieConsentDetailClass }, words.settingsDescription),
      ),
    ),
    h(
      'div',
      { className: cookieConsentListClass },
      ...state.categories.map((cat) =>
        h(
          'div',
          { key: cat.id, className: cookieConsentCategoryClass },
          h(
            'div',
            { className: cookieConsentTextClass },
            h('p', { className: cookieConsentLabelClass }, cat.label),
            cat.description ? h('p', { id: `${id}-${cat.id}`, className: cookieConsentDetailClass }, cat.description) : null,
          ),
          h(Toggle, {
            checked: !!state.preferences[cat.id],
            disabled: cat.required,
            label: cat.label,
            alwaysOn: words.alwaysOn,
            describedBy: cat.description ? `${id}-${cat.id}` : undefined,
            onChange: (v: boolean) => setPreference(cat.id, v),
          }),
        ),
      ),
    ),
    h(
      'div',
      { className: cookieConsentSettingsActionsClass },
      h('button', { type: 'button', className: cookieConsentBackButtonClass, onClick: () => turnTo(false) }, words.back),
      h('button', { type: 'button', className: cookieConsentOutlineButtonClass, onClick: () => acceptAll() }, words.acceptAll),
      h('button', { type: 'button', className: cookieConsentPrimaryButtonClass, onClick: () => savePreferences(state.preferences) }, words.save),
    ),
  )

  return h(
    'div',
    {
      ref,
      className: cn(cookieConsentClass, cookieConsentPositionClass[position], className),
      role: 'dialog',
      'aria-label': words.banner,
      'aria-modal': false,
    },
    h('div', { className: cookieConsentPanelClass }, settings ? settingsView : promptView),
  )
  },
)
