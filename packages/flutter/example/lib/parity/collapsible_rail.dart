import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

const _small = TextStyle(fontSize: 14, height: 20 / 14);

const _entries = [('Inbox', MailIcon()), ('New letter', PlusIcon())];

class _Page extends StatefulWidget {
  const _Page({this.tone = RefractionRailTone.normal, this.small = false});

  final RefractionRailTone tone;
  final bool small;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  late final _rail = RefractionCollapsibleRailController(
    collapsed: widget.small,
  );

  @override
  void dispose() {
    _rail.dispose();
    super.dispose();
  }

  Widget _contents(BuildContext context) {
    final colors = context.refractionColors;
    final tertiary = widget.tone == RefractionRailTone.tertiary;
    final ink = tertiary ? colors.tertiaryForeground : null;
    final collapsed = _rail.isCollapsed;
    return Container(
      decoration: BoxDecoration(
        color: tertiary ? colors.tertiary : colors.card,
        border: tertiary
            ? null
            : BorderDirectional(end: BorderSide(color: colors.border)),
      ),
      child: DefaultTextStyle.merge(
        style: _small.copyWith(color: ink),
        child: IconTheme.merge(
          data: IconThemeData(size: 20, color: ink ?? colors.foreground),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 48,
                alignment: AlignmentDirectional.centerStart,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  collapsed ? 'N' : 'Northwind',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              for (final (name, icon) in _entries)
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    spacing: 12,
                    children: [icon, if (!collapsed) Text(name)],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 320,
    child: RefractionCollapsibleRail(
      controller: _rail,
      tone: widget.tone,
      railBuilder: _contents,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(32, 24, 24, 24),
        child: Align(
          alignment: AlignmentDirectional.topStart,
          child: ListenableBuilder(
            listenable: _rail,
            builder: (context, _) => _rail.isOverlay
                ? RefractionButton(
                    variant: RefractionButtonVariant.outline,
                    onPressed: _rail.open,
                    child: const Text('Open navigation'),
                  )
                : const Text('The page'),
          ),
        ),
      ),
    ),
  );
}

final Map<String, WidgetBuilder> examples = {
  'wide': (_) => const _Page(),
  'collapsed': (_) => const _Page(small: true),
  'tertiary': (_) => const _Page(tone: RefractionRailTone.tertiary),
  'rtl': (_) =>
      const Directionality(textDirection: TextDirection.rtl, child: _Page()),
};
