/** One colour on offer: its value, what it is called, and what paints it. */
export interface SwatchOption<V extends string = string> {
  value: V
  /** The colour's name, read out by a screen reader and shown as a tooltip. */
  label: string
  /** The background class of its swatch: a token class such as `bg-primary`. */
  swatchClassName?: string
  /** The colour of its swatch, in place of a class: one that is only known while the app runs, such as `#0d9488`. */
  color?: string
}

/** The option shown as chosen: the one with `value`, else the first, so that one always is. */
export function chosenSwatch<V extends string>(options: readonly SwatchOption<V>[], value: V): SwatchOption<V> | undefined {
  return options.find((option) => option.value === value) ?? options[0]
}
