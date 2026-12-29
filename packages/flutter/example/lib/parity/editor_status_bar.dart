import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _all = RefractionEditorStatusBar(
  line: 17,
  col: 4,
  indentation: 'Spaces: 4',
  language: 'Python 3.14',
  encoding: 'UTF-8',
  eol: 'LF',
  status: 'Saved',
);

final Map<String, WidgetBuilder> examples = {
  'values': (_) => _all,
  'segments': (_) => const RefractionEditorStatusBar(
    segments: [
      StatusSegment(
        id: 'branch',
        label: 'main',
        tone: StatusSegmentTone.accent,
      ),
      StatusSegment(id: 'problems', label: '2 problems'),
      StatusSegment(
        id: 'tests',
        label: '12 tests passed',
        tone: StatusSegmentTone.muted,
      ),
      StatusSegment(id: 'zoom', label: '125%', align: StatusSegmentAlign.right),
      StatusSegment(
        id: 'mode',
        label: 'Read only',
        align: StatusSegmentAlign.right,
        tone: StatusSegmentTone.muted,
      ),
    ],
  ),
  'narrow': (_) => const SizedBox(width: 240, child: _all),
  'long': (_) => const RefractionEditorStatusBar(
    segments: [
      StatusSegment(
        id: 'path',
        label:
            'services/orders/northern_warehouse/inventory_of_every_shelf_and_box.py',
      ),
      StatusSegment(
        id: 'language',
        label: 'Python',
        align: StatusSegmentAlign.right,
        tone: StatusSegmentTone.accent,
      ),
    ],
  ),
  'some': (_) =>
      const RefractionEditorStatusBar(line: 1, col: 1, language: 'TypeScript'),
  'empty': (_) => const RefractionEditorStatusBar(),
  'rtl': (_) =>
      const Directionality(textDirection: TextDirection.rtl, child: _all),
};
