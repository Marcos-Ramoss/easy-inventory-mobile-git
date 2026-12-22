import 'package:easy_inventory_mobile/core/network/dio_client.dart';
import 'package:easy_inventory_mobile/core/storage/secure_storage_service.dart';
import 'package:easy_inventory_mobile/modules/cliente/models/cliente_models.dart';
import 'package:easy_inventory_mobile/modules/cliente/repositories/cliente_repository.dart';
import 'package:easy_inventory_mobile/modules/cliente/services/cliente_service.dart';
import 'package:easy_inventory_mobile/modules/relatorio/controllers/configuracao_pdf_controller.dart';
import 'package:easy_inventory_mobile/modules/relatorio/models/relatorio_models.dart';
import 'package:easy_inventory_mobile/modules/relatorio/repositories/relatorio_repository.dart';
import 'package:easy_inventory_mobile/modules/relatorio/services/relatorio_service.dart';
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

class _FakeRelatorioRepo extends RelatorioRepository {
  _FakeRelatorioRepo() : super(DioClient(storageService: SecureStorageService()));

  @override
  Future<ConfiguracaoPdf> obterConfiguracaoPdf(String clienteId) async {
    return ConfiguracaoPdf(
      clienteId: clienteId,
      corPrimaria: '#1E3A8A',
      tituloRelatorio: 'Relatório Oficial',
      subtituloRelatorio: null,
      textoRodape: null,
      assinatura1Label: 'Gerente',
      assinatura2Label: 'Auditor',
      exibirDivergencias: true,
      logoBase64: null,
    );
  }
}

void main() {
  test('ConfiguracaoPdfController carrega configuracao inicial do cliente', () async {
    final controller = ConfiguracaoPdfController(
      clienteService: ClienteService(_FakeClienteRepo()),
      relatorioService: RelatorioService(_FakeRelatorioRepo()),
    );

    await controller.carregarInicial();

    expect(controller.carregando, isFalse);
    expect(controller.configuracao?.tituloRelatorio, 'Relatório Oficial');
    expect(controller.configuracao?.corPrimaria, '#1E3A8A');
  });
}
