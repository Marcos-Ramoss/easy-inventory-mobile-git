import 'dart:typed_data';
import '../../../shared/models/pagina.dart';
import '../models/inventario_models.dart';
import '../repositories/inventario_repository.dart';

class InventarioService {
  InventarioService(this._repository);

  final InventarioRepository _repository;

  Future<Pagina<InventarioResumo>> listarPaginado({
    required String clienteId,
    String? busca,
    String? status,
    int page = 0,
    int size = 10,
  }) {
    return _repository.listarPaginado(
      clienteId: clienteId,
      busca: busca,
      status: status,
      page: page,
      size: size,
    );
  }

  Future<InventarioResumo> criar({
    required String clienteId,
    required String dataIso,
  }) {
    return _repository.criar(clienteId: clienteId, dataIso: dataIso);
  }

  Future<InventarioDetalhe> detalhar(String inventarioId) {
    return _repository.detalhar(inventarioId);
  }

  Future<void> liberar(String inventarioId) {
    return _repository.liberar(inventarioId);
  }

  Future<void> finalizar(String inventarioId) {
    return _repository.finalizar(inventarioId);
  }

  Future<List<RodadaResumo>> listarRodadas(String inventarioId) {
    return _repository.listarRodadas(inventarioId);
  }

  Future<void> atribuirEmLote(String rodadaId, List<String> usuarioIds) {
    return _repository.atribuirEmLote(rodadaId, usuarioIds);
  }

  Future<void> fecharRodada(String rodadaId) {
    return _repository.fecharRodada(rodadaId);
  }

  Future<DivergenciasPaginadas> listarDivergenciasPaginado({
    required String inventarioId,
    String? busca,
    String? operador,
    bool somenteDivergencias = false,
    int page = 0,
    int size = 15,
  }) {
    return _repository.listarDivergenciasPaginado(
      inventarioId: inventarioId,
      busca: busca,
      operador: operador,
      somenteDivergencias: somenteDivergencias,
      page: page,
      size: size,
    );
  }

  Future<List<HistoricoMovimentoItem>> listarHistoricoItem(
    String inventarioId,
    String itemId,
  ) {
    return _repository.listarHistoricoItem(inventarioId, itemId);
  }

  Future<ImportacaoPreview> previewImportacao({
    required String inventarioId,
    required Uint8List bytes,
    required String nomeArquivo,
  }) {
    return _repository.previewImportacao(
      inventarioId: inventarioId,
      bytes: bytes,
      nomeArquivo: nomeArquivo,
    );
  }

  Future<int> confirmarImportacao({
    required String inventarioId,
    required Uint8List bytes,
    required String nomeArquivo,
  }) {
    return _repository.confirmarImportacao(
      inventarioId: inventarioId,
      bytes: bytes,
      nomeArquivo: nomeArquivo,
    );
  }

  Future<Uint8List> baixarModeloPlanilha() {
    return _repository.baixarModeloPlanilha();
  }

  Future<Uint8List> exportarExcel(String inventarioId) {
    return _repository.exportarExcel(inventarioId);
  }

  Future<Uint8List> exportarPdf(String inventarioId) {
    return _repository.exportarPdf(inventarioId);
  }
}
