import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

final Map<String, WidgetBuilder> examples = {
  'basic': (_) => const RefractionPagination(totalPages: 5),
  'middle': (_) => const RefractionPagination(totalPages: 24, initialPage: 10),
  'last': (_) =>
      const RefractionPagination(totalPages: 1000, initialPage: 1000),
  'disabled': (_) => const RefractionPagination(
    totalPages: 24,
    initialPage: 2,
    enabled: false,
  ),
  'arrows': (_) => const RefractionPagination(
    totalPages: 5,
    initialPage: 2,
    previousLabel: null,
    nextLabel: null,
  ),
  'words': (_) => const RefractionPagination(
    totalPages: 3,
    initialPage: 2,
    previousLabel: 'Newer',
    nextLabel: 'Older',
  ),
  'rtl': (_) => const Directionality(
    textDirection: TextDirection.rtl,
    child: Align(
      alignment: AlignmentDirectional.topStart,
      child: RefractionPagination(totalPages: 24, initialPage: 10),
    ),
  ),
};
