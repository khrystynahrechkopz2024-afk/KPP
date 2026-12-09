import 'package:flutter/material.dart';

/// Валідація поля без помилок під час першого введення.
///
/// Помилка показується, коли користувач покидає непорожнє поле або натискає
/// кнопку відправлення форми. Після цього поле перевіряється під час
/// введення, щоб помилка зникла, щойно значення стане правильним.
mixin LazyValidation<T extends StatefulWidget> on State<T> {
  final fieldKey = GlobalKey<FormFieldState<String>>();
  final focusNode = FocusNode();
  AutovalidateMode autovalidateMode = AutovalidateMode.disabled;

  @override
  void initState() {
    super.initState();
    focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    final field = fieldKey.currentState;
    if (focusNode.hasFocus || field == null) return;
    if ((field.value ?? '').isEmpty) return;
    _enableLiveValidation();
    field.validate();
  }

  /// Викликається під час введення: якщо поле вже показує помилку
  /// (після спроби відправити форму), вмикається перевірка на льоту.
  void onFieldChanged(String _) {
    if (fieldKey.currentState?.hasError ?? false) _enableLiveValidation();
  }

  void _enableLiveValidation() {
    if (autovalidateMode == AutovalidateMode.onUserInteraction) return;
    setState(() => autovalidateMode = AutovalidateMode.onUserInteraction);
  }

  @override
  void dispose() {
    focusNode.dispose();
    super.dispose();
  }
}
