enum TipoMovimentoContagem {
  incremento('INCREMENTO'),
  decremento('DECREMENTO'),
  ajuste('AJUSTE'),
  confirmacaoZero('CONFIRMACAO_ZERO');

  const TipoMovimentoContagem(this.apiValue);
  final String apiValue;
}

class MinhaContagem {
  const MinhaContagem({
    required this.rodadaId,
    required this.inventarioId,
    required this.inventarioDescricao,
    required this.numeroContagem,
    required this.rodadaFechada,
    required this.minhaContagemFinalizada,
    required this.totalItens,
    required this.itensContados,
  });

  final String rodadaId;
  final String inventarioId;
  final String inventarioDescricao;
  final int numeroContagem;
  final bool rodadaFechada;
  final bool minhaContagemFinalizada;
  final int totalItens;
  final int itensContados;

  bool get estaEncerrada => minhaContagemFinalizada || rodadaFechada;

  factory MinhaContagem.fromJson(Map<String, dynamic> json) {
    return MinhaContagem(
      rodadaId: json['rodadaId']?.toString() ?? '',
      inventarioId: json['inventarioId']?.toString() ?? '',
      inventarioDescricao: json['inventarioDescricao']?.toString() ?? '',
      numeroContagem: (json['numeroContagem'] as num?)?.toInt() ?? 1,
      rodadaFechada: json['rodadaFechada'] == true,
      minhaContagemFinalizada: json['minhaContagemFinalizada'] == true,
      totalItens: (json['totalItens'] as num?)?.toInt() ?? 0,
      itensContados: (json['itensContados'] as num?)?.toInt() ?? 0,
    );
  }

  MinhaContagem copyWith({
    bool? rodadaFechada,
    bool? minhaContagemFinalizada,
    int? itensContados,
  }) {
    return MinhaContagem(
      rodadaId: rodadaId,
      inventarioId: inventarioId,
      inventarioDescricao: inventarioDescricao,
      numeroContagem: numeroContagem,
      rodadaFechada: rodadaFechada ?? this.rodadaFechada,
      minhaContagemFinalizada:
          minhaContagemFinalizada ?? this.minhaContagemFinalizada,
      totalItens: totalItens,
      itensContados: itensContados ?? this.itensContados,
    );
  }
}

class ItemContagemCega {
  const ItemContagemCega({
    required this.contagemId,
    required this.codigo,
    required this.nome,
    required this.unidadeMedida,
    required this.endereco,
    required this.quantidade,
    required this.status,
    required this.versao,
    this.disponivel = false,
  });

  final String contagemId;
  final String codigo;
  final String nome;
  final String? unidadeMedida;
  final String? endereco;
  final int? quantidade;
  final String status;
  final int versao;
  final bool disponivel;

  bool get foiContado => quantidade != null;

  String get unidadeExibicao =>
      (unidadeMedida == null || unidadeMedida!.trim().isEmpty)
          ? 'un'
          : unidadeMedida!.trim();

  factory ItemContagemCega.fromJson(Map<String, dynamic> json) {
    return ItemContagemCega(
      contagemId: json['contagemId']?.toString() ?? '',
      codigo: json['codigo']?.toString() ?? '',
      nome: json['nome']?.toString() ?? '',
      unidadeMedida: json['unidadeMedida']?.toString(),
      endereco: json['endereco']?.toString(),
      quantidade: (json['quantidade'] as num?)?.toInt(),
      status: json['status']?.toString() ?? '',
      versao: (json['versao'] as num?)?.toInt() ?? 0,
      disponivel: json['disponivel'] == true,
    );
  }

  ItemContagemCega copyWith({
    int? quantidade,
    String? status,
    bool? disponivel,
  }) {
    return ItemContagemCega(
      contagemId: contagemId,
      codigo: codigo,
      nome: nome,
      unidadeMedida: unidadeMedida,
      endereco: endereco,
      quantidade: quantidade ?? this.quantidade,
      status: status ?? this.status,
      versao: versao,
      disponivel: disponivel ?? this.disponivel,
    );
  }
}

class RegistrarMovimentoRequest {
  const RegistrarMovimentoRequest({
    required this.eventoClienteId,
    required this.contagemId,
    required this.tipo,
    required this.quantidadeDelta,
    this.observacao,
  });

  final String eventoClienteId;
  final String contagemId;
  final TipoMovimentoContagem tipo;
  final int quantidadeDelta;
  final String? observacao;

  Map<String, dynamic> toJson() => {
        'eventoClienteId': eventoClienteId,
        'contagemId': contagemId,
        'tipo': tipo.apiValue,
        'quantidadeDelta': quantidadeDelta,
        if (observacao != null && observacao!.trim().isNotEmpty)
          'observacao': observacao!.trim(),
      };
}

class MovimentoContagemResponse {
  const MovimentoContagemResponse({
    required this.contagemId,
    required this.eventoClienteId,
    required this.quantidadeAnterior,
    required this.quantidadeNova,
    required this.statusItem,
    required this.idempotenteRepetido,
  });

  final String contagemId;
  final String eventoClienteId;
  final int? quantidadeAnterior;
  final int quantidadeNova;
  final String statusItem;
  final bool idempotenteRepetido;

  factory MovimentoContagemResponse.fromJson(Map<String, dynamic> json) {
    return MovimentoContagemResponse(
      contagemId: json['contagemId']?.toString() ?? '',
      eventoClienteId: json['eventoClienteId']?.toString() ?? '',
      quantidadeAnterior: (json['quantidadeAnterior'] as num?)?.toInt(),
      quantidadeNova: (json['quantidadeNova'] as num?)?.toInt() ?? 0,
      statusItem: json['statusItem']?.toString() ?? '',
      idempotenteRepetido: json['idempotenteRepetido'] == true,
    );
  }
}
