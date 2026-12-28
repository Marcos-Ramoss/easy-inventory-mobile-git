import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../../cliente/models/cliente_models.dart';
import '../../cliente/services/cliente_service.dart';
import '../models/dashboard_models.dart';
import '../services/dashboard_service.dart';

class DashboardController extends ChangeNotifier {
  DashboardController({
    required ClienteService clienteService,
    required DashboardService dashboardService,
  })  : _clienteService = clienteService,
        _dashboardService = dashboardService;

  final ClienteService _clienteService;
  final DashboardService _dashboardService;

  List<ClienteResumo> _clientes = const [];
  String? _clienteSelecionadoId;
  DashboardResumo? _resumo;
  bool _carregando = true;
  String? _erro;

  List<ClienteResumo> get clientes => _clientes;
  String? get clienteSelecionadoId => _clienteSelecionadoId;
  DashboardResumo? get resumo => _resumo;
  bool get carregando => _carregando;
  String? get erro => _erro;

  Future<void> carregarInicial() async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      _clientes = await _clienteService.listar();
      if (_clientes.isEmpty) {
        _clienteSelecionadoId = null;
        _resumo = null;
        _carregando = false;
        notifyListeners();
        return;
      }

      _clienteSelecionadoId ??= _clientes.first.id;
      _resumo = await _dashboardService.obterResumo(_clienteSelecionadoId!);
      _carregando = false;
      notifyListeners();
    } on ApiException catch (e) {
      _erro = e.message;
      _carregando = false;
      notifyListeners();
    } catch (_) {
      _erro = 'Não foi possível carregar os indicadores do dashboard.';
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> selecionarCliente(String clienteId) async {
    _clienteSelecionadoId = clienteId;
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      _resumo = await _dashboardService.obterResumo(clienteId);
      _carregando = false;
      notifyListeners();
    } on ApiException catch (e) {
      _erro = e.message;
      _carregando = false;
      notifyListeners();
    } catch (_) {
      _erro = 'Não foi possível carregar os indicadores do cliente.';
      _carregando = false;
      notifyListeners();
    }
  }
}
