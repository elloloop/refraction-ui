import {
  canAdvance,
  getNextIndex,
  getPrevIndex,
  getStepState,
  showStep,
  wizardConnectorVariants,
  wizardStepIndicatorVariants,
  wizardStepItemVariants,
  wizardStepLabelVariants,
  wizardStepTriggerVariants,
  type WizardOrientation,
  type WizardStep,
} from '@refraction-ui/wizard'

/** Lets the buttons of every wizard on the page go from step to step. */
export function initWizards(): void {
  document.querySelectorAll<HTMLElement>('[data-rfr-wizard]').forEach((root) => {
    if (root.hasAttribute('data-rfr-wizard-init')) return
    root.setAttribute('data-rfr-wizard-init', '')

    // Not those of another wizard in this one.
    const parts = (name: string) =>
      [...root.querySelectorAll<HTMLElement>(`[data-rfr-wizard-${name}]`)].filter((el) => el.closest('[data-rfr-wizard]') === root)
    const steps: WizardStep[] = parts('item').map((item) => ({ id: '', label: '', optional: item.dataset.rfrWizardItem === 'optional' }))
    const orientation = root.dataset.orientation as WizardOrientation
    const check = root.querySelector<HTMLTemplateElement>('template[data-rfr-wizard-check]')
    const [rail] = parts('rail')
    const opensFinished = rail.dataset.rfrWizardRail === 'opens'
    const [back] = parts('back') as HTMLButtonElement[]
    const [skip] = parts('skip')
    const [next] = parts('next')
    let current = Number(root.dataset.step)

    /** Puts a button around the label of a step that can be opened, and takes it away from one that cannot. */
    function setTrigger(label: HTMLElement, opens: boolean): HTMLElement | undefined {
      const trigger = label.querySelector<HTMLElement>('[data-slot=step-trigger]')
      if (!opens) {
        trigger?.replaceWith(...trigger.childNodes)
        return undefined
      }
      if (trigger) return trigger
      const button = document.createElement('button')
      button.type = 'button'
      button.id = label.dataset.rfrWizardNameId ?? ''
      button.setAttribute('aria-labelledby', label.dataset.rfrWizardNamedBy ?? '')
      button.dataset.slot = 'step-trigger'
      button.className = wizardStepTriggerVariants()
      button.append(...label.childNodes)
      label.append(button)
      return button
    }

    function show(index: number) {
      if (index === current) return
      current = index
      root.dataset.step = String(index)
      const items = parts('item')
      const indicators = parts('indicator')
      const labels = parts('label')
      const connectors = parts('connector')
      getStepState(steps, index).forEach(({ status }, i) => {
        items[i].className = wizardStepItemVariants({ orientation, status })
        indicators[i].className = wizardStepIndicatorVariants({ status })
        const trigger = setTrigger(labels[i], opensFinished && status !== 'upcoming')
        for (const el of [indicators[i], trigger]) el?.removeAttribute('aria-current')
        if (status === 'current') (trigger ?? indicators[i]).setAttribute('aria-current', 'step')
        const number = document.createElement('span')
        number.textContent = String(i + 1)
        indicators[i].replaceChildren(status === 'complete' && check ? check.content.cloneNode(true) : number)
        labels[i].className = wizardStepLabelVariants({ status })
        if (connectors[i])
          connectors[i].className = wizardConnectorVariants({ orientation, complete: status === 'complete' ? 'true' : 'false' })
      })
      for (const content of parts('content')) content.hidden = content.dataset.rfrWizardContent !== String(index)
      back.disabled = index === 0
      skip.hidden = !steps[index]?.optional
      next.textContent = next.dataset[canAdvance(index, steps.length) ? 'next' : 'complete'] ?? ''
      showStep(rail, index)
      root.dispatchEvent(new CustomEvent('rfr-wizard-step', { bubbles: true, detail: { index } }))
    }

    function advance() {
      if (canAdvance(current, steps.length)) show(getNextIndex(current, steps.length))
      else root.dispatchEvent(new CustomEvent('rfr-wizard-complete', { bubbles: true }))
    }

    back.addEventListener('click', () => show(getPrevIndex(current)))
    skip.addEventListener('click', advance)
    next.addEventListener('click', advance)
    rail.addEventListener('click', (event) => {
      const trigger = (event.target as Element).closest('[data-slot=step-trigger]')
      if (trigger) show(parts('label').findIndex((label) => label.contains(trigger)))
    })
    showStep(rail, current)
  })
}
