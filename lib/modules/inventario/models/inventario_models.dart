class InventarioResumo {
  const InventarioResumo({
    required this.id,
    required this.clienteId,
    required this.descricao,
    required this.data,
    required this.status,
    required this.totalItens,
  });

  final String id;
  final String clienteId;
  final String descricao;
  final String data;
  final String status;
  final int totalItens;

  factory InventarioResumo.fromJson(Map<String, dynamic> json) {
    return InventarioResumo(
      id: json['id']?.toString() ?? '',
      clienteId: json['clienteId']?.toString() ?? '',
      descricao: json['descricao']?.toString() ?? '',
      data: json['data']?.toString() ?? '',
      status: json['status']?.toString() ?? 'ABERTO',
      totalItens: (json['totalItens'] as num?)?.toInt() ?? 0,
    );
  }
}

class InventarioItemResumo {
  const InventarioItemResumo({
    required this.id,
    required this.codigo,
    required this.nome,
    required this.quantidadeSistema,
    required this.unidadeMedida,
    required this.endereco,
    required this.linha,
    required this.status,
  });

  final String id;
  final String codigo;
  final String nome;
  final int quantidadeSistema;
  final String? unidadeMedida;
  final String? endereco;
  final int linha;
  final String status;

  factory InventarioItemResumo.fromJson(Map<String, dynamic> json) {
    return InventarioItemResumo(
      id: json['id']?.toString() ?? '',
      codigo: json['codigo']?.toString() ?? '',
      nome: json['nome']?.toString() ?? '',
      quantidadeSistema: (json['quantidadeSistema'] as num?)?.toInt() ?? 0,
      unidadeMedida: json['unidadeMedida']?.toString(),
      endereco: json['endereco']?.toString(),
      linha: (json['linha'] as num?)?.toInt() ?? 0,
      status: json['status']?.toString() ?? '',
    );
  }
}

class InventarioDetalhe {
  const InventarioDetalhe({
    required this.resumo,
    required this.itens,
  });

  final InventarioResumo resumo;
  final List<InventarioItemResumo> itens;

  factory InventarioDetalhe.fromJson(Map<String, dynamic> json) {
    final rawItens = json['itens'] as List<dynamic>? ?? const [];
    return InventarioDetalhe(
      resumo: InventarioResumo.fromJson(
        (json['resumo'] as Map<String, dynamic>?) ?? const {},
      ),
      itens: rawItens
          .whereType<Map<String, dynamic>>()
          .map(InventarioItemResumo.fromJson)
          .toList(),
    );
  }
}

class RodadaResumo {
  const RodadaResumo({
    required this.rodadaId,
    required this.inventarioId,
    required this.numeroContagem,
    required this.fechada,
    required this.totalItens,
    required this.itensContados,
    required this.itensAtribuidos,
  });

  final String rodadaId;
  final String inventarioId;
  final int numeroContagem;
  final bool fechada;
  final int totalItens;
  final int itensContados;
  final int itensAtribuidos;

  factory RodadaResumo.fromJson(Map<String, dynamic> json) {
    return RodadaResumo(
      rodadaId: json['rodadaId']?.toString() ?? '',
      inventarioId: json['inventarioId']?.toString() ?? '',
      numeroContagem: (json['numeroContagem'] as num?)?.toInt() ?? 1,
      fechada: json['fechada'] == true,
      totalItens: (json['totalItens'] as num?)?.toInt() ?? 0,
      itensContados: (json['itensContados'] as num?)?.toInt() ?? 0,
      itensAtribuidos: (json['itensAtribuidos'] as num?)?.toInt() ?? 0,
    );
  }
}

class DivergenciaItem {
  const DivergenciaItem({
    required this.itemId,
    required this.codigo,
    required this.nome,
    required this.unidadeMedida,
    required this.endereco,
    required this.quantidadeSistema,
    required this.contagem1,
    required this.operador1,
    required this.contagem2,
    required this.operador2,
    required this.contagem3,
    required this.operador3,
    required this.quantidadeValidada,
    required this.diferenca,
    required this.status,
  });

  final String itemId;
  final String codigo;
  final String nome;
  final String? unidadeMedida;
  final String? endereco;
  final int quantidadeSistema;
  final int? contagem1;
  final String? operador1;
  final int? contagem2;
  final String? operador2;
  final int? contagem3;
  final String? operador3;
  final int? quantidadeValidada;
  final int? diferenca;
  final String status;

  String get unidadeExibicao =>
      (unidadeMedida == null || unidadeMedida!.trim().isEmpty)
          ? 'un.'
          : unidadeMedida!.trim();

  factory DivergenciaItem.fromJson(Map<String, dynamic> json) {
    return DivergenciaItem(
      itemId: json['itemId']?.toString() ?? '',
      codigo: json['codigo']?.toString() ?? '',
      nome: json['nome']?.toString() ?? '',
      unidadeMedida: json['unidadeMedida']?.toString(),
      endereco: json['endereco']?.toString(),
      quantidadeSistema: (json['quantidadeSistema'] as num?)?.toInt() ?? 0,
      contagem1: (json['contagem1'] as num?)?.toInt(),
      operador1: json['operador1']?.toString(),
      contagem2: (json['contagem2'] as num?)?.toInt(),
      operador2: json['operador2']?.toString(),
      contagem3: (json['contagem3'] as num?)?.toInt(),
      operador3: json['operador3']?.toString(),
      quantidadeValidada: (json['quantidadeValidada'] as num?)?.toInt(),
      diferenca: (json['diferenca'] as num?)?.toInt(),
      status: json['status']?.toString() ?? '',
    );
  }
}

