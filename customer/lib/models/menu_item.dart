import 'localized_text.dart';

class MenuItem {
  final String id;
  final LocalizedText name;
  final LocalizedText description;
  final double price;
  final String emoji;

  /// A category *key* (e.g. 'main', 'drinks'); translated via [categoryName].
  final String category;

  /// Label sent by the restaurant for categories they created themselves
  /// (built-in keys are translated locally instead).
  final String? categoryLabel;

  /// Photo uploaded by the restaurant (data URI or URL); null = use emoji.
  final String? photoUrl;

  const MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.emoji,
    required this.category,
    this.categoryLabel,
    this.photoUrl,
  });
}

/// Localized display labels for the menu category keys.
const categoryNames = <String, LocalizedText>{
  'main': LocalizedText('Esasy tagamlar',
      ru: 'Основные блюда', en: 'Main dishes', tr: 'Ana yemekler'),
  'appetizers': LocalizedText('Işdäaçarlar',
      ru: 'Закуски', en: 'Appetizers', tr: 'Başlangıçlar'),
  'shashlik': LocalizedText('Şaşlyk',
      ru: 'Шашлык', en: 'Skewers', tr: 'Şiş kebap'),
  'pizza': LocalizedText('Pizzalar',
      ru: 'Пицца', en: 'Pizzas', tr: 'Pizzalar'),
  'burgers': LocalizedText('Burgerler',
      ru: 'Бургеры', en: 'Burgers', tr: 'Burgerler'),
  'sides': LocalizedText('Goşundylar',
      ru: 'Гарниры', en: 'Sides', tr: 'Garnitürler'),
  'desserts': LocalizedText('Desertler',
      ru: 'Десерты', en: 'Desserts', tr: 'Tatlılar'),
  'drinks': LocalizedText('Içgiler',
      ru: 'Напитки', en: 'Drinks', tr: 'İçecekler'),
};

/// Localized label for a category key (falls back to the raw key).
LocalizedText categoryName(String key) =>
    categoryNames[key] ?? LocalizedText(key);
