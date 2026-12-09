/// Валідатори полів форм. Повертають текст помилки або null.
class Validators {
  Validators._();

  static final _emailRegExp = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
  static final _phoneRegExp = RegExp(r'^\+380\d{9}$');

  static String? required(String? value, [String field = 'Поле']) {
    if (value == null || value.trim().isEmpty) {
      return '$field не може бути порожнім';
    }
    return null;
  }

  static String? name(String? value) {
    final error = required(value, 'Ім\'я');
    if (error != null) return error;
    if (value!.trim().length < 2) return 'Ім\'я має містити щонайменше 2 символи';
    if (value.trim().length > 60) return 'Ім\'я має містити не більше 60 символів';
    return null;
  }

  static String? email(String? value) {
    final error = required(value, 'Email');
    if (error != null) return error;
    if (!_emailRegExp.hasMatch(value!.trim())) {
      return 'Введіть email у форматі name@example.com';
    }
    return null;
  }

  /// Вимоги до пароля: 8–64 символи, щонайменше одна літера й одна цифра,
  /// без пробілів.
  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Введіть пароль';
    if (value.length < 8) return 'Пароль має містити щонайменше 8 символів';
    if (value.length > 64) return 'Пароль має містити не більше 64 символів';
    if (value.contains(' ')) return 'Пароль не може містити пробіли';
    if (!RegExp(r'[A-Za-zА-Яа-яІіЇїЄєҐґ]').hasMatch(value)) {
      return 'Пароль має містити хоча б одну літеру';
    }
    if (!RegExp(r'\d').hasMatch(value)) {
      return 'Пароль має містити хоча б одну цифру';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Повторіть пароль';
    if (value != password) return 'Паролі не збігаються';
    return null;
  }

  /// Необов'язковий телефон у форматі +380XXXXXXXXX.
  static String? optionalPhone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final normalized = value.replaceAll(RegExp(r'[\s()-]'), '');
    if (!_phoneRegExp.hasMatch(normalized)) {
      return 'Введіть номер у форматі +380XXXXXXXXX';
    }
    return null;
  }

  /// Необов'язкове посилання; якщо задане, має починатися з https://.
  static String? optionalHttpsUrl(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final uri = Uri.tryParse(value.trim());
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return 'Посилання має починатися з https://';
    }
    return null;
  }

  static String? optionalEmail(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return email(value);
  }

  static String? maxLength(String? value, int max) {
    if (value != null && value.trim().length > max) {
      return 'Не більше $max символів';
    }
    return null;
  }
}
