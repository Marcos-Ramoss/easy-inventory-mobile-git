import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Armazena com segurança o token JWT e os dados básicos do usuário autenticado.
class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _tokenKey = 'easy_inventory_jwt_token';
  static const String _userJsonKey = 'easy_inventory_user_json';
  static const String _pularConfirmacaoDefinirKey =
      'easy_inventory_pular_confirmacao_definir';

  final FlutterSecureStorage _storage;

  Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<void> saveUserJson(String userJson) =>
      _storage.write(key: _userJsonKey, value: userJson);

  Future<String?> readUserJson() => _storage.read(key: _userJsonKey);

  Future<void> savePularConfirmacaoDefinir(bool pular) => _storage.write(
        key: _pularConfirmacaoDefinirKey,
        value: pular ? 'true' : 'false',
      );

  Future<bool> readPularConfirmacaoDefinir() async {
    try {
      return (await _storage.read(key: _pularConfirmacaoDefinirKey)) == 'true';
    } catch (_) {
      return false;
    }
  }

  Future<void> clearAll() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userJsonKey);
  }
}
