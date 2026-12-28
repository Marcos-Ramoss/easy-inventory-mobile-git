import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../../cliente/models/cliente_models.dart';
import '../../cliente/services/cliente_service.dart';
import '../models/relatorio_models.dart';
import '../services/relatorio_service.dart';

class ConfiguracaoPdfController extends ChangeNotifier {
  ConfiguracaoPdfController({
    required ClienteService clienteService,
    required RelatorioService relatorioService,
  })  : _clienteService = clienteService,
        _relatorioService = relatorioService;

  final ClienteService _clienteService;
  final RelatorioService _relatorioService;

  List<ClienteResumo> _clientes = const [];
  String? _clienteSelecionadoId;
  ConfiguracaoPdf? _configuracao;
  bool _carregando = true;
  bool _salvando = false;
  String? _erro;

  List<ClienteResumo> get clientes => _clientes;
  String? get clienteSelecionadoId => _clienteSelecionadoId;
  ConfiguracaoPdf? get configuracao => _configuracao;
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
        _configuracao = null;
        _carregando = false;
        notifyListeners();
        return;
      }

      _clienteSelecionadoId ??= _clientes.first.id;
      _configuracao = await _relatorioService.obterConfiguracaoPdf(
        _clienteSelecionadoId!,
      );
      _carregando = false;
      notifyListeners();
    } on ApiException catch (e) {
      _erro = e.message;
      _carregando = false;
      notifyListeners();
    } catch (_) {
      _erro = 'Erro ao carregar configuração do PDF.';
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
      _configuracao = await _relatorioService.obterConfiguracaoPdf(clienteId);
      _carregando = false;
      notifyListeners();
    } on ApiException catch (e) {
      _erro = e.message;
      _carregando = false;
      notifyListeners();
    } catch (_) {
      _erro = 'Erro ao carregar configuração do PDF.';
      _carregando = false;
      notifyListeners();
    }
  }

  Future<bool> salvar(ConfiguracaoPdf nova) async {
    final clienteId = _clienteSelecionadoId;
    if (clienteId == null) return false;

    _salvando = true;
    _erro = null;
    notifyListeners();

    try {
      _configuracao = await _relatorioService.salvarConfiguracaoPdf(
        clienteId,
        nova,
      );
      _salvando = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _erro = e.message;
      _salvando = false;
      notifyListeners();
      return false;
    } catch (_) {
      _erro = 'Erro ao salvar modelo PDF.';
      _salvando = false;
      notifyListeners();
      return false;
    }
  }
}
