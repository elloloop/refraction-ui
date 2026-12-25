import { Toast, Toaster, ToastProvider } from '@refraction-ui/react-toast'

const entry = { id: 'toast', duration: 0, createdAt: 0 }
const AstroToast = Toast as never as React.FC<Record<string, unknown>>

export default {
  react: (
    <div>
      <Toast
        entry={{ ...entry, variant: 'success', title: 'Published', message: 'Your changes are live.' }}
        onDismiss={() => {}}
      />
      <Toast
        entry={{ ...entry, variant: 'default', message: 'Draft deleted.', action: { label: 'Undo', onClick: () => {} } }}
        onDismiss={() => {}}
      />
      <Toast entry={{ ...entry, variant: 'error', message: 'Not saved.' }} />
    </div>
  ),
  astro: (
    <div>
      <AstroToast duration={0} variant="success" title="Published" message="Your changes are live." />
      <AstroToast duration={0} actionLabel="Undo">
        Draft deleted.
      </AstroToast>
      <AstroToast duration={0} variant="error" message="Not saved." dismissible={false} />
    </div>
  ),
}

export const toaster = {
  react: (
    <ToastProvider>
      <Toaster />
    </ToastProvider>
  ),
  astro: <Toaster />,
}
