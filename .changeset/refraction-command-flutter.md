---
'@refraction-ui/react': minor
'@refraction-ui/astro': minor
---

The `refraction` command works in Flutter apps. A Dart project is found by its `pubspec.yaml`, and
every command reads the catalogue of the `refraction_ui` version that project resolved: `list`,
`search`, `show` and `tokens` print Dart imports, constructor parameters and
`context.refractionColors.<name>`; `doctor` checks the package, the theme and the imports; `check`
applies its five rules to Dart files; `describe`, `info`, `update`, `init` and `create` follow.
`refraction_ui` brings the command itself, as `dart run refraction_ui:refraction`.

`refraction update` no longer offers the latest release to a project that is on a pre-release
ahead of it.
