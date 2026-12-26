final _trailingSlashes = RegExp(r'/+$');
final _endOfHome = RegExp(r'^/?(?:[?#]|$)');
final _endOfSegment = RegExp('^[/?#]');

/// Whether [path] is the page of [href] or one below it, so that "/orders/42"
/// marks "/orders" and "/ordering" does not. The start page has nothing below
/// it: "/" is the current one only on "/" itself.
bool isWithinPath(String? path, String href) {
  if (path == null) return false;
  if (path == href) return true;
  if (href.isEmpty) return false;
  final base = href.replaceFirst(_trailingSlashes, '');
  if (!path.startsWith(base)) return false;
  final rest = path.substring(base.length);
  if (base.isEmpty) return _endOfHome.hasMatch(rest);
  return rest.isEmpty || _endOfSegment.hasMatch(rest);
}
