import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

void _none() {}

RefractionCallControlsToggle _toggle(bool active, [int? count]) =>
    RefractionCallControlsToggle(active: active, onToggle: _none, count: count);

Widget _full() => RefractionCallControls(
  mic: const RefractionCallControlsMediaToggle(active: true, onToggle: _none),
  camera: const RefractionCallControlsMediaToggle(
    active: false,
    onToggle: _none,
  ),
  screenShare: _toggle(false),
  hand: _toggle(true, 2),
  reactions: RefractionCallControlsReactions(onOpen: (_) {}),
  captions: _toggle(true),
  pip: _toggle(false),
  record: _toggle(true),
  chat: _toggle(false, 3),
  people: _toggle(true, 12),
  onLeave: _none,
);

Widget _menu(String label) => RefractionDropdownMenu(
  triggerBuilder: (context, toggle) => RefractionCallControlMenuTrigger(
    label: '$label options',
    onPressed: toggle,
  ),
  items: [
    RefractionDropdownGroup(
      label: label,
      children: [
        RefractionDropdownItem(label: 'Built-in', onSelected: _none),
        RefractionDropdownItem(label: 'Desk headset', onSelected: _none),
      ],
    ),
  ],
);

final Map<String, WidgetBuilder> examples = {
  'dock': (context) =>
      Padding(padding: const EdgeInsets.only(top: 480), child: _full()),
  'devices': (context) => Padding(
    padding: const EdgeInsets.only(top: 200),
    child: RefractionCallControls(
      mic: RefractionCallControlsMediaToggle(
        active: true,
        onToggle: _none,
        menu: _menu('Microphone'),
      ),
      camera: RefractionCallControlsMediaToggle(
        active: false,
        onToggle: _none,
        menu: _menu('Camera'),
      ),
      onLeave: _none,
    ),
  ),
  'small': (context) => RefractionCallControls(
    size: RefractionCallControlsSize.sm,
    mic: const RefractionCallControlsMediaToggle(
      active: false,
      onToggle: _none,
    ),
    camera: const RefractionCallControlsMediaToggle(
      active: true,
      onToggle: _none,
    ),
    screenShare: _toggle(true),
    chat: _toggle(false, 120),
    onLeave: _none,
  ),
  'buttons': (context) => const RefractionCallControls(
    children: [
      RefractionCallControlButton(
        label: 'Add someone',
        icon: PlusIcon(),
        onPressed: _none,
      ),
      RefractionCallControlButton(
        label: 'Send notes',
        icon: MailIcon(),
        tone: RefractionCallControlTone.active,
        pressed: true,
        onPressed: _none,
      ),
      RefractionCallControlButton(
        label: 'Stop',
        icon: PlusIcon(),
        tone: RefractionCallControlTone.destructive,
        onPressed: _none,
      ),
      RefractionCallControlButton(
        label: 'Unavailable',
        icon: MailIcon(),
        onPressed: null,
      ),
      RefractionCallControlButton(
        label: 'Leave',
        tone: RefractionCallControlTone.destructive,
        onPressed: _none,
      ),
    ],
  ),
  'pending': (context) => RefractionCallControls(
    mic: const RefractionCallControlsMediaToggle(
      active: true,
      onToggle: _none,
      pending: true,
    ),
    camera: const RefractionCallControlsMediaToggle(
      active: true,
      onToggle: _none,
    ),
    screenShare: const RefractionCallControlsToggle(
      active: false,
      onToggle: _none,
      pending: true,
    ),
  ),
  'rtl': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Padding(padding: const EdgeInsets.only(top: 480), child: _full()),
  ),
};
