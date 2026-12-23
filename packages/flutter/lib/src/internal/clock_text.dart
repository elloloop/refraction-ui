/// A length of time as a player shows it: `m:ss`, or `h:mm:ss` from one hour.
///
/// Part seconds are dropped, so the clock never shows one that has not passed.
/// Less than nothing reads `0:00`.
String clockText(Duration time) {
  final total = time.isNegative ? 0 : time.inSeconds;
  final hours = total ~/ 3600;
  final minutes = total ~/ 60 % 60;
  final seconds = (total % 60).toString().padLeft(2, '0');
  return hours > 0
      ? '$hours:${minutes.toString().padLeft(2, '0')}:$seconds'
      : '$minutes:$seconds';
}
