---
'@refraction-ui/react': minor
---

`RefractionComposer` takes `attachmentTray` (default `true`). Set it to `false` when the host draws its own row of attached files (thumbnails, upload progress, retry): the composer stops drawing its chips but still stages, validates and submits the attachments. The behaviour matches a local patch an app carried on 0.27.0, so that app can drop the patch.

A pasted, dropped or picked file's preview link (`previewUrl`) is now released however its attachment is removed: through the built-in chip, through `apiRef`'s `removeAttachment` or `reset`, or by the composer unmounting with it still staged. Before, only the built-in chip released it, so a host drawing its own chips leaked every link it removed. A submitted file's link is kept, since it goes to the host with the submission, and a link the host added itself stays the host's to release.
