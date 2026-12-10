---
'@refraction-ui/react': patch
'@refraction-ui/astro': patch
---

The telemetry scrubber closes three gaps a review found. A `Cookie:` or `Set-Cookie:` line is redacted to its end, so every cookie on it goes, not only the first. A secret written after a bare `:` is redacted to the end of its line (`password: correct horse battery staple`), not only its first word. `pw`, `pass`, `pin` and `passphrase` are recognised; `pw`, `pass` and `pin` only after `=`, so `pass: true` and `pin: 2` stay readable.
