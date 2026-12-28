import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../models/cliente_models.dart';
import '../services/cliente_service.dart';

class UsuariosController extends ChangeNotifier {
  UsuariosController(this._clienteService);

  final ClienteService _clienteService;

  List<ClienteResumo> _clientes = const [];
  String? _clienteSelecionadoId;
  List<UsuarioClienteResumo> _usuarios = const [];

  String _busca = '';
  String? _statusFiltro;
  int _page = 0;
  final int _size = 10;
  int _totalElementos = 0;
  int _totalPaginas = 0;

  bool _carregando = true;
  bool _salvando = false;
  String? _erro;

  List<ClienteResumo> get clientes => _clientes;
  String? get clienteSelecionadoId => _clienteSelecionadoId;
  List<UsuarioClienteResumo> get usuarios => _usuarios;
  int get page => _page;
  int get totalElementos => _totalElementos;
  int get totalPaginas => _totalPaginas;
  bool get carregando => _carregando;
  bool get salvando => _salvando;
  String? get erro => _erro;

  Future<void> carregarInicial() async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      _clientes = await _clienteService.listar();
      if (_clientes.isEmpty) {
        _clienteSelecionadoId = null;
        _usuarios = const [];
        _carregando = false;
        notifyListeners();
        return;
      }

      _clienteSelecionadoId ??= _clientes.first.id;
      await _carregarPagina();
    } on ApiException catch (e) {
      _erro = e.message;
      _carregando = false;
      notifyListeners();
    } catch (_) {
      _erro = 'Não foi possível carregar os usuários.';
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> selecionarCliente(String clienteId) async {
    _clienteSelecionadoId = clienteId;
    _page = 0;
    await recarregar();
  }

  Future<void> aplicarFiltros({required String busca, String? status}) async {
    _busca = busca;
    _statusFiltro = status;
    _page = 0;
    await recarregar();
  }

  Future<void> limparFiltros() async {
    _busca = '';
    _statusFiltro = null;
    _page = 0;
    await recarregar();
  }

  Future<void> irParaPagina(int novaPagina) async {
    if (novaPagina < 0 || (_totalPaginas > 0 && novaPagina >= _totalPaginas)) {
      return;
    }
    _page = novaPagina;
    await recarregar();
  }

  Future<void> recarregar() async {
    if (_clienteSelecionadoId == null) return;
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      await _carregarPagina();
    } on ApiException catch (e) {
      _erro = e.message;
      _carregando = false;
      notifyListeners();
    } catch (_) {
      _erro = 'Erro ao listar usuários.';
      _carregando = false;
      notifyListeners();
    }
  }

  Future<bool> criarUsuario({
    required String nome,
    String? cpf,
    required String email,
    required String senha,
    required String perfil,
  }) async {
    final clienteId = _clienteSelecionadoId;
    if (clienteId == null) return false;

    _salvando = true;
    _erro = null;
    notifyListeners();

    try {
      await _clienteService.criarUsuario(
        clienteId: clienteId,
        nome: nome,
        cpf: cpf,
        email: email,
        senha: senha,
        perfil: perfil,
      );
      _salvando = false;
      notifyListeners();
      await recarregar();
      return true;
    } on ApiException catch (e) {
      _erro = e.message;
      _salvando = false;
      notifyListeners();
      return false;
    } catch (_) {
      _erro = 'Não foi possível cadastrar o usuário.';
      _salvando = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> atualizarUsuario({
    required String usuarioId,
    required String nome,
    String? cpf,
    required String perfil,
    required String status,
    String? novaSenha,
  }) async {
    final clienteId = _clienteSelecionadoId;
    if (clienteId == null) return false;

    _salvando = true;
    _erro = null;
    notifyListeners();

    try {
      await _clienteService.atualizarUsuario(
        clienteId: clienteId,
        usuarioId: usuarioId,
        nome: nome,
        cpf: cpf,
        perfil: perfil,
        status: status,
        novaSenha: novaSenha,
      );
      _salvando = false;
      notifyListeners();
      await recarregar();
      return true;
    } on ApiException catch (e) {
      _erro = e.message;
      _salvando = false;
      notifyListeners();
      return false;
    } catch (_) {
      _erro = 'Não foi possível atualizar o usuário.';
      _salvando = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> _carregarPagina() async {
    final pagina = await _clienteService.listarUsuariosPaginado(
      clienteId: _clienteSelecionadoId!,
      busca: _busca,
      status: _statusFiltro,
      page: _page,
      size: _size,
    );
    _usuarios = pagina.itens;
    _totalElementos = pagina.totalElementos;
    _totalPaginas = pagina.totalPaginas;
    _carregando = false;
    notifyListeners();
  }
}
