import 'dart:ui' show SemanticsRole;

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

class _Page extends StatefulWidget {
  const _Page({this.label = 'Skip to main content'});

  final String label;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  final _content = FocusNode();

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      RefractionSkipToContent(targetNode: _content, label: widget.label),
      RefractionButton(
        variant: RefractionButtonVariant.outline,
        onPressed: () {},
        child: const Text('Menu'),
      ),
      const SizedBox(height: 16),
      Semantics(
        role: SemanticsRole.main,
        child: Focus(
          focusNode: _content,
          skipTraversal: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              const Text('Notes on the analytical engine'),
              RefractionButton(
                variant: RefractionButtonVariant.outline,
                onPressed: () {},
                child: const Text('Read on'),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

final Map<String, WidgetBuilder> examples = {
  'page': (context) => const _Page(),
  'custom-label': (context) => const _Page(label: 'Skip to the notes'),
  'long-label': (context) => const _Page(
    label:
        'Skip past the whole of the site navigation and go straight to the notes on the analytical engine',
  ),
  'rtl': (context) => const Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: double.infinity,
      child: _Page(label: 'انتقل إلى المحتوى الرئيسي'),
    ),
  ),
};
