// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkmen (`tk`).
class AppLocalizationsTk extends AppLocalizations {
  AppLocalizationsTk([String locale = 'tk']) : super(locale);

  @override
  String get appName => 'Tagamlar';

  @override
  String get chooseLanguage => 'Diliňizi saýlaň';

  @override
  String get continueButton => 'Dowam et';

  @override
  String get navHome => 'Baş sahypa';

  @override
  String get navOrders => 'Sargytlar';

  @override
  String get navProfile => 'Profil';

  @override
  String get searchHint => 'Restoran gözle';

  @override
  String get deliverTo => 'Eltiş salgysy';

  @override
  String get delivery => 'Eltip bermek';

  @override
  String get free => 'Mugt';

  @override
  String get minOrder => 'Iň az sargyt';

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String get add => 'Goş';

  @override
  String get open => 'Açyk';

  @override
  String get closed => 'Ýapyk';

  @override
  String get menu => 'Menýu';

  @override
  String get cart => 'Sebet';

  @override
  String get cartEmpty => 'Sebediňiz boş';

  @override
  String get cartEmptyHint => 'Başlamak üçin restorandan tagam goşuň';

  @override
  String get subtotal => 'Aralyk jemi';

  @override
  String get total => 'Jemi';

  @override
  String get checkout => 'Töleg';

  @override
  String get placeOrder => 'Sargyt et';

  @override
  String get deliveryAddress => 'Eltiş salgysy';

  @override
  String get addressHint => 'Köçe, jaý, öý';

  @override
  String get phone => 'Telefon belgisi';

  @override
  String get payment => 'Töleg';

  @override
  String get cashOnDelivery => 'Elden nagt töleg';

  @override
  String get courierNote => 'Kurýer üçin bellik (hökman däl)';

  @override
  String get orderPlaced => 'Sargyt kabul edildi!';

  @override
  String get orderPlacedHint => 'Restoran sargydyňyzy tizden tassyklar.';

  @override
  String orderNumber(String id) {
    return 'Sargyt №$id';
  }

  @override
  String get orderStatusTitle => 'Sargyt ýagdaýy';

  @override
  String get statusPending => 'Restorana garaşylýar';

  @override
  String get statusAccepted => 'Kabul edildi';

  @override
  String get statusPreparing => 'Tagamyňyz taýýarlanýar';

  @override
  String get statusOnTheWay => 'Ýolda';

  @override
  String get statusDelivered => 'Eltildi';

  @override
  String get statusRejected => 'Restoran ret etdi';

  @override
  String get orderFailed =>
      'Sargyt edip bolmady. Internetiňizi barlaň we gaýtadan synanyşyň.';

  @override
  String get trackOrder => 'Sargydy yzarla';

  @override
  String get noOrders => 'Entek sargyt ýok';

  @override
  String get noOrdersHint => 'Öňki sargytlaryňyz şu ýerde görüner';

  @override
  String get language => 'Dil';

  @override
  String get logout => 'Çyk';

  @override
  String get viewCart => 'Sebede seret';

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
  String get clearCart => 'Arassala';

  @override
  String get orderSummary => 'Sargyt jemi';

  @override
  String get backToHome => 'Baş sahypa';

  @override
  String priceTmt(String amount) {
    return '$amount TMT';
  }

  @override
  String get cancel => 'Ýatyr';

  @override
  String get startNewCart => 'Täze sebet';

  @override
  String get newCartMessage =>
      'Sebediňizde başga restorandan tagamlar bar. Täze sebet başlanylsynmy?';

  @override
  String get guest => 'Myhman';

  @override
  String get requiredField => 'Hökman';

  @override
  String get navFavorites => 'Halanlarym';

  @override
  String get favoritesEmpty => 'Halanlaryňyz ýok';

  @override
  String get favoritesEmptyHint =>
      'Restorany ýatda saklamak üçin ýürejige basyň';

  @override
  String get filterAll => 'Hemmesi';

  @override
  String get openNow => 'Häzir açyk';

  @override
  String get sortBy => 'Tertiple';

  @override
  String get sortRecommended => 'Maslahat berilýän';

  @override
  String get sortTopRated => 'Reýting boýunça';

  @override
  String get sortFastest => 'Iň çalt eltip berme';

  @override
  String get orderAgain => 'Gaýtadan sargyt';

  @override
  String get noResults => 'Hiç zat tapylmady';

  @override
  String get phoneInvalid => 'Dogry telefon belgisini giriziň (+993 ýa-da +36)';

  @override
  String get signInSubtitle => 'Telefon belgiňiz bilen içeri giriň';

  @override
  String get verifyNumber => 'Belgiňizi tassyklaň';

  @override
  String demoCode(String code) {
    return 'Siziň koduňyz (demo): $code';
  }

  @override
  String get smsCode => 'SMS kody';

  @override
  String get wrongCode => 'Nädogry kod';

  @override
  String get yourDetails => 'Maglumatlaryňyz';

  @override
  String get firstName => 'Adyňyz';

  @override
  String get lastName => 'Familiýaňyz';

  @override
  String get emailInvalid => 'Dogry e-mail giriziň';

  @override
  String get useMyLocation => 'Ýerleşýän ýerimi ulan';

  @override
  String get locationDenied => 'Ýerleşýän ýere rugsat berilmedi';

  @override
  String get locationFailed => 'Ýerleşýän ýeriňizi anyklap bolmady';

  @override
  String get addressInvalid => 'Dogry salgy giriziň (köçe we jaý)';

  @override
  String get navCarts => 'Sebetler';

  @override
  String get cartsEmpty => 'Häzirlikçe sebet ýok';

  @override
  String get cartsEmptyHint =>
      'Restorandan tagam goşuň — sebet şu ýerde saklanar';

  @override
  String get addMore => 'Ýene goş';

  @override
  String get ongoingOrders => 'Häzirki sargytlar';

  @override
  String get pastOrders => 'Öňki sargytlar';

  @override
  String get orderDetails => 'Sargyt maglumaty';

  @override
  String get whereIsMyOrder => 'Sargydym nirede?';

  @override
  String get chooseAddress => 'Eltiş salgysyny saýlaň';

  @override
  String get chooseCity => 'Şäheriňizi saýlaň';

  @override
  String get typeManually => 'Elde ýazmak';

  @override
  String get save => 'Ýatda sakla';
}
