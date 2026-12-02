abstract final class Env {
  static const useHttp = bool.fromEnvironment('USE_HTTP', defaultValue: false);
  static const name = String.fromEnvironment('ENV', defaultValue: 'demo');
  static const useFakes = bool.fromEnvironment('USE_FAKES', defaultValue: true);
  static const host = String.fromEnvironment('API_HOST', defaultValue: '');
  static const basePath = String.fromEnvironment(
    'API_PATH',
    defaultValue: '/api/v1',
  );
  static const catalogueHost = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'countries.dev',
  );
}
