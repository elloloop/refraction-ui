import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'package:refraction_ui_media/refraction_ui_media.dart';

const _names = [
  'Ada Lovelace',
  'Grace Hopper',
  'Alan Turing',
  'Edsger Dijkstra',
  'Barbara Liskov',
  'Donald Knuth',
  'Frances Allen',
  'John Backus',
  'Radia Perlman',
  'Ken Thompson',
  'Margaret Hamilton',
  'Dennis Ritchie',
];

List<RefractionVideoStageParticipant> _people(int count, {int? sharing}) => [
  for (var i = 0; i < count; i++)
    RefractionVideoStageParticipant(
      id: 'p$i',
      name: _names[i],
      local: i == 0,
      micState: i == 1
          ? RefractionVideoTileMicState.muted
          : RefractionVideoTileMicState.on,
      speaking: i == 2,
      handRaised: i == 3,
      screenShare: i == sharing,
    ),
];

/// A stage with the pin kept in a controller, as an app sets one up.
class _Pinned extends StatefulWidget {
  const _Pinned(this.count);

  final int count;

  @override
  State<_Pinned> createState() => _PinnedState();
}

class _PinnedState extends State<_Pinned> {
  final _controller = RefractionVideoStageController(pinnedId: 'p1');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RefractionVideoStage(
    participants: _people(widget.count),
    controller: _controller,
  );
}

Widget _sized(Widget child) =>
    SizedBox(width: double.infinity, height: 480, child: child);

final Map<String, WidgetBuilder> examples = {
  'one': (context) => _sized(RefractionVideoStage(participants: _people(1))),
  'grid': (context) => _sized(
    RefractionVideoStage(
      participants: _people(4),
      renderTileActions: (context, participant, region, closeOptions) => [
        RefractionButton(
          size: RefractionButtonSize.sm,
          variant: RefractionButtonVariant.ghost,
          onPressed: () {},
          child: const Text('Remove'),
        ),
      ],
    ),
  ),
  'pinned': (context) => _sized(const _Pinned(4)),
  'share': (context) => _sized(
    RefractionVideoStage(
      participants: _people(4, sharing: 2),
      renderMedia: (context, participant, region) =>
          const SizedBox.expand(child: ColoredBox(color: Color(0xFF2A6F97))),
    ),
  ),
  'many': (context) => _sized(
    RefractionVideoStage(
      participants: _people(12),
      layout: RefractionVideoStageLayout.grid,
    ),
  ),
  'crowded-rail': (context) => _sized(const _Pinned(12)),
  'empty': (context) => _sized(const RefractionVideoStage(participants: [])),
  'right-to-left': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: _sized(RefractionVideoStage(participants: _people(5))),
  ),
};
