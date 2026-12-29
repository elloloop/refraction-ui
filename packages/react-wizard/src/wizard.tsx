import * as React from 'react'
import {
  createWizard,
  clampStepIndex,
  getStepState,
  getNextIndex,
  getPrevIndex,
  canAdvance,
  showStep,
  wizardVariants,
  wizardRailVariants,
  wizardStepItemVariants,
  wizardStepIndicatorVariants,
  wizardStepTextVariants,
  wizardStepLabelVariants,
  wizardStepOptionalClass,
  wizardConnectorVariants,
  wizardContentClass,
  wizardFooterClass,
  wizardStepTriggerVariants,
  type WizardStep,
  type WizardOrientation,
} from '@refraction-ui/wizard'
import { Button } from '@refraction-ui/react-button'
import { cn } from '@refraction-ui/shared'

export type { WizardStep, WizardOrientation }

// ---------------------------------------------------------------------------
// Context
// ---------------------------------------------------------------------------

interface WizardContextValue {
  currentIndex: number
  steps: WizardStep[]
  orientation: WizardOrientation
}

const WizardContext = React.createContext<WizardContextValue | null>(null)

function useWizardContext(): WizardContextValue {
  const ctx = React.useContext(WizardContext)
  if (!ctx) throw new Error('useWizardContext must be used inside <Wizard>')
  return ctx
}

// ---------------------------------------------------------------------------
// Props
// ---------------------------------------------------------------------------

export interface WizardProps extends Omit<React.HTMLAttributes<HTMLDivElement>, 'onChange' | 'children'> {
  /** Step definitions for the rail. */
  steps: WizardStep[]
  /** Controlled current step index (0-based). */
  step?: number
  /** Initial step index for uncontrolled usage. */
  defaultStep?: number
  /** Called when the current step changes (Back/Next). */
  onStepChange?: (index: number) => void
  /** Called when the user completes the final step. */
  onComplete?: () => void
  /** Orientation of the step rail. Default `'vertical'`. */
  orientation?: WizardOrientation
  /** Label for the Next button. */
  nextLabel?: React.ReactNode
  /** Label for the Back button. */
  backLabel?: React.ReactNode
  /** Label for the button on the final step. */
  completeLabel?: React.ReactNode
  /** Label for the Skip button (shown on optional steps only). */
  skipLabel?: React.ReactNode
  /** What an optional step says below its label. */
  optionalLabel?: React.ReactNode
  /** What a screen reader calls the list of steps. */
  progressLabel?: string
  /**
   * Work is under way, such as sending the answers: the main button shows a
   * spinner, and the wizard stays on its step.
   */
  loading?: boolean
  /** The words beside that spinner, such as `Sending…`. */
  loadingLabel?: string
  /**
   * Lets a press on a finished step go back to it, with the same `onStepChange`
   * as Back.
   */
  openFinishedSteps?: boolean
  /**
   * Content for the active step. Either pass a render prop that receives the
   * current step index, or plain children shown for every step.
   */
  children?: React.ReactNode | ((currentIndex: number) => React.ReactNode)
}

// ---------------------------------------------------------------------------
// Wizard
// ---------------------------------------------------------------------------

/**
 * Wizard — a multi-step flow orchestration component.
 *
 * Renders a step rail (vertical by default) alongside the active step content
 * and a footer with Back / Skip (optional steps) / Next-or-Complete actions.
 * Supports controlled (`step` / `onStepChange`) and uncontrolled
 * (`defaultStep`) usage. Logic and styles come from the headless
 * `@refraction-ui/wizard` core.
 *
 * @example
 * ```tsx
 * <Wizard steps={steps} onComplete={handleComplete}>
 *   {(index) => <StepContent stepIndex={index} />}
 * </Wizard>
 * ```
 */
