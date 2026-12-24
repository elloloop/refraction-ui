import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui_media/refraction_ui_media.dart';

import 'golden_test_helper.dart';

const _people = [
  RefractionVideoStageParticipant(
    id: '1',
    name: 'Ada Lovelace',
    speaking: true,
    local: true,
  ),
  RefractionVideoStageParticipant(
    id: '2',
    name: 'Alan Turing',
    micState: RefractionVideoTileMicState.muted,
    handRaised: true,
  ),
  RefractionVideoStageParticipant(id: '3', name: 'Grace Hopper'),
  RefractionVideoStageParticipant(id: '4', name: 'Edsger Dijkstra'),
  RefractionVideoStageParticipant(id: '5', name: 'Barbara Liskov'),
];

Widget _box(double width, double height, Widget child) =>
    SizedBox(width: width, height: height, child: child);

Widget _scene() => Column(
  mainAxisSize: MainAxisSize.min,
  spacing: 24,
  children: [
    _box(560, 320, const RefractionVideoStage(participants: _people)),
    _box(
      560,
      320,
      RefractionVideoStage(
        participants: _people,
        controller: RefractionVideoStageController(pinnedId: '2'),
      ),
    ),
    _box(
      320,
      360,
      RefractionVideoStage(
        participants: _people.sublist(0, 3),
        controller: RefractionVideoStageController(pinnedId: '1'),
      ),
    ),
  ],
);

void main() {
  testGoldens('video stage', tags: ['golden'], (tester) async {
    await loadAppFonts();
    for (final (name, material, refraction) in [
      ('light', ThemeData.light(), RefractionThemeData.minimalLight()),
      ('dark', ThemeData.dark(), RefractionThemeData.minimalDark()),
    ]) {
      await tester.pumpWidgetBuilder(
        _scene(),
        wrapper: (child) => buildThemedChild(child, material, refraction),
        surfaceSize: const Size(600, 1080),
      );
      // Open one tile's options, to see them over the tile.
      await tester.tap(find.byTooltip('Options for Ada Lovelace').first);
      await screenMatchesGolden(tester, 'video_stage_$name', autoHeight: false);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
