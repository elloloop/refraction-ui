/// Lets scripts/parity/native.mjs drive the parity app on a simulator or an emulator, over HTTP on the
/// loopback address. Positions and sizes are in logical pixels of the screen.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'parity.dart';

const _port = int.fromEnvironment('PARITY_PORT');

/// The keys with names that the steps of an example press.
const _keys = {
  'Tab': (PhysicalKeyboardKey.tab, LogicalKeyboardKey.tab),
  'Enter': (PhysicalKeyboardKey.enter, LogicalKeyboardKey.enter),
  'Escape': (PhysicalKeyboardKey.escape, LogicalKeyboardKey.escape),
  'Space': (PhysicalKeyboardKey.space, LogicalKeyboardKey.space),
  ' ': (PhysicalKeyboardKey.space, LogicalKeyboardKey.space),
  'Backspace': (PhysicalKeyboardKey.backspace, LogicalKeyboardKey.backspace),
  'Delete': (PhysicalKeyboardKey.delete, LogicalKeyboardKey.delete),
  'ArrowUp': (PhysicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowUp),
  'ArrowDown': (PhysicalKeyboardKey.arrowDown, LogicalKeyboardKey.arrowDown),
  'ArrowLeft': (PhysicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowLeft),
  'ArrowRight': (PhysicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowRight),
  'Home': (PhysicalKeyboardKey.home, LogicalKeyboardKey.home),
  'End': (PhysicalKeyboardKey.end, LogicalKeyboardKey.end),
  'PageUp': (PhysicalKeyboardKey.pageUp, LogicalKeyboardKey.pageUp),
  'PageDown': (PhysicalKeyboardKey.pageDown, LogicalKeyboardKey.pageDown),
  'F10': (PhysicalKeyboardKey.f10, LogicalKeyboardKey.f10),
  'ContextMenu': (
    PhysicalKeyboardKey.contextMenu,
    LogicalKeyboardKey.contextMenu,
  ),
  'Shift': (PhysicalKeyboardKey.shiftLeft, LogicalKeyboardKey.shiftLeft),
  'Control': (PhysicalKeyboardKey.controlLeft, LogicalKeyboardKey.controlLeft),
  'Alt': (PhysicalKeyboardKey.altLeft, LogicalKeyboardKey.altLeft),
  'Meta': (PhysicalKeyboardKey.metaLeft, LogicalKeyboardKey.metaLeft),
};

/// Where a key that writes a character sits: the number of its place on a US
/// keyboard, as USB counts them.
int _place(String character) {
  const usb = 0x00070000;
  final code = character.toLowerCase().codeUnitAt(0);
  if (code >= 0x61 && code <= 0x7a) return usb + 0x04 + code - 0x61;
  if (code >= 0x31 && code <= 0x39) return usb + 0x1e + code - 0x31;
  return usb +
      switch (character) {
        '0' => 0x27,
        '+' || '=' => 0x2e,
        '/' || '?' => 0x38,
        _ => throw ArgumentError('No key writes $character'),
      };
}

/// What was reported as wrong since the last time it was asked for.
final _errors = <String>[];
var _pointer = 0;
Offset? _down;

Future<void> attachParityBridge(ParityStage stage) async {
  if (_port == 0) {
    throw StateError('Start with --dart-define=PARITY_PORT=<port>.');
  }
  final report = FlutterError.onError;
  FlutterError.onError = (details) {
    _errors.add(details.exceptionAsString().split('\n').first);
    report?.call(details);
  };
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, _port);
  // One request after the other: each one looks at what the one before did.
  unawaited(_serve(server, stage));
}

Future<void> _serve(HttpServer server, ParityStage stage) async {
  await for (final request in server) {
    final response = request.response;
    try {
      final asked = request.uri.queryParameters;
      if (request.uri.path == '/screenshot') {
        response.headers.contentType = ContentType('image', 'png');
        response.add(await _screenshot(stage));
      } else {
        response.headers.contentType = ContentType.json;
        response.write(
          jsonEncode(await _answer(stage, request.uri.path, asked)),
        );
      }
    } catch (error) {
      response.statusCode = HttpStatus.internalServerError;
      response.write('$error');
    }
    await response.close();
  }
}

