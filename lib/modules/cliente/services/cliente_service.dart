import '../../../shared/models/pagina.dart';
import '../models/cliente_models.dart';
import '../repositories/cliente_repository.dart';

class ClienteService {
  ClienteService(this._repository);

  final ClienteRepository _repository;

  Future<List<ClienteResumo>> listar({String? busca}) {
    return _repository.listar(busca: busca);
  }

  Future<Pagina<ClienteResumo>> listarPaginado({
    String? busca,
    int page = 0,
    int size = 10,
  }) {
    return _repository.listarPaginado(busca: busca, page: page, size: size);
  }

  Future<ClienteResumo> criar({required String nome, String? cnpj}) {
    return _repository.criar(nome: nome, cnpj: cnpj);
  }

  Future<ClienteResumo> atualizar({
    required String clienteId,
    required String nome,
    String? cnpj,
    required String status,
  }) {
    return _repository.atualizar(
      clienteId: clienteId,
      nome: nome,
      cnpj: cnpj,
      status: status,
    );
  }

  Future<void> excluir(String clienteId) {
    return _repository.excluir(clienteId);
  }

  Future<List<UsuarioClienteResumo>> listarUsuarios(String clienteId) {
    return _repository.listarUsuarios(clienteId);
  }

  Future<Pagina<UsuarioClienteResumo>> listarUsuariosPaginado({
    required String clienteId,
    String? busca,
    String? status,
    int page = 0,
    int size = 10,
  }) {
    return _repository.listarUsuariosPaginado(
      clienteId: clienteId,
      busca: busca,
      status: status,
      page: page,
      size: size,
    );
  }

  Future<UsuarioClienteResumo> criarUsuario({
    required String clienteId,
    required String nome,
    String? cpf,
    required String email,
    required String senha,
    required String perfil,
  }) {
    return _repository.criarUsuario(
      clienteId: clienteId,
      nome: nome,
      cpf: cpf,
      email: email,
      senha: senha,
      perfil: perfil,
    );
  }

  Future<UsuarioClienteResumo> atualizarUsuario({
    required String clienteId,
    required String usuarioId,
    required String nome,
    String? cpf,
    required String perfil,
    required String status,
    String? novaSenha,
  }) {
    return _repository.atualizarUsuario(
      clienteId: clienteId,
      usuarioId: usuarioId,
      nome: nome,
      cpf: cpf,
      perfil: perfil,
      status: status,
      novaSenha: novaSenha,
    );
  }
}
