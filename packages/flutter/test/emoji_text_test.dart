import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'widget_test_helper.dart';

void main() {
  testWidgets('a text is plain text until pictures are asked for', (
    tester,
  ) async {
    await tester.pumpWidget(themed(const RefractionEmojiText('a 🎉 b')));
    expect(find.text('a 🎉 b'), findsOneWidget);
    expect(find.byType(SvgPicture), findsNothing);
    await tester.pumpWidget(
      themed(const RefractionEmojiText('a 🎉 b', emojiArtwork: true)),
    );
    expect(find.byType(SvgPicture), findsOneWidget);
    // The picture keeps the room of the emoji of the font.
    expect(
      tester.getSize(find.byType(SvgPicture)).width,
      lessThanOrEqualTo(tester.getSize(find.text('🎉')).width),
    );
  });
}
