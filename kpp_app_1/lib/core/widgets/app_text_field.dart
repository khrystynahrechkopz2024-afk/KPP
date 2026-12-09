import 'package:flutter/material.dart';

import 'lazy_validation.dart';

/// Стилізоване текстове поле форми.
///
/// Підпис відображається над полем, а приклад значення — напівпрозорою
/// підказкою (hint), тобто поле не заповнюється замість користувача.
/// Помилки показуються після виходу з поля або спроби відправити форму.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.icon,
    this.validator,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.maxLines = 1,
    this.enabled = true,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? icon;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final int maxLines;
  final bool enabled;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField>
    with LazyValidation<AppTextField> {
  @override
  Widget build(BuildContext context) {
    final multiline = widget.maxLines > 1;
    return TextFormField(
      key: fieldKey,
      focusNode: focusNode,
      controller: widget.controller,
      validator: widget.validator,
      enabled: widget.enabled,
      keyboardType: multiline ? TextInputType.multiline : widget.keyboardType,
      textInputAction:
          multiline ? TextInputAction.newline : widget.textInputAction,
      maxLines: widget.maxLines,
      minLines: 1,
      autofillHints: widget.autofillHints,
      textCapitalization: widget.textCapitalization,
      autovalidateMode: autovalidateMode,
      onChanged: onFieldChanged,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        prefixIcon: widget.icon == null ? null : Icon(widget.icon),
        alignLabelWithHint: multiline,
      ),
    );
  }
}
