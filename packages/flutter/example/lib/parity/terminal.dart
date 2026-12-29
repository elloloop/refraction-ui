import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _kinds = [
  TerminalLine(id: '1', kind: TerminalLineKind.command, text: 'pnpm build'),
  TerminalLine(
    id: '2',
    kind: TerminalLineKind.stdout,
    text: 'Reading 214 files',
  ),
  TerminalLine(id: '3', kind: TerminalLineKind.success, text: 'Built 12 pages'),
  TerminalLine(id: '4', kind: TerminalLineKind.info, text: 'Done in 2.4 s'),
  TerminalLine(
    id: '5',
    kind: TerminalLineKind.command,
    text: 'python test_sort.py',
  ),
  TerminalLine(
    id: '6',
    kind: TerminalLineKind.stderr,
    text: 'AssertionError: expected [3, 2, 1] but got [1, 2, 3]',
  ),
];

const _stations = [
  'Aberdeen',
  'Brest',
  'Cork',
  'Dover',
  'Galway',
  'Holyhead',
  'Kirkwall',
  'Lerwick',
  'Oban',
  'Stornoway',
];

final _many = [
  const TerminalLine(
    id: 'command',
    kind: TerminalLineKind.command,
    text: 'tide build --year 2027',
  ),
  for (final name in _stations)
    TerminalLine(
      id: name,
      kind: TerminalLineKind.stdout,
      text: 'Built the table of $name',
    ),
  const TerminalLine(
    id: 'success',
    kind: TerminalLineKind.success,
    text: 'Built 10 tables',
  ),
];

const _long = [
  TerminalLine(
    id: '1',
    kind: TerminalLineKind.command,
    text:
        'curl --silent --show-error --location https://example.com/releases/latest/download/checksums.txt',
  ),
  TerminalLine(
    id: '2',
    kind: TerminalLineKind.stdout,
    text:
        'sha256 9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08 archive.tar.gz',
  ),
  TerminalLine(id: '3', kind: TerminalLineKind.stdout, text: ''),
  TerminalLine(
    id: '4',
    kind: TerminalLineKind.stdout,
    text: 'name\tsize\tchanged',
  ),
  TerminalLine(
    id: '5',
    kind: TerminalLineKind.stdout,
    text: '  indented by two spaces',
  ),
];

final Map<String, WidgetBuilder> examples = {
  'kinds': (_) => const RefractionTerminal(
    lines: _kinds,
    semanticLabel: 'Output of a build',
  ),
  'prompt': (_) => RefractionTerminal(
    lines: _kinds.sublist(0, 3),
    promptSymbol: '❯',
    semanticLabel: 'Output',
  ),
  'scrolls': (_) => RefractionTerminal(
    lines: _many,
    maxHeight: TerminalMaxHeight.sm,
    semanticLabel: 'Output of a long build',
  ),
  'long': (_) =>
      const RefractionTerminal(lines: _long, semanticLabel: 'Output'),
  'empty': (_) => const RefractionTerminal(lines: [], semanticLabel: 'Output'),
  'large': (_) =>
      RefractionTerminal(lines: _many, maxHeight: TerminalMaxHeight.lg),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: RefractionTerminal(
      lines: _kinds.sublist(0, 4),
      semanticLabel: 'Output',
    ),
  ),
};
