# refraction_ui_clipboard

Pastes images from the clipboard into the composer of
[Refraction UI](https://github.com/elloloop/refraction-ui), on iOS, Android, macOS, Windows
and Linux.

Flutter's own clipboard has plain text only. Reading images takes native code, which is
written in Rust and compiled with your app. That is why it is not in `refraction_ui`: only
apps that want it need a Rust toolchain on their build machines.

You do not need this package

- in a browser, where `RefractionComposer` gets pasted images from the page itself;
- to paste text, which every `RefractionComposer` does with Flutter's own clipboard.

## Usage

Add it beside `refraction_ui`:

```yaml
dependencies:
  refraction_ui: ^0.57.0
  refraction_ui_clipboard: ^0.2.0
```

Register it once, before `runApp`. Every `RefractionComposer` with `onImagesPasted` then
takes PNG and JPEG images:

```dart
import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui_clipboard/refraction_ui_clipboard.dart';

void main() {
  RefractionSuperClipboard.register();
  runApp(
    MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: RefractionComposer(
              onImagesPasted: (images) {
                for (final image in images) {
                  debugPrint('${image.name}: ${image.bytes.length} bytes');
                }
              },
            ),
          ),
        ),
      ),
    ),
  );
}
```

Each item on the clipboard gives one image, PNG before JPEG. TIFF and DIB, which macOS and
Windows use, come as PNG. An image over 100 MiB is not read, and the composer says that the
paste failed.

If your app reads the clipboard with `super_clipboard` itself,
`RefractionSuperClipboard.readFrom(reader)` gives the text and images of its
`ClipboardReader`.

## What your build machines need

The native code comes from [`super_clipboard`](https://pub.dev/packages/super_clipboard),
whose build hook compiles it.

- [rustup](https://rustup.rs). It installs the version of Rust that `super_clipboard` asks
  for on the first build, so that build needs the network or a filled cache.
- Flutter 3.44 or newer.
- Android: API 24 or newer, and the NDK that Flutter selects.
- Linux: clang, CMake, Ninja, pkg-config and the GTK 3 headers, as for every Flutter app.
- Windows: Visual Studio with "Desktop development with C++", as for every Flutter app.

The app asks for no permission. iOS may ask the person whether the app may paste.

## Without it

`refraction_ui` works as before, without images from the clipboard on a phone or a desktop.
Pasting one does nothing, and a debug build prints which line is missing. An app can also
write its own reader: extend `RefractionRichClipboard` and set
`RefractionRichClipboard.instance`.
