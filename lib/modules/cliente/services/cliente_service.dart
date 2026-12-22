import '../models/cliente_models.dart';
import '../repositories/cliente_repository.dart';

class ClienteService {
  ClienteService(this._repository);

  final ClienteRepository _repository;

  Future<List<ClienteResumo>> listar({String? busca}) {
    return _repository.listar(busca: busca);
  }

  Future<List<UsuarioClienteResumo>> listarUsuarios(String clienteId) {
    return _repository.listarUsuarios(clienteId);
  }
}
