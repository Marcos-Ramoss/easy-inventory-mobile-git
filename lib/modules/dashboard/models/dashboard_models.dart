class ItemDashboardResumo {
  const ItemDashboardResumo({
    required this.inventarioId,
    required this.inventarioDescricao,
    required this.nome,
    required this.endereco,
    required this.status,
  });

  final String inventarioId;
  final String inventarioDescricao;
  final String nome;
  final String? endereco;
  final String status;

  factory ItemDashboardResumo.fromJson(Map<String, dynamic> json) {
    return ItemDashboardResumo(
      inventarioId: json['inventarioId']?.toString() ?? '',
      inventarioDescricao: json['inventarioDescricao']?.toString() ?? '',
      nome: json['nome']?.toString() ?? '',
      endereco: json['endereco']?.toString(),
      status: json['status']?.toString() ?? '',
    );
  }
}

class DashboardResumo {
  const DashboardResumo({
    required this.clienteId,
    required this.inventariosAtivos,
    required this.inventariosFinalizados,
    required this.totalItensPrevistos,
    required this.itensValidados,
    required this.itensPendentes,
    required this.totalFaltas,
    required this.totalSobras,
    required this.progressoPercentual,
    required this.acuracidadePercentual,
    required this.itensRecentes,
  });

  final String clienteId;
  final int inventariosAtivos;
  final int inventariosFinalizados;
  final int totalItensPrevistos;
  final int itensValidados;
  final int itensPendentes;
  final int totalFaltas;
  final int totalSobras;
  final double progressoPercentual;
  final double acuracidadePercentual;
  final List<ItemDashboardResumo> itensRecentes;

  factory DashboardResumo.fromJson(Map<String, dynamic> json) {
    final rawItens = json['itensRecentes'] as List<dynamic>? ?? const [];
    return DashboardResumo(
      clienteId: json['clienteId']?.toString() ?? '',
      inventariosAtivos: (json['inventariosAtivos'] as num?)?.toInt() ?? 0,
      inventariosFinalizados:
          (json['inventariosFinalizados'] as num?)?.toInt() ?? 0,
      totalItensPrevistos: (json['totalItensPrevistos'] as num?)?.toInt() ?? 0,
      itensValidados: (json['itensValidados'] as num?)?.toInt() ?? 0,
      itensPendentes: (json['itensPendentes'] as num?)?.toInt() ?? 0,
      totalFaltas: (json['totalFaltas'] as num?)?.toInt() ?? 0,
      totalSobras: (json['totalSobras'] as num?)?.toInt() ?? 0,
      progressoPercentual:
          (json['progressoPercentual'] as num?)?.toDouble() ?? 0,
      acuracidadePercentual:
          (json['acuracidadePercentual'] as num?)?.toDouble() ?? 0,
      itensRecentes: rawItens
          .whereType<Map<String, dynamic>>()
          .map(ItemDashboardResumo.fromJson)
          .toList(),
    );
  }
}
