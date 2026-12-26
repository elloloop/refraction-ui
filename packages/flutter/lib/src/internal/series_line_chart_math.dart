import 'dart:math' as math;

/// An axis in round numbers: its ends, the values of its gridlines, and how many
/// decimals those have at most.
typedef ChartScale = ({
  double min,
  double max,
  List<double> ticks,
  int decimals,
});

/// A scale from [rawMin] to [rawMax], which always holds zero, in at most
/// [intervals] steps of 1, 2 or 5 times a power of ten on either side.
ChartScale niceScale(double rawMin, double rawMax, {int intervals = 4}) {
  final low = math.min(0.0, rawMin);
  final high = math.max(0.0, rawMax);
  if (high == low) return (min: 0, max: 1, ticks: const [0, 1], decimals: 0);
  return roundScale(low, high, intervals: intervals);
}

/// The smallest scale with round ends that holds [min] and [max], in about
/// [intervals] steps of 1, 2 or 5 times a power of ten.
ChartScale roundScale(
  double min,
  double max, {
  int intervals = 5,
  bool integers = false,
}) {
  final target = (max > min ? max - min : 1) / intervals;
  final magnitude = math
      .pow(10, (math.log(target) / math.ln10).floor())
      .toDouble();
  final round = [
    1,
    2,
    5,
    10,
  ].map((m) => m * magnitude).firstWhere((s) => s >= target * (1 - 1e-9));
  final step = integers ? math.max(1.0, round) : round;
  final first = (min / step + 1e-9).floor();
  final last = math.max(first + 1, (max / step - 1e-9).ceil());
  // Without this a step of 0.1 gives ticks such as 0.30000000000000004.
  final decimals = (-(math.log(step) / math.ln10 + 1e-9).floor()).clamp(0, 20);
  final ticks = [
    for (var i = first; i <= last; i++)
      double.parse((i * step).toStringAsFixed(decimals)),
  ];
  return (min: ticks.first, max: ticks.last, ticks: ticks, decimals: decimals);
}

/// The [roundScale] with as many ticks as an axis of [length] has room for,
/// where each takes the [room] of its label.
ChartScale fittingScale(
  double min,
  double max, {
  required double length,
  required double Function(ChartScale scale) room,
  bool integers = false,
}) {
  for (var intervals = 5; ; intervals--) {
    final scale = roundScale(
      min,
      max,
      intervals: intervals,
      integers: integers,
    );
    if (intervals == 1 || room(scale) * (scale.ticks.length - 1) <= length) {
      return scale;
    }
  }
}

/// From where to where a label runs along its axis.
typedef LabelSpan = ({double start, double end});

/// A label of [width] around [center], moved inside an axis of [length] where
/// it would run over one of its ends.
LabelSpan labelSpan(double center, double width, double length) {
  final start = (center - width / 2)
      .clamp(0.0, math.max(0.0, length - width))
      .toDouble();
  return (start: start, end: start + width);
}

/// Which labels along an axis to draw: every n-th, counted back from the last,
/// for the least n with which none comes nearer than [gap] to the next. The
/// last one is always there.
List<int> fittingLabels(List<LabelSpan> labels, {double gap = 12}) {
  final last = labels.length - 1;
  var every = 1;
  for (var i = last; i >= every;) {
    if (labels[i].start - labels[i - every].end < gap) {
      every += 1;
      i = last;
    } else {
      i -= every;
    }
  }
  return [
    for (var i = 0; i <= last; i++)
      if ((last - i) % every == 0) i,
  ];
}
