import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../models/auth_models.dart';
import '../services/auth_service.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._authService);

  final AuthService _authService;

  UsuarioResumo? _usuario;
  bool _inicializando = true;
  bool _carregando = false;
  String? _erro;

  UsuarioResumo? get usuario => _usuario;
  bool get autenticado => _usuario != null;
  bool get inicializando => _inicializando;
  bool get carregando => _carregando;
  String? get erro => _erro;

  Future<void> inicializarSessao() async {
    _inicializando = true;
    notifyListeners();
    _usuario = await _authService.restaurarSessao();
    _inicializando = false;
    notifyListeners();
  }

  Future<bool> entrar({
    required String email,
    required String senha,
  }) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      _usuario = await _authService.autenticar(email: email, senha: senha);
      _carregando = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _erro = e.message;
      _carregando = false;
      notifyListeners();
      return false;
    } catch (_) {
      _erro = 'Não foi possível realizar login. Tente novamente.';
      _carregando = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> sair() async {
    await _authService.sair();
    _usuario = null;
    _erro = null;
    notifyListeners();
  }

  void invalidarSessaoPorExpiracao() {
    _usuario = null;
    _erro = 'Sua sessão expirou. Faça login novamente.';
    notifyListeners();
  }
}
