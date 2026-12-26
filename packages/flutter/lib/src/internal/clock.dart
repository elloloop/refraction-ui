import 'package:flutter/material.dart';

/// The words and date forms of the app's language, or null where that is English
/// or not known: the components write English themselves.
MaterialLocalizations? otherLanguageOf(BuildContext context) =>
    Localizations.maybeLocaleOf(context)?.languageCode == 'en'
    ? null
    : Localizations.of<MaterialLocalizations>(context, MaterialLocalizations);

/// Whether times are read and written on the 24-hour clock here: what the person
/// set on their device, or else what their language uses.
bool uses24HourClock(BuildContext context) =>
    MediaQuery.alwaysUse24HourFormatOf(context) ||
    hourFormat(of: MaterialLocalizations.of(context).timeOfDayFormat()) !=
        HourFormat.h;
