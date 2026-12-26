import { LinkPreview } from '@refraction-ui/react-link-preview'

const icon =
  'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32"><rect width="32" height="32" rx="8" fill="slateblue"/><path d="M11 9h11v3h-7v3h6v3h-6v3h7v3H11z" fill="white"/></svg>'

const image =
  'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 200"><defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="slateblue"/><stop offset="1" stop-color="deepskyblue"/></linearGradient></defs><rect width="640" height="200" fill="url(%23g)"/><circle cx="500" cy="40" r="120" fill="white" fill-opacity="0.18"/><circle cx="580" cy="170" r="90" fill="white" fill-opacity="0.18"/></svg>'

/** What the components page shows for LinkPreview. */
export default function Preview() {
  return (
    <LinkPreview
      url="https://www.example.dev/blog/v2-release"
      siteName="Example Dev Blog"
      siteIcon={icon}
      title="Version 2.0 is here"
      description="Faster builds and a new plugin API."
      image={{ src: image, width: 640, height: 200 }}
      className="[--rfr-link-preview-padding:0.75rem] [--rfr-link-preview-width:18rem]"
    />
  )
}
