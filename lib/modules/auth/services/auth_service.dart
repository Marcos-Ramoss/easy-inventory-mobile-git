import '../../../core/storage/secure_storage_service.dart';
import '../models/auth_models.dart';
import '../repositories/auth_repository.dart';

class AuthService {
  AuthService({
    required AuthRepository repository,
    required SecureStorageService storage,
  })  : _repository = repository,
        _storage = storage;

  final AuthRepository _repository;
  final SecureStorageService _storage;

  Future<UsuarioResumo> autenticar({
    required String email,
    required String senha,
  }) async {
    final response = await _repository.login(
      LoginRequest(email: email, senha: senha),
    );
    await _storage.saveToken(response.token);
    await _storage.saveUserJson(response.usuario.toJsonString());
    return response.usuario;
  }

  Future<UsuarioResumo?> restaurarSessao() async {
    final token = await _storage.readToken();
    final userRaw = await _storage.readUserJson();
    if (token == null || token.isEmpty || userRaw == null || userRaw.isEmpty) {
      return null;
    }
    try {
      return UsuarioResumo.fromJsonString(userRaw);
    } catch (_) {
      await _storage.clearAll();
      return null;
    }
  }

  Future<void> sair() => _storage.clearAll();
}
