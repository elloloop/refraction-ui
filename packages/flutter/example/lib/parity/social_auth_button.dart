import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

void _nothing() {}

Widget _column(List<Widget> children, {double spacing = 16}) => SizedBox(
  width: 288,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: spacing,
    children: children,
  ),
);

final Map<String, WidgetBuilder> examples = {
  'providers': (_) => _column([
    for (final provider in RefractionSocialProvider.values)
      RefractionSocialAuthButton(provider: provider, onPressed: _nothing),
  ]),
  'sizes': (_) => _column([
    for (final size in const [
      RefractionButtonSize.xs,
      RefractionButtonSize.sm,
      RefractionButtonSize.defaultSize,
      RefractionButtonSize.lg,
    ])
      RefractionSocialAuthButton(
        size: size,
        provider: RefractionSocialProvider.google,
        onPressed: _nothing,
      ),
  ]),
  'last-used': (_) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: _column(spacing: 24, const [
      RefractionSocialAuthButton(
        provider: RefractionSocialProvider.google,
        lastUsed: true,
        onPressed: _nothing,
      ),
      RefractionSocialAuthButton(
        size: RefractionButtonSize.sm,
        provider: RefractionSocialProvider.github,
        lastUsed: true,
        onPressed: _nothing,
      ),
    ]),
  ),
  'states': (_) => _column(const [
    RefractionSocialAuthButton(
      provider: RefractionSocialProvider.google,
      loading: true,
      onPressed: _nothing,
    ),
    RefractionSocialAuthButton(
      provider: RefractionSocialProvider.github,
      loading: true,
      loadingLabel: 'Signing in…',
      onPressed: _nothing,
    ),
    RefractionSocialAuthButton(provider: RefractionSocialProvider.microsoft),
    RefractionSocialAuthButton(
      provider: RefractionSocialProvider.apple,
      lastUsed: true,
    ),
  ]),
  'row': (_) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: RefractionSocialAuthRow(
      children: [
        for (final provider in RefractionSocialProvider.values)
          RefractionSocialAuthButton(
            provider: provider,
            lastUsed: provider == RefractionSocialProvider.github,
            onPressed: _nothing,
          ),
      ],
    ),
  ),
  'narrow': (_) => const SizedBox(
    width: 160,
    child: RefractionSocialAuthButton(
      provider: RefractionSocialProvider.microsoft,
      onPressed: _nothing,
    ),
  ),
  'rtl': (_) => const Directionality(
    textDirection: TextDirection.rtl,
    child: Padding(
      padding: EdgeInsets.only(top: 16),
      child: SizedBox(
        width: 288,
        child: RefractionSocialAuthButton(
          provider: RefractionSocialProvider.google,
          lastUsed: true,
          onPressed: _nothing,
        ),
      ),
    ),
  ),
};
