// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Tagamlar';

  @override
  String get chooseLanguage => 'Выберите язык';

  @override
  String get continueButton => 'Продолжить';

  @override
  String get navHome => 'Главная';

  @override
  String get navOrders => 'Заказы';

  @override
  String get navProfile => 'Профиль';

  @override
  String get searchHint => 'Поиск ресторанов';

  @override
  String get deliverTo => 'Доставить по адресу';

  @override
  String get delivery => 'Доставка';

  @override
  String get free => 'Бесплатно';

  @override
  String get minOrder => 'Мин. заказ';

  @override
  String minutesShort(int count) {
    return '$count мин';
  }

  @override
  String get add => 'Добавить';

  @override
  String get open => 'Открыто';

  @override
  String get closed => 'Закрыто';

  @override
  String get menu => 'Меню';

  @override
  String get cart => 'Корзина';

  @override
  String get cartEmpty => 'Ваша корзина пуста';

  @override
  String get cartEmptyHint => 'Добавьте блюда из ресторана, чтобы начать';

  @override
  String get subtotal => 'Сумма';

  @override
  String get total => 'Итого';

  @override
  String get checkout => 'Оформление';

  @override
  String get placeOrder => 'Оформить заказ';

  @override
  String get deliveryAddress => 'Адрес доставки';

  @override
  String get addressHint => 'Улица, дом, квартира';

  @override
  String get phone => 'Номер телефона';

  @override
  String get payment => 'Оплата';

  @override
  String get cashOnDelivery => 'Наличными при получении';

  @override
  String get courierNote => 'Комментарий курьеру (необязательно)';

  @override
  String get orderPlaced => 'Заказ оформлен!';

  @override
  String get orderPlacedHint => 'Ресторан скоро подтвердит ваш заказ.';

  @override
  String orderNumber(String id) {
    return 'Заказ №$id';
  }

  @override
  String get orderStatusTitle => 'Статус заказа';

  @override
  String get statusPending => 'Ожидание ресторана';

  @override
  String get statusAccepted => 'Принят';

  @override
  String get statusPreparing => 'Готовим вашу еду';

  @override
  String get statusOnTheWay => 'В пути';

  @override
  String get statusDelivered => 'Доставлен';

  @override
  String get statusRejected => 'Отклонён рестораном';

  @override
  String get orderFailed =>
      'Не удалось оформить заказ. Проверьте интернет и попробуйте снова.';

  @override
  String get trackOrder => 'Отследить заказ';

  @override
  String get noOrders => 'Заказов пока нет';

  @override
  String get noOrdersHint => 'Здесь появятся ваши прошлые заказы';

  @override
  String get language => 'Язык';

  @override
  String get logout => 'Выйти';

  @override
  String get viewCart => 'Посмотреть корзину';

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
  String get clearCart => 'Очистить';

  @override
  String get orderSummary => 'Ваш заказ';

  @override
  String get backToHome => 'На главную';

  @override
  String priceTmt(String amount) {
    return '$amount TMT';
  }

  @override
  String get cancel => 'Отмена';

  @override
  String get startNewCart => 'Новая корзина';

  @override
  String get newCartMessage =>
      'В корзине блюда из другого ресторана. Начать новую корзину?';

  @override
  String get guest => 'Гость';

  @override
  String get requiredField => 'Обязательно';

  @override
  String get navFavorites => 'Избранное';

  @override
  String get favoritesEmpty => 'Пока нет избранного';

  @override
  String get favoritesEmptyHint =>
      'Нажмите на сердечко у ресторана, чтобы сохранить его здесь';

  @override
  String get filterAll => 'Все';

  @override
  String get openNow => 'Открыто сейчас';

  @override
  String get sortBy => 'Сортировка';

  @override
  String get sortRecommended => 'Рекомендуемые';

  @override
  String get sortTopRated => 'По рейтингу';

  @override
  String get sortFastest => 'Быстрая доставка';

  @override
  String get orderAgain => 'Повторить заказ';

  @override
  String get noResults => 'Ничего не найдено';

  @override
  String get phoneInvalid => 'Введите правильный номер (+993 или +36)';

  @override
  String get signInSubtitle => 'Войдите по номеру телефона';

  @override
  String get verifyNumber => 'Подтвердите номер';

  @override
  String demoCode(String code) {
    return 'Ваш код (демо): $code';
  }

  @override
  String get smsCode => 'Код из SMS';

  @override
  String get wrongCode => 'Неверный код';

  @override
  String get yourDetails => 'Ваши данные';

  @override
  String get firstName => 'Имя';

  @override
  String get lastName => 'Фамилия';

  @override
  String get emailInvalid => 'Введите правильный e-mail';

  @override
  String get useMyLocation => 'Использовать моё местоположение';

  @override
  String get locationDenied => 'Доступ к геолокации запрещён';

  @override
  String get locationFailed => 'Не удалось определить местоположение';

  @override
  String get addressInvalid => 'Введите настоящий адрес (улица и дом)';

  @override
  String get navCarts => 'Корзины';

  @override
  String get cartsEmpty => 'Корзин пока нет';

  @override
  String get cartsEmptyHint =>
      'Добавьте блюда из ресторана — корзина сохранится здесь';

  @override
  String get addMore => 'Добавить ещё';

  @override
  String get ongoingOrders => 'Текущие заказы';

  @override
  String get pastOrders => 'Прошлые заказы';

  @override
  String get orderDetails => 'Детали заказа';

  @override
  String get whereIsMyOrder => 'Где мой заказ?';

  @override
  String get chooseAddress => 'Выберите адрес доставки';

  @override
  String get chooseCity => 'Выберите город';

  @override
  String get typeManually => 'Ввести вручную';

  @override
  String get save => 'Сохранить';
}
