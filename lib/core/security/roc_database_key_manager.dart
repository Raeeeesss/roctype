import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:roc_type/core/constants/roc_constants.dart';

abstract interface class SecureKeyVault {
  Future<String?> readKey(String key);
  Future<void> writeKey(String key, String value);
  Future<void> deleteKey(String key);
}

final class HardwareSecureKeyVault implements SecureKeyVault {
  HardwareSecureKeyVault({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(
                storageNamespace: 'com_roc_type_sqlcipher_vault',
              ),
              iOptions: IOSOptions(
                groupId: RocConstants.iosAppGroup,
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
            );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readKey(String key) => _storage.read(key: key);

  @override
  Future<void> writeKey(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> deleteKey(String key) => _storage.delete(key: key);
}

final class InMemorySecureKeyVault implements SecureKeyVault {
  final Map<String, String> _map = <String, String>{};

  @override
  Future<String?> readKey(String key) async => _map[key];

  @override
  Future<void> writeKey(String key, String value) async {
    _map[key] = value;
  }

  @override
  Future<void> deleteKey(String key) async {
    _map.remove(key);
  }
}

final class RocDatabaseKeyManager {
  RocDatabaseKeyManager({SecureKeyVault? vault})
      : _vault = vault ?? HardwareSecureKeyVault();

  static const String _sqlCipherKeySlot = 'roc_type_sqlcipher_256bit_hex_v1';
  final SecureKeyVault _vault;
  String? _cachedHexKey;

  /// Retrieves or atomically generates a cryptographically strong 256-bit (32-byte)
  /// hex passphrase stored inside Android Keystore / iOS Shared Keychain.
  Future<String> getOrCreate256BitHexKey() async {
    final cached = _cachedHexKey;
    if (cached != null && _isValidHex256(cached)) {
      return cached;
    }

    final existing = await _vault.readKey(_sqlCipherKeySlot);
    if (existing != null && _isValidHex256(existing)) {
      _cachedHexKey = existing;
      return existing;
    }

    final generated = generateSecure256BitHex();
    await _vault.writeKey(_sqlCipherKeySlot, generated);
    _cachedHexKey = generated;
    return generated;
  }

  static String generateSecure256BitHex() {
    final random = Random.secure();
    final buffer = StringBuffer();
    for (var i = 0; i < 32; i++) {
      final byte = random.nextInt(256);
      buffer.write(byte.toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  static bool _isValidHex256(String value) {
    if (value.length != 64) return false;
    return RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(value);
  }
}
