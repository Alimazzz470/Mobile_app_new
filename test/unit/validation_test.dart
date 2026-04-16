import 'package:flutter_test/flutter_test.dart';
import 'package:taxiapp_mobile/shared/utils/validation.dart';

void main() {
  group('Email Validation', () {
    test('accepts standard email formats', () {
      expect(isEmailValid('user@example.com'), isTrue);
      expect(isEmailValid('user.name@example.com'), isTrue);
      expect(isEmailValid('user+tag@example.com'), isTrue);
      expect(isEmailValid('user@mail.example.com'), isTrue); // subdomain
      expect(isEmailValid('user@example.co.uk'), isTrue); // multi-part TLD
      expect(isEmailValid('USER@EXAMPLE.COM'), isTrue); // uppercase
      expect(isEmailValid('user@example-domain.com'), isTrue); // hyphen
      expect(isEmailValid('user.name@sub.domain.example.com'),
          isTrue); // multiple subdomains
    });

    test('rejects invalid email formats', () {
      expect(isEmailValid(''), isFalse);
      expect(isEmailValid('user'), isFalse);
      expect(isEmailValid('user@'), isFalse);
      expect(isEmailValid('@example.com'), isFalse);
      expect(isEmailValid('user@.com'), isFalse);
      expect(isEmailValid('user@example'), isFalse);
      expect(isEmailValid('user name@example.com'), isFalse);
      expect(isEmailValid('user@exam ple.com'), isFalse);
      expect(isEmailValid('.user@example.com'), isFalse);
      expect(isEmailValid('user.@example.com'), isFalse);
    });
  });
}
