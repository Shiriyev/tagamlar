// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Tagamlar Restoran';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get continueButton => 'Continue';

  @override
  String get navOrders => 'Orders';

  @override
  String get navMenu => 'Menu';

  @override
  String get navSettings => 'Settings';

  @override
  String get sectionNew => 'New orders';

  @override
  String get sectionPreparing => 'Preparing';

  @override
  String get sectionReady => 'Ready / with courier';

  @override
  String get sectionHistory => 'History';

  @override
  String get statusIncoming => 'New';

  @override
  String get statusPreparing => 'Preparing';

  @override
  String get statusReady => 'Ready';

  @override
  String get statusOnCourier => 'With courier';

  @override
  String get statusDone => 'Completed';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get accept => 'Accept';

  @override
  String get reject => 'Reject';

  @override
  String get markReady => 'Order is ready';

  @override
  String get giveToCourier => 'Handed to courier';

  @override
  String get noOrders => 'No orders yet';

  @override
  String get noOrdersHint => 'New orders will appear here with a sound';

  @override
  String orderNumber(String id) {
    return 'Order #$id';
  }

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String priceTmt(String amount) {
    return '$amount TMT';
  }

  @override
  String get total => 'Total';

  @override
  String get customer => 'Customer';

  @override
  String get deliveryAddress => 'Delivery address';

  @override
  String get phone => 'Phone';

  @override
  String get note => 'Note';

  @override
  String get orderDetails => 'Order details';

  @override
  String get acceptingOrders => 'Accepting orders';

  @override
  String get acceptingOrdersHint =>
      'When off, customers see the restaurant as closed';

  @override
  String get language => 'Language';

  @override
  String get editPrice => 'Change price';

  @override
  String get available => 'Available';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get requiredField => 'Required';
}
