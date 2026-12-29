/// One step of a funnel, worked out against the first and the next step.
typedef FunnelFigures = ({
  /// Percent of the first step's value.
  double shareOfTop,

  /// Width of the bar in percent.
  double barPercent,

  /// Percent of this step that reached the next; null on the last step.
  double? conversion,

  /// What was lost before the next step, negative for a gain; null on the last
  /// step.
  num? dropped,
});

double _percentOf(num part, num whole) =>
    whole == 0 || !part.isFinite || !whole.isFinite ? 0 : part / whole * 100;

/// The figures of every step, from their [values] with the top step first.
List<FunnelFigures> funnelFigures(List<num> values, double minBarPercent) => [
  for (var i = 0; i < values.length; i++)
    (
      shareOfTop: _percentOf(values[i], values.first),
      barPercent: _percentOf(
        values[i],
        values.first,
      ).clamp(minBarPercent, 100).toDouble(),
      conversion: i + 1 < values.length
          ? _percentOf(values[i + 1], values[i])
          : null,
      dropped: i + 1 < values.length ? values[i] - values[i + 1] : null,
    ),
];

/// [value] with commas between the thousands and at most [decimals] decimals.
String groupThousands(num value, {int decimals = 3}) {
  var text = value.toStringAsFixed(decimals);
  if (text.contains('.')) text = text.replaceFirst(RegExp(r'\.?0+$'), '');
  if (text == '-0') return '0';
  final whole = text.split('.').first;
  final grouped = whole.replaceAllMapped(
    RegExp(r'(?<=\d)(?=(\d{3})+$)'),
    (_) => ',',
  );
  return grouped + text.substring(whole.length);
}
