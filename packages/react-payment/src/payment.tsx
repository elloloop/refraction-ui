import * as React from 'react';
import {
  createPayment,
  paymentVariants,
  paymentHeaderClass,
  paymentTitleClass,
  paymentDescriptionClass,
  paymentContentClass,
  paymentFooterClass,
  paymentButtonClass,
  type PaymentProps as CorePaymentProps,
} from '@refraction-ui/payment';
import { cn } from '@refraction-ui/shared';

export interface PaymentProps extends React.HTMLAttributes<HTMLDivElement>, CorePaymentProps {
  /** Dims the card and keeps the pointer and the keyboard out of it, so nobody pays twice. */
  disabled?: boolean;
}

/** The card of a checkout: the parts below, or any fields and actions, go inside. */
export const Payment = React.forwardRef<HTMLDivElement, PaymentProps>(
  function Payment({ className, disabled, ...props }, ref) {
    const api = createPayment({ disabled });
    const cardRef = React.useRef<HTMLDivElement>(null);
    React.useImperativeHandle(ref, () => cardRef.current as HTMLDivElement);

    // Set by hand: React 18 and React 19 do not take the same value for `inert`.
    React.useEffect(() => {
      const card = cardRef.current;
      if (!disabled || !card) return;
      card.setAttribute('inert', '');
      return () => card.removeAttribute('inert');
    }, [disabled]);

    return (
      <div
        ref={cardRef}
        className={cn(paymentVariants({ disabled: disabled ? 'true' : 'false' }), className)}
        {...api.props}
        {...props}
      />
    );
  }
);

export interface PaymentHeaderProps extends React.HTMLAttributes<HTMLDivElement> {}

export const PaymentHeader = React.forwardRef<HTMLDivElement, PaymentHeaderProps>(
  function PaymentHeader({ className, ...props }, ref) {
    return (
      <div ref={ref} className={cn(paymentHeaderClass, className)} {...props} />
    )
  }
);

export interface PaymentTitleProps extends React.HTMLAttributes<HTMLHeadingElement> {}

export const PaymentTitle = React.forwardRef<HTMLHeadingElement, PaymentTitleProps>(
  function PaymentTitle({ className, ...props }, ref) {
    return (
      <h3 ref={ref} className={cn(paymentTitleClass, className)} {...props} />
    )
  }
);

export interface PaymentDescriptionProps extends React.HTMLAttributes<HTMLParagraphElement> {}

export const PaymentDescription = React.forwardRef<HTMLParagraphElement, PaymentDescriptionProps>(
  function PaymentDescription({ className, ...props }, ref) {
    return (
      <p ref={ref} className={cn(paymentDescriptionClass, className)} {...props} />
    )
  }
);

export interface PaymentContentProps extends React.HTMLAttributes<HTMLDivElement> {}

export const PaymentContent = React.forwardRef<HTMLDivElement, PaymentContentProps>(
  function PaymentContent({ className, ...props }, ref) {
    return (
      <div ref={ref} className={cn(paymentContentClass, className)} {...props} />
    )
  }
);

export interface PaymentFooterProps extends React.HTMLAttributes<HTMLDivElement> {}

export const PaymentFooter = React.forwardRef<HTMLDivElement, PaymentFooterProps>(
  function PaymentFooter({ className, ...props }, ref) {
    return (
      <div ref={ref} className={cn(paymentFooterClass, className)} {...props} />
    )
  }
);

export interface PaymentButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {}

export const PaymentButton = React.forwardRef<HTMLButtonElement, PaymentButtonProps>(
  function PaymentButton({ className, ...props }, ref) {
    return (
      <button
        ref={ref}
        className={cn(paymentButtonClass, className)}
        {...props}
      />
    )
  }
);
