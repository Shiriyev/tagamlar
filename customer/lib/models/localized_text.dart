import 'package:flutter/widgets.dart';

/// A short piece of text stored in the app's four languages.
///
/// Used for content that the app itself ships (menu item names, descriptions,
/// category labels). Real restaurant/menu data will arrive already-localized
/// from Firebase later; this keeps the same shape. Missing translations fall
/// back to Turkmen.
class LocalizedText {
  final String tk;
  final String? ru;
  final String? en;
  final String? tr;

  const LocalizedText(this.tk, {this.ru, this.en, this.tr});

  /// Resolve for a language code: tk / ru / en / tr (falls back to Turkmen).
  String of(String lang) => switch (lang) {
        'ru' => ru ?? tk,
        'en' => en ?? tk,
        'tr' => tr ?? tk,
        _ => tk,
      };
}

extension LocalizedContext on BuildContext {
  /// The active language code (tk / ru / en / tr).
  String get lang => Localizations.localeOf(this).languageCode;
}
