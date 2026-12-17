/// Configuração centralizada de ambiente sem hardcode espalhado pelo app.
///
/// Para sobrescrever em build/execução:
/// `flutter run --dart-define=API_URL=http://10.0.2.2:8080/api`
class EnvConfig {
  const EnvConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://easy-inventory-ektl.onrender.com/api',
  );

  static const Duration connectTimeout = Duration(seconds: 45);
  static const Duration receiveTimeout = Duration(seconds: 45);
}
