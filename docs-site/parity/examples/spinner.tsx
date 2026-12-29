import * as React from 'react'
import { Spinner } from '@refraction-ui/react-spinner'
import type { Examples } from '../main'

const row = 'flex flex-wrap items-center gap-4'

const examples: Examples = {
  sizes: () => (
    <div className={row}>
      <Spinner size="sm" />
      <Spinner />
      <Spinner size="lg" />
    </div>
  ),
  colors: () => (
    <div className={row}>
      <Spinner size="lg" className="text-primary" />
      <Spinner size="lg" className="text-success" />
      <Spinner size="lg" className="text-destructive" />
      <Spinner size="lg" className="text-muted-foreground" />
    </div>
  ),
  'beside-words': () => (
    <div className="flex w-80 max-w-full flex-col items-start gap-4">
      <div className="flex items-center gap-2">
        <Spinner size="sm" label="" />
        <span>Loading your messages</span>
      </div>
      <div className="flex items-center gap-2">
        <Spinner label="" />
        <span>Sending the answers</span>
      </div>
      <Spinner label="Loading the report" />
    </div>
  ),
  large: () => (
    <div className={row}>
      <Spinner className="h-16 w-16" />
      <Spinner className="h-32 w-32" label="Loading the page" />
    </div>
  ),
  rtl: () => (
    <div className="flex w-80 max-w-full items-center gap-2" dir="rtl">
      <Spinner size="lg" label="" />
      <span>Loading your messages</span>
    </div>
  ),
}
export default examples
