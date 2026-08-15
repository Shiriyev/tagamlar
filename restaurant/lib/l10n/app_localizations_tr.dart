// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Tagamlar Restoran';

  @override
  String get chooseLanguage => 'Dilinizi seçin';

  @override
  String get continueButton => 'Devam';

  @override
  String get navOrders => 'Siparişler';

  @override
  String get navMenu => 'Menü';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get sectionNew => 'Yeni siparişler';

  @override
  String get sectionPreparing => 'Hazırlanıyor';

  @override
  String get sectionReady => 'Hazır / kuryede';

  @override
  String get sectionHistory => 'Geçmiş';

  @override
  String get statusIncoming => 'Yeni';

  @override
  String get statusPreparing => 'Hazırlanıyor';

  @override
  String get statusReady => 'Hazır';

  @override
  String get statusOnCourier => 'Kuryede';

  @override
  String get statusDone => 'Tamamlandı';

  @override
  String get statusRejected => 'Reddedildi';

  @override
  String get accept => 'Kabul et';

  @override
  String get reject => 'Reddet';

  @override
  String get markReady => 'Sipariş hazır';

  @override
  String get giveToCourier => 'Kuryeye verildi';

  @override
  String get noOrders => 'Henüz sipariş yok';

  @override
  String get noOrdersHint => 'Yeni siparişler burada görünecek';

  @override
  String orderNumber(String id) {
    return 'Sipariş #$id';
  }

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ürün',
      one: '1 ürün',
    );
    return '$_temp0';
  }

  @override
  String priceTmt(String amount) {
    return '$amount TMT';
  }

  @override
  String get total => 'Toplam';

  @override
  String get customer => 'Müşteri';

  @override
  String get deliveryAddress => 'Teslimat adresi';

  @override
  String get phone => 'Telefon';

  @override
  String get note => 'Not';

  @override
  String get orderDetails => 'Sipariş detayı';

  @override
  String get acceptingOrders => 'Sipariş kabulü';

  @override
  String get acceptingOrdersHint =>
      'Kapalıyken müşteriler restoranı kapalı görür';

  @override
  String get language => 'Dil';

  @override
  String get editPrice => 'Fiyatı değiştir';

  @override
  String get available => 'Mevcut';

  @override
  String get save => 'Kaydet';

  @override
  String get cancel => 'İptal';

  @override
  String get requiredField => 'Zorunlu';
}
