import '../../../core/network/dio_client.dart';
import '../../../shared/models/pagina.dart';
import '../models/inventario_models.dart';

class InventarioRepository {
  InventarioRepository(this._dioClient);

  final DioClient _dioClient;

  Future<Pagina<InventarioResumo>> listarPaginado({
    required String clienteId,
    String? busca,
    String? status,
    int page = 0,
    int size = 10,
  }) async {
    try {
      final params = <String, dynamic>{
        'clienteId': clienteId,
        'page': page,
        'size': size,
      };
      if (busca != null && busca.trim().isNotEmpty) {
        params['busca'] = busca.trim();
      }
      if (status != null && status.trim().isNotEmpty) {
        params['status'] = status.trim();
      }

      final response = await _dioClient.instance.get<Map<String, dynamic>>(
        '/inventarios/paginado',
        queryParameters: params,
      );
      return Pagina.fromJson(
        response.data ?? const {},
        InventarioResumo.fromJson,
      );
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }

  Future<InventarioResumo> criar({
    required String clienteId,
    required String dataIso,
  }) async {
    try {
      final response = await _dioClient.instance.post<Map<String, dynamic>>(
        '/inventarios',
        data: {'clienteId': clienteId, 'data': dataIso},
      );
      return InventarioResumo.fromJson(response.data ?? const {});
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }

  Future<InventarioDetalhe> detalhar(String inventarioId) async {
    try {
      final response = await _dioClient.instance.get<Map<String, dynamic>>(
        '/inventarios/$inventarioId',
      );
      return InventarioDetalhe.fromJson(response.data ?? const {});
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }

  Future<void> liberar(String inventarioId) async {
    try {
      await _dioClient.instance.post<void>('/inventarios/$inventarioId/liberar');
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }

  Future<void> finalizar(String inventarioId) async {
    try {
      await _dioClient.instance.post<void>(
        '/inventarios/$inventarioId/finalizar',
      );
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }

  Future<List<RodadaResumo>> listarRodadas(String inventarioId) async {
    try {
      final response = await _dioClient.instance.get<List<dynamic>>(
        '/contagens',
        queryParameters: {'inventarioId': inventarioId},
      );
      final list = response.data ?? const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(RodadaResumo.fromJson)
          .toList();
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }

  Future<void> atribuirEmLote(
    String rodadaId,
    List<String> usuarioIds,
  ) async {
    try {
      await _dioClient.instance.post<void>(
        '/contagens/$rodadaId/atribuicoes/lote',
        data: {'usuarioIds': usuarioIds},
      );
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }

  Future<void> fecharRodada(String rodadaId) async {
    try {
      await _dioClient.instance.post<void>('/contagens/$rodadaId/finalizar');
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }

  Future<DivergenciasPaginadas> listarDivergenciasPaginado({
    required String inventarioId,
    String? busca,
    String? operador,
    bool somenteDivergencias = false,
    int page = 0,
    int size = 15,
  }) async {
    try {
      final params = <String, dynamic>{
        'page': page,
        'size': size,
        'somenteDivergencias': somenteDivergencias,
      };
      if (busca != null && busca.trim().isNotEmpty) {
        params['busca'] = busca.trim();
      }
      if (operador != null && operador.trim().isNotEmpty) {
        params['operador'] = operador.trim();
      }

      final response = await _dioClient.instance.get<Map<String, dynamic>>(
        '/inventarios/$inventarioId/divergencias/paginado',
        queryParameters: params,
      );
      return DivergenciasPaginadas.fromJson(response.data ?? const {});
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }

  Future<List<HistoricoMovimentoItem>> listarHistoricoItem(
    String inventarioId,
    String itemId,
  ) async {
    try {
      final response = await _dioClient.instance.get<List<dynamic>>(
        '/inventarios/$inventarioId/itens/$itemId/historico',
      );
      final list = response.data ?? const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(HistoricoMovimentoItem.fromJson)
          .toList();
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }
}
