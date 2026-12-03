import 'package:flutter/material.dart';

enum AppLanguage {
  english('en', 'English', Locale('en')),
  romanUrdu('ur_Latn', 'Roman Urdu', Locale('en', 'PK')),
  urdu('ur', 'اردو', Locale('ur'));

  const AppLanguage(this.code, this.displayName, this.flutterLocale);

  final String code;
  final String displayName;
  final Locale flutterLocale;

  bool get isRtl => this == AppLanguage.urdu;

  TextDirection get textDirection =>
      isRtl ? TextDirection.rtl : TextDirection.ltr;

  static AppLanguage fromCode(String? code) {
    for (final lang in AppLanguage.values) {
      if (lang.code == code) return lang;
    }
    return AppLanguage.english;
  }
}
