import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

final _lesson = Padding(
  padding: const EdgeInsets.all(16),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      const Text('Photosynthesis turns light, water and air into sugar.'),
      const Text(
        'The first step catches light and splits water. The second builds sugar out of carbon dioxide, and the leaf gives off oxygen.',
      ),
      RefractionButton(
        variant: RefractionButtonVariant.outline,
        onPressed: () {},
        child: const Text('Read more'),
      ),
    ],
  ),
);

final Map<String, WidgetBuilder> examples = {
  'watermark': (_) => RefractionContentProtection(
    isLocked: false,
    watermarkText: 'Ada Lovelace',
    child: _lesson,
  ),
  'strong': (_) => RefractionContentProtection(
    isLocked: false,
    watermarkText: 'Ada Lovelace, confidential',
    watermarkOpacity: 0.3,
    watermarkAngle: -20,
    child: _lesson,
  ),
  'locked': (_) => RefractionContentProtection(
    overlay: RefractionButton(onPressed: () {}, child: const Text('Subscribe')),
    child: _lesson,
  ),
  'locked-plain': (_) =>
      RefractionContentProtection(blurSigma: 8, child: _lesson),
  'unlocked': (_) =>
      RefractionContentProtection(isLocked: false, child: _lesson),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: RefractionContentProtection(
      isLocked: false,
      watermarkText: 'Grace Hopper',
      child: _lesson,
    ),
  ),
};
