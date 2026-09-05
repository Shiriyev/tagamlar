import 'localized_text.dart';

class MenuItem {
  final String id;
  final LocalizedText name;

  /// Ingredients. Shown to customers in the ordering app only — the
  /// restaurant app never displays this.
  final LocalizedText description;
  final double price;
  final String emoji;

  /// A category *key* (e.g. 'main', 'drinks', or a 'cat_N' key the owner
  /// created); translated via the menu controller's categoryLabel().
  final String category;

  /// Label for owner-created categories, carried so the customer app can
  /// show the same heading.
  final String? categoryLabel;

  /// Photo as a data URI, stored with the dish.
  final String? photoUrl;

  /// Absolute path to a photo the owner uploaded. Null for demo dishes,
  /// which fall back to [emoji].
  final String? imagePath;

  const MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.emoji,
    required this.category,
    this.categoryLabel,
    this.photoUrl,
    this.imagePath,
  });
}

/// Localized display labels for the built-in menu category keys (same keys as
/// the customer app so the shared backend can use them unchanged). Categories
/// the owner adds live in the menu controller instead.
const categoryNames = <String, LocalizedText>{
  'main': LocalizedText('Esasy tagamlar',
      ru: 'Основные блюда', en: 'Main dishes', tr: 'Ana yemekler'),
  'appetizers': LocalizedText('Işdäaçarlar',
      ru: 'Закуски', en: 'Appetizers', tr: 'Başlangıçlar'),
  'drinks': LocalizedText('Içgiler',
      ru: 'Напитки', en: 'Drinks', tr: 'İçecekler'),
};

bool isBuiltInCategory(String key) => categoryNames.containsKey(key);

LocalizedText categoryName(String key) =>
    categoryNames[key] ?? LocalizedText(key);
