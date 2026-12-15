import 'dart:io';

import 'package:flutter/services.dart';

abstract final class DeviceChannel {
  static const _channel = MethodChannel('pocket/device');

  static Future<void> excludeFromBackup(String path) async {
    if (!Platform.isIOS) return;
    try {
      await _channel.invokeMethod<bool>('excludeFromBackup', path);
    } catch (_) {}
  }

  static Future<bool> copySecret(String text, Duration expiresAfter) async {
    if (!Platform.isIOS) return false;
    try {
      return await _channel.invokeMethod<bool>('copySecret', {
            'text': text,
            'seconds': expiresAfter.inSeconds.toDouble(),
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }
}
