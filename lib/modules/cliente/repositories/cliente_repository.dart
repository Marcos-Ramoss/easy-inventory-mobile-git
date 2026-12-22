import '../../../core/network/dio_client.dart';
import '../models/cliente_models.dart';

class ClienteRepository {
  ClienteRepository(this._dioClient);

  final DioClient _dioClient;

  Future<List<ClienteResumo>> listar({String? busca}) async {
    try {
      final response = await _dioClient.instance.get<List<dynamic>>(
        '/clientes',
        queryParameters: (busca != null && busca.trim().isNotEmpty)
            ? {'busca': busca.trim()}
            : null,
      );
      final list = response.data ?? const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(ClienteResumo.fromJson)
          .toList();
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }

  Future<List<UsuarioClienteResumo>> listarUsuarios(String clienteId) async {
    try {
      final response = await _dioClient.instance.get<List<dynamic>>(
        '/clientes/$clienteId/usuarios',
      );
      final list = response.data ?? const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(UsuarioClienteResumo.fromJson)
          .toList();
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }
}
