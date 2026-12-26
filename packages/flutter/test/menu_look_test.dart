import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/menu_look.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

/// A row whose words were found by a search.
class _Found extends StatelessWidget {
  const _Found({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) => MenuRow(
    active: active,
    child: RefractionHighlightText(
      'Open recent',
      terms: const ['open'],
      markStyle: MenuLook.of(context).matchStyle(active: active),
    ),
  );
}

void main() {
  expectReadableInEveryTheme(
    'every row of a menu',
    () => Builder(
      builder: (context) => Container(
        width: 320,
        decoration: MenuLook.of(context).surface(),
        padding: MenuLook.of(context).padding,
        child: const Column(
          children: [
            MenuHeading('This project'),
            MenuRow(
              icon: Icon(Icons.edit),
              shortcut: 'Ctrl+R',
              child: Text('Rename'),
            ),
            MenuRow(active: true, shortcut: 'Ctrl+C', child: Text('Copy')),
            MenuSeparator(),
            MenuRow(destructive: true, shortcut: 'Del', child: Text('Remove')),
            MenuRow(
              destructive: true,
              active: true,
              shortcut: 'Ctrl+D',
              child: Text('Delete'),
            ),
            _Found(active: false),
            _Found(active: true),
            MenuEmpty('No results found.'),
          ],
        ),
      ),
    ),
  );

  testWidgets('a row shares the centre of its corners with the surface', (
    tester,
  ) async {
    late MenuLook look;
    await tester.pumpWidget(
      themed(
        Builder(
          builder: (context) {
            look = MenuLook.of(context);
            return const MenuRow(child: Text('Rename'));
          },
        ),
      ),
    );
    expect(
      look.itemBorderRadius.topLeft.x,
      look.borderRadius.topLeft.x - look.padding.left,
    );
    expect(tester.getSize(find.byType(MenuRow)).height, look.itemHeight);
  });
}
