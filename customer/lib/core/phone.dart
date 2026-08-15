/// Phone validation. Turkmen numbers are the real audience; Hungarian is
/// temporarily accepted so the developer can test with their own number.
library;

final tmFullPhone = RegExp(r'^\+993 ?[67]\d{7}$');
final huFullPhone = RegExp(r'^\+36 ?(20|30|31|50|70)\d{7}$');

/// Validates a full number like "+993 65123456" or "+36 301234567".
bool isValidFullPhone(String value) {
  final v = value.trim();
  return tmFullPhone.hasMatch(v) || huFullPhone.hasMatch(v);
}

/// Validates just the national part for a given country prefix.
bool isValidNationalNumber(String prefix, String digits) => switch (prefix) {
      '+993' => RegExp(r'^[67]\d{7}$').hasMatch(digits),
      '+36' => RegExp(r'^(20|30|31|50|70)\d{7}$').hasMatch(digits),
      _ => false,
    };

/// Max national digits for the given prefix (used to cap the input field).
int nationalLength(String prefix) => prefix == '+993' ? 8 : 9;
