import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageFrave {
  final secureStorage = const FlutterSecureStorage();

  // ─────────────────────────────────────────────────────────────────────────
  // Token
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> persistenToken(String token) async {
    await secureStorage.write(key: 'token', value: token);
  }

  Future<String?> readToken() async {
    return await secureStorage.read(key: 'token');
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Name
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> persistenName(String name) async {
    await secureStorage.write(key: 'name', value: name);
  }

  Future<String?> readName() async {
    return await secureStorage.read(key: 'name');
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Device Registration (FCM)
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> setDeviceRegistered(bool registered) async {
    await secureStorage.write(
      key: 'device_registered',
      value: registered ? 'true' : 'false',
    );
  }

  Future<bool> isDeviceRegistered() async {
    final value = await secureStorage.read(key: 'device_registered');
    return value == 'true';
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Clear Storage (Logout)
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> deleteSecureStorage() async {
    await secureStorage.delete(key: 'token');
    await secureStorage.delete(key: 'name');
    // Note: device_registered is NOT deleted - it's device-based, not user-based
  }
}

final secureStorage = SecureStorageFrave();
