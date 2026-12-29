import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// Circles without words, each named by its row.
class _Rows extends StatefulWidget {
  const _Rows(
    this.names, {
    required this.question,
    this.initial,
    this.disabled = false,
    this.invalid = false,
  });

  final List<String> names;

  /// What the names are a choice of, for a screen reader.
  final String question;
  final String? initial;
  final bool disabled;
  final bool invalid;

  @override
  State<_Rows> createState() => _RowsState();
}

class _RowsState extends State<_Rows> {
  late String? _value = widget.initial;

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    return RefractionRadioSet(
      semanticLabel: widget.question,
      disabled: widget.disabled,
      invalid: widget.invalid,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          for (final name in widget.names)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                RefractionRadio<String>(
                  value: name,
                  groupValue: _value,
                  semanticLabel: name,
                  onChanged: (value) => setState(() => _value = value),
                ),
                ExcludeSemantics(
                  child: Text(
                    name,
                    style: data.resolvedTypography.body.copyWith(
                      color: data.colors.foreground,
                      height: 20 / 14,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

final Map<String, WidgetBuilder> examples = {
  'states': (_) =>
      const _Rows(['Ada', 'Grace', 'Alan'], question: 'Owner', initial: 'Ada'),
  'disabled': (_) => const _Rows(
    ['Off', 'On'],
    question: 'Power',
    initial: 'On',
    disabled: true,
  ),
  'invalid': (_) =>
      const _Rows(['Yes', 'No'], question: 'Answer', invalid: true),
  'rtl': (_) => const Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: 320,
      child: _Rows(['עדה', 'גרייס'], question: 'בעלים', initial: 'עדה'),
    ),
  ),
};
