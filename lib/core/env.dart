abstract final class Env {
  static const fakes = bool.fromEnvironment('USE_FAKES', defaultValue: true);
  static const name = String.fromEnvironment('ENV', defaultValue: 'defence');
  static const host = String.fromEnvironment('API_HOST', defaultValue: '');
  static const path = String.fromEnvironment('API_PATH', defaultValue: '');
  static const http = bool.fromEnvironment('USE_HTTP', defaultValue: false);
  static const omdbKey = String.fromEnvironment('OMDB_API_KEY');
  static const catalogue = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'www.omdbapi.com',
  );
}
