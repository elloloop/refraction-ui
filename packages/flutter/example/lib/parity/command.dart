import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

void _none() {}

Widget _box(Widget child) => SizedBox(width: 320, child: child);

const _grouped = RefractionCommand(
  groups: [
    RefractionCommandGroup(
      heading: 'Suggestions',
      items: [
        RefractionCommandItem(
          onSelected: _none,
          icon: PlusIcon(),
          label: 'Calendar',
        ),
        RefractionCommandItem(
          onSelected: _none,
          icon: MailIcon(),
          label: 'Calculator',
          shortcut: '⌘C',
        ),
      ],
    ),
    RefractionCommandGroup(
      heading: 'Settings',
      items: [
        RefractionCommandItem(
          onSelected: _none,
          label: 'Profile',
          shortcut: '⌘P',
        ),
        RefractionCommandItem(
          onSelected: _none,
          label: 'Billing',
          shortcut: '⌘B',
          disabled: true,
        ),
        RefractionCommandItem(onSelected: _none, label: 'Keyboard'),
      ],
    ),
  ],
);

final Map<String, WidgetBuilder> examples = {
  'grouped': (context) => _box(_grouped),
  'plain': (context) => _box(
    const RefractionCommand(
      placeholder: 'Search files',
      groups: [
        RefractionCommandGroup(
          items: [
            RefractionCommandItem(onSelected: _none, label: 'New file'),
            RefractionCommandItem(onSelected: _none, label: 'Open file'),
            RefractionCommandItem(onSelected: _none, label: 'Rename'),
            RefractionCommandItem(onSelected: _none, label: 'Delete'),
          ],
        ),
      ],
    ),
  ),
  'separators': (context) => _box(
    const RefractionCommand(
      showSeparators: true,
      groups: [
        RefractionCommandGroup(
          heading: 'File',
          items: [
            RefractionCommandItem(onSelected: _none, label: 'New file'),
            RefractionCommandItem(onSelected: _none, label: 'Rename'),
          ],
        ),
        RefractionCommandGroup(
          heading: 'View',
          items: [
            RefractionCommandItem(onSelected: _none, label: 'Reload window'),
            RefractionCommandItem(onSelected: _none, label: 'Zoom in'),
          ],
        ),
      ],
    ),
  ),
  'scrolls': (context) => _box(
    RefractionCommand(
      groups: [
        RefractionCommandGroup(
          heading: 'Chapters',
          items: [
            for (var i = 0; i < 14; i++)
              RefractionCommandItem(
                onSelected: _none,
                label: 'Chapter ${i + 1}',
              ),
          ],
        ),
      ],
    ),
  ),
  'long-text': (context) => _box(
    const RefractionCommand(
      placeholder: 'Type the name of a command that you want to run now',
      groups: [
        RefractionCommandGroup(
          heading:
              'A very long heading of a group that does not fit on one line of the palette',
          items: [
            RefractionCommandItem(
              onSelected: _none,
              icon: MailIcon(),
              label:
                  'Send the quarterly report to everybody in the whole department',
              value: 'long',
              shortcut: '⌘⇧S',
            ),
            RefractionCommandItem(
              onSelected: _none,
              icon: PlusIcon(),
              label:
                  'Supercalifragilisticexpialidocioussupercalifragilisticexpialidocious',
              value: 'unbroken',
            ),
          ],
        ),
      ],
    ),
  ),
  'empty': (context) => _box(
    const RefractionCommand(groups: [], emptyLabel: 'Nothing here yet.'),
  ),
  'in-box': (context) =>
      const SizedBox(width: 320, height: 384, child: _grouped),
  'rtl': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: _box(
      const RefractionCommand(
        placeholder: 'ابحث عن أمر',
        emptyLabel: 'لا توجد نتائج',
        groups: [
          RefractionCommandGroup(
            heading: 'اقتراحات',
            items: [
              RefractionCommandItem(
                onSelected: _none,
                icon: PlusIcon(),
                label: 'التقويم',
                value: 'calendar',
                shortcut: '⌘K',
              ),
              RefractionCommandItem(
                onSelected: _none,
                icon: MailIcon(),
                label: 'البريد',
                value: 'mail',
              ),
            ],
          ),
        ],
      ),
    ),
  ),
};
