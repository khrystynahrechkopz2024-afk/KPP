import 'package:flutter_test/flutter_test.dart';
import 'package:kpp_app_1/core/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('порожнє значення — помилка', () {
      expect(Validators.email(''), isNotNull);
    });
    test('некоректний формат — помилка', () {
      expect(Validators.email('user@'), isNotNull);
      expect(Validators.email('user.example.com'), isNotNull);
    });
    test('коректний email — без помилки', () {
      expect(Validators.email('olena.koval@gmail.com'), isNull);
    });
  });

  group('Validators.password', () {
    test('короткий пароль — помилка', () {
      expect(Validators.password('abc12'), isNotNull);
    });
    test('без цифри — помилка', () {
      expect(Validators.password('abcdefgh'), isNotNull);
    });
    test('з пробілом — помилка', () {
      expect(Validators.password('abcd 1234'), isNotNull);
    });
    test('коректний пароль — без помилки', () {
      expect(Validators.password('qwerty123'), isNull);
    });
    test('паролі не збігаються — помилка', () {
      expect(Validators.confirmPassword('qwerty124', 'qwerty123'), isNotNull);
      expect(Validators.confirmPassword('qwerty123', 'qwerty123'), isNull);
    });
  });

  group('Необов\'язкові поля', () {
    test('порожній телефон допустимий', () {
      expect(Validators.optionalPhone(''), isNull);
    });
    test('телефон у форматі +380', () {
      expect(Validators.optionalPhone('+380501234567'), isNull);
      expect(Validators.optionalPhone('0501234567'), isNotNull);
    });
    test('посилання лише https', () {
      expect(Validators.optionalHttpsUrl('https://example.com/a.png'), isNull);
      expect(Validators.optionalHttpsUrl('http://example.com'), isNotNull);
    });
  });
}
