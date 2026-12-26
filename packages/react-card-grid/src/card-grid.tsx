import * as React from 'react'
import { cardGridVariants, createCardGrid, type CardGridProps } from '@refraction-ui/card-grid'
import { cn } from '@refraction-ui/shared'

export interface ReactCardGridProps extends React.HTMLAttributes<HTMLDivElement>, CardGridProps {}

export const CardGrid = React.forwardRef<HTMLDivElement, ReactCardGridProps>(
  function CardGrid({ className, columns, style, ...props }, ref) {
    const api = createCardGrid({ columns })
    return (
      <div
        ref={ref}
        className={cn(cardGridVariants(), className)}
        style={columns == null ? style : ({ '--rfr-card-grid-columns': columns, ...style } as React.CSSProperties)}
        {...api.dataAttributes}
        {...props}
      />
    )
  }
)
