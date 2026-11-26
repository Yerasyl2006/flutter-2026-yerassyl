import 'package:flutter_test/flutter_test.dart';
import 'package:validated_form/validation.dart';

void main() {
  test('validateEmail accepts trimmed addresses and rejects invalid input', () {
    expect(validateEmail('  user@example.com  '), isNull);
    for (final invalid in [null, '', 'user@example', 'user @example.com']) {
      expect(validateEmail(invalid), isNotNull);
    }
  });
}
