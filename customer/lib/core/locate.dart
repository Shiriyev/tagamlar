import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

enum LocateError { denied, failed }

/// Result of trying to resolve the device's current address.
/// [cityId] is one of our supported city ids when the locality could be
/// matched, otherwise null.
typedef LocateOutcome = ({String? address, String? cityId, LocateError? error});

/// Spelling variants (Latin/Cyrillic/old names) used to map a geocoded
/// locality onto our supported cities.
const _cityKeywords = <String, List<String>>{
  'ashgabat': ['aşgabat', 'ashgabat', 'ашхабад', 'ашгабад'],
  'balkanabat': ['balkanabat', 'балканабат', 'балканабад', 'nebitdag'],
  'turkmenbashy': [
    'türkmenbaşy', 'turkmenbashi', 'turkmenbashy', 'туркменбаши',
    'туркменбашы', 'awaza', 'avaza', 'аваза', 'krasnovodsk'
  ],
  'mary': ['mary', 'мары'],
  'bayramaly': ['baýramaly', 'bayramaly', 'байрамали', 'байрамалы'],
  'turkmenabat': [
    'türkmenabat', 'turkmenabat', 'туркменабат', 'туркменабад', 'çärjew'
  ],
  'dashoguz': ['daşoguz', 'dashoguz', 'dasoguz', 'дашогуз', 'ташауз'],
};

String? _detectCity(Placemark p) {
  final hay = [p.locality, p.subAdministrativeArea, p.administrativeArea]
      .whereType<String>()
      .join(' ')
      .toLowerCase();
  if (hay.isEmpty) return null;
  for (final entry in _cityKeywords.entries) {
    if (entry.value.any(hay.contains)) return entry.key;
  }
  return null;
}

/// Gets the device position and reverse-geocodes it into a short address
/// ("street, district, city"). Falls back to "GPS: lat, lon" when reverse
/// geocoding is unavailable so the courier still gets something usable.
Future<LocateOutcome> resolveCurrentAddress() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return (address: null, cityId: null, error: LocateError.failed);
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return (address: null, cityId: null, error: LocateError.denied);
    }
    final pos = await Geolocator.getCurrentPosition();
    var text =
        'GPS: ${pos.latitude.toStringAsFixed(5)}, ${pos.longitude.toStringAsFixed(5)}';
    String? cityId;
    try {
      final placemarks =
          await Geocoding().placemarkFromCoordinates(pos.latitude, pos.longitude);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        cityId = _detectCity(p);
        final parts = [p.street, p.subLocality]
            .whereType<String>()
            .where((s) => s.isNotEmpty)
            .toList();
        if (parts.isNotEmpty) text = parts.join(', ');
      }
    } catch (_) {
      // Reverse geocoding failed (offline etc.) — keep the GPS fallback.
    }
    return (address: text, cityId: cityId, error: null);
  } catch (_) {
    return (address: null, cityId: null, error: LocateError.failed);
  }
}

/// Heuristic sanity check: a real address has at least a few letters and
/// either a house number or several words — rejects "123", "!!!", "asdf".
bool looksLikeRealAddress(String value) {
  final t = value.trim();
  if (t.length < 5) return false;
  final letters = RegExp(r'[A-Za-zÀ-žА-яЁё]').allMatches(t).length;
  if (letters < 3) return false;
  final hasDigit = RegExp(r'\d').hasMatch(t);
  final words = t.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  return hasDigit || words >= 2;
}
