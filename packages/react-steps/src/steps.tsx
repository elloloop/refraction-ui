import * as React from 'react'
import {
  createSteps,
  createStep,
  createStepIndicator,
  createStepContent,
  createStepTitle,
  createStepTrigger,
  createStepDescription,
  stepsVariants,
  stepVariants,
  stepIndicatorVariants,
  stepContentVariants,
  stepTitleVariants,
  stepTriggerVariants,
  stepDescriptionVariants,
  type StepTitleLevel,
} from '@refraction-ui/steps'
import { cn } from '@refraction-ui/shared'

export interface StepsProps extends React.HTMLAttributes<HTMLDivElement> {
  orientation?: 'vertical' | 'horizontal'
}

export const Steps = React.forwardRef<HTMLDivElement, StepsProps>(
  function Steps({ className, orientation, ...props }, ref) {
    const api = createSteps(orientation)
    return (
      <div
        ref={ref}
        className={cn(stepsVariants({ orientation }), className)}
        {...api.dataAttributes}
        {...props}
      />
    )
  },
)

export interface StepProps extends React.HTMLAttributes<HTMLDivElement> {
  status?: 'completed' | 'active' | 'upcoming'
}

export const Step = React.forwardRef<HTMLDivElement, StepProps>(
  function Step({ className, status, ...props }, ref) {
    const api = createStep(status)
    return (
      <div
        ref={ref}
        className={cn(stepVariants({ status }), className)}
        {...api.dataAttributes}
        {...props}
      />
    )
  },
)

export interface StepIndicatorProps extends React.HTMLAttributes<HTMLDivElement> {
  status?: 'completed' | 'active' | 'upcoming'
}

export const StepIndicator = React.forwardRef<HTMLDivElement, StepIndicatorProps>(
  function StepIndicator({ className, status, ...props }, ref) {
    const api = createStepIndicator(status)
    return (
      <div
        ref={ref}
        className={cn(stepIndicatorVariants({ status }), className)}
        {...api.dataAttributes}
        {...props}
      />
    )
  },
)

export const StepContent = React.forwardRef<HTMLDivElement, React.HTMLAttributes<HTMLDivElement>>(
  function StepContent({ className, ...props }, ref) {
    const api = createStepContent()
    return (
      <div
        ref={ref}
        className={cn(stepContentVariants(), className)}
        {...api.dataAttributes}
        {...props}
      />
    )
  },
)

export interface StepTitleProps extends React.HTMLAttributes<HTMLHeadingElement> {
  /** The heading level that fits the page around the steps, or `div` for no heading. Defaults to `h4`. */
  as?: StepTitleLevel
}

export const StepTitle = React.forwardRef<HTMLHeadingElement, StepTitleProps>(
  function StepTitle({ className, as = 'h4', ...props }, ref) {
    const api = createStepTitle()
    // Every level takes the same ref and attributes; one name of them keeps the types simple.
    const Heading = as as 'h4'
    return (
      <Heading
        ref={ref}
        className={cn(stepTitleVariants(), className)}
        {...api.dataAttributes}
        {...props}
      />
    )
  },
)

/**
 * Makes a step one to press: a button inside its `StepTitle`, which reaches over
 * the whole step. Leave it out, or pass `disabled`, for a step nobody can go to.
 */
export const StepTrigger = React.forwardRef<HTMLButtonElement, React.ButtonHTMLAttributes<HTMLButtonElement>>(
  function StepTrigger({ className, type = 'button', ...props }, ref) {
    const api = createStepTrigger()
    return (
      <button
        ref={ref}
        type={type}
        className={cn(stepTriggerVariants(), className)}
        {...api.dataAttributes}
        {...props}
      />
    )
  },
)

export const StepDescription = React.forwardRef<HTMLParagraphElement, React.HTMLAttributes<HTMLParagraphElement>>(
  function StepDescription({ className, ...props }, ref) {
    const api = createStepDescription()
    return (
      <p
        ref={ref}
        className={cn(stepDescriptionVariants(), className)}
        {...api.dataAttributes}
        {...props}
      />
    )
  },
)
