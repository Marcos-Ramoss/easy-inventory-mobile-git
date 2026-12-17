import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../models/contagem_models.dart';
import '../services/contagem_service.dart';

class ResultadoAcao {
  const ResultadoAcao({
    required this.sucesso,
    this.mensagem,
    this.titulo,
  });

  final bool sucesso;
  final String? titulo;
  final String? mensagem;
}

class ContagemController extends ChangeNotifier {
  ContagemController(this._service);

  final ContagemService _service;

  List<MinhaContagem> _minhasContagens = const [];
  List<ItemContagemCega> _itens = const [];
  String? _rodadaSelecionadaId;
  String? _itemSelecionadoId;

  bool _carregandoLista = true;
  bool _carregandoItens = false;
  bool _salvando = false;
  bool _finalizando = false;

  List<MinhaContagem> get minhasContagens => _minhasContagens;
  List<ItemContagemCega> get itens => _itens;
  String? get rodadaSelecionadaId => _rodadaSelecionadaId;
  String? get itemSelecionadoId => _itemSelecionadoId;
  bool get carregandoLista => _carregandoLista;
  bool get carregandoItens => _carregandoItens;
  bool get salvando => _salvando;
  bool get finalizando => _finalizando;

  MinhaContagem? get rodadaSelecionada {
    for (final r in _minhasContagens) {
      if (r.rodadaId == _rodadaSelecionadaId) {
        return r;
      }
    }
    return null;
  }

  ItemContagemCega? get itemSelecionado {
    for (final item in _itens) {
      if (item.contagemId == _itemSelecionadoId) {
        return item;
      }
    }
    return null;
  }

  int get totalContados => _itens.where((i) => i.foiContado).length;

  bool get todosContados =>
      _itens.isNotEmpty && _itens.every((i) => i.foiContado);

  String get progressoTexto => '$totalContados/${_itens.length} registrados';

  Future<ResultadoAcao> carregarMinhasContagens({bool preservarSelecao = false}) async {
    _carregandoLista = true;
    notifyListeners();

    try {
      _minhasContagens = await _service.listarMinhasContagens();
      _carregandoLista = false;

      if (_minhasContagens.isEmpty) {
        _rodadaSelecionadaId = null;
        _itens = const [];
        _itemSelecionadoId = null;
        notifyListeners();
        return const ResultadoAcao(sucesso: true);
      }

      final selecaoValida = preservarSelecao &&
          _rodadaSelecionadaId != null &&
          _minhasContagens.any((c) => c.rodadaId == _rodadaSelecionadaId);

      if (!selecaoValida) {
        final inicial = _service.selecionarRodadaInicial(_minhasContagens);
        _rodadaSelecionadaId = inicial?.rodadaId;
      }

      notifyListeners();
      if (_rodadaSelecionadaId != null) {
        return await carregarItens(_rodadaSelecionadaId!);
      }
      return const ResultadoAcao(sucesso: true);
    } on ApiException catch (e) {
      _carregandoLista = false;
      notifyListeners();
      return ResultadoAcao(sucesso: false, titulo: 'Erro', mensagem: e.message);
    } catch (_) {
      _carregandoLista = false;
      notifyListeners();
      return const ResultadoAcao(
        sucesso: false,
        titulo: 'Erro',
        mensagem: 'Não foi possível carregar suas contagens.',
      );
    }
  }

  Future<ResultadoAcao> selecionarRodada(String rodadaId) async {
    if (_rodadaSelecionadaId == rodadaId) {
      return const ResultadoAcao(sucesso: true);
    }
    _rodadaSelecionadaId = rodadaId;
    _itemSelecionadoId = null;
    notifyListeners();
    return carregarItens(rodadaId);
  }

  Future<ResultadoAcao> carregarItens(String rodadaId) async {
    _carregandoItens = true;
    notifyListeners();

    try {
      _itens = await _service.listarItensCegos(rodadaId);
      _carregandoItens = false;

      if (_itens.isNotEmpty) {
        final proximoPendente = _itens.where((i) => !i.foiContado).firstOrNull;
        _itemSelecionadoId = (proximoPendente ?? _itens.first).contagemId;
      } else {
        _itemSelecionadoId = null;
      }

      notifyListeners();
      return const ResultadoAcao(sucesso: true);
    } on ApiException catch (e) {
      _carregandoItens = false;
      notifyListeners();
      return ResultadoAcao(sucesso: false, titulo: 'Erro', mensagem: e.message);
    } catch (_) {
      _carregandoItens = false;
      notifyListeners();
      return const ResultadoAcao(
        sucesso: false,
        titulo: 'Erro',
        mensagem: 'Não foi possível carregar os itens da rodada.',
      );
    }
  }

  void selecionarItem(ItemContagemCega item) {
    _itemSelecionadoId = item.contagemId;
    notifyListeners();
  }

