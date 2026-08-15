// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Tagamlar Restoran';

  @override
  String get chooseLanguage => 'Выберите язык';

  @override
  String get continueButton => 'Продолжить';

  @override
  String get navOrders => 'Заказы';

  @override
  String get navMenu => 'Меню';

  @override
  String get navSettings => 'Настройки';

  @override
  String get sectionNew => 'Новые заказы';

  @override
  String get sectionPreparing => 'Готовятся';

  @override
  String get sectionReady => 'Готовы / у курьера';

  @override
  String get sectionHistory => 'История';

  @override
  String get statusIncoming => 'Новый';

  @override
  String get statusPreparing => 'Готовится';

  @override
  String get statusReady => 'Готов';

  @override
  String get statusOnCourier => 'У курьера';

  @override
  String get statusDone => 'Завершён';

  @override
  String get statusRejected => 'Отклонён';

  @override
  String get accept => 'Принять';

  @override
  String get reject => 'Отклонить';

  @override
  String get markReady => 'Заказ готов';

  @override
  String get giveToCourier => 'Передан курьеру';

  @override
  String get noOrders => 'Заказов пока нет';

  @override
  String get noOrdersHint => 'Новые заказы появятся здесь';

  @override
  String orderNumber(String id) {
    return 'Заказ №$id';
  }

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count товаров',
      many: '$count товаров',
      few: '$count товара',
      one: '$count товар',
    );
    return '$_temp0';
  }

  @override
  String priceTmt(String amount) {
    return '$amount TMT';
  }

  @override
  String get total => 'Итого';

  @override
  String get customer => 'Клиент';

  @override
  String get deliveryAddress => 'Адрес доставки';

  @override
  String get phone => 'Телефон';

  @override
  String get note => 'Комментарий';

  @override
  String get orderDetails => 'Детали заказа';

  @override
  String get acceptingOrders => 'Приём заказов';

  @override
  String get acceptingOrdersHint =>
      'Если выключено, клиенты видят ресторан закрытым';

  @override
  String get language => 'Язык';

  @override
  String get editPrice => 'Изменить цену';

  @override
  String get available => 'В наличии';

  @override
  String get save => 'Сохранить';

  @override
  String get cancel => 'Отмена';

  @override
  String get requiredField => 'Обязательно';
}
