export interface PaymentProps {
  disabled?: boolean;
}

export interface PaymentAPI {
  props: PaymentProps;
}

export function createPayment(props: PaymentProps = {}): PaymentAPI {
  return {
    props: {
      ...props,
      'data-slot': 'payment',
    } as PaymentProps & Record<string, unknown>,
  };
}

/** Something that is bought. */
export interface PaymentItem {
  id: string;
  name: string;
  /** A few words under the name. */
  description?: string;
  /** What one of it costs. */
  price: number;
  /** How many of it. Default 1. */
  quantity?: number;
}

/** A way to pay. */
export interface PaymentMethod {
  id: string;
  title: string;
  /** A few words under the title. */
  description?: string;
}

/** The words of a payment. */
export interface PaymentLabels {
  orderSummary: string;
  paymentMethod: string;
  subtotal: string;
  tax: string;
  shipping: string;
  total: string;
}

export const PAYMENT_DEFAULT_LABELS: PaymentLabels = {
  orderSummary: 'Order Summary',
  paymentMethod: 'Payment Method',
  subtotal: 'Subtotal',
  tax: 'Tax',
  shipping: 'Shipping',
  total: 'Total',
};

export interface PaymentSummaryOptions {
  /** What is bought. */
  items: PaymentItem[];
  /** The tax on top. Its line is only there when it is more than 0. */
  taxAmount?: number;
  /** The shipping on top. Its line is only there when it is more than 0. */
  shippingAmount?: number;
  /** The currency of all amounts, such as `EUR`. Default `USD`. */
  currency?: string;
  /** The language that the amounts are written in. Default `en-US`. */
  locale?: string;
  /** Writes an amount in your own way, in place of `currency` and `locale`. */
  formatAmount?: (amount: number) => string;
  labels?: Partial<PaymentLabels>;
}

/** One line of a summary: what it says, and what it costs. */
export interface PaymentLine {
  id: string;
  label: string;
  /** What is said under it, each on a line of its own. */
  details: string[];
  amount: string;
}

export interface PaymentSummary {
  title: string;
  items: PaymentLine[];
  /** The subtotal, and the tax and the shipping where there are any. */
  sums: PaymentLine[];
  total: PaymentLine;
}

/** The lines of an order, added up and written out. */
export function createPaymentSummary({
  items,
  taxAmount = 0,
  shippingAmount = 0,
  currency = 'USD',
  locale = 'en-US',
  formatAmount = (amount) => new Intl.NumberFormat(locale, { style: 'currency', currency }).format(amount),
  labels: ownLabels,
}: PaymentSummaryOptions): PaymentSummary {
  const labels = { ...PAYMENT_DEFAULT_LABELS, ...ownLabels };
  const subtotal = items.reduce((sum, { price, quantity = 1 }) => sum + price * quantity, 0);
  const line = (id: string, label: string, amount: number, details: string[] = []): PaymentLine => ({
    id,
    label,
    details,
    amount: formatAmount(amount),
  });
  return {
    title: labels.orderSummary,
    items: items.map(({ id, name, description, price, quantity = 1 }) =>
      line(id, name, price * quantity, [
        ...(description ? [description] : []),
        ...(quantity > 1 ? [`${quantity} × ${formatAmount(price)}`] : []),
      ]),
    ),
    sums: [
      line('subtotal', labels.subtotal, subtotal),
      ...(taxAmount > 0 ? [line('tax', labels.tax, taxAmount)] : []),
      ...(shippingAmount > 0 ? [line('shipping', labels.shipping, shippingAmount)] : []),
    ],
    total: line('total', labels.total, subtotal + taxAmount + shippingAmount),
  };
}

/** Home and End choose the first and the last method. The browser's own radio buttons only know the arrow keys. */
export function handlePaymentMethodKey(
  event: Pick<KeyboardEvent, 'key' | 'ctrlKey' | 'metaKey' | 'altKey' | 'preventDefault'>,
  group: HTMLElement,
): void {
  if ((event.key !== 'Home' && event.key !== 'End') || event.ctrlKey || event.metaKey || event.altKey) return;
  const radios = group.querySelectorAll<HTMLInputElement>('input[type="radio"]');
  const radio = radios[event.key === 'Home' ? 0 : radios.length - 1];
  if (!radio) return;
  event.preventDefault();
  radio.focus();
  radio.click();
}
