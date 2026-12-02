import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tripfolio/core/storage/secure_store.dart';

class MemorySecureStore extends SecureStore {
  MemorySecureStore() : super(const FlutterSecureStorage());
  String? token;
  @override
  Future<String?> read() async => token;
  @override
  Future<void> write(String value) async {
    token = value;
  }

  @override
  Future<void> clear() async {
    token = null;
  }
}
