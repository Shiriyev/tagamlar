import 'localized_text.dart';

class MenuItem {
  final String id;
  final LocalizedText name;
  final LocalizedText description;
  final double price;
  final String emoji;

  /// A category *key* (e.g. 'main', 'drinks'); translated via [categoryName].
  final String category;

  const MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.emoji,
    required this.category,
  });
}

/// Localized display labels for the menu category keys (same keys as the
/// customer app so the shared backend can use them unchanged).
const categoryNames = <String, LocalizedText>{
  'main': LocalizedText('Esasy tagamlar',
      ru: 'Основные блюда', en: 'Main dishes', tr: 'Ana yemekler'),
  'appetizers': LocalizedText('Işdäaçarlar',
      ru: 'Закуски', en: 'Appetizers', tr: 'Başlangıçlar'),
  'drinks': LocalizedText('Içgiler',
      ru: 'Напитки', en: 'Drinks', tr: 'İçecekler'),
};

LocalizedText categoryName(String key) =>
    categoryNames[key] ?? LocalizedText(key);
