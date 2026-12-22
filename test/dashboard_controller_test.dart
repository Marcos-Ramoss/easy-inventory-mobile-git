import 'package:easy_inventory_mobile/core/network/dio_client.dart';
import 'package:easy_inventory_mobile/core/storage/secure_storage_service.dart';
import 'package:easy_inventory_mobile/modules/cliente/models/cliente_models.dart';
import 'package:easy_inventory_mobile/modules/cliente/repositories/cliente_repository.dart';
import 'package:easy_inventory_mobile/modules/cliente/services/cliente_service.dart';
import 'package:easy_inventory_mobile/modules/dashboard/controllers/dashboard_controller.dart';
import 'package:easy_inventory_mobile/modules/dashboard/models/dashboard_models.dart';
import 'package:easy_inventory_mobile/modules/dashboard/repositories/dashboard_repository.dart';
import 'package:easy_inventory_mobile/modules/dashboard/services/dashboard_service.dart';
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

class _FakeDashboardRepo extends DashboardRepository {
  _FakeDashboardRepo() : super(DioClient(storageService: SecureStorageService()));

  @override
  Future<DashboardResumo> obterResumo(String clienteId) async {
    return DashboardResumo(
      clienteId: clienteId,
      inventariosAtivos: 1,
      inventariosFinalizados: 2,
      totalItensPrevistos: 50,
      itensValidados: 45,
      itensPendentes: 5,
      totalFaltas: 2,
      totalSobras: 1,
      progressoPercentual: 90,
      acuracidadePercentual: 94,
      itensRecentes: const [],
    );
  }
}

void main() {
  test('DashboardController carrega primeiro cliente e resumo', () async {
    final controller = DashboardController(
      clienteService: ClienteService(_FakeClienteRepo()),
      dashboardService: DashboardService(_FakeDashboardRepo()),
    );

    await controller.carregarInicial();

    expect(controller.carregando, isFalse);
    expect(controller.clienteSelecionadoId, 'cli-1');
    expect(controller.resumo?.totalItensPrevistos, 50);
    expect(controller.resumo?.acuracidadePercentual, 94);
  });
}
