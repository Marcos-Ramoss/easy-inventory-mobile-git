class Pagina<T> {
  const Pagina({
    required this.itens,
    required this.totalElementos,
    required this.page,
    required this.size,
    required this.totalPaginas,
  });

  final List<T> itens;
  final int totalElementos;
  final int page;
  final int size;
  final int totalPaginas;

  factory Pagina.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) itemMapper,
  ) {
    final rawItens = json['itens'] as List<dynamic>? ?? const [];
    return Pagina(
      itens: rawItens
          .whereType<Map<String, dynamic>>()
          .map(itemMapper)
          .toList(),
      totalElementos: (json['totalElementos'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 0,
      size: (json['size'] as num?)?.toInt() ?? 10,
      totalPaginas: (json['totalPaginas'] as num?)?.toInt() ?? 0,
    );
  }
}