class DivergenciasPaginadas {
  const DivergenciasPaginadas({
    required this.itens,
    required this.totalElementos,
    required this.totalProdutos,
    required this.totalSemDivergencia,
    required this.totalComDivergencia,
    required this.operadores,
    required this.page,
    required this.size,
    required this.totalPaginas,
  });

  final List<DivergenciaItem> itens;
  final int totalElementos;
  final int totalProdutos;
  final int totalSemDivergencia;
  final int totalComDivergencia;
  final List<String> operadores;
  final int page;
  final int size;
  final int totalPaginas;

  factory DivergenciasPaginadas.fromJson(Map<String, dynamic> json) {
    final rawItens = json['itens'] as List<dynamic>? ?? const [];
    final rawOps = json['operadores'] as List<dynamic>? ?? const [];
    return DivergenciasPaginadas(
      itens: rawItens
          .whereType<Map<String, dynamic>>()
          .map(DivergenciaItem.fromJson)
          .toList(),
      totalElementos: (json['totalElementos'] as num?)?.toInt() ?? 0,
      totalProdutos: (json['totalProdutos'] as num?)?.toInt() ?? 0,
      totalSemDivergencia: (json['totalSemDivergencia'] as num?)?.toInt() ?? 0,
      totalComDivergencia: (json['totalComDivergencia'] as num?)?.toInt() ?? 0,
      operadores: rawOps.map((e) => e.toString()).toList(),
      page: (json['page'] as num?)?.toInt() ?? 0,
      size: (json['size'] as num?)?.toInt() ?? 15,
      totalPaginas: (json['totalPaginas'] as num?)?.toInt() ?? 0,
    );
  }
}

class HistoricoMovimentoItem {
  const HistoricoMovimentoItem({
    required this.id,
    required this.numeroContagem,
    required this.operadorNome,
    required this.tipoMovimento,
    required this.quantidadeAnterior,
    required this.quantidadeInformada,
    required this.quantidadeNova,
    required this.origem,
    required this.criadoEm,
  });

  final String id;
  final int numeroContagem;
  final String operadorNome;
  final String tipoMovimento;
  final int? quantidadeAnterior;
  final int quantidadeInformada;
  final int quantidadeNova;
  final String? origem;
  final String criadoEm;

  String get acaoAmigavel {
    switch (tipoMovimento) {
      case 'INCREMENTO':
        return 'Leitura (+1)';
      case 'AJUSTE':
        return 'Quantidade definida';
      case 'DECREMENTO':
        return 'Redução (-1)';
      case 'CONFIRMACAO_ZERO':
        return 'Confirmação zero';
      default:
        return tipoMovimento;
    }
  }

  String get origemAmigavel {
    switch (origem) {
      case 'CAMERA':
        return 'Câmera';
      case 'COLETOR':
        return 'Leitor BT/USB';
      case 'MANUAL':
        return 'Manual';
      default:
        return origem ?? '—';
    }
  }

  factory HistoricoMovimentoItem.fromJson(Map<String, dynamic> json) {
    return HistoricoMovimentoItem(
      id: json['id']?.toString() ?? '',
      numeroContagem: (json['numeroContagem'] as num?)?.toInt() ?? 1,
      operadorNome: json['operadorNome']?.toString() ?? 'Operador',
      tipoMovimento: json['tipoMovimento']?.toString() ?? '',
      quantidadeAnterior: (json['quantidadeAnterior'] as num?)?.toInt(),
      quantidadeInformada: (json['quantidadeInformada'] as num?)?.toInt() ?? 0,
      quantidadeNova: (json['quantidadeNova'] as num?)?.toInt() ?? 0,
      origem: json['origem']?.toString(),
      criadoEm: json['criadoEm']?.toString() ?? '',
    );
  }
}

class ImportacaoLinhaPreview {
  const ImportacaoLinhaPreview({
    required this.linha,
    required this.codigo,
    required this.nome,
    required this.endereco,
    required this.quantidadeSistema,
    required this.valida,
    required this.erro,
  });

  final int linha;
  final String codigo;
  final String nome;
  final String? endereco;
  final int? quantidadeSistema;
  final bool valida;
  final String? erro;

  factory ImportacaoLinhaPreview.fromJson(Map<String, dynamic> json) {
    return ImportacaoLinhaPreview(
      linha: (json['linha'] as num?)?.toInt() ?? 0,
      codigo: json['codigo']?.toString() ?? '',
      nome: json['nome']?.toString() ?? '',
      endereco: json['endereco']?.toString(),
      quantidadeSistema: (json['quantidadeSistema'] as num?)?.toInt(),
      valida: json['valida'] == true,
      erro: json['erro']?.toString(),
    );
  }
}

class ImportacaoPreview {
  const ImportacaoPreview({
    required this.totalLinhas,
    required this.linhasValidas,
    required this.linhasComErro,
    required this.linhas,
  });

  final int totalLinhas;
  final int linhasValidas;
  final int linhasComErro;
  final List<ImportacaoLinhaPreview> linhas;

  factory ImportacaoPreview.fromJson(Map<String, dynamic> json) {
    final rawLinhas = json['linhas'] as List<dynamic>? ?? const [];
    return ImportacaoPreview(
      totalLinhas: (json['totalLinhas'] as num?)?.toInt() ?? 0,
      linhasValidas: (json['linhasValidas'] as num?)?.toInt() ?? 0,
      linhasComErro: (json['linhasComErro'] as num?)?.toInt() ?? 0,
      linhas: rawLinhas
          .whereType<Map<String, dynamic>>()
          .map(ImportacaoLinhaPreview.fromJson)
          .toList(),
    );
  }
}
