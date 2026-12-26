import { FeedbackButton, FeedbackDialog } from '@refraction-ui/react-feedback-dialog'
import type { Pair } from '../to-astro'

const dialog = (open: boolean) => (
  <FeedbackDialog open={open}>
    <FeedbackButton>Tell us</FeedbackButton>
  </FeedbackDialog>
)

const pair = (open: boolean): Pair => ({
  react: dialog(open),
  astro: dialog(open),
  unwrap: '[data-rfr-feedback-trigger], [data-rfr-feedback-form]',
})

export default pair(true)

export const closed = pair(false)

const inFrench = (
  <FeedbackDialog
    open
    labels={{ title: 'Écrivez-nous', description: 'Ce qui marche, et ce qui gêne.', comment: 'Votre avis', commentPlaceholder: 'Votre avis…', cancel: 'Annuler', submit: 'Envoyer' }}
  >
    <FeedbackButton>Votre avis</FeedbackButton>
  </FeedbackDialog>
)

export const labels: Pair = { ...pair(true), react: inFrench, astro: inFrench }
