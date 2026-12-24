import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import '../theme/refraction_theme.dart';
import 'markup_text.dart';

/// Numbered steps on a quiet surface, such as how to allow the microphone in
/// the system's settings.
///
/// ```dart
/// RefractionInstructionList(
///   title: 'On your Mac',
///   steps: [
///     'Open **System Settings**.',
///     'Choose **Privacy & Security**, then **Microphone**.',
///   ],
/// )
/// ```
///
/// See also:
///
///  * [RefractionMarkupText], which draws each step.
///  * [RefractionNumberedSteps], the large steps of a landing page.
class RefractionInstructionList extends StatelessWidget {
  /// Words above the steps. They also name the list for a screen reader.
  final String? title;

  /// The steps in order, each with the marks of a [RefractionMarkupText]. Blank
  /// ones are left out.
  final List<String> steps;

  /// The widget for each `{token}` in the steps.
  final Map<String, Widget> inline;

  /// Creates a list of steps.
  const RefractionInstructionList({
    super.key,
    required this.steps,
    this.title,
    this.inline = const {},
  });

  @override
  Widget build(BuildContext context) {
    final steps = [
      for (final step in this.steps)
        if (step.trim().isNotEmpty) step,
    ];
    if (steps.isEmpty) return const SizedBox.shrink();

    final theme = context.refractionTheme;
    final title = this.title?.trim() ?? '';
    final style = theme.textStyle.copyWith(
      color: theme.colors.foreground,
      fontSize: 14,
      height: 1.6,
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colors.muted,
        borderRadius: BorderRadius.circular(theme.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          if (title.isNotEmpty)
            ExcludeSemantics(
              child: Text(
                title,
                style: style.copyWith(fontWeight: FontWeight.w500),
              ),
            ),
          Semantics(
            role: SemanticsRole.list,
            label: title.isEmpty ? null : title,
            container: true,
            explicitChildNodes: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                for (final (index, step) in steps.indexed)
                  Semantics(
                    role: SemanticsRole.listItem,
                    container: true,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 16),
                          child: Text(
                            '${index + 1}.',
                            textAlign: TextAlign.end,
                            style: style.copyWith(
                              color: theme.colors.mutedForeground,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Expanded(
                          child: RefractionMarkupText(
                            step,
                            inline: inline,
                            style: style,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
