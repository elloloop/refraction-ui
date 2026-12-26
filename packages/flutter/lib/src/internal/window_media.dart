import 'package:flutter/widgets.dart';

/// What the device covers of the window, for something in the overlay above
/// [context].
///
/// A scaffold takes the keyboard and the bars out of the media of its body, as
/// it lays the body out clear of them. What a trigger in that body opens lies in
/// the overlay, which goes on below the keyboard.
MediaQueryData windowMediaOf(BuildContext context) {
  final media = Overlay.of(context).context
      .getElementForInheritedWidgetOfExactType<MediaQuery>();
  if (media == null) return MediaQuery.of(context);
  return (context.dependOnInheritedElement(media) as MediaQuery).data;
}
