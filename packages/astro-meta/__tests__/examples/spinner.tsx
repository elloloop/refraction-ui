import { Spinner } from '@refraction-ui/react-spinner'

export const sizes = (
  <div>
    <Spinner size="sm" />
    <Spinner />
    <Spinner size="lg" className="h-16 w-16" />
  </div>
)

export const besideWords = (
  <p>
    <Spinner size="sm" label="" /> Saving the plan
  </p>
)
