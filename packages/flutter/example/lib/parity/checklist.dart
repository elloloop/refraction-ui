import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _list(Widget list) => SizedBox(width: 320, child: list);

final Map<String, WidgetBuilder> examples = {
  'states': (_) => _list(
    const RefractionChecklist(
      semanticLabel: 'Setup',
      defaultItems: [
        RefractionChecklistItemData(
          id: '1',
          label: 'Create a project',
          checked: true,
        ),
        RefractionChecklistItemData(
          id: '2',
          label: 'Invite your team',
          description: 'They get a letter with a link.',
        ),
        RefractionChecklistItemData(id: '3', label: 'Choose a theme'),
      ],
    ),
  ),
  'progress': (_) => _list(
    const RefractionChecklist(
      semanticLabel: 'Report',
      showProgress: true,
      defaultItems: [
        RefractionChecklistItemData(id: '1', label: 'Outline', checked: true),
        RefractionChecklistItemData(id: '2', label: 'Draft'),
        RefractionChecklistItemData(
          id: '3',
          label: 'Review',
          checked: true,
          description: 'Two readers.',
        ),
      ],
    ),
  ),
  'disabled': (_) => _list(
    const RefractionChecklist(
      semanticLabel: 'Forms',
      showProgress: true,
      defaultItems: [
        RefractionChecklistItemData(
          id: '1',
          label: 'Sign the form',
          disabled: true,
        ),
        RefractionChecklistItemData(
          id: '2',
          label: 'Send the form',
          checked: true,
          disabled: true,
          description: 'Sent on 3 March.',
        ),
        RefractionChecklistItemData(id: '3', label: 'File a copy'),
      ],
    ),
  ),
  'long': (_) => _list(
    const RefractionChecklist(
      semanticLabel: 'Long',
      defaultItems: [
        RefractionChecklistItemData(
          id: '1',
          label:
              'A label that is much longer than the room there is for it in one line of this list',
          description:
              'And a description that also runs on over more than one line, to show how the two sit under each other.',
        ),
        RefractionChecklistItemData(
          id: '2',
          label:
              'A finished task with a label so long that the line through it goes over two lines',
          checked: true,
        ),
      ],
    ),
  ),
  'empty': (_) => _list(
    const RefractionChecklist(
      semanticLabel: 'Nothing',
      showProgress: true,
      defaultItems: [],
    ),
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _list(
      const RefractionChecklist(
        semanticLabel: 'רשימה',
        showProgress: true,
        defaultItems: [
          RefractionChecklistItemData(
            id: '1',
            label: 'ליצור פרויקט',
            checked: true,
          ),
          RefractionChecklistItemData(
            id: '2',
            label: 'להזמין את הצוות',
            description: 'הם יקבלו מכתב.',
          ),
        ],
      ),
    ),
  ),
};
