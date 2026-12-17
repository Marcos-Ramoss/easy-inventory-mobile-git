import 'package:easy_inventory_mobile/core/network/dio_client.dart';
import 'package:easy_inventory_mobile/core/storage/secure_storage_service.dart';
import 'package:easy_inventory_mobile/modules/contagem/models/contagem_models.dart';
import 'package:easy_inventory_mobile/modules/contagem/repositories/contagem_repository.dart';
import 'package:easy_inventory_mobile/modules/contagem/services/contagem_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeContagemRepository extends ContagemRepository {
  _FakeContagemRepository()
      : super(DioClient(storageService: SecureStorageService()));

  RegistrarMovimentoRequest? ultimoRequest;

  @override
  Future<MovimentoContagemResponse> registrarMovimento(
    String rodadaId,
    RegistrarMovimentoRequest request,
  ) async {
    ultimoRequest = request;
    return MovimentoContagemResponse(
      contagemId: request.contagemId,
      eventoClienteId: request.eventoClienteId,
      quantidadeAnterior: null,
      quantidadeNova: request.quantidadeDelta,
      statusItem: 'CONTADO',
      idempotenteRepetido: false,
    );
  }
}

void main() {
  group('ContagemService', () {
    late _FakeContagemRepository fakeRepo;
    late ContagemService service;

    setUp(() {
      fakeRepo = _FakeContagemRepository();
      service = ContagemService(repository: fakeRepo);
    });

    test('selecionarRodadaInicial prioriza primeira rodada aberta', () {
      const rodadas = [
        MinhaContagem(
          rodadaId: 'r1',
          inventarioId: 'inv1',
          inventarioDescricao: 'Inventário 14/12/2026',
          numeroContagem: 1,
          rodadaFechada: true,
          minhaContagemFinalizada: true,
          totalItens: 3,
          itensContados: 3,
        ),
        MinhaContagem(
          rodadaId: 'r2',
          inventarioId: 'inv2',
          inventarioDescricao: 'Inventário 15/12/2026',
          numeroContagem: 1,
          rodadaFechada: false,
          minhaContagemFinalizada: false,
          totalItens: 5,
          itensContados: 1,
        ),
      ];

      final inicial = service.selecionarRodadaInicial(rodadas);
      expect(inicial?.rodadaId, 'r2');
    });

    test('buscarItemPorCodigo ignora espaços e case', () {
      const itens = [
        ItemContagemCega(
          contagemId: 'c1',
          codigo: '00789000001',
          nome: 'Camiseta',
          unidadeMedida: 'un',
          endereco: 'A-01',
          quantidade: null,
          status: 'EM_CONTAGEM',
          versao: 0,
        ),
      ];

      final encontrado = service.buscarItemPorCodigo(itens, ' 00789000001 ');
      expect(encontrado?.contagemId, 'c1');
      expect(service.buscarItemPorCodigo(itens, '999'), isNull);
    });

    test('buscarProximoItemId avanca para proximo item nao contado', () {
      const itens = [
        ItemContagemCega(
          contagemId: 'c1',
          codigo: '1',
          nome: 'Item 1',
          unidadeMedida: 'un',
          endereco: null,
          quantidade: 10,
          status: 'CONTADO',
          versao: 1,
        ),
        ItemContagemCega(
          contagemId: 'c2',
          codigo: '2',
          nome: 'Item 2',
          unidadeMedida: 'un',
          endereco: null,
          quantidade: 5,
          status: 'CONTADO',
          versao: 1,
        ),
        ItemContagemCega(
          contagemId: 'c3',
          codigo: '3',
          nome: 'Item 3',
          unidadeMedida: 'un',
          endereco: null,
          quantidade: null,
          status: 'EM_CONTAGEM',
          versao: 0,
        ),
      ];

      expect(service.buscarProximoItemId(itens, 'c1'), 'c3');
    });

    test('definirQuantidade envia AJUSTE com eventoClienteId UUID', () async {
      final resp = await service.definirQuantidade(
        rodadaId: 'r1',
        contagemId: 'c1',
        quantidade: 0,
      );

      expect(resp.quantidadeNova, 0);
      expect(fakeRepo.ultimoRequest?.tipo, TipoMovimentoContagem.ajuste);
      expect(fakeRepo.ultimoRequest?.quantidadeDelta, 0);
      expect(fakeRepo.ultimoRequest?.eventoClienteId.isNotEmpty, isTrue);
    });

    test('incrementarPorCodigo envia INCREMENTO +1 com origem', () async {
      final resp = await service.incrementarPorCodigo(
        rodadaId: 'r1',
        contagemId: 'c1',
        origem: 'CAMERA',
      );

      expect(resp.quantidadeNova, 1);
      expect(fakeRepo.ultimoRequest?.tipo, TipoMovimentoContagem.incremento);
      expect(fakeRepo.ultimoRequest?.quantidadeDelta, 1);
      expect(fakeRepo.ultimoRequest?.observacao, 'CAMERA');
      expect(fakeRepo.ultimoRequest?.eventoClienteId.isNotEmpty, isTrue);
    });
  });
}
