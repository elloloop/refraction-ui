import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

List<double> _levels(int count) =>
    List.generate(count, (i) => ((i * 37 + 11) % 100) / 100);

// An outline round the column: a canvas is not measured, so the picture is
// cropped to this.
Widget _column(List<Widget> children, {double width = 320}) => Container(
  width: width + 2,
  decoration: BoxDecoration(border: Border.all(color: const Color(0xFF888888))),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: children,
  ),
);

final Map<String, WidgetBuilder> examples = {
  'bars': (context) =>
      _column([RefractionWaveform(samples: _levels(48), paused: true)]),
  'line': (context) => _column([
    RefractionWaveform(
      samples: _levels(48),
      variant: WaveformVariant.line,
      paused: true,
    ),
  ]),
  'rings': (context) => _column([
    RefractionWaveform(
      samples: _levels(48),
      variant: WaveformVariant.rings,
      height: 160,
      paused: true,
    ),
  ]),
  'quiet': (context) => _column([
    RefractionWaveform(
      samples: _levels(48),
      barCount: 16,
      intensity: 0.5,
      height: 48,
      paused: true,
    ),
    RefractionWaveform(
      samples: _levels(48),
      amplitude: 0.3,
      height: 48,
      paused: true,
    ),
    const RefractionWaveform(
      samples: [-1, -0.5, 0, 0.5, 1],
      barCount: 5,
      height: 48,
      paused: true,
    ),
  ]),
  'silent': (context) => _column(const [
    RefractionWaveform(samples: [0, 0, 0, 0], height: 48, paused: true),
    RefractionWaveform(
      samples: [0, 0, 0, 0],
      variant: WaveformVariant.line,
      height: 48,
      paused: true,
    ),
  ]),
  'narrow': (context) => _column([
    RefractionWaveform(
      samples: _levels(48),
      barCount: 96,
      height: 32,
      paused: true,
    ),
  ], width: 120),
  'right-to-left': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column(const [
      RefractionWaveform(
        samples: [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.8, 1],
        barCount: 8,
        paused: true,
      ),
    ]),
  ),
};
