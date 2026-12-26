import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: RefractionCallControls)
Widget callControlsDefaultUseCase(BuildContext context) {
  return Center(
    child: RefractionCallControls(
      children: [
        RefractionCallControlButton(
          label: 'Mute',
          icon: const Icon(Icons.mic),
          tone: RefractionCallControlTone.active,
          pressed: true,
          onPressed: () {},
        ),
        RefractionCallControlButton(
          label: 'Video',
          icon: const Icon(Icons.videocam),
          tone: RefractionCallControlTone.defaultTone,
          pressed: false,
          onPressed: () {},
        ),
        RefractionCallControlButton(
          label: 'Leave',
          icon: const Icon(Icons.call_end),
          tone: RefractionCallControlTone.destructive,
          onPressed: () {},
        ),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'Small Size', type: RefractionCallControls)
Widget callControlsSmallUseCase(BuildContext context) {
  return Center(
    child: RefractionCallControls(
      size: RefractionCallControlsSize.sm,
      children: [
        RefractionCallControlButton(
          size: RefractionCallControlsSize.sm,
          label: 'Mute',
          icon: const Icon(Icons.mic),
          tone: RefractionCallControlTone.active,
          pressed: true,
          onPressed: () {},
        ),
        RefractionCallControlButton(
          size: RefractionCallControlsSize.sm,
          label: 'Video',
          icon: const Icon(Icons.videocam),
          tone: RefractionCallControlTone.defaultTone,
          pressed: false,
          onPressed: () {},
        ),
        RefractionCallControlButton(
          size: RefractionCallControlsSize.sm,
          label: 'Leave',
          icon: const Icon(Icons.call_end),
          tone: RefractionCallControlTone.destructive,
          onPressed: () {},
        ),
      ],
    ),
  );
}

/// The controls of a call, whose state is kept here as an app would keep it.
class _Call extends StatefulWidget {
  const _Call({this.width, this.deviceMenus = false});

  final double? width;
  final bool deviceMenus;

  @override
  State<_Call> createState() => _CallState();
}

class _CallState extends State<_Call> {
  final _on = {'mic', 'share', 'captions'};
  final _device = {'mic': 'Built-in microphone', 'camera': 'Built-in camera'};

  RefractionCallControlsToggle _toggle(String id, {int? count}) =>
      RefractionCallControlsToggle(
        active: _on.contains(id),
        count: count,
        onToggle: () => _flip(id),
      );

  RefractionCallControlsMediaToggle _media(
    String id, {
    required String options,
    required List<String> devices,
  }) => RefractionCallControlsMediaToggle(
    active: _on.contains(id),
    onToggle: () => _flip(id),
    menu: !widget.deviceMenus
        ? null
        : RefractionDropdownMenu(
            triggerBuilder: (context, toggle) =>
                RefractionCallControlMenuTrigger(
                  label: options,
                  onPressed: toggle,
                ),
            items: [
              for (final device in devices)
                RefractionContextMenuRadioItem<String>(
                  label: device,
                  value: device,
                  groupValue: _device[id],
                  onChanged: (device) => setState(() => _device[id] = device),
                ),
            ],
          ),
  );

  void _flip(String id) =>
      setState(() => _on.contains(id) ? _on.remove(id) : _on.add(id));

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      width: widget.width,
      child: RefractionCallControls(
        mic: _media(
          'mic',
          options: 'Microphone options',
          devices: ['Built-in microphone', 'USB headset', 'Studio microphone'],
        ),
        camera: _media(
          'camera',
          options: 'Camera options',
          devices: ['Built-in camera', 'Desk camera'],
        ),
        screenShare: _toggle('share'),
        hand: _toggle('hand'),
        reactions: RefractionCallControlsReactions(
          expanded: _on.contains('reactions'),
          onOpen: (_) => _flip('reactions'),
        ),
        captions: _toggle('captions'),
        record: _toggle('record'),
        chat: _toggle('chat', count: 3),
        people: _toggle('people', count: 4),
        onLeave: () {},
      ),
    ),
  );
}

@widgetbook.UseCase(name: 'Dock', type: RefractionCallControls)
Widget callControlsDockUseCase(BuildContext context) => const _Call();

@widgetbook.UseCase(name: 'Short Dock', type: RefractionCallControls)
Widget callControlsShortDockUseCase(BuildContext context) =>
    const _Call(width: 360);

@widgetbook.UseCase(
  name: 'Dock with Device Menus',
  type: RefractionCallControls,
)
Widget callControlsDeviceMenusUseCase(BuildContext context) =>
    const _Call(deviceMenus: true);
