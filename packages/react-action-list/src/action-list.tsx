import * as React from 'react'
import {
  createActionListItem,
  actionListClass,
  actionListItemVariants,
  actionListItemBodyClass,
  actionListItemTitleClass,
  actionListItemDescriptionClass,
  actionListItemMetaClass,
  actionListItemTrailingClass,
  type ActionListDensity,
} from '@refraction-ui/action-list'
import { cn } from '@refraction-ui/shared'

export type { ActionListDensity }

export interface ActionListProps extends React.HTMLAttributes<HTMLUListElement> {}

/** ActionList — a vertical list whose rows are each one action. Renders a `<ul>`. */
export const ActionList = React.forwardRef<HTMLUListElement, ActionListProps>(function ActionList(
  { className, ...props },
  ref,
) {
  return <ul ref={ref} className={cn(actionListClass, className)} data-slot="action-list" {...props} />
})

export interface ActionListItemProps
  extends Omit<React.ButtonHTMLAttributes<HTMLButtonElement>, 'title' | 'type'> {
  /** Primary line (required). */
  title: React.ReactNode
  /** Optional supporting line under the title. */
  description?: React.ReactNode
  /** Optional tertiary line (owner, tags, ids). */
  meta?: React.ReactNode
  /** Optional trailing column (dates, sizes, counts). */
  trailing?: React.ReactNode
  /** Row padding. Defaults to `default`. */
  density?: ActionListDensity
  /**
   * The place the row leads to. It is then an `<a>`, which opens in a new tab
   * like any link. A `disabled` row stays a button that nobody can press.
   */
  href?: string
  /** Where the link opens, as on an `<a>`. */
  target?: React.HTMLAttributeAnchorTarget
  /** The `rel` of the link, as on an `<a>`. */
  rel?: string
  /**
   * Draws the link in place of `<a>`, such as the one of a router. It gets all
   * the props of the link, its content among them.
   */
  renderLink?: (props: React.ComponentPropsWithRef<'a'> & { href: string }) => React.ReactElement
}

/**
 * ActionListItem — one row: an `<li>` holding a full-width native button, or
 * a link with `href`, with a title, optional supporting lines and a trailing
 * column. The ref and all other props go to the button or link.
 */
export const ActionListItem = React.forwardRef<HTMLButtonElement, ActionListItemProps>(
  function ActionListItem(
    {
      title,
      description,
      meta,
      trailing,
      density = 'default',
      disabled,
      href,
      target,
      rel,
      renderLink,
      className,
      ...props
    },
    ref,
  ) {
    const api = createActionListItem({ disabled, density })
    const row = {
      className: cn(actionListItemVariants({ density }), className),
      ...api.ariaProps,
      ...api.dataAttributes,
      ...props,
      children: (
        <>
          <span className={actionListItemBodyClass}>
            <span className={actionListItemTitleClass}>{title}</span>
            {description != null && (
              <span className={actionListItemDescriptionClass}>{description}</span>
            )}
            {meta != null && <span className={actionListItemMetaClass}>{meta}</span>}
          </span>
          {trailing != null && <span className={actionListItemTrailingClass}>{trailing}</span>}
        </>
      ),
    }

    if (href === undefined || disabled) {
      return (
        <li>
          <button ref={ref} type="button" disabled={disabled} {...row} />
        </li>
      )
    }
    const link = {
      ...(row as React.ComponentPropsWithoutRef<'a'>),
      ref: ref as unknown as React.Ref<HTMLAnchorElement>,
      href,
      target,
      rel,
    }
    return <li>{renderLink ? renderLink(link) : <a {...link} />}</li>
  },
)
