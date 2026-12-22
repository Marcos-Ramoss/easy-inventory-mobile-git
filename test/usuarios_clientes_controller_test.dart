import 'package:easy_inventory_mobile/core/network/dio_client.dart';
import 'package:easy_inventory_mobile/core/storage/secure_storage_service.dart';
import 'package:easy_inventory_mobile/modules/cliente/controllers/clientes_controller.dart';
import 'package:easy_inventory_mobile/modules/cliente/controllers/usuarios_controller.dart';
import 'package:easy_inventory_mobile/modules/cliente/models/cliente_models.dart';
import 'package:easy_inventory_mobile/modules/cliente/repositories/cliente_repository.dart';
import 'package:easy_inventory_mobile/modules/cliente/services/cliente_service.dart';
import 'package:easy_inventory_mobile/shared/models/pagina.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeClienteRepo extends ClienteRepository {
  _FakeClienteRepo() : super(DioClient(storageService: SecureStorageService()));

  @override
  Future<List<ClienteResumo>> listar({String? busca}) async {
    return const [
      ClienteResumo(id: 'cli-1', nome: 'Super Mercado Cristine', cnpj: null, status: 'ATIVO'),
    ];
  }

  @override
  Future<Pagina<ClienteResumo>> listarPaginado({
    String? busca,
    int page = 0,
    int size = 10,
  }) async {
    return const Pagina(
      itens: [
        ClienteResumo(id: 'cli-1', nome: 'Super Mercado Cristine', cnpj: null, status: 'ATIVO'),
      ],
      totalElementos: 1,
      page: 0,
      size: 10,
      totalPaginas: 1,
    );
  }

  @override
  Future<Pagina<UsuarioClienteResumo>> listarUsuariosPaginado({
    required String clienteId,
    String? busca,
    String? status,
    int page = 0,
    int size = 10,
  }) async {
    return const Pagina(
      itens: [
        UsuarioClienteResumo(
          usuarioId: 'u-1',
          nome: 'Marcos',
          cpf: null,
          email: 'marcos@easyinventory.com',
          perfil: 'OPERADOR',
          status: 'ATIVO',
        ),
      ],
      totalElementos: 1,
      page: 0,
      size: 10,
      totalPaginas: 1,
    );
  }
}

void main() {
  test('UsuariosController carrega cliente inicial e pagina de usuarios', () async {
    final controller = UsuariosController(ClienteService(_FakeClienteRepo()));
    await controller.carregarInicial();

    expect(controller.carregando, isFalse);
    expect(controller.usuarios.length, 1);
    expect(controller.usuarios.first.nome, 'Marcos');
  });

  test('ClientesController carrega lista paginada de clientes', () async {
    final controller = ClientesController(ClienteService(_FakeClienteRepo()));
    await controller.carregarInicial();

    expect(controller.carregando, isFalse);
    expect(controller.clientes.length, 1);
    expect(controller.clientes.first.nome, 'Super Mercado Cristine');
  });
}
