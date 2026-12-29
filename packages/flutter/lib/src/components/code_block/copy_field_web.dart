import 'dart:js_interop';

/// Copies [text] the way browsers did before they had a clipboard to write to,
/// for a page that is refused it, such as one not served over HTTPS. Says
/// whether that worked.
bool copyFromField(String text) {
  final focused = _document.activeElement;
  final field = _document.createElement('textarea')
    ..value = text
    ..readOnly = true;
  field.style
    ..position = 'fixed'
    ..top = '0'
    ..opacity = '0';
  _document.body.append(field);
  field.select();
  final copied = _document.execCommand('copy');
  field.remove();
  focused?.focus();
  return copied;
}

@JS('document')
external _Document get _document;

extension type _Document(JSObject _) implements JSObject {
  external _Element createElement(String tag);
  external _Element? get activeElement;
  external _Element get body;
  external bool execCommand(String command);
}

extension type _Element(JSObject _) implements JSObject {
  external set value(String value);
  external set readOnly(bool readOnly);
  external _Style get style;
  external void append(_Element child);
  external void select();
  external void remove();
  external void focus();
}

extension type _Style(JSObject _) implements JSObject {
  external set position(String value);
  external set top(String value);
  external set opacity(String value);
}
