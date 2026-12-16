import 'package:flutter_test/flutter_test.dart';
import 'package:gigtask/core/utils/validators.dart';

void main() {
  group('Validators.validateEmail', () {
    test('returns error when email is empty', () {
      expect(Validators.validateEmail(''), isNotNull);
      expect(Validators.validateEmail('   '), isNotNull);
      expect(Validators.validateEmail(null), isNotNull);
    });

    test('returns error for invalid email format', () {
      expect(Validators.validateEmail('notanemail'), isNotNull);
      expect(Validators.validateEmail('user@'), isNotNull);
      expect(Validators.validateEmail('user@domain'), isNotNull);
    });

    test('returns null for valid email', () {
      expect(Validators.validateEmail('worker@gigtask.app'), isNull);
      expect(Validators.validateEmail('  alex.driver+1@mail.co  '), isNull);
    });
  });

  group('Validators.validatePassword', () {
    test('returns error when password is empty', () {
      expect(Validators.validatePassword(''), isNotNull);
      expect(Validators.validatePassword(null), isNotNull);
    });

    test('returns error when password is shorter than 6 characters', () {
      expect(Validators.validatePassword('12345'), isNotNull);
    });

    test('returns null when password has at least 6 characters', () {
      expect(Validators.validatePassword('123456'), isNull);
      expect(Validators.validatePassword('strongPass99'), isNull);
    });
  });

  group('Validators.validateConfirmPassword', () {
    test('returns error when passwords do not match', () {
      expect(
        Validators.validateConfirmPassword('abcdef', '123456'),
        isNotNull,
      );
    });

    test('returns null when passwords match', () {
      expect(
        Validators.validateConfirmPassword('secret1', 'secret1'),
        isNull,
      );
    });
  });
}