  Future<ResultadoAcao> processarCodigoLido(
    String codigo, {
    required String origem,
  }) async {
    final rodadaId = _rodadaSelecionadaId;
    if (rodadaId == null) {
      return const ResultadoAcao(
        sucesso: false,
        titulo: 'Atenção',
        mensagem: 'Nenhuma rodada selecionada.',
      );
    }

    final encontrado = _service.buscarItemPorCodigo(_itens, codigo);
    if (encontrado == null) {
      return ResultadoAcao(
        sucesso: false,
        titulo: 'Código não encontrado',
        mensagem: 'Código "${codigo.trim()}" não pertence à sua lista nesta rodada.',
      );
    }

    _itemSelecionadoId = encontrado.contagemId;
    _salvando = true;
    notifyListeners();

    try {
      final resp = await _service.incrementarPorCodigo(
        rodadaId: rodadaId,
        contagemId: encontrado.contagemId,
        origem: origem,
      );

      _itens = _itens
          .map(
            (i) => i.contagemId == encontrado.contagemId
                ? i.copyWith(
                    quantidade: resp.quantidadeNova,
                    status: resp.statusItem,
                  )
                : i,
          )
          .toList();

      _atualizarResumoContadosRodada(rodadaId);
      _salvando = false;
      notifyListeners();

      return ResultadoAcao(
        sucesso: true,
        titulo: 'Registrado',
        mensagem: '${encontrado.nome}: ${resp.quantidadeNova} ${encontrado.unidadeExibicao}',
      );
    } on ApiException catch (e) {
      _salvando = false;
      notifyListeners();
      return ResultadoAcao(sucesso: false, titulo: 'Erro', mensagem: e.message);
    } catch (_) {
      _salvando = false;
      notifyListeners();
      return const ResultadoAcao(
        sucesso: false,
        titulo: 'Erro',
        mensagem: 'Não foi possível registrar a leitura do código.',
      );
    }
  }

  Future<ResultadoAcao> definirQuantidade(
    ItemContagemCega item,
    int quantidade,
  ) async {
    final rodadaId = _rodadaSelecionadaId;
    if (rodadaId == null || quantidade < 0) {
      return const ResultadoAcao(
        sucesso: false,
        titulo: 'Quantidade inválida',
        mensagem: 'Informe um número inteiro maior ou igual a zero.',
      );
    }

    _salvando = true;
    notifyListeners();

    try {
      final resp = await _service.definirQuantidade(
        rodadaId: rodadaId,
        contagemId: item.contagemId,
        quantidade: quantidade,
      );

      _itens = _itens
          .map(
            (i) => i.contagemId == item.contagemId
                ? i.copyWith(
                    quantidade: resp.quantidadeNova,
                    status: resp.statusItem,
                  )
                : i,
          )
          .toList();

      _atualizarResumoContadosRodada(rodadaId);
      _itemSelecionadoId = _service.buscarProximoItemId(_itens, item.contagemId);
      _salvando = false;
      notifyListeners();

      return ResultadoAcao(
        sucesso: true,
        titulo: 'Quantidade registrada',
        mensagem: '${item.nome}: ${resp.quantidadeNova} ${item.unidadeExibicao}',
      );
    } on ApiException catch (e) {
      _salvando = false;
      notifyListeners();
      return ResultadoAcao(sucesso: false, titulo: 'Erro ao salvar', mensagem: e.message);
    } catch (_) {
      _salvando = false;
      notifyListeners();
      return const ResultadoAcao(
        sucesso: false,
        titulo: 'Erro ao salvar',
        mensagem: 'Não foi possível registrar a contagem.',
      );
    }
  }

  Future<ResultadoAcao> finalizarMinhaContagem() async {
    final rodadaId = _rodadaSelecionadaId;
    if (rodadaId == null || !todosContados) {
      return const ResultadoAcao(
        sucesso: false,
        titulo: 'Atenção',
        mensagem: 'Conte todos os itens antes de finalizar.',
      );
    }

    _finalizando = true;
    notifyListeners();

    try {
      final atualizada = await _service.finalizarOperador(rodadaId);
      _minhasContagens = _minhasContagens
          .map((r) => r.rodadaId == rodadaId ? atualizada : r)
          .toList();
      _finalizando = false;
      notifyListeners();
      return const ResultadoAcao(
        sucesso: true,
        titulo: 'Contagem finalizada',
        mensagem: 'Todos os itens desta rodada foram enviados.',
      );
    } on ApiException catch (e) {
      _finalizando = false;
      notifyListeners();
      return ResultadoAcao(sucesso: false, titulo: 'Erro ao finalizar', mensagem: e.message);
    } catch (_) {
      _finalizando = false;
      notifyListeners();
      return const ResultadoAcao(
        sucesso: false,
        titulo: 'Erro ao finalizar',
        mensagem: 'Não foi possível finalizar sua contagem.',
      );
    }
  }

  void _atualizarResumoContadosRodada(String rodadaId) {
    final contados = totalContados;
    _minhasContagens = _minhasContagens
        .map(
          (r) => r.rodadaId == rodadaId
              ? r.copyWith(itensContados: contados)
              : r,
        )
        .toList();
  }
}
