import 'package:flutter/services.dart';

class MoneyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(',', '.');
    if (text.isEmpty) return newValue;
    if (!RegExp(r'^\d{0,9}(\.\d{0,2})?$').hasMatch(text)) return oldValue;
    return newValue.copyWith(text: text);
  }
}
