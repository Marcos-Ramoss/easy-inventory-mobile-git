import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../../cliente/models/cliente_models.dart';
import '../../cliente/services/cliente_service.dart';
import '../models/inventario_models.dart';
import '../services/inventario_service.dart';

class InventarioDetalheController extends ChangeNotifier {
  InventarioDetalheController({
    required InventarioService inventarioService,
    required ClienteService clienteService,
  })  : _inventarioService = inventarioService,
        _clienteService = clienteService;

  final InventarioService _inventarioService;
  final ClienteService _clienteService;

  String _inventarioId = '';
  InventarioDetalhe? _detalhe;
  List<RodadaResumo> _rodadas = const [];
  List<UsuarioClienteResumo> _operadores = const [];

  List<DivergenciaItem> _divergencias = const [];
  List<String> _operadoresFiltro = const [];
  int _totalProdutos = 0;
  int _totalSemDivergencia = 0;
  int _totalComDivergencia = 0;
  int _totalElementosDiv = 0;
  int _totalPaginasDiv = 0;
  int _pageDiv = 0;
  final int _sizeDiv = 15;

  String _buscaDiv = '';
  String? _operadorDiv;
  bool _somenteDivergencias = false;

  bool _carregando = true;
  bool _executandoAcao = false;
  String? _erro;
  Timer? _pollingTimer;

  ImportacaoPreview? _previewImportacao;
  Uint8List? _arquivoImportacaoBytes;
  String? _arquivoImportacaoNome;

  InventarioDetalhe? get detalhe => _detalhe;
  List<RodadaResumo> get rodadas => _rodadas;
  List<UsuarioClienteResumo> get operadores => _operadores;
  List<DivergenciaItem> get divergencias => _divergencias;
  List<String> get operadoresFiltro => _operadoresFiltro;
  int get totalProdutos => _totalProdutos;
  int get totalSemDivergencia => _totalSemDivergencia;
  int get totalComDivergencia => _totalComDivergencia;
  int get totalElementosDiv => _totalElementosDiv;
  int get totalPaginasDiv => _totalPaginasDiv;
  int get pageDiv => _pageDiv;
  String get buscaDiv => _buscaDiv;
  String? get operadorDiv => _operadorDiv;
  bool get somenteDivergencias => _somenteDivergencias;
  bool get carregando => _carregando;
  bool get executandoAcao => _executandoAcao;
  String? get erro => _erro;
  ImportacaoPreview? get previewImportacao => _previewImportacao;
  String? get arquivoImportacaoNome => _arquivoImportacaoNome;

  bool get emContagem => _detalhe?.resumo.status == 'EM_CONTAGEM';

  bool get podeFinalizar {
    final det = _detalhe;
    if (det == null ||
        det.resumo.status == 'ABERTO' ||
        det.resumo.status == 'FINALIZADO') {
      return false;
    }
    return det.itens.isNotEmpty &&
        det.itens.every((i) => i.status == 'VALIDADO');
  }

  Future<void> inicializar(String inventarioId) async {
    _inventarioId = inventarioId;
    _pageDiv = 0;
    _buscaDiv = '';
    _operadorDiv = null;
    _somenteDivergencias = false;
    await carregarTudo();
    _iniciarPolling();
  }

  void pararPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  @override
  void dispose() {
    pararPolling();
    super.dispose();
  }

