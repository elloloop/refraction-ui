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
  paymentButtonLoadingClass,
  paymentButtonSpinnerClass,
  paymentButtonSpinnerIconClass,
  createPaymentSummary,
  handlePaymentMethodKey,
  PAYMENT_DEFAULT_LABELS,
  paymentSummaryClass,
  paymentItemsClass,
  paymentSumsClass,
  paymentLineClass,
  paymentLineTextClass,
  paymentAmountClass,
  paymentItemClass,
  paymentTotalClass,
  paymentDetailClass,
  paymentSumLabelClass,
  paymentSeparatorClass,
  paymentMethodsClass,
  paymentMethodListClass,
  paymentMethodClass,
  paymentMethodIconClass,
  paymentMethodTextClass,
  paymentMethodMarkClass,
  type PaymentLabels,
  type PaymentLine,
  type PaymentMethod as CorePaymentMethod,
  type PaymentProps as CorePaymentProps,
  type PaymentSummaryOptions,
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

export interface PaymentButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  /** While it pays: a spinner in the place of the words, which stay its name, and a press does nothing. */
  loading?: boolean
}

/** A press that does nothing, as on a disabled button. */
function ignoreClick(event: React.MouseEvent) {
  event.preventDefault()
  event.stopPropagation()
}

export const PaymentButton = React.forwardRef<HTMLButtonElement, PaymentButtonProps>(
  function PaymentButton({ className, loading = false, onClick, children, ...props }, ref) {
    return (
      <button
        ref={ref}
        className={cn(loading ? paymentButtonLoadingClass : paymentButtonClass, className)}
        data-loading={loading ? '' : undefined}
        aria-busy={loading || undefined}
        aria-disabled={loading || undefined}
        // Not `disabled`, so that the focus stays on it.
        onClick={loading ? ignoreClick : onClick}
        {...props}
      >
        {children}
        {loading && (
          <span data-button-spinner="" className={paymentButtonSpinnerClass}>
            <svg className={paymentButtonSpinnerIconClass} fill="none" viewBox="0 0 24 24" aria-hidden="true">
              <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4" />
              <path
                className="opacity-75"
                fill="currentColor"
                d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"
              />
            </svg>
          </span>
        )}
      </button>
    )
  }
);

export interface PaymentSummaryProps
  extends Omit<React.HTMLAttributes<HTMLElement>, 'children'>,
    PaymentSummaryOptions {}

function Line({ line, item = false }: { line: PaymentLine; item?: boolean }) {
  return (
    <>
      <span className={cn(paymentLineTextClass, item ? paymentItemClass : paymentSumLabelClass)}>
        {line.label}
        {line.details.map((detail) => (
          <span key={detail} className={paymentDetailClass}>
            {detail}
          </span>
        ))}
      </span>
      <span className={cn(paymentAmountClass, item && paymentItemClass)}>{line.amount}</span>
    </>
  );
}

/** What is bought and what it costs, added up. */
export const PaymentSummary = React.forwardRef<HTMLElement, PaymentSummaryProps>(
  function PaymentSummary(
    { items, taxAmount, shippingAmount, currency, locale, formatAmount, labels, className, ...props },
    ref,
  ) {
    const summary = createPaymentSummary({ items, taxAmount, shippingAmount, currency, locale, formatAmount, labels });
    return (
      <section
        ref={ref}
        aria-label={summary.title}
        data-slot="payment-summary"
        className={cn(paymentSummaryClass, className)}
        {...props}
      >
        <h3 className={paymentTitleClass}>{summary.title}</h3>
        <ul role="list" className={paymentItemsClass}>
          {summary.items.map((line) => (
            <li key={line.id} className={paymentLineClass}>
              <Line line={line} item />
            </li>
          ))}
        </ul>
        <hr className={paymentSeparatorClass} />
        <ul role="list" className={cn(paymentItemsClass, paymentSumsClass)}>
          {summary.sums.map((line) => (
            <li key={line.id} className={paymentLineClass}>
              <Line line={line} />
            </li>
          ))}
        </ul>
        <hr className={paymentSeparatorClass} />
        <p className={cn(paymentLineClass, paymentTotalClass, 'm-0')}>
          <span className={paymentLineTextClass}>{summary.total.label}</span>
          <span className={paymentAmountClass}>{summary.total.amount}</span>
        </p>
      </section>
    );
  }
);

/** A way to pay. */
export interface PaymentMethod extends CorePaymentMethod {
  /** An icon in front of the title, such as the sign of a card. */
  icon?: React.ReactNode;
}

export interface PaymentMethodsProps
  extends Omit<React.FieldsetHTMLAttributes<HTMLFieldSetElement>, 'children' | 'defaultValue' | 'onChange'> {
  /** The ways to pay. */
  methods: PaymentMethod[];
  /** The id of the chosen method, when your code keeps track of it. */
  value?: string;
  /** The id of the method that is chosen at first. Default the first one. */
  defaultValue?: string;
  onValueChange?: (id: string) => void;
  /** The name under which a form sends the id. */
  name?: string;
  labels?: Partial<Pick<PaymentLabels, 'paymentMethod'>>;
}

/** The ways to pay, one of which is chosen. */
export const PaymentMethods = React.forwardRef<HTMLFieldSetElement, PaymentMethodsProps>(
  function PaymentMethods(
    { methods, value, defaultValue, onValueChange, name: fieldName, labels, className, onKeyDown, ...props },
    ref,
  ) {
    const ownName = React.useId();
    const title = labels?.paymentMethod ?? PAYMENT_DEFAULT_LABELS.paymentMethod;
    const [chosen, setChosen] = React.useState(defaultValue);
    const known = (id: string | undefined) => methods.some((method) => method.id === id);
    const current = value ?? (known(chosen) ? chosen : methods[0]?.id);
    return (
      <fieldset
        ref={ref}
        role="radiogroup"
        aria-label={title}
        data-slot="payment-methods"
        className={cn(paymentMethodsClass, className)}
        onKeyDown={(event) => {
          onKeyDown?.(event);
          if (!event.defaultPrevented) handlePaymentMethodKey(event, event.currentTarget);
        }}
        {...props}
      >
        <h3 className={paymentTitleClass}>{title}</h3>
        <div className={paymentMethodListClass}>
          {methods.map(({ id, title: name, description, icon }) => (
            <label key={id} className={paymentMethodClass}>
              {icon && (
                <span aria-hidden="true" className={paymentMethodIconClass}>
                  {icon}
                </span>
              )}
              <span className={paymentMethodTextClass}>
                {name}
                {description && <span className={paymentDetailClass}>{description}</span>}
              </span>
              <input
                type="radio"
                name={fieldName ?? ownName}
                value={id}
                checked={id === current}
                onChange={() => {
                  setChosen(id);
                  onValueChange?.(id);
                }}
                className={paymentMethodMarkClass}
              />
            </label>
          ))}
        </div>
      </fieldset>
    );
  }
);
