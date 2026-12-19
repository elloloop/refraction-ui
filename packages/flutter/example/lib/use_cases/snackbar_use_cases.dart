import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'With an action', type: RefractionSnackbar)
Widget actionSnackbar(BuildContext context) {
  return Center(
    child: RefractionButton(
      onPressed: () {
        RefractionSnackbar.show(
          context: context,
          message: 'Item archived',
          actionLabel: 'Undo',
          onAction: () {},
        );
      },
      child: const Text('Archive'),
    ),
  );
}

@widgetbook.UseCase(name: 'Message only', type: RefractionSnackbar)
Widget plainSnackbar(BuildContext context) {
  return Center(
    child: RefractionButton(
      onPressed: () {
        RefractionSnackbar.show(context: context, message: 'Link copied');
      },
      child: const Text('Copy link'),
    ),
  );
}
