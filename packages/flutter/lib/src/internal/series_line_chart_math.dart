import 'dart:math' as math;

/// A y axis in round numbers: its ends and the values of its gridlines.
typedef ChartScale = ({double min, double max, List<double> ticks});

/// A scale from [rawMin] to [rawMax], which always holds zero, in at most
/// [intervals] steps of 1, 2 or 5 times a power of ten on either side.
ChartScale niceScale(double rawMin, double rawMax, {int intervals = 4}) {
  final low = math.min(0.0, rawMin);
  var high = math.max(0.0, rawMax);
  if (high == low) high = 1;
  final target = (high - low) / intervals;
  final magnitude = math
      .pow(10, (math.log(target) / math.ln10).floor())
      .toDouble();
  final step = [
    1,
    2,
    5,
    10,
  ].map((m) => m * magnitude).firstWhere((s) => s >= target * (1 - 1e-9));
  final first = (low / step + 1e-9).floor();
  final last = (high / step - 1e-9).ceil();
  // Without this a step of 0.1 gives ticks such as 0.30000000000000004.
  final decimals = math.max(0, -(math.log(step) / math.ln10 - 1e-9).floor());
  final ticks = [
    for (var i = first; i <= last; i++)
      double.parse((i * step).toStringAsFixed(math.min(decimals, 20))),
  ];
  return (min: ticks.first, max: ticks.last, ticks: ticks);
}

/// Which of [count] labels to draw when only every [every]th fits. The last is
/// always drawn, and the one that would run into it is left out.
List<int> thinnedIndices(int count, int every) => [
  for (var i = 0; i < count - 1; i += every)
    if (count - 1 - i >= every) i,
  if (count > 0) count - 1,
];
