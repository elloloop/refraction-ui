/// A tile's name. A shared screen is told apart from the same person's camera.
String videoTileName(
  String name, {
  required bool screenShare,
  required String screenShareLabel,
}) => screenShare ? '$name ($screenShareLabel)' : name;
