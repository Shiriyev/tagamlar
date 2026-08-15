import 'localized_text.dart';

/// A city Tagamlar operates in. Restaurants belong to exactly one city and
/// customers only see restaurants from their selected city.
class City {
  final String id;
  final LocalizedText name;
  const City(this.id, this.name);
}

const cities = <City>[
  City('ashgabat',
      LocalizedText('Aşgabat', ru: 'Ашхабад', en: 'Ashgabat', tr: 'Aşkabat')),
  City(
      'balkanabat',
      LocalizedText('Balkanabat',
          ru: 'Балканабат', en: 'Balkanabat', tr: 'Balkanabat')),
  City(
      'turkmenbashy',
      LocalizedText('Türkmenbaşy (Awaza)',
          ru: 'Туркменбаши (Аваза)',
          en: 'Turkmenbashy (Awaza)',
          tr: 'Türkmenbaşı (Avaza)')),
  City('mary', LocalizedText('Mary', ru: 'Мары', en: 'Mary', tr: 'Mary')),
  City(
      'bayramaly',
      LocalizedText('Baýramaly',
          ru: 'Байрамалы', en: 'Bayramaly', tr: 'Bayramalı')),
  City(
      'turkmenabat',
      LocalizedText('Türkmenabat',
          ru: 'Туркменабат', en: 'Turkmenabat', tr: 'Türkmenabat')),
  City('dashoguz',
      LocalizedText('Daşoguz', ru: 'Дашогуз', en: 'Dashoguz', tr: 'Daşoguz')),
];

/// Falls back to the capital for unknown ids.
City cityById(String id) {
  for (final c in cities) {
    if (c.id == id) return c;
  }
  return cities.first;
}
