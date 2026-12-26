import 'dart:math' as math;

/// A wider bar looks like a block, not like a value.
const double maxBarWidth = 40;

/// What is between two bars or slices that would otherwise touch.
const double markGap = 2;

/// The share of a step from one bar to the next that stays empty in any case,
/// and the share of the rest that a bar fills.
const double _bandPadding = 0.1;
const double _barShare = 0.7;

/// Where [count] bars stand side by side in [width]: the middle of each, and
/// how wide they are. They have [spacing] between them at least, or a part of
/// the room without one.
({List<double> centers, double barWidth}) barBands(
  int count,
  double width, [
  double? spacing,
]) {
  if (count == 0) return (centers: const [], barWidth: 0);
  final double gap, band, share;
  if (spacing == null) {
    final step = count == 1 ? width : width / (count - _bandPadding);
    gap = count == 1 ? 0 : step * _bandPadding;
    band = step - gap;
    share = _barShare;
  } else {
    // Many bars in little room are never narrower than the gap beside them.
    gap = math.min(spacing, width / (2 * count - 1));
    band = (width - gap * (count - 1)) / count;
    share = 1;
  }
  return (
    centers: [for (var i = 0; i < count; i++) i * (band + gap) + band / 2],
    barWidth: math.min(maxBarWidth, band * share),
  );
}

/// How many values lie from [start] up to [end].
typedef HistogramBin = ({double start, double end, int count});

/// [data] in [count] bins of one width. Values that are all the same are one
/// bin, not one bin and empty ones beside it.
List<HistogramBin> histogramBins(List<double> data, int count) {
  if (data.isEmpty) return const [(start: 0, end: 0, count: 0)];
  final low = data.reduce(math.min);
  final high = data.reduce(math.max);
  if (low == high) return [(start: low, end: high, count: data.length)];
  final bins = math.max(1, count);
  final width = (high - low) / bins;
  final counts = List.filled(bins, 0);
  for (final value in data) {
    // The greatest value belongs to the last bin.
    counts[math.min(((value - low) / width).floor(), bins - 1)] += 1;
  }
  return [
    for (final (i, count) in counts.indexed)
      (start: low + i * width, end: low + (i + 1) * width, count: count),
  ];
}

/// How many decimals the edges of bins that are [width] wide need.
int edgeDecimals(double width) =>
    width > 0 ? (1 - (math.log(width) / math.ln10).floor()).clamp(0, 6) : 2;

/// A slice of a pie: from where it goes, and how far, in radians.
typedef PieSlice = ({double start, double sweep});

/// The slices for [values], clockwise from the top.
List<PieSlice> pieSlices(List<double> values) {
  final sizes = [for (final value in values) math.max(0.0, value)];
  final total = sizes.fold(0.0, (sum, size) => sum + size);
  final slices = <PieSlice>[];
  var start = -math.pi / 2;
  for (final size in sizes) {
    final sweep = total > 0 ? size / total * 2 * math.pi : 0.0;
    slices.add((start: start, sweep: sweep));
    start += sweep;
  }
  return slices;
}
