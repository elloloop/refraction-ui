import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/time_text.dart';

void main() {
  test("writes a time given in UTC on the reader's clock", () {
    final sent = DateTime.utc(2026, 3, 4, 21, 5);
    final local = sent.toLocal();
    final minutes = local.hour * 60 + local.minute;
    expect(
      formatTimeOf(sent, use24Hour: true),
      formatTime(minutes, use24Hour: true),
    );
    expect(
      formatTimeOf(sent, use24Hour: false),
      formatTime(minutes, use24Hour: false),
    );
  });
}
