import '../../../core/network/dio_client.dart';
import '../../../shared/models/pagina.dart';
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

  Future<Pagina<ClienteResumo>> listarPaginado({
    String? busca,
    int page = 0,
    int size = 10,
  }) async {
    try {
      final params = <String, dynamic>{'page': page, 'size': size};
      if (busca != null && busca.trim().isNotEmpty) {
        params['busca'] = busca.trim();
      }
      final response = await _dioClient.instance.get<Map<String, dynamic>>(
        '/clientes/paginado',
        queryParameters: params,
      );
      return Pagina.fromJson(
        response.data ?? const {},
        ClienteResumo.fromJson,
      );
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }

  Future<ClienteResumo> criar({
    required String nome,
    String? cnpj,
  }) async {
    try {
      final response = await _dioClient.instance.post<Map<String, dynamic>>(
        '/clientes',
        data: {
          'nome': nome.trim(),
          if (cnpj != null && cnpj.trim().isNotEmpty) 'cnpj': cnpj.trim(),
        },
      );
      return ClienteResumo.fromJson(response.data ?? const {});
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }

  Future<ClienteResumo> atualizar({
    required String clienteId,
    required String nome,
    String? cnpj,
    required String status,
  }) async {
    try {
      final response = await _dioClient.instance.put<Map<String, dynamic>>(
        '/clientes/$clienteId',
        data: {
          'nome': nome.trim(),
          'cnpj': (cnpj != null && cnpj.trim().isNotEmpty) ? cnpj.trim() : null,
          'status': status,
        },
      );
      return ClienteResumo.fromJson(response.data ?? const {});
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }

  Future<void> excluir(String clienteId) async {
    try {
      await _dioClient.instance.delete<void>('/clientes/$clienteId');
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

  Future<Pagina<UsuarioClienteResumo>> listarUsuariosPaginado({
    required String clienteId,
    String? busca,
    String? status,
    int page = 0,
    int size = 10,
  }) async {
    try {
      final params = <String, dynamic>{'page': page, 'size': size};
      if (busca != null && busca.trim().isNotEmpty) {
        params['busca'] = busca.trim();
      }
      if (status != null && status.trim().isNotEmpty) {
        params['status'] = status.trim();
      }
      final response = await _dioClient.instance.get<Map<String, dynamic>>(
        '/clientes/$clienteId/usuarios/paginado',
        queryParameters: params,
      );
      return Pagina.fromJson(
        response.data ?? const {},
        UsuarioClienteResumo.fromJson,
      );
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }

  Future<UsuarioClienteResumo> criarUsuario({
    required String clienteId,
    required String nome,
    String? cpf,
    required String email,
    required String senha,
    required String perfil,
  }) async {
    try {
      final response = await _dioClient.instance.post<Map<String, dynamic>>(
        '/clientes/$clienteId/usuarios',
        data: {
          'nome': nome.trim(),
          if (cpf != null && cpf.trim().isNotEmpty) 'cpf': cpf.trim(),
          'email': email.trim(),
          'senha': senha,
          'perfil': perfil,
        },
      );
      return UsuarioClienteResumo.fromJson(response.data ?? const {});
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }

  Future<UsuarioClienteResumo> atualizarUsuario({
    required String clienteId,
    required String usuarioId,
    required String nome,
    String? cpf,
    required String perfil,
    required String status,
    String? novaSenha,
  }) async {
    try {
      final response = await _dioClient.instance.put<Map<String, dynamic>>(
        '/clientes/$clienteId/usuarios/$usuarioId',
        data: {
          'nome': nome.trim(),
          'cpf': (cpf != null && cpf.trim().isNotEmpty) ? cpf.trim() : null,
          'perfil': perfil,
          'status': status,
          if (novaSenha != null && novaSenha.trim().isNotEmpty)
            'novaSenha': novaSenha,
        },
      );
      return UsuarioClienteResumo.fromJson(response.data ?? const {});
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }
}
