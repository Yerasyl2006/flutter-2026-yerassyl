import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStore {
  const SecureStore(this.storage);
  final FlutterSecureStorage storage;
  Future<String?> read() => storage.read(key: 'session');
  Future<void> write(String token) =>
      storage.write(key: 'session', value: token);
  Future<void> clear() => storage.delete(key: 'session');
}
