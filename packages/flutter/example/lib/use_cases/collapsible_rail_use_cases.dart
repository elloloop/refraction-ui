import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: RefractionCollapsibleRail)
Widget defaultCollapsibleRail(BuildContext context) =>
    const _Page(collapsed: false);

@widgetbook.UseCase(name: 'Small', type: RefractionCollapsibleRail)
Widget collapsedCollapsibleRail(BuildContext context) =>
    const _Page(collapsed: true);

@widgetbook.UseCase(name: 'In a narrow window', type: RefractionCollapsibleRail)
Widget overlayCollapsibleRail(BuildContext context) =>
    const _Page(collapsed: false, narrow: true);

@widgetbook.UseCase(
  name: 'On the tertiary surface',
  type: RefractionCollapsibleRail,
)
Widget tertiaryCollapsibleRail(BuildContext context) =>
    const _Page(collapsed: false, tone: RefractionRailTone.tertiary);

class _Page extends StatefulWidget {
  const _Page({
    required this.collapsed,
    this.narrow = false,
    this.tone = RefractionRailTone.normal,
  });

  final bool collapsed;
  final bool narrow;
  final RefractionRailTone tone;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  late final _rail = RefractionCollapsibleRailController(
    collapsed: widget.collapsed,
  );

  @override
  void dispose() {
    _rail.dispose();
    super.dispose();
  }

  Widget _railContent(BuildContext context) {
    final colors = context.refractionColors;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 44, 8, 8),
      decoration: BoxDecoration(
        color: switch (widget.tone) {
          RefractionRailTone.normal => colors.card,
          RefractionRailTone.tertiary => colors.tertiary,
        },
        border: BorderDirectional(end: BorderSide(color: colors.border)),
      ),
      child: Column(
        spacing: 4,
        children: [
          for (final (icon, label, active) in const [
            (Icons.chat_bubble_outline, 'Chat', true),
            (Icons.videocam_outlined, 'Calls', false),
            (Icons.folder_outlined, 'Files', false),
          ])
            RefractionNavItem(
              icon: Icon(icon),
              label: label,
              selected: active,
              collapsed: _rail.isCollapsed,
              onTap: () {},
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: widget.narrow ? 340 : 560,
    height: 220,
    child: RefractionCollapsibleRail(
      controller: _rail,
      tone: widget.tone,
      breakpoint: widget.narrow ? double.infinity : 0,
      railBuilder: _railContent,
      child: ColoredBox(
        color: context.refractionColors.background,
        child: Center(
          child: widget.narrow
              ? RefractionIconButton(
                  icon: const Icon(Icons.menu),
                  label: 'Open navigation',
                  onPressed: _rail.open,
                )
              : Text('The page', style: context.refractionTheme.textStyle),
        ),
      ),
    ),
  );
}
