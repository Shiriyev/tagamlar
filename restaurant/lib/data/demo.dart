import '../models/localized_text.dart';
import '../models/menu_item.dart';

/// Demo profile: the owner of "Aşgabat Kafe" (same restaurant that appears
/// in the customer app). Replaced by the restaurant's Firebase account later.
const myRestaurantName = 'Aşgabat Kafe';

const myMenu = <MenuItem>[
  MenuItem(
    id: 'r1m1',
    name: LocalizedText('Palow', ru: 'Плов', en: 'Palow (pilaf)', tr: 'Pilav'),
    description: LocalizedText('Etli tüwi, käşir we sogan bilen',
        ru: 'Рис с мясом, морковью и луком',
        en: 'Rice with meat, carrot and onion',
        tr: 'Etli pirinç, havuç ve soğan ile'),
    price: 35, emoji: '🍚', category: 'main',
  ),
  MenuItem(
    id: 'r1m2',
    name: LocalizedText('Manty', ru: 'Манты', en: 'Manti', tr: 'Mantı'),
    description: LocalizedText('Bugda bişirilen etli manty (5 sany)',
        ru: 'Мясные манты на пару (5 шт.)',
        en: 'Steamed meat dumplings (5 pcs)',
        tr: 'Buharda pişmiş etli mantı (5 adet)'),
    price: 30, emoji: '🥟', category: 'main',
  ),
  MenuItem(
    id: 'r1m3',
    name: LocalizedText('Dograma', ru: 'Дограма', en: 'Dograma', tr: 'Dograma'),
    description: LocalizedText('Çörek, et we sogan bilen milli tagam',
        ru: 'Национальное блюдо из хлеба, мяса и лука',
        en: 'National dish of bread, meat and onion',
        tr: 'Ekmek, et ve soğanlı milli yemek'),
    price: 28, emoji: '🍲', category: 'main',
  ),
  MenuItem(
    id: 'r1m4',
    name: LocalizedText('Gutap', ru: 'Гутап', en: 'Gutap', tr: 'Gutap'),
    description: LocalizedText('Otly ýa-da etli gutap (2 sany)',
        ru: 'Гутап с зеленью или мясом (2 шт.)',
        en: 'Pastry with greens or meat (2 pcs)',
        tr: 'Otlu veya etli gutap (2 adet)'),
    price: 18, emoji: '🥠', category: 'appetizers',
  ),
  MenuItem(
    id: 'r1m5',
    name: LocalizedText('Çorba', ru: 'Чорба', en: 'Chorba (soup)', tr: 'Çorba'),
    description: LocalizedText('Etli, gök önümli yssy çorba',
        ru: 'Горячий суп с мясом и овощами',
        en: 'Hot soup with meat and vegetables',
        tr: 'Etli, sebzeli sıcak çorba'),
    price: 22, emoji: '🍜', category: 'appetizers',
  ),
  MenuItem(
    id: 'r1m6',
    name: LocalizedText('Gök çaý',
        ru: 'Зелёный чай', en: 'Green tea', tr: 'Yeşil çay'),
    description: LocalizedText('Demlenen gök çaý (çäýnek)',
        ru: 'Заваренный зелёный чай (чайник)',
        en: 'Brewed green tea (pot)',
        tr: 'Demlenmiş yeşil çay (demlik)'),
    price: 6, emoji: '🍵', category: 'drinks',
  ),
  MenuItem(
    id: 'r1m7',
    name: LocalizedText('Aýran', ru: 'Айран', en: 'Ayran', tr: 'Ayran'),
    description: LocalizedText('Sowuk aýran',
        ru: 'Холодный айран', en: 'Cold ayran', tr: 'Soğuk ayran'),
    price: 8, emoji: '🥛', category: 'drinks',
  ),
];

/// Pools used to fabricate incoming demo orders.
const demoCustomers = [
  'Merdan', 'Aýna', 'Serdar', 'Gözel', 'Batyr', 'Jeren', 'Kerim', 'Maral',
];

const demoAddresses = [
  'Görogly köç. 24, öý 7',
  'Magtymguly şaýoly 90, öý 12',
  'Atatürk köç. 15, öý 3',
  '10 ýyl Abadançylyk köç. 5',
  'Bitarap Türkmenistan şaýoly 45, öý 21',
  'Oguzhan köç. 8, öý 14',
];

const demoNotes = [
  '',
  '',
  'Jaň etmäň, gapyny kakyň',
  'Gapyda garaşaryn',
  '2-nji gat, çep gapy',
  '',
];
