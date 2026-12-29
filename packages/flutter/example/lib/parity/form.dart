import 'dart:async';

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _form(List<Widget> children, {Future<void> Function()? onSubmit}) =>
    ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: RefractionForm(
        onSubmit: onSubmit ?? () async {},
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: children,
        ),
      ),
    );

Widget _submit(String words) => Builder(
  builder: (context) => RefractionButton(
    isLoading: RefractionForm.isLoading(context),
    onPressed: () => RefractionForm.of(context)?.submit(),
    child: Text(words),
  ),
);

Widget _input(TextEditingController controller, [String? placeholder]) =>
    Builder(
      builder: (context) => RefractionInput(
        controller: controller,
        placeholder: placeholder,
        onSubmitted: (_) => RefractionForm.of(context)?.submit(),
      ),
    );

Widget _signup() => _form([
  RefractionTextFormField(
    label: 'Name',
    required: true,
    hint: 'As it should appear to others.',
    validator: (text) => text!.isEmpty ? 'Enter your name.' : null,
    builder: (context, c) => _input(c, 'Ada Lovelace'),
  ),
  RefractionTextFormField(
    label: 'Email',
    required: true,
    validator: (text) => text!.isEmpty
        ? 'Enter your email.'
        : RegExp(r'.+@.+\..+').hasMatch(text)
        ? null
        : 'Enter an address such as ada@example.com.',
    builder: (context, c) => _input(c, 'ada@example.com'),
  ),
  RefractionTextFormField(
    label: 'Nickname',
    optional: true,
    builder: (context, c) => _input(c),
  ),
  _submit('Create account'),
]);

final Map<String, WidgetBuilder> examples = {
  'signup': (_) => _signup(),
  'refused': (_) => _form(
    [
      RefractionTextFormField(
        label: 'Email',
        initialValue: 'ada@example.com',
        builder: (context, c) => _input(c),
      ),
      _submit('Sign in'),
    ],
    onSubmit: () async =>
        throw Exception('That address and password do not match.'),
  ),
  'saving': (_) => _form([
    RefractionTextFormField(
      label: 'Name',
      initialValue: 'Grace Hopper',
      hint: 'Everyone in the workspace can see it.',
      builder: (context, c) => _input(c),
    ),
    _submit('Save changes'),
  ], onSubmit: () => Completer<void>().future),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: Align(
      alignment: AlignmentDirectional.topStart,
      heightFactor: 1,
      child: _signup(),
    ),
  ),
};
