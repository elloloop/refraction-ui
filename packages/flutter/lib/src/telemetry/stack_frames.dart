/// Reads the frames of a stack trace, as the Dart VM writes them
/// (`#0  name (file:line:column)`) and as a browser does (`at name (url:l:c)`,
/// `name@url:l:c`).
library;

import 'scrub.dart';

/// How many frames of a stack a report carries.
const int maxFrames = 30;

/// One frame of an exception's stack.
class StackFrame {
  /// Creates a [StackFrame].
  const StackFrame({
    required this.filename,
    required this.function,
    required this.lineno,
    required this.colno,
  });

  /// Source address, scrubbed.
  final String filename;

  /// Function name, `'?'` when the stack names none.
  final String function;

  /// Line number.
  final int lineno;

  /// Column number.
  final int colno;

  /// The wire form.
  Map<String, Object> toJson() => <String, Object>{
    'filename': filename,
    'function': function,
    'lineno': lineno,
    'colno': colno,
  };
}

final List<RegExp> _shapes = <RegExp>[
  RegExp(r'^#\d+\s+(.*?)\s+\((.*?):(\d+)(?::(\d+))?\)$'),
  RegExp(r'^\s*at (?:(.*?) \()?(.*?):(\d+):(\d+)\)?$'),
  RegExp(r'^\s*(.*?)@(.*?):(\d+):(\d+)$'),
  // Compiled Dart on the web: `url line:column  name`.
  RegExp(r'^()(\S+) (\d+):(\d+)\s+\S.*$'),
];

/// The first [maxFrames] frames read from [stack].
List<StackFrame> stackFrames(String? stack) {
  final frames = <StackFrame>[];
  for (final line in (stack ?? '').split('\n')) {
    for (final shape in _shapes) {
      final match = shape.firstMatch(line.trimRight());
      if (match == null) continue;
      final name = match.group(1) ?? '';
      frames.add(
        StackFrame(
          filename: scrubUrl(match.group(2)!),
          function: name.isEmpty ? '?' : name,
          lineno: int.parse(match.group(3)!),
          colno: int.tryParse(match.group(4) ?? '') ?? 0,
        ),
      );
      break;
    }
    if (frames.length == maxFrames) break;
  }
  return frames;
}
