import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Sizes and states', type: RefractionIconButton)
Widget defaultIconButton(BuildContext context) {
  return Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      for (final size in RefractionIconButtonSize.values)
        RefractionIconButton(
          icon: const Icon(Icons.search),
          label: 'Search',
          shortcutHint: 'Mod+K',
          size: size,
          onPressed: () {},
        ),
      RefractionIconButton(
        icon: const Icon(Icons.format_bold),
        label: 'Bold',
        pressed: true,
        onPressed: () {},
      ),
      RefractionIconButton(
        icon: const Icon(Icons.format_italic),
        label: 'Italic',
        pressed: false,
        onPressed: () {},
      ),
      const RefractionIconButton(
        icon: Icon(Icons.undo),
        label: 'Undo',
        onPressed: null,
      ),
      RefractionIconButton(
        icon: const Icon(Icons.add),
        label: 'Add',
        variant: RefractionButtonVariant.primary,
        onPressed: () {},
      ),
      RefractionIconButton(
        icon: const Icon(Icons.share_outlined),
        label: 'Share',
        variant: RefractionButtonVariant.outline,
        onPressed: () {},
      ),
      RefractionIconButton(
        icon: const Icon(Icons.delete_outline),
        label: 'Delete',
        variant: RefractionButtonVariant.destructive,
        onPressed: () {},
      ),
    ],
  );
}
