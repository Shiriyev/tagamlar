// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkmen (`tk`).
class AppLocalizationsTk extends AppLocalizations {
  AppLocalizationsTk([String locale = 'tk']) : super(locale);

  @override
  String get appName => 'Tagamlar Restoran';

  @override
  String get chooseLanguage => 'Diliňizi saýlaň';

  @override
  String get continueButton => 'Dowam et';

  @override
  String get navOrders => 'Sargytlar';

  @override
  String get navMenu => 'Menýu';

  @override
  String get navSettings => 'Sazlamalar';

  @override
  String get sectionNew => 'Täze sargytlar';

  @override
  String get sectionPreparing => 'Taýýarlanýar';

  @override
  String get sectionReady => 'Taýýar / kurýerde';

  @override
  String get sectionHistory => 'Taryh';

  @override
  String get statusIncoming => 'Täze';

  @override
  String get statusPreparing => 'Taýýarlanýar';

  @override
  String get statusReady => 'Taýýar';

  @override
  String get statusOnCourier => 'Kurýerde';

  @override
  String get statusDone => 'Tamamlandy';

  @override
  String get statusRejected => 'Ret edildi';

  @override
  String get accept => 'Kabul et';

  @override
  String get reject => 'Ret et';

  @override
  String get markReady => 'Sargyt taýýar';

  @override
  String get giveToCourier => 'Kurýere berildi';

  @override
  String get noOrders => 'Entek sargyt ýok';

  @override
  String get noOrdersHint => 'Täze sargytlar şu ýerde görüner';

  @override
  String orderNumber(String id) {
    return 'Sargyt №$id';
  }

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sany',
      one: '1 sany',
    );
    return '$_temp0';
  }

  @override
  String priceTmt(String amount) {
    return '$amount TMT';
  }

  @override
  String get total => 'Jemi';

  @override
  String get customer => 'Müşderi';

  @override
  String get deliveryAddress => 'Eltiş salgysy';

  @override
  String get phone => 'Telefon';

  @override
  String get note => 'Bellik';

  @override
  String get orderDetails => 'Sargyt maglumaty';

  @override
  String get acceptingOrders => 'Sargyt kabul edilýär';

  @override
  String get acceptingOrdersHint =>
      'Öçürilende müşderiler restorany ýapyk görer';

  @override
  String get language => 'Dil';

  @override
  String get editPrice => 'Bahany üýtget';

  @override
  String get available => 'Bar';

  @override
  String get save => 'Ýatda sakla';

  @override
  String get cancel => 'Ýatyr';

  @override
  String get requiredField => 'Hökman';
}
