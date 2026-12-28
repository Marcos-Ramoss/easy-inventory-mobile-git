import 'package:uuid/uuid.dart';
import '../models/contagem_models.dart';
import '../repositories/contagem_repository.dart';

class ContagemService {
  ContagemService({
    required ContagemRepository repository,
    Uuid? uuid,
  })  : _repository = repository,
        _uuid = uuid ?? const Uuid();

  final ContagemRepository _repository;
  final Uuid _uuid;

  Future<List<MinhaContagem>> listarMinhasContagens() {
    return _repository.listarMinhasContagens();
  }

  Future<List<ItemContagemCega>> listarItensCegos(String rodadaId) {
    return _repository.listarItensCegos(rodadaId);
  }

  Future<ItemContagemCega> pegarItem({
    required String rodadaId,
    required String contagemId,
  }) {
    return _repository.pegarItem(rodadaId, contagemId);
  }

  Future<MovimentoContagemResponse> definirQuantidade({
    required String rodadaId,
    required String contagemId,
    required int quantidade,
    String? eventoClienteId,
  }) {
    final eventoId = eventoClienteId ?? _uuid.v4();
    return _repository.registrarMovimento(
      rodadaId,
      RegistrarMovimentoRequest(
        eventoClienteId: eventoId,
        contagemId: contagemId,
        tipo: TipoMovimentoContagem.ajuste,
        quantidadeDelta: quantidade,
      ),
    );
  }

  Future<MovimentoContagemResponse> incrementarPorCodigo({
    required String rodadaId,
    required String contagemId,
    required String origem,
    String? eventoClienteId,
  }) {
    final eventoId = eventoClienteId ?? _uuid.v4();
    return _repository.registrarMovimento(
      rodadaId,
      RegistrarMovimentoRequest(
        eventoClienteId: eventoId,
        contagemId: contagemId,
        tipo: TipoMovimentoContagem.incremento,
        quantidadeDelta: 1,
        observacao: origem,
      ),
    );
  }

  Future<MinhaContagem> finalizarOperador(String rodadaId) {
    return _repository.finalizarOperador(rodadaId);
  }

  /// Seleciona prioritariamente a primeira rodada aberta atribuída ao operador.
  MinhaContagem? selecionarRodadaInicial(List<MinhaContagem> rodadas) {
    if (rodadas.isEmpty) {
      return null;
    }
    for (final rodada in rodadas) {
      if (!rodada.estaEncerrada) {
        return rodada;
      }
    }
    return rodadas.first;
  }

  /// Busca um item pelo código de barras (ignora espaços e maiúsculas/minúsculas).
  ItemContagemCega? buscarItemPorCodigo(
    List<ItemContagemCega> itens,
    String codigoRaw,
  ) {
    final codigo = codigoRaw.trim().toLowerCase();
    if (codigo.isEmpty) {
      return null;
    }
    for (final item in itens) {
      if (item.codigo.trim().toLowerCase() == codigo) {
        return item;
      }
    }
    return null;
  }

  /// Avança automaticamente para o próximo item não contado (ou o próximo da lista).
  String? buscarProximoItemId(
    List<ItemContagemCega> itens,
    String atualContagemId,
  ) {
    if (itens.isEmpty) {
      return null;
    }
    final atualIndex = itens.indexWhere((i) => i.contagemId == atualContagemId);
    if (atualIndex == -1) {
      return itens.first.contagemId;
    }

    for (var i = atualIndex + 1; i < itens.length; i++) {
      if (!itens[i].foiContado) {
        return itens[i].contagemId;
      }
    }
    for (var i = 0; i < atualIndex; i++) {
      if (!itens[i].foiContado) {
        return itens[i].contagemId;
      }
    }

    final proximoIndex = (atualIndex + 1) < itens.length ? atualIndex + 1 : atualIndex;
    return itens[proximoIndex].contagemId;
  }
}
