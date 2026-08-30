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

  @override
  String get addItem => 'Add dish';

  @override
  String get addCategory => 'Add category';

  @override
  String get categoryNameLabel => 'Category name';

  @override
  String get categoryNameHint => 'e.g. Salads, Soups, Desserts';

  @override
  String get categoryEmpty => 'No dishes here yet';

  @override
  String get itemName => 'Name';

  @override
  String get itemPrice => 'Price';

  @override
  String get ingredients => 'Ingredients';

  @override
  String get ingredientsHint => 'e.g. rice, meat, carrot, onion';

  @override
  String get ingredientsNote => 'Shown to customers in the ordering app';

  @override
  String get addPhoto => 'Add a photo';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get photoRequired => 'A photo is required';

  @override
  String get photoFailed => 'Could not open the photo';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get fromGallery => 'Choose from gallery';

  @override
  String get delete => 'Delete';

  @override
  String get deleteCategory => 'Delete category';

  @override
  String deleteItemConfirm(String name) {
    return 'Delete $name from the menu?';
  }

  @override
  String deleteCategoryConfirm(String name) {
    return 'Delete the category $name?';
  }

  @override
  String deleteCategoryWithItems(String name, int count) {
    return 'Delete $name and its $count dishes?';
  }
}
