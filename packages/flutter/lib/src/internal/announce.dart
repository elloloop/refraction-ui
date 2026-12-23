import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

/// Makes a screen reader say [message].
///
/// Some platforms cannot be told to say something. There it does nothing, and
/// the widget that shows the change must be a live region instead: one whose
/// `Semantics.liveRegion` is [needsLiveRegion].
void announce(BuildContext context, String message) {
  if (needsLiveRegion(context)) return;
  SemanticsService.sendAnnouncement(
    View.of(context),
    message,
    Directionality.of(context),
  );
}

/// Whether a change must be shown in a live region to be said.
bool needsLiveRegion(BuildContext context) =>
    !MediaQuery.supportsAnnounceOf(context);
