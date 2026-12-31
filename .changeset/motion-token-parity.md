---
'@refraction-ui/react': patch
'@refraction-ui/astro': patch
---

Derive transition durations in `file-card`, `audio-room`, `mascot`, and `video-stage` from `--transition-duration` (keeping all default timings unchanged) so web and Flutter honor theme motion settings consistently.