  Future<void> carregarTudo() async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      _detalhe = await _inventarioService.detalhar(_inventarioId);
      if (_detalhe != null && _detalhe!.resumo.status != 'ABERTO') {
        await Future.wait([
          _carregarOperacao(_detalhe!.resumo.clienteId),
          carregarDivergencias(),
        ]);
      }
      _carregando = false;
      notifyListeners();
    } on ApiException catch (e) {
      _erro = e.message;
      _carregando = false;
      notifyListeners();
    } catch (_) {
      _erro = 'Erro ao carregar detalhes do inventário.';
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> _carregarOperacao(String clienteId) async {
    _rodadas = await _inventarioService.listarRodadas(_inventarioId);
    final usuarios = await _clienteService.listarUsuarios(clienteId);
    _operadores = usuarios.where((u) => u.estaAtivo).toList();
  }

  Future<void> carregarDivergencias() async {
    final res = await _inventarioService.listarDivergenciasPaginado(
      inventarioId: _inventarioId,
      busca: _buscaDiv,
      operador: _operadorDiv,
      somenteDivergencias: _somenteDivergencias,
      page: _pageDiv,
      size: _sizeDiv,
    );
    _divergencias = res.itens;
    _totalElementosDiv = res.totalElementos;
    _totalPaginasDiv = res.totalPaginas;
    _totalProdutos = res.totalProdutos;
    _totalSemDivergencia = res.totalSemDivergencia;
    _totalComDivergencia = res.totalComDivergencia;
    _operadoresFiltro = res.operadores;
    notifyListeners();
  }

  Future<void> aplicarFiltrosDivergencias({
    String? busca,
    String? operador,
    bool? somenteDivergencias,
  }) async {
    if (busca != null) _buscaDiv = busca;
    _operadorDiv = operador;
    if (somenteDivergencias != null) {
      _somenteDivergencias = somenteDivergencias;
    }
    _pageDiv = 0;
    await carregarDivergencias();
  }

  Future<void> limparFiltrosDivergencias() async {
    _buscaDiv = '';
    _operadorDiv = null;
    _somenteDivergencias = false;
    _pageDiv = 0;
    await carregarDivergencias();
  }

  Future<void> irParaPaginaDiv(int novaPagina) async {
    if (novaPagina < 0 ||
        (_totalPaginasDiv > 0 && novaPagina >= _totalPaginasDiv)) {
      return;
    }
    _pageDiv = novaPagina;
    await carregarDivergencias();
  }

  Future<String?> liberarParaContagem() async {
    return _executarAcao(() async {
      await _inventarioService.liberar(_inventarioId);
      await carregarTudo();
      return 'Inventário liberado! 1ª Rodada aberta.';
    });
  }

  Future<String?> atribuirOperadores(
    String rodadaId,
    List<String> usuarioIds,
  ) async {
    return _executarAcao(() async {
      await _inventarioService.atribuirEmLote(rodadaId, usuarioIds);
      await carregarTudo();
      return 'Itens distribuídos aos operadores selecionados.';
    });
  }

  Future<String?> fecharRodada(String rodadaId) async {
    return _executarAcao(() async {
      await _inventarioService.fecharRodada(rodadaId);
      await carregarTudo();
      return 'Rodada fechada com sucesso.';
    });
  }

  Future<String?> finalizarInventario() async {
    return _executarAcao(() async {
      await _inventarioService.finalizar(_inventarioId);
      await carregarTudo();
      return 'Inventário finalizado com sucesso!';
    });
  }

  Future<List<HistoricoMovimentoItem>> buscarHistoricoItem(String itemId) {
    return _inventarioService.listarHistoricoItem(_inventarioId, itemId);
  }

  Future<bool> preVisualizarPlanilha({
    required Uint8List bytes,
    required String nomeArquivo,
  }) async {
    _executandoAcao = true;
    _erro = null;
    notifyListeners();

    try {
      _previewImportacao = await _inventarioService.previewImportacao(
        inventarioId: _inventarioId,
        bytes: bytes,
        nomeArquivo: nomeArquivo,
      );
      _arquivoImportacaoBytes = bytes;
      _arquivoImportacaoNome = nomeArquivo;
      _executandoAcao = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _erro = e.message;
      _executandoAcao = false;
      notifyListeners();
      return false;
    } catch (_) {
      _erro = 'Erro ao ler a planilha.';
      _executandoAcao = false;
      notifyListeners();
      return false;
    }
  }

  void cancelarPreview() {
    _previewImportacao = null;
    _arquivoImportacaoBytes = null;
    _arquivoImportacaoNome = null;
    notifyListeners();
  }

  Future<String?> confirmarImportacao() async {
    final bytes = _arquivoImportacaoBytes;
    final nome = _arquivoImportacaoNome;
    if (bytes == null || nome == null) return null;

    return _executarAcao(() async {
      final total = await _inventarioService.confirmarImportacao(
        inventarioId: _inventarioId,
        bytes: bytes,
        nomeArquivo: nome,
      );
      _previewImportacao = null;
      _arquivoImportacaoBytes = null;
      _arquivoImportacaoNome = null;
      await carregarTudo();
      return '$total itens importados com sucesso.';
    });
  }

  Future<Uint8List?> baixarModeloPlanilha() =>
      _baixarArquivo(_inventarioService.baixarModeloPlanilha);

  Future<Uint8List?> exportarExcel() =>
      _baixarArquivo(() => _inventarioService.exportarExcel(_inventarioId));

  Future<Uint8List?> exportarPdf() =>
      _baixarArquivo(() => _inventarioService.exportarPdf(_inventarioId));

  Future<Uint8List?> _baixarArquivo(Future<Uint8List> Function() fn) async {
    _executandoAcao = true;
    _erro = null;
    notifyListeners();
    try {
      final bytes = await fn();
      _executandoAcao = false;
      notifyListeners();
      return bytes;
    } on ApiException catch (e) {
      _erro = e.message;
      _executandoAcao = false;
      notifyListeners();
      return null;
    } catch (_) {
      _erro = 'Não foi possível gerar o arquivo.';
      _executandoAcao = false;
      notifyListeners();
      return null;
    }
  }

  Future<String?> _executarAcao(Future<String> Function() action) async {
    _executandoAcao = true;
    _erro = null;
    notifyListeners();
    try {
      final msg = await action();
      _executandoAcao = false;
      notifyListeners();
      return msg;
    } on ApiException catch (e) {
      _erro = e.message;
      _executandoAcao = false;
      notifyListeners();
      return null;
    } catch (_) {
      _erro = 'Não foi possível concluir a operação.';
      _executandoAcao = false;
      notifyListeners();
      return null;
    }
  }

  void _iniciarPolling() {
    pararPolling();
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      if (!emContagem || _executandoAcao) return;
      try {
        _rodadas = await _inventarioService.listarRodadas(_inventarioId);
        await carregarDivergencias();
      } catch (_) {
        // Polling silencioso não interrompe o usuário em oscilações pontuais
      }
    });
  }
}
