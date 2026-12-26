# refraction_ui_clipboard example

A composer that takes images from the clipboard. The folders of the platforms are not in
the repository, so make the one you need first:

```sh
flutter create --empty --platforms=macos .
flutter run -d macos
```

`integration_test/clipboard_image_test.dart` puts a picture on the clipboard of the device,
pastes it and checks that the draft and the focus are still there. It replaces what is on
your clipboard:

```sh
flutter test integration_test/clipboard_image_test.dart -d macos
```
