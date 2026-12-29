import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

class _Note extends StatelessWidget {
  const _Note();

  @override
  Widget build(BuildContext context) {
    final muted = context.refractionTheme.colors.mutedForeground;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Storage',
          style: TextStyle(
            fontSize: 14,
            height: 20 / 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          '12 GB of 15 GB used. Photos take the most room.',
          style: TextStyle(fontSize: 14, height: 20 / 14, color: muted),
        ),
      ],
    );
  }
}

Widget _plain(
  String name, {
  RefractionPlacement placement = RefractionPlacement.bottom,
  RefractionPlacementAlign align = RefractionPlacementAlign.center,
  bool disabled = false,
}) => RefractionPopover(
  semanticLabel: name,
  placement: placement,
  align: align,
  trigger: RefractionButton(
    variant: RefractionButtonVariant.outline,
    onPressed: disabled ? null : () {},
    child: Text(name),
  ),
  content: const _Note(),
);

Widget _form({bool sheet = false}) => RefractionPopover(
  semanticLabel: 'Filter',
  sheetOnPhone: sheet,
  trigger: RefractionButton(
    variant: RefractionButtonVariant.outline,
    onPressed: () {},
    child: const Text('Filter'),
  ),
  content: Builder(
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        const Text(
          'Owner',
          style: TextStyle(
            fontSize: 14,
            height: 20 / 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const RefractionInput(placeholder: 'Anyone'),
        RefractionButton(
          size: RefractionButtonSize.sm,
          onPressed: () => RefractionPopover.close(context),
          child: const Text('Apply'),
        ),
      ],
    ),
  ),
);

Widget _centred(double top, List<Widget> children) => Padding(
  padding: EdgeInsets.only(top: top),
  child: SizedBox(
    width: double.infinity,
    child: Column(spacing: 12, children: children),
  ),
);

final Map<String, WidgetBuilder> examples = {
  'form': (_) => _centred(160, [_form()]),
  'sheet': (_) => _centred(160, [_form(sheet: true)]),
  'sides': (_) => _centred(240, [
    _plain('Top', placement: RefractionPlacement.top),
    _plain('Right', placement: RefractionPlacement.right),
    _plain('Bottom'),
    _plain('Left', placement: RefractionPlacement.left),
  ]),
  'aligns': (_) => _centred(160, [
    _plain('Start', align: RefractionPlacementAlign.start),
    _plain('Centre'),
    _plain('End', align: RefractionPlacementAlign.end),
  ]),
  'edge': (_) => Padding(
    padding: const EdgeInsets.only(top: 680),
    child: Align(alignment: Alignment.topRight, child: _plain('Corner')),
  ),
  'disabled': (_) => _plain('Storage', disabled: true),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _centred(160, [
      _plain('Storage', align: RefractionPlacementAlign.start),
    ]),
  ),
};
