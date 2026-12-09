---
'@refraction-ui/react': minor
---

`RefractionComposer` takes `attachmentTray` (default `true`). Set it to `false` when the host draws its own row of attached files (thumbnails, upload progress, retry): the composer stops drawing its chips but still stages, validates and submits the attachments. The behaviour matches a local patch an app carried on 0.27.0, so that app can drop the patch.
