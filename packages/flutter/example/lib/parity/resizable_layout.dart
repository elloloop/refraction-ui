import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _words(String words) => Align(
  alignment: AlignmentDirectional.topStart,
  child: Padding(padding: const EdgeInsets.all(12), child: Text(words)),
);

/// The web's `border` class on the layout: one pixel around it.
Widget _frame(Widget layout, {double height = 256}) => Builder(
  builder: (context) => Container(
    height: height,
    decoration: BoxDecoration(
      border: Border.all(color: context.refractionTheme.colors.border),
    ),
    child: layout,
  ),
);

Widget _two() => _frame(
  RefractionResizableLayout(
    defaultSizes: const [40, 60],
    children: [_words('Files'), _words('Editor')],
  ),
);

final Map<String, WidgetBuilder> examples = {
  'two': (context) => _two(),
  'limits': (context) => _frame(
    RefractionResizableLayout(
      defaultSizes: const [50, 50],
      minSizes: const [25, 20],
      maxSizes: const [70, 100],
      children: [_words('Between a quarter and seventy'), _words('The rest')],
    ),
  ),
  'collapsible': (context) => _frame(
    RefractionResizableLayout(
      panes: const [
        RefractionResizablePaneOptions(
          defaultSize: RefractionPaneSize.px(160),
          minSize: RefractionPaneSize.px(120),
          collapsible: true,
          collapsedSize: RefractionPaneSize.px(40),
        ),
        RefractionResizablePaneOptions(),
      ],
      children: [_words('Places'), _words('Page')],
    ),
  ),
  'vertical': (context) => _frame(
    RefractionResizableLayout(
      orientation: Axis.vertical,
      defaultSizes: const [50, 50],
      children: [_words('Preview'), _words('Console')],
    ),
    height: 384,
  ),
  'three': (context) => _frame(
    RefractionResizableLayout(
      children: [_words('One'), _words('Two'), _words('Three')],
    ),
  ),
  'pixels': (context) => _frame(
    RefractionResizableLayout(
      panes: const [
        RefractionResizablePaneOptions(defaultSize: RefractionPaneSize.px(120)),
        RefractionResizablePaneOptions(),
      ],
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [for (var i = 0; i < 20; i++) Text('File ${i + 1}')],
          ),
        ),
        _words(
          'A long line of words that wraps inside its own pane however narrow that pane gets.',
        ),
      ],
    ),
  ),
  'rtl': (context) =>
      Directionality(textDirection: TextDirection.rtl, child: _two()),
};
