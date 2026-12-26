import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

Widget _wrap(List<Widget> children) => Wrap(
  spacing: 16,
  runSpacing: 16,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: children,
);

@widgetbook.UseCase(name: 'Sizes', type: RefractionAvatar)
Widget avatarSizesUseCase(BuildContext context) => _wrap([
  for (final size in RefractionAvatarSize.values)
    RefractionAvatar(fallbackText: 'Grace Hopper', sizeName: size),
]);

@widgetbook.UseCase(name: 'A team', type: RefractionAvatar)
Widget avatarTeamUseCase(BuildContext context) => _wrap([
  for (final size in RefractionAvatarSize.values)
    RefractionAvatar(
      fallbackText: 'Support team',
      icon: const Icon(Icons.groups_outlined),
      shape: RefractionAvatarShape.square,
      sizeName: size,
      presence: RefractionPresenceStatus.away,
    ),
]);

@widgetbook.UseCase(name: 'Presence', type: RefractionAvatar)
Widget avatarPresenceUseCase(BuildContext context) => _wrap([
  for (final presence in RefractionPresenceStatus.values)
    RefractionAvatar(
      fallbackText: 'Ada Lovelace',
      semanticLabel: 'Ada Lovelace',
      presence: presence,
      sizeName: RefractionAvatarSize.lg,
    ),
]);

@widgetbook.UseCase(name: 'Branded', type: RefractionAvatar)
Widget avatarBrandedUseCase(BuildContext context) {
  final theme = RefractionTheme.of(context);
  final colors = theme.colors;
  return RefractionTheme(
    data: theme.data.copyWith(
      componentStyles: [
        ...theme.data.componentStyles,
        RefractionAvatarStyle(
          background: colors.primary,
          foreground: colors.primaryForeground,
          borderColor: Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          size: 44,
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          presenceRadius: BorderRadius.circular(3),
          sizes: const {
            RefractionAvatarSize.xs: RefractionAvatarStyle(
              textStyle: TextStyle(fontSize: 9),
            ),
          },
        ),
      ],
    ),
    child: _wrap(const [
      RefractionAvatar(
        fallbackText: 'Grace Hopper',
        semanticLabel: 'Grace Hopper',
        presence: RefractionPresenceStatus.online,
      ),
      RefractionAvatar(fallbackText: 'Edsger Dijkstra'),
      RefractionAvatar(
        fallbackText: 'Alan Turing',
        sizeName: RefractionAvatarSize.xs,
      ),
    ]),
  );
}
