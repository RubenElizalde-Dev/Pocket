import 'dart:async';

import 'package:flutter/services.dart';

import '../platform/device_channel.dart';

abstract final class SecureClipboard {
  static const clearAfter = Duration(seconds: 30);

  static Timer? _timer;

  static Future<void> copy(String text) async {
    _timer?.cancel();
    if (await DeviceChannel.copySecret(text, clearAfter)) return;
    await Clipboard.setData(ClipboardData(text: text));
    _timer = Timer(clearAfter, () {
      Clipboard.setData(const ClipboardData(text: ''));
    });
  }
}
