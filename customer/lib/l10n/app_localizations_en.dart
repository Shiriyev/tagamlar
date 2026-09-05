// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Tagamlar';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get continueButton => 'Continue';

  @override
  String get navHome => 'Home';

  @override
  String get navOrders => 'Orders';

  @override
  String get navProfile => 'Profile';

  @override
  String get searchHint => 'Search restaurants';

  @override
  String get deliverTo => 'Deliver to';

  @override
  String get delivery => 'Delivery';

  @override
  String get free => 'Free';

  @override
  String get minOrder => 'Min. order';

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String get add => 'Add';

  @override
  String get open => 'Open';

  @override
  String get closed => 'Closed';

  @override
  String get menu => 'Menu';

  @override
  String get cart => 'Cart';

  @override
  String get cartEmpty => 'Your cart is empty';

  @override
  String get cartEmptyHint => 'Add dishes from a restaurant to get started';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get total => 'Total';

  @override
  String get checkout => 'Checkout';

  @override
  String get placeOrder => 'Place order';

  @override
  String get deliveryAddress => 'Delivery address';

  @override
  String get addressHint => 'Street, building, apartment';

  @override
  String get phone => 'Phone number';

  @override
  String get payment => 'Payment';

  @override
  String get cashOnDelivery => 'Cash on delivery';

  @override
  String get courierNote => 'Note for courier (optional)';

  @override
  String get orderPlaced => 'Order placed!';

  @override
  String get orderPlacedHint =>
      'The restaurant will confirm your order shortly.';

  @override
  String orderNumber(String id) {
    return 'Order #$id';
  }

  @override
  String get orderStatusTitle => 'Order status';

  @override
  String get statusPending => 'Waiting for restaurant';

  @override
  String get statusAccepted => 'Accepted';

  @override
  String get statusPreparing => 'Preparing your food';

  @override
  String get statusOnTheWay => 'On the way';

  @override
  String get statusDelivered => 'Delivered';

  @override
  String get statusRejected => 'Rejected by restaurant';

  @override
  String get orderFailed =>
      'Could not place the order. Check your internet and try again.';

  @override
  String get trackOrder => 'Track order';

  @override
  String get noOrders => 'No orders yet';

  @override
  String get noOrdersHint => 'Your past orders will appear here';

  @override
  String get language => 'Language';

  @override
  String get logout => 'Log out';

  @override
  String get viewCart => 'View cart';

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
  String get clearCart => 'Clear';

  @override
  String get orderSummary => 'Order summary';

  @override
  String get backToHome => 'Back to home';

  @override
  String priceTmt(String amount) {
    return '$amount TMT';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get startNewCart => 'Start new cart';

  @override
  String get newCartMessage =>
      'Your cart has items from another restaurant. Start a new cart?';

  @override
  String get guest => 'Guest';

  @override
  String get requiredField => 'Required';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get favoritesEmpty => 'No favorites yet';

  @override
  String get favoritesEmptyHint =>
      'Tap the heart on a restaurant to save it here';

  @override
  String get filterAll => 'All';

  @override
  String get openNow => 'Open now';

  @override
  String get sortBy => 'Sort';

  @override
  String get sortRecommended => 'Recommended';

  @override
  String get sortTopRated => 'Top rated';

  @override
  String get sortFastest => 'Fastest';

  @override
  String get orderAgain => 'Order again';

  @override
  String get noResults => 'Nothing found';

  @override
  String get phoneInvalid => 'Enter a valid phone number (+993 or +36)';

  @override
  String get signInSubtitle => 'Sign in with your phone number';

  @override
  String get verifyNumber => 'Confirm your number';

  @override
  String demoCode(String code) {
    return 'Your code (demo): $code';
  }

  @override
  String get smsCode => 'SMS code';

  @override
  String get wrongCode => 'Wrong code';

  @override
  String get yourDetails => 'Your details';

  @override
  String get firstName => 'Name';

  @override
  String get lastName => 'Surname';

  @override
  String get emailInvalid => 'Enter a valid e-mail';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get locationDenied => 'Location permission denied';

  @override
  String get locationFailed => 'Couldn\'t get your location';

  @override
  String get addressInvalid => 'Enter a real address (street and house)';

  @override
  String get navCarts => 'Carts';

  @override
  String get cartsEmpty => 'No carts yet';

  @override
  String get cartsEmptyHint =>
      'Add dishes from a restaurant — the cart will be saved here';

  @override
  String get addMore => 'Add more';

  @override
  String get ongoingOrders => 'Ongoing orders';

  @override
  String get pastOrders => 'Past orders';

  @override
  String get orderDetails => 'Order details';

  @override
  String get whereIsMyOrder => 'Where is my order?';

  @override
  String get chooseAddress => 'Choose delivery address';

  @override
  String get chooseCity => 'Choose your city';

  @override
  String get typeManually => 'Type manually';

  @override
  String get save => 'Save';
}
