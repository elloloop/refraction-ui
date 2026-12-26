import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

class KeyboardShortcutPage extends StatefulWidget {
  const KeyboardShortcutPage({super.key});

  @override
  State<KeyboardShortcutPage> createState() => _KeyboardShortcutPageState();
}

class _KeyboardShortcutPageState extends State<KeyboardShortcutPage> {
  String _done = 'Nothing yet';

  void _do(String what) => setState(() => _done = what);

  @override
  Widget build(BuildContext context) {
    final text = RefractionTheme.of(context).data.textStyle;
    return Scaffold(
      appBar: AppBar(title: const Text('Keyboard Shortcut')),
      body: RefractionShortcutProvider(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Shows the keys of a shortcut, and listens for them.',
                style: text,
              ),
              const SizedBox(height: 32),
              const _Section(
                title: 'On this keyboard',
                child: RefractionShortcutBadge(keys: ['Mod', 'K']),
              ),
              const _Section(
                title: 'On an Apple keyboard',
                child: RefractionShortcutBadge(
                  keys: ['Mod', 'Shift', 'P'],
                  platform: RefractionKeyPlatform.apple,
                ),
              ),
              const _Section(
                title: 'On any other keyboard',
                child: RefractionShortcutBadge(
                  keys: ['Mod', 'Shift', 'P'],
                  platform: RefractionKeyPlatform.other,
                ),
              ),
              const _Section(
                title: 'Named keys',
                child: Wrap(
                  spacing: 8,
                  children: [
                    RefractionShortcutBadge(keys: ['Enter']),
                    RefractionShortcutBadge(keys: ['Space']),
                    RefractionShortcutBadge(keys: ['Escape']),
                    RefractionShortcutBadge(keys: ['ArrowUp']),
                  ],
                ),
              ),
              _Section(
                title: 'Press E, or hold Alt to see the keys of the buttons',
                child: RefractionShortcutListener(
                  keys: const ['E'],
                  description: 'Export the report',
                  onTrigger: () => _do('Exported'),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      RefractionShortcutHint(
                        shortcut: 'E',
                        child: SizedBox(
                          width: 180,
                          child: RefractionButton(
                            onPressed: () => _do('Exported'),
                            variant: RefractionButtonVariant.outline,
                            child: const Text('Export'),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 180,
                        child: RefractionButton(
                          onPressed: () => _do('New folder'),
                          shortcut: 'Alt+N',
                          variant: RefractionButtonVariant.outline,
                          child: const Text('New folder'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Text(_done, style: text),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: RefractionTheme.of(context).data.textStyle
                .copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