export const Wizard = React.forwardRef<HTMLDivElement, WizardProps>(
  function Wizard(
    {
      steps,
      step: stepProp,
      defaultStep = 0,
      onStepChange,
      onComplete,
      orientation = 'vertical',
      nextLabel = 'Next',
      backLabel = 'Back',
      completeLabel = 'Complete',
      skipLabel = 'Skip',
      optionalLabel = '(Optional)',
      progressLabel = 'Progress',
      loading = false,
      loadingLabel,
      openFinishedSteps = false,
      children,
      className,
      ...props
    },
    ref,
  ) {
    const isControlled = stepProp !== undefined
    const [internal, setInternal] = React.useState(defaultStep)
    const currentIndex = clampStepIndex(isControlled ? stepProp : internal, steps.length)
    const id = React.useId()

    const goTo = (index: number) => {
      if (index === currentIndex) return
      if (!isControlled) setInternal(index)
      onStepChange?.(index)
    }

    const advance = () => {
      if (canAdvance(currentIndex, steps.length)) goTo(getNextIndex(currentIndex, steps.length))
      else onComplete?.()
    }

    const railRef = React.useRef<HTMLElement>(null)
    React.useEffect(() => {
      if (railRef.current) showStep(railRef.current, currentIndex)
    }, [currentIndex, orientation])

    const stepStates = React.useMemo(
      () => getStepState(steps, currentIndex),
      [steps, currentIndex],
    )

    const isLastStep = !canAdvance(currentIndex, steps.length)
    const currentStep = steps[currentIndex]
    const isOptional = currentStep?.optional ?? false

    const api = createWizard({
      currentIndex,
      count: steps.length,
      orientation,
    })

    return (
      <WizardContext.Provider value={{ currentIndex, steps, orientation }}>
        <div
          ref={ref}
          className={cn(wizardVariants({ orientation }), className)}
          {...api.ariaProps}
          {...api.dataAttributes}
          {...props}
        >
          {/* Step Rail */}
          <nav
            ref={railRef}
            aria-label={progressLabel}
            className={wizardRailVariants({ orientation })}
          >
            {stepStates.map((state, i) => {
              const isLast = i === stepStates.length - 1
              const current = state.status === 'current' ? 'step' : undefined
              const opens = openFinishedSteps && state.status !== 'upcoming'
              return (
                <div
                  key={state.step.id}
                  data-slot="step"
                  className={wizardStepItemVariants({
                    orientation,
                    status: state.status,
                  })}
                >
                  <span
                    id={`${id}-${i}-number`}
                    data-slot="step-indicator"
                    aria-current={opens ? undefined : current}
                    className={wizardStepIndicatorVariants({ status: state.status })}
                  >
                    {state.status === 'complete' ? (
                      <CheckIcon />
                    ) : (
                      <span>{state.index + 1}</span>
                    )}
                  </span>
                  <div className={wizardStepTextVariants({ orientation })}>
                    <span
                      className={wizardStepLabelVariants({ status: state.status })}
                    >
                      {opens ? (
                        <button
                          type="button"
                          id={`${id}-${i}-name`}
                          // Its number and whether it is optional are part of its name.
                          aria-labelledby={[
                            `${id}-${i}-number`,
                            `${id}-${i}-name`,
                            state.step.optional ? `${id}-${i}-optional` : '',
                          ].join(' ').trim()}
                          data-slot="step-trigger"
                          aria-current={current}
                          disabled={loading}
                          className={wizardStepTriggerVariants()}
                          onClick={() => goTo(state.index)}
                        >
                          {state.step.label}
                        </button>
                      ) : (
                        state.step.label
                      )}
                    </span>
                    {state.step.optional && (
                      <span id={`${id}-${i}-optional`} className={wizardStepOptionalClass}>{optionalLabel}</span>
                    )}
                  </div>
                  {!isLast && (
                    <div
                      aria-hidden="true"
                      className={wizardConnectorVariants({
                        orientation,
                        complete: state.status === 'complete' ? 'true' : 'false',
                      })}
                    />
                  )}
                </div>
              )
            })}
          </nav>

          {/* Content + Footer */}
          <div className={wizardContentClass}>
            <div className="flex-1">
              {typeof children === 'function' ? children(currentIndex) : children}
            </div>

            <div className={wizardFooterClass}>
              <Button
                variant="outline"
                disabled={currentIndex === 0 || loading}
                onClick={() => goTo(getPrevIndex(currentIndex))}
              >
                {backLabel}
              </Button>

              {isOptional && (
                <Button variant="outline" disabled={loading} onClick={advance}>
                  {skipLabel}
                </Button>
              )}

              <Button loading={loading} loadingLabel={loadingLabel} onClick={advance}>
                {isLastStep ? completeLabel : nextLabel}
              </Button>
            </div>
          </div>
        </div>
      </WizardContext.Provider>
    )
  },
)

// ---------------------------------------------------------------------------
// useWizard hook (for children that need context access)
// ---------------------------------------------------------------------------

/**
 * Access wizard state from within a child component rendered inside `<Wizard>`.
 */
export function useWizard(): WizardContextValue {
  return useWizardContext()
}

// ---------------------------------------------------------------------------
// Internal icons (no external dep — SVG inline)
// ---------------------------------------------------------------------------

function CheckIcon() {
  return (
    <svg
      aria-hidden="true"
      xmlns="http://www.w3.org/2000/svg"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth={2.5}
      strokeLinecap="round"
      strokeLinejoin="round"
      className="size-4"
    >
      <polyline points="20 6 9 17 4 12" />
    </svg>
  )
}
