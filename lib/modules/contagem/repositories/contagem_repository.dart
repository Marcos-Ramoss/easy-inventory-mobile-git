import '../../../core/network/dio_client.dart';
import '../models/contagem_models.dart';

class ContagemRepository {
  ContagemRepository(this._dioClient);

  final DioClient _dioClient;

  Future<List<MinhaContagem>> listarMinhasContagens() async {
    try {
      final response = await _dioClient.instance.get<List<dynamic>>(
        '/contagens/minhas',
      );
      final list = response.data ?? const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(MinhaContagem.fromJson)
          .toList();
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }

  Future<List<ItemContagemCega>> listarItensCegos(String rodadaId) async {
    try {
      final response = await _dioClient.instance.get<List<dynamic>>(
        '/contagens/$rodadaId/itens',
      );
      final list = response.data ?? const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(ItemContagemCega.fromJson)
          .toList();
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }

  Future<ItemContagemCega> pegarItem(String rodadaId, String contagemId) async {
    try {
      final response = await _dioClient.instance.post<Map<String, dynamic>>(
        '/contagens/$rodadaId/itens/$contagemId/pegar',
        data: const <String, dynamic>{},
      );
      return ItemContagemCega.fromJson(response.data ?? const {});
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }

  Future<MovimentoContagemResponse> registrarMovimento(
    String rodadaId,
    RegistrarMovimentoRequest request,
  ) async {
    try {
      final response = await _dioClient.instance.post<Map<String, dynamic>>(
        '/contagens/$rodadaId/movimentos',
        data: request.toJson(),
      );
      return MovimentoContagemResponse.fromJson(response.data ?? const {});
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }

  Future<MinhaContagem> finalizarOperador(String rodadaId) async {
    try {
      final response = await _dioClient.instance.post<Map<String, dynamic>>(
        '/contagens/$rodadaId/finalizar-operador',
        data: const <String, dynamic>{},
      );
      return MinhaContagem.fromJson(response.data ?? const {});
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }
}
