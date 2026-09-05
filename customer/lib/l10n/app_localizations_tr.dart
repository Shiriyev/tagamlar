// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Tagamlar';

  @override
  String get chooseLanguage => 'Dilinizi seçin';

  @override
  String get continueButton => 'Devam';

  @override
  String get navHome => 'Ana sayfa';

  @override
  String get navOrders => 'Siparişler';

  @override
  String get navProfile => 'Profil';

  @override
  String get searchHint => 'Restoran ara';

  @override
  String get deliverTo => 'Teslimat adresi';

  @override
  String get delivery => 'Teslimat';

  @override
  String get free => 'Ücretsiz';

  @override
  String get minOrder => 'Min. sipariş';

  @override
  String minutesShort(int count) {
    return '$count dk';
  }

  @override
  String get add => 'Ekle';

  @override
  String get open => 'Açık';

  @override
  String get closed => 'Kapalı';

  @override
  String get menu => 'Menü';

  @override
  String get cart => 'Sepet';

  @override
  String get cartEmpty => 'Sepetiniz boş';

  @override
  String get cartEmptyHint => 'Başlamak için bir restorandan yemek ekleyin';

  @override
  String get subtotal => 'Ara toplam';

  @override
  String get total => 'Toplam';

  @override
  String get checkout => 'Ödeme';

  @override
  String get placeOrder => 'Sipariş ver';

  @override
  String get deliveryAddress => 'Teslimat adresi';

  @override
  String get addressHint => 'Sokak, bina, daire';

  @override
  String get phone => 'Telefon numarası';

  @override
  String get payment => 'Ödeme';

  @override
  String get cashOnDelivery => 'Kapıda nakit ödeme';

  @override
  String get courierNote => 'Kurye için not (isteğe bağlı)';

  @override
  String get orderPlaced => 'Sipariş verildi!';

  @override
  String get orderPlacedHint => 'Restoran siparişinizi birazdan onaylayacak.';

  @override
  String orderNumber(String id) {
    return 'Sipariş #$id';
  }

  @override
  String get orderStatusTitle => 'Sipariş durumu';

  @override
  String get statusPending => 'Restoran bekleniyor';

  @override
  String get statusAccepted => 'Kabul edildi';

  @override
  String get statusPreparing => 'Yemeğiniz hazırlanıyor';

  @override
  String get statusOnTheWay => 'Yolda';

  @override
  String get statusDelivered => 'Teslim edildi';

  @override
  String get statusRejected => 'Restoran reddetti';

  @override
  String get orderFailed =>
      'Sipariş verilemedi. İnternetinizi kontrol edip tekrar deneyin.';

  @override
  String get trackOrder => 'Siparişi takip et';

  @override
  String get noOrders => 'Henüz sipariş yok';

  @override
  String get noOrdersHint => 'Geçmiş siparişleriniz burada görünecek';

  @override
  String get language => 'Dil';

  @override
  String get logout => 'Çıkış yap';

  @override
  String get viewCart => 'Sepeti görüntüle';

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
  String get clearCart => 'Temizle';

  @override
  String get orderSummary => 'Sipariş özeti';

  @override
  String get backToHome => 'Ana sayfaya dön';

  @override
  String priceTmt(String amount) {
    return '$amount TMT';
  }

  @override
  String get cancel => 'İptal';

  @override
  String get startNewCart => 'Yeni sepet';

  @override
  String get newCartMessage =>
      'Sepetinizde başka bir restorandan ürünler var. Yeni sepet başlatılsın mı?';

  @override
  String get guest => 'Misafir';

  @override
  String get requiredField => 'Zorunlu';

  @override
  String get navFavorites => 'Favoriler';

  @override
  String get favoritesEmpty => 'Henüz favori yok';

  @override
  String get favoritesEmptyHint =>
      'Bir restoranı burada kaydetmek için kalbe dokunun';

  @override
  String get filterAll => 'Tümü';

  @override
  String get openNow => 'Şu an açık';

  @override
  String get sortBy => 'Sırala';

  @override
  String get sortRecommended => 'Önerilen';

  @override
  String get sortTopRated => 'En yüksek puan';

  @override
  String get sortFastest => 'En hızlı';

  @override
  String get orderAgain => 'Tekrar sipariş ver';

  @override
  String get noResults => 'Bir şey bulunamadı';

  @override
  String get phoneInvalid => 'Geçerli bir numara girin (+993 veya +36)';

  @override
  String get signInSubtitle => 'Telefon numaranızla giriş yapın';

  @override
  String get verifyNumber => 'Numaranızı doğrulayın';

  @override
  String demoCode(String code) {
    return 'Kodunuz (demo): $code';
  }

  @override
  String get smsCode => 'SMS kodu';

  @override
  String get wrongCode => 'Yanlış kod';

  @override
  String get yourDetails => 'Bilgileriniz';

  @override
  String get firstName => 'Ad';

  @override
  String get lastName => 'Soyad';

  @override
  String get emailInvalid => 'Geçerli bir e-posta girin';

  @override
  String get useMyLocation => 'Konumumu kullan';

  @override
  String get locationDenied => 'Konum izni reddedildi';

  @override
  String get locationFailed => 'Konum alınamadı';

  @override
  String get addressInvalid => 'Gerçek bir adres girin (sokak ve bina)';

  @override
  String get navCarts => 'Sepetler';

  @override
  String get cartsEmpty => 'Henüz sepet yok';

  @override
  String get cartsEmptyHint =>
      'Bir restorandan yemek ekleyin — sepet burada saklanır';

  @override
  String get addMore => 'Daha ekle';

  @override
  String get ongoingOrders => 'Devam eden siparişler';

  @override
  String get pastOrders => 'Geçmiş siparişler';

  @override
  String get orderDetails => 'Sipariş detayı';

  @override
  String get whereIsMyOrder => 'Siparişim nerede?';

  @override
  String get chooseAddress => 'Teslimat adresini seçin';

  @override
  String get chooseCity => 'Şehrinizi seçin';

  @override
  String get typeManually => 'Elle yaz';

  @override
  String get save => 'Kaydet';
}
