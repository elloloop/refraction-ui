import {
  canAdvance,
  getNextIndex,
  getPrevIndex,
  getStepState,
  wizardConnectorVariants,
  wizardStepIndicatorVariants,
  wizardStepItemVariants,
  wizardStepLabelVariants,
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
    const [back] = parts('back') as HTMLButtonElement[]
    const [skip] = parts('skip')
    const [next] = parts('next')
    let current = Number(root.dataset.step)

    function show(index: number) {
      current = index
      root.dataset.step = String(index)
      const items = parts('item')
      const indicators = parts('indicator')
      const labels = parts('label')
      const connectors = parts('connector')
      getStepState(steps, index).forEach(({ status }, i) => {
        items[i].className = wizardStepItemVariants({ orientation, status })
        indicators[i].className = wizardStepIndicatorVariants({ status })
        if (status === 'current') indicators[i].setAttribute('aria-current', 'step')
        else indicators[i].removeAttribute('aria-current')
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
      root.dispatchEvent(new CustomEvent('rfr-wizard-step', { bubbles: true, detail: { index } }))
    }

    function advance() {
      if (canAdvance(current, steps.length)) show(getNextIndex(current, steps.length))
      else root.dispatchEvent(new CustomEvent('rfr-wizard-complete', { bubbles: true }))
    }

    back.addEventListener('click', () => show(getPrevIndex(current)))
    skip.addEventListener('click', advance)
    next.addEventListener('click', advance)
  })
}
