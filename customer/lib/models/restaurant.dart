import 'localized_text.dart';
import 'menu_item.dart';

class Restaurant {
  final String id;
  final String name;
  final String cuisine;

  /// Cuisine category key for the home filter chips (see [cuisineTypeNames]).
  final String cuisineType;

  /// City id this restaurant serves (see models/city.dart). Customers only
  /// see restaurants from their own city.
  final String city;
  final String emoji;
  final int color; // ARGB value for the header accent
  final double rating;
  final int deliveryMinutes;
  final double deliveryFee; // 0 == free
  final double minOrder;
  final bool isOpen;
  final List<MenuItem> menu;

  const Restaurant({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.cuisineType,
    required this.city,
    required this.emoji,
    required this.color,
    required this.rating,
    required this.deliveryMinutes,
    required this.deliveryFee,
    required this.minOrder,
    required this.isOpen,
    required this.menu,
  });

  /// Distinct menu categories in the order they first appear.
  List<String> get categories {
    final seen = <String>[];
    for (final item in menu) {
      if (!seen.contains(item.category)) seen.add(item.category);
    }
    return seen;
  }

  List<MenuItem> itemsInCategory(String category) =>
      menu.where((m) => m.category == category).toList();
}

/// Cuisine categories shown as filter chips on the home screen, in order.
const cuisineCategoryKeys = [
  'national',
  'grill',
  'pizza',
  'burger',
  'fish',
  'dessert',
];

/// Localized labels for the cuisine category keys.
const cuisineTypeNames = <String, LocalizedText>{
  'national':
      LocalizedText('Milli', ru: 'Национальная', en: 'National', tr: 'Milli'),
  'grill': LocalizedText('Grill', ru: 'Гриль', en: 'Grill', tr: 'Izgara'),
  'pizza': LocalizedText('Pizza', ru: 'Пицца', en: 'Pizza', tr: 'Pizza'),
  'burger':
      LocalizedText('Burger', ru: 'Бургеры', en: 'Burgers', tr: 'Burger'),
  'fish': LocalizedText('Balyk', ru: 'Рыба', en: 'Fish', tr: 'Balık'),
  'dessert':
      LocalizedText('Desertler', ru: 'Десерты', en: 'Desserts', tr: 'Tatlılar'),
};

LocalizedText cuisineTypeName(String key) =>
    cuisineTypeNames[key] ?? LocalizedText(key);
