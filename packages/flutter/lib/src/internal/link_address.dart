import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'link_address_stub.dart'
    if (dart.library.js_interop) 'link_address_web.dart';

/// What a link with an address needs from a web page. Phones and desktop apps
/// have none: there a link without a callback of its own has no way to open.
abstract interface class LinkBrowser {
  /// Goes to [address], here or in a new tab.
  void follow(Uri address, {required bool newTab});

  /// Keeps a click on a link that the package drew from being followed by the
  /// browser as well. What is pressed is then the widget's alone to do.
  void holdClicks();

  /// A key has just pressed a link. Some browsers make a click of that key as
  /// well, which must not press it a second time.
  void pressedByKey();
}

/// Stands in for the browser in a test.
@visibleForTesting
LinkBrowser? debugLinkBrowser;

/// The browser the app runs in, or null outside of one.
LinkBrowser? get linkBrowser => debugLinkBrowser ?? platformLinkBrowser();

/// Marks the elements whose clicks [LinkBrowser.holdClicks] keeps.
const linkIdentifier = 'refraction-link';

/// The schemes that are followed; none is an address within the page.
const _followed = {'', 'http', 'https', 'mailto', 'tel'};

/// [address], if a link may lead to it: never to a script or to data.
Uri? followable(Uri? address) =>
    address != null && _followed.contains(address.scheme) ? address : null;

/// The address that [href] names, if a link may lead to it.
Uri? linkAddress(String? href) =>
    href == null || href.isEmpty ? null : followable(Uri.tryParse(href));

/// Whether the keys held down ask for a new tab or window.
bool get opensElsewhere {
  final keys = HardwareKeyboard.instance;
  return keys.isControlPressed || keys.isMetaPressed || keys.isShiftPressed;
}