Future<Object?> _answer(
  ParityStage stage,
  String path,
  Map<String, String> asked,
) async {
  switch (path) {
    case '/screen':
      return _screen();
    case '/show':
      _release();
      FocusManager.instance.primaryFocus?.unfocus();
      _errors.clear();
      final scale = asked['textScale'];
      final shown = stage.show(
        asked['component']!,
        asked['example']!,
        asked['theme']!,
        layout: ParityLayout.values.byName(asked['layout']!),
        textScale: scale == null ? null : double.parse(scale),
      );
      await _settled();
      return shown;
    case '/measure':
      await _settled();
      final errors = [..._errors];
      _errors.clear();
      return {'items': jsonDecode(stage.measure()), 'errors': errors};
    case '/nodes':
      await _settled();
      return {'screen': _screen(), 'nodes': _nodes(), 'focused': _focused()};
    case '/pointer':
      _touch(
        asked['type']!,
        Offset(double.parse(asked['x']!), double.parse(asked['y']!)),
      );
      return true;
    case '/scroll':
      GestureBinding.instance.handlePointerEvent(
        PointerScrollEvent(
          position: Offset(
            double.parse(asked['x']!),
            double.parse(asked['y']!),
          ),
          scrollDelta: Offset(
            double.parse(asked['dx']!),
            double.parse(asked['dy']!),
          ),
        ),
      );
      return true;
    case '/key':
      return _press(asked['name']!);
    case '/type':
      return _type(asked['text']!);
    default:
      throw ArgumentError('Nothing answers to $path');
  }
}

/// Waits until what was just done is on the screen.
Future<void> _settled() async {
  for (var frame = 0; frame < 2; frame++) {
    WidgetsBinding.instance.scheduleFrame();
    await WidgetsBinding.instance.endOfFrame;
  }
}

Map<String, Object> _screen() {
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  final ratio = view.devicePixelRatio;
  return {
    'width': view.physicalSize.width / ratio,
    'height': view.physicalSize.height / ratio,
    'ratio': ratio,
    'top': view.viewPadding.top / ratio,
    'bottom': view.viewPadding.bottom / ratio,
    'left': view.viewPadding.left / ratio,
    'right': view.viewPadding.right / ratio,
    'keyboard': view.viewInsets.bottom / ratio,
    'textScale': WidgetsBinding.instance.platformDispatcher.textScaleFactor,
  };
}

