import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: RefractionCookieConsent)
Widget cookieConsent(BuildContext context) => const _Page();

@widgetbook.UseCase(
  name: 'At the top, in its own words',
  type: RefractionCookieConsent,
)
Widget ownCookieConsent(BuildContext context) => const _Page(
  categories: [
    CookieCategory(
      id: 'necessary',
      label: 'Signing in',
      description: 'Keeps you signed in.',
      required: true,
    ),
    CookieCategory(
      id: 'analytics',
      label: 'Statistics',
      description: 'Shows us which pages are read.',
    ),
  ],
  position: RefractionCookieConsentPosition.top,
  title: 'Your privacy',
  description:
      'One cookie keeps you signed in. Another one counts visits, if you let '
      'it.',
  labels: RefractionCookieConsentLabels(
    customize: 'Choose',
    acceptAll: 'Allow both',
  ),
);

/// A page with the banner at one of its edges.
class _Page extends StatefulWidget {
  const _Page({
    this.categories,
    this.position = RefractionCookieConsentPosition.bottom,
    this.title = 'We use cookies',
    this.description =
        'We use cookies to run the site, remember your preferences, and '
        'measure traffic. Choose which to allow.',
    this.labels = const RefractionCookieConsentLabels(),
  });

  final List<CookieCategory>? categories;
  final RefractionCookieConsentPosition position;
  final String title;
  final String description;
  final RefractionCookieConsentLabels labels;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  late final _consent = CookieConsentController(categories: widget.categories);

  @override
  void dispose() {
    _consent.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: Center(
          child: RefractionButton(
            variant: RefractionButtonVariant.outline,
            onPressed: _consent.openSettings,
            child: const Text('Cookie settings'),
          ),
        ),
      ),
      Positioned.fill(
        child: RefractionCookieConsent(
          controller: _consent,
          position: widget.position,
          title: widget.title,
          description: widget.description,
          labels: widget.labels,
          onPolicyTap: () {},
        ),
      ),
    ],
  );
}
