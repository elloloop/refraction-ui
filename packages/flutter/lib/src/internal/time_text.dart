/// Times of day as minutes since midnight: reading, writing and stepping them.
library;

const _minutesPerDay = 24 * 60;

/// `9:30`, `9.30`, `9 30`, `9h30`.
final _separated = RegExp(r'^(\d{1,2})(?:\s*[:.h]\s*|\s+)(\d{2})$');

/// `9`, `21`, `930`, `0930`.
final _compact = RegExp(r'^\d{1,4}$');

/// A trailing `am`, `a.m.`, `a`, `p m` and the like.
final _meridiem = RegExp(r'([ap])\.?\s*(?:m\.?)?$');

/// Reads a typed time: `930`, `9:30`, `21:30`, `9.30 PM`, `12am`, or with
/// [am] and [pm], the caller's own words for them. Without either it is read on
/// the 24-hour clock. Null for anything that is not a time.
int? parseTime(String input, {String am = 'AM', String pm = 'PM'}) {
  var body = input.trim().toLowerCase();
  if (body.isEmpty) return null;
  bool? afternoon;
  // The caller's words first: "p. m." would otherwise be half read.
  for (final (label, isPm) in [(am, false), (pm, true)]) {
    final word = label.trim().toLowerCase();
    if (afternoon == null && word.isNotEmpty && body.endsWith(word)) {
      body = body.substring(0, body.length - word.length).trim();
      afternoon = isPm;
    }
  }
  final english = afternoon == null ? _meridiem.firstMatch(body) : null;
  if (english != null) {
    afternoon = english[1] == 'p';
    body = body.substring(0, english.start).trim();
  }

  final int hours;
  final int minutes;
  final separated = _separated.firstMatch(body);
  if (separated != null) {
    hours = int.parse(separated[1]!);
    minutes = int.parse(separated[2]!);
  } else if (_compact.hasMatch(body)) {
    final cut = body.length <= 2 ? body.length : body.length - 2;
    hours = int.parse(body.substring(0, cut));
    minutes = cut == body.length ? 0 : int.parse(body.substring(cut));
  } else {
    return null;
  }
  if (minutes > 59) return null;
  if (afternoon == null) return hours < 24 ? hours * 60 + minutes : null;
  if (hours < 1 || hours > 12) return null;
  return (hours % 12 + (afternoon ? 12 : 0)) * 60 + minutes;
}

/// Writes [minutes] as `21:30`, or as `9:30 PM` on the 12-hour clock.
String formatTime(
  int minutes, {
  required bool use24Hour,
  String am = 'AM',
  String pm = 'PM',
}) {
  final value = minutes % _minutesPerDay;
  final hours = value ~/ 60;
  final rest = '${value % 60}'.padLeft(2, '0');
  if (use24Hour) return '${'$hours'.padLeft(2, '0')}:$rest';
  final hour = hours % 12 == 0 ? 12 : hours % 12;
  return '$hour:$rest ${hours < 12 ? am : pm}';
}

/// The time of day of [time] on the reader's clock, written as [formatTime]
/// writes it. A time given in UTC is turned into the reader's own.
String formatTimeOf(
  DateTime time, {
  required bool use24Hour,
  String am = 'AM',
  String pm = 'PM',
}) {
  final local = time.toLocal();
  return formatTime(
    local.hour * 60 + local.minute,
    use24Hour: use24Hour,
    am: am,
    pm: pm,
  );
}

/// `45 min`, `1 h`, `1 h 30 min`.
String formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes % 60;
  if (hours == 0) return '$minutes min';
  return minutes == 0 ? '$hours h' : '$hours h $minutes min';
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// How long ago [time] was: `just now`, `5 minutes ago`, `2 hours ago`,
/// `3 days ago`, and after a week the date, `Mar 4, 2026`.
String formatRelativeTime(DateTime time, {DateTime? now}) {
  String ago(int count, String unit) =>
      '$count $unit${count == 1 ? '' : 's'} ago';
  final past = (now ?? DateTime.now()).difference(time);
  if (past.inSeconds < 60) return 'just now';
  if (past.inMinutes < 60) return ago(past.inMinutes, 'minute');
  if (past.inHours < 24) return ago(past.inHours, 'hour');
  if (past.inDays < 7) return ago(past.inDays, 'day');
  final day = time.toLocal();
  return '${_months[day.month - 1]} ${day.day}, ${day.year}';
}

/// One step later (`1`) or earlier (`-1`) on a grid of [step] minutes through
/// [origin], kept within [min] and [max]. A time off the grid goes to the next
/// line of it. With no [value] it starts from the matching end.
int stepTime(
  int? value,
  int direction, {
  required int step,
  required int origin,
  required int min,
  required int max,
}) {
  final int line;
  if (value == null) {
    final offset = ((direction > 0 ? min : max) - origin) / step;
    line = direction > 0 ? offset.ceil() : offset.floor();
  } else {
    final offset = (value - origin) / step;
    line = direction > 0 ? offset.floor() + 1 : offset.ceil() - 1;
  }
  return (origin + line * step).clamp(min, max);
}

/// The times to suggest every [step] minutes within [min] and [max]. With a
/// [start] they begin one step after it, as an end time comes after a start.
List<int> suggestTimes({
  required int step,
  required int min,
  required int max,
  int? start,
}) {
  final origin = start ?? 0;
  final lowest = start != null && start + step > min ? start + step : min;
  return [
    for (
      var value = origin + ((lowest - origin) / step).ceil() * step;
      value <= max;
      value += step
    )
      value,
  ];
}

/// The index in [times] closest to [value], the earlier of two as close. -1
/// without a value or any times.
int nearestTime(List<int> times, int? value) {
  if (value == null || times.isEmpty) return -1;
  var best = 0;
  for (var i = 1; i < times.length; i++) {
    if ((times[i] - value).abs() < (times[best] - value).abs()) best = i;
  }
  return best;
}
