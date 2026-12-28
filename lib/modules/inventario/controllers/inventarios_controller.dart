import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../../cliente/models/cliente_models.dart';
import '../../cliente/services/cliente_service.dart';
import '../models/inventario_models.dart';
import '../services/inventario_service.dart';

class InventariosController extends ChangeNotifier {
  InventariosController({
    required ClienteService clienteService,
    required InventarioService inventarioService,
  })  : _clienteService = clienteService,
        _inventarioService = inventarioService;

  final ClienteService _clienteService;
  final InventarioService _inventarioService;

  List<ClienteResumo> _clientes = const [];
  String? _clienteSelecionadoId;
  List<InventarioResumo> _inventarios = const [];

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
  List<InventarioResumo> get inventarios => _inventarios;
  String get busca => _busca;
  String? get statusFiltro => _statusFiltro;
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
        _inventarios = const [];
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
      _erro = 'Não foi possível carregar os inventários.';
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
      _erro = 'Erro ao listar inventários.';
      _carregando = false;
      notifyListeners();
    }
  }

  Future<InventarioResumo?> criarInventario(DateTime data) async {
    final clienteId = _clienteSelecionadoId;
    if (clienteId == null) return null;

    _salvando = true;
    _erro = null;
    notifyListeners();

    try {
      final ano = data.year.toString().padLeft(4, '0');
      final mes = data.month.toString().padLeft(2, '0');
      final dia = data.day.toString().padLeft(2, '0');
      final criado = await _inventarioService.criar(
        clienteId: clienteId,
        dataIso: '$ano-$mes-$dia',
      );
      _salvando = false;
      notifyListeners();
      await recarregar();
      return criado;
    } on ApiException catch (e) {
      _erro = e.message;
      _salvando = false;
      notifyListeners();
      return null;
    } catch (_) {
      _erro = 'Erro ao criar inventário.';
      _salvando = false;
      notifyListeners();
      return null;
    }
  }

  Future<void> _carregarPagina() async {
    final pagina = await _inventarioService.listarPaginado(
      clienteId: _clienteSelecionadoId!,
      busca: _busca,
      status: _statusFiltro,
      page: _page,
      size: _size,
    );
    _inventarios = pagina.itens;
    _totalElementos = pagina.totalElementos;
    _totalPaginas = pagina.totalPaginas;
    _carregando = false;
    notifyListeners();
  }
}
