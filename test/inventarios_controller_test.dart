import 'package:easy_inventory_mobile/core/network/dio_client.dart';
import 'package:easy_inventory_mobile/core/storage/secure_storage_service.dart';
import 'package:easy_inventory_mobile/modules/cliente/models/cliente_models.dart';
import 'package:easy_inventory_mobile/modules/cliente/repositories/cliente_repository.dart';
import 'package:easy_inventory_mobile/modules/cliente/services/cliente_service.dart';
import 'package:easy_inventory_mobile/modules/inventario/controllers/inventarios_controller.dart';
import 'package:easy_inventory_mobile/modules/inventario/models/inventario_models.dart';
import 'package:easy_inventory_mobile/modules/inventario/repositories/inventario_repository.dart';
import 'package:easy_inventory_mobile/modules/inventario/services/inventario_service.dart';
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
}

class _FakeInventarioRepo extends InventarioRepository {
  _FakeInventarioRepo() : super(DioClient(storageService: SecureStorageService()));

  @override
  Future<Pagina<InventarioResumo>> listarPaginado({
    required String clienteId,
    String? busca,
    String? status,
    int page = 0,
    int size = 10,
  }) async {
    return const Pagina(
      itens: [
        InventarioResumo(
          id: 'inv-1',
          clienteId: 'cli-1',
          descricao: 'Inventário 22/12/2026',
          data: '2026-12-22',
          status: 'EM_CONTAGEM',
          totalItens: 5,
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
  test('InventariosController carrega cliente inicial e lista paginada', () async {
    final controller = InventariosController(
      clienteService: ClienteService(_FakeClienteRepo()),
      inventarioService: InventarioService(_FakeInventarioRepo()),
    );

    await controller.carregarInicial();

    expect(controller.carregando, isFalse);
    expect(controller.clienteSelecionadoId, 'cli-1');
    expect(controller.inventarios.length, 1);
    expect(controller.inventarios.first.descricao, 'Inventário 22/12/2026');
    expect(controller.totalPaginas, 1);
  });
}
