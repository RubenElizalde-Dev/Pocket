import 'dart:async';

import 'package:flutter/services.dart';

abstract final class SecureClipboard {
  static const clearAfter = Duration(seconds: 30);

  static Timer? _timer;

  static Future<void> copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    _timer?.cancel();
    _timer = Timer(clearAfter, () {
      Clipboard.setData(const ClipboardData(text: ''));
    });
  }
}
