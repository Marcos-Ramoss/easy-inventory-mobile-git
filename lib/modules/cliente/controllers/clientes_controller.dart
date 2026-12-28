import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../models/cliente_models.dart';
import '../services/cliente_service.dart';

class ClientesController extends ChangeNotifier {
  ClientesController(this._clienteService);

  final ClienteService _clienteService;

  List<ClienteResumo> _clientes = const [];
  String _busca = '';
  int _page = 0;
  final int _size = 10;
  int _totalElementos = 0;
  int _totalPaginas = 0;

  bool _carregando = true;
  bool _salvando = false;
  String? _erro;

  List<ClienteResumo> get clientes => _clientes;
  int get page => _page;
  int get totalElementos => _totalElementos;
  int get totalPaginas => _totalPaginas;
  bool get carregando => _carregando;
  bool get salvando => _salvando;
  String? get erro => _erro;

  Future<void> carregarInicial() async {
    _page = 0;
    await recarregar();
  }

  Future<void> aplicarBusca(String busca) async {
    _busca = busca;
    _page = 0;
    await recarregar();
  }

  Future<void> limparBusca() async {
    _busca = '';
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
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      final pagina = await _clienteService.listarPaginado(
        busca: _busca,
        page: _page,
        size: _size,
      );
      _clientes = pagina.itens;
      _totalElementos = pagina.totalElementos;
      _totalPaginas = pagina.totalPaginas;
      _carregando = false;
      notifyListeners();
    } on ApiException catch (e) {
      _erro = e.message;
      _carregando = false;
      notifyListeners();
    } catch (_) {
      _erro = 'Não foi possível carregar os clientes.';
      _carregando = false;
      notifyListeners();
    }
  }

  Future<bool> salvar({
    String? clienteId,
    required String nome,
    String? cnpj,
    required String status,
  }) async {
    _salvando = true;
    _erro = null;
    notifyListeners();

    try {
      if (clienteId == null) {
        await _clienteService.criar(nome: nome, cnpj: cnpj);
      } else {
        await _clienteService.atualizar(
          clienteId: clienteId,
          nome: nome,
          cnpj: cnpj,
          status: status,
        );
      }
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
      _erro = 'Erro ao salvar cliente.';
      _salvando = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> excluir(String clienteId) async {
    _erro = null;
    try {
      await _clienteService.excluir(clienteId);
      await recarregar();
      return true;
    } on ApiException catch (e) {
      _erro = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      _erro = 'Não foi possível excluir o cliente.';
      notifyListeners();
      return false;
    }
  }
}
