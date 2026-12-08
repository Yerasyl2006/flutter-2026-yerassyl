abstract interface class SessionRepository {
  Future<bool> hasSession();
  Future<void> login(String email, String password);
  Future<void> logout();
}
