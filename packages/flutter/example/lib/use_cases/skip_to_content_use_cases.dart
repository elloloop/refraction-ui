import 'package:flutter/material.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:refraction_ui/refraction_ui.dart';

@widgetbook.UseCase(name: 'Default', type: RefractionSkipToContent)
Widget defaultSkipToContent(BuildContext context) => const _Page();

@widgetbook.UseCase(name: 'Custom Label', type: RefractionSkipToContent)
Widget customLabelSkipToContent(BuildContext context) =>
    const _Page(label: 'Skip to the news');

/// A small page: Tab shows the link, and Enter follows it to the text.
class _Page extends StatefulWidget {
  final String? label;

  const _Page({this.label});

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  final _content = FocusNode(debugLabel: 'content');

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.label;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 24,
        children: [
          if (label == null)
            RefractionSkipToContent(targetNode: _content)
          else
            RefractionSkipToContent(targetNode: _content, label: label),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final place in ['Timetable', 'Prices', 'Help'])
                RefractionButton(
                  variant: RefractionButtonVariant.ghost,
                  onPressed: () {},
                  child: Text(place),
                ),
            ],
          ),
          Focus(
            focusNode: _content,
            child: Builder(
              builder: (context) => Text(
                Focus.of(context).hasFocus
                    ? 'The focus is here now.'
                    : 'Press Tab for the link, then Enter to follow it here.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