Future<Uint8List> _screenshot(ParityStage stage) async {
  await _settled();
  final box =
      stage.boundary.currentContext!.findRenderObject()!
          as RenderRepaintBoundary;
  final ratio =
      WidgetsBinding.instance.platformDispatcher.views.first.devicePixelRatio;
  final image = await box.toImage(pixelRatio: ratio);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

/// The semantics tree, which VoiceOver and TalkBack are given.
List<Map<String, Object?>> _nodes() {
  final view = WidgetsBinding.instance.renderViews.first;
  final ratio = view.flutterView.devicePixelRatio;
  final nodes = <Map<String, Object?>>[];
  void visit(SemanticsNode node, Matrix4 above) {
    final transform = node.transform;
    final here = transform == null ? above : above.multiplied(transform);
    final data = node.getSemanticsData();
    final flags = data.flagsCollection;
    final rect = MatrixUtils.transformRect(here, node.rect);
    nodes.add({
      'x': rect.left / ratio,
      'y': rect.top / ratio,
      'w': rect.width / ratio,
      'h': rect.height / ratio,
      'role': data.role.name,
      'label': data.label,
      'value': data.value,
      'hint': data.hint,
      'tooltip': data.tooltip,
      'headingLevel': data.headingLevel,
      'button': flags.isButton,
      'link': flags.isLink,
      'textField': flags.isTextField,
      'slider': flags.isSlider,
      'header': flags.isHeader,
      'image': flags.isImage,
      'hidden': flags.isHidden,
      'exclusive': flags.isInMutuallyExclusiveGroup,
      'checked': flags.isChecked.name,
      'toggled': flags.isToggled.name,
      'enabled': flags.isEnabled.name,
      'selected': flags.isSelected.name,
      'expanded': flags.isExpanded.name,
      'pressable':
          data.hasAction(ui.SemanticsAction.tap) ||
          data.hasAction(ui.SemanticsAction.longPress) ||
          data.hasAction(ui.SemanticsAction.increase) ||
          data.hasAction(ui.SemanticsAction.decrease),
    });
    // A node that takes in all under it has said what they say.
    if (node.mergeAllDescendantsIntoThisNode) return;
    node.visitChildren((child) {
      visit(child, here);
      return true;
    });
  }

  final root = view.owner?.semanticsOwner?.rootSemanticsNode;
  if (root != null) visit(root, Matrix4.identity());
  return nodes;
}

/// Where the focused text field is, if a text field has the focus.
Map<String, double>? _focused() {
  final field = _editable();
  final box = field?.context.findRenderObject();
  if (box is! RenderBox || !box.attached) return null;
  final rect = MatrixUtils.transformRect(
    box.getTransformTo(null),
    Offset.zero & box.size,
  );
  return {'x': rect.left, 'y': rect.top, 'w': rect.width, 'h': rect.height};
}

EditableTextState? _editable() => FocusManager.instance.primaryFocus?.context
    ?.findAncestorStateOfType<EditableTextState>();

/// A finger: down, moved and lifted again.
void _touch(String type, Offset at) {
  final binding = GestureBinding.instance;
  final time = Duration(microseconds: DateTime.now().microsecondsSinceEpoch);
  if (type == 'down') {
    _release();
    _down = at;
    binding.handlePointerEvent(
      PointerDownEvent(pointer: ++_pointer, position: at, timeStamp: time),
    );
    return;
  }
  final from = _down;
  if (from == null) return;
  if (type == 'move') {
    _down = at;
    binding.handlePointerEvent(
      PointerMoveEvent(
        pointer: _pointer,
        position: at,
        delta: at - from,
        timeStamp: time,
      ),
    );
  } else {
    _down = null;
    binding.handlePointerEvent(
      PointerUpEvent(pointer: _pointer, position: at, timeStamp: time),
    );
  }
}

void _release() {
  final at = _down;
  if (at == null) return;
  _down = null;
  GestureBinding.instance.handlePointerEvent(
    PointerCancelEvent(pointer: _pointer, position: at),
  );
}

/// A key, or keys held together as in `Shift+Tab`, of a keyboard attached to
/// the phone.
bool _press(String chord) {
  // The plus key has the name of what joins the others.
  final names = chord == '+' ? [chord] : chord.split('+');
  final held = names.sublist(0, names.length - 1);
  for (final name in held) {
    _key(name, ui.KeyEventType.down);
  }
  final name = names.last;
  _key(name, ui.KeyEventType.down);
  _key(name, ui.KeyEventType.up);
  for (final name in held.reversed) {
    _key(name, ui.KeyEventType.up);
  }
  // A field gets its letters from the phone's text input, not from the key.
  final written = name == 'Space' ? ' ' : name;
  if (written.length == 1 && held.every((other) => other == 'Shift')) {
    _type(written);
  }
  return true;
}

void _key(String name, ui.KeyEventType type) {
  final known = _keys[name];
  final writes = known == null || name == ' ';
  ServicesBinding.instance.platformDispatcher.onKeyData?.call(
    ui.KeyData(
      timeStamp: Duration(microseconds: DateTime.now().microsecondsSinceEpoch),
      type: type,
      physical: known?.$1.usbHidUsage ?? _place(name),
      logical: known?.$2.keyId ?? name.toLowerCase().codeUnitAt(0),
      character: writes && type == ui.KeyEventType.down ? name : null,
      // Dispatched at once: no message of the platform follows it.
      synthesized: true,
    ),
  );
}

/// Puts [text] into the focused field, as its keyboard would.
bool _type(String text) {
  final field = _editable();
  if (field == null) return false;
  final value = field.textEditingValue;
  final at = value.selection.isValid
      ? value.selection
      : TextSelection.collapsed(offset: value.text.length);
  field.userUpdateTextEditingValue(
    value
        .replaced(at, text)
        .copyWith(
          selection: TextSelection.collapsed(offset: at.start + text.length),
        ),
    SelectionChangedCause.keyboard,
  );
  return true;
}
