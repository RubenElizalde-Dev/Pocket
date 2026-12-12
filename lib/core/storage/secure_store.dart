import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../utils/random_hex.dart';

class SecureStore {
  const SecureStore();

  static const _databaseKey = 'database_key_v1';

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
      synchronizable: false,
    ),
  );

  Future<String?> read(String key) => _storage.read(key: key);

  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  Future<void> delete(String key) => _storage.delete(key: key);

  Future<String> databaseKey() async {
    final existing = await read(_databaseKey);
    if (existing != null && existing.length == 64) return existing;
    final key = randomHex(32);
    await write(_databaseKey, key);
    return key;
  }
}
