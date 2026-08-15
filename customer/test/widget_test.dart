import 'package:flutter_test/flutter_test.dart';
import 'package:customer/core/format.dart';

void main() {
  test('formatAmount shows whole numbers without decimals', () {
    expect(formatAmount(35), '35');
    expect(formatAmount(12.5), '12.50');
    expect(formatAmount(0), '0');
  });
}
