import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:refraction_ui/refraction_ui.dart';

class CommandInputPage extends StatelessWidget {
  const CommandInputPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context);

    return Scaffold(
      backgroundColor: theme.colors.background,
      appBar: AppBar(
        title: const Text('Command Input'),
        backgroundColor: theme.colors.background,
        foregroundColor: theme.colors.foreground,
        elevation: 0,
        iconTheme: IconThemeData(color: theme.colors.foreground),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Command Input',
              style: theme.data.textStyle.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'A text field that opens a list for commands or mentions.',
              style: theme.data.textStyle.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
            const SizedBox(height: 32),
            const SuggestingInput(
              placeholder: 'Type @ to mention someone or / for commands...',
            ),
          ],
        ),
      ),
    );
  }
}

const _words = {
  '@': ['ada', 'alan', 'grace', 'katherine'],
  '/': ['assign', 'due', 'remind'],
};

/// A field that lists what fits the word at the caret, and puts in the one that
/// is picked.
class SuggestingInput extends StatelessWidget {
  final String? placeholder;

  const SuggestingInput({super.key, this.placeholder});

  @override
  Widget build(BuildContext context) => RefractionCommandInput(
    placeholder: placeholder,
    triggers: [for (final char in _words.keys) CommandTrigger(char: char)],
    popoverWidth: 224,
    popoverBuilder: (context, trigger, search, close) {
      final words = [
        for (final word in _words[trigger]!)
          if (word.startsWith(search.toLowerCase())) word,
      ];
      if (words.isEmpty) return const SizedBox.shrink();
      return _Suggestions(
        words: words,
        onPicked: (word) =>
            RefractionCommandInput.replace(context, '$trigger$word '),
      );
    },
  );
}

class _Suggestions extends StatefulWidget {
  final List<String> words;
  final ValueChanged<String> onPicked;

  const _Suggestions({required this.words, required this.onPicked});

  @override
  State<_Suggestions> createState() => _SuggestionsState();
}

class _SuggestionsState extends State<_Suggestions> {
  String? _chosen;

  int get _active {
    final index = widget.words.indexOf(_chosen ?? '');
    return index < 0 ? 0 : index;
  }

  // The caret stays in the text, so the list takes its keys before it does.
  @override
  void initState() {
    super.initState();
    FocusManager.instance.addEarlyKeyEventHandler(_onKey);
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_onKey);
    super.dispose();
  }

  void _move(int step) => setState(
    () => _chosen = widget.words[(_active + step) % widget.words.length],
  );

  KeyEventResult _onKey(KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        _move(1);
      case LogicalKeyboardKey.arrowUp:
        _move(-1);
      case LogicalKeyboardKey.enter:
        widget.onPicked(widget.words[_active]);
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.colors.popover,
        borderRadius: BorderRadius.circular(theme.data.radiusMd),
        border: Border.all(color: theme.colors.border),
        boxShadow: theme.data.elevationMd,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, word) in widget.words.indexed)
            InkWell(
              onTap: () => widget.onPicked(word),
              borderRadius: BorderRadius.circular(theme.data.radiusSm),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: index == _active ? theme.colors.accent : null,
                  borderRadius: BorderRadius.circular(theme.data.radiusSm),
                ),
                child: Text(
                  word,
                  style: theme.data.textStyle.copyWith(
                    color: index == _active
                        ? theme.colors.accentForeground
                        : theme.colors.popoverForeground,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
