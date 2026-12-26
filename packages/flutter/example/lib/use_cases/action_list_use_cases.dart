import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Files', type: RefractionActionList)
Widget defaultActionList(BuildContext context) {
  return Center(
    child: SizedBox(
      width: 420,
      child: RefractionActionList(
        semanticLabel: 'Files',
        children: [
          RefractionActionListItem(
            title: const Text('Quarterly report'),
            description: const Text('Updated yesterday'),
            meta: const Text('Finance'),
            trailing: const Text('2.4 MB'),
            onPressed: () {},
          ),
          RefractionActionListItem(
            title: const Text('Meeting notes'),
            trailing: const Text('18 KB'),
            onPressed: () {},
          ),
          const RefractionActionListItem(
            title: Text('Archived plan'),
            description: Text('You cannot open this file'),
            trailing: Text('1.1 MB'),
            onPressed: null,
          ),
        ],
      ),
    ),
  );
}

@widgetbook.UseCase(name: 'Links', type: RefractionActionList)
Widget linkActionList(BuildContext context) {
  return Center(
    child: SizedBox(
      width: 420,
      child: RefractionActionList(
        semanticLabel: 'Reports',
        children: [
          for (final (title, trailing) in const [
            ('Quarterly report', '2 hours ago'),
            ('Annual summary', 'Yesterday'),
          ])
            RefractionActionListItem(
              title: Text(title),
              trailing: Text(trailing),
              isLink: true,
              onPressed: () {},
            ),
        ],
      ),
    ),
  );
}

@widgetbook.UseCase(name: 'Compact', type: RefractionActionList)
Widget compactActionList(BuildContext context) {
  return Center(
    child: SizedBox(
      width: 420,
      child: RefractionActionList(
        semanticLabel: 'Recent searches',
        children: [
          for (final search in ['invoices', 'onboarding', 'release notes'])
            RefractionActionListItem(
              density: RefractionActionListDensity.compact,
              title: Text(search),
              onPressed: () {},
            ),
        ],
      ),
    ),
  );
}
