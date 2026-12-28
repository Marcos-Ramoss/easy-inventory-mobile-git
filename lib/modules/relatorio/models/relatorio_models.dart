class ConfiguracaoPdf {
  const ConfiguracaoPdf({
    required this.clienteId,
    required this.corPrimaria,
    required this.tituloRelatorio,
    required this.subtituloRelatorio,
    required this.textoRodape,
    required this.assinatura1Label,
    required this.assinatura2Label,
    required this.exibirDivergencias,
    required this.logoBase64,
  });

  final String clienteId;
  final String corPrimaria;
  final String tituloRelatorio;
  final String? subtituloRelatorio;
  final String? textoRodape;
  final String assinatura1Label;
  final String assinatura2Label;
  final bool exibirDivergencias;
  final String? logoBase64;

  factory ConfiguracaoPdf.fromJson(Map<String, dynamic> json) {
    return ConfiguracaoPdf(
      clienteId: json['clienteId']?.toString() ?? '',
      corPrimaria: json['corPrimaria']?.toString() ?? '#1E3A8A',
      tituloRelatorio:
          json['tituloRelatorio']?.toString() ?? 'Relatório de Inventário Físico',
      subtituloRelatorio: json['subtituloRelatorio']?.toString(),
      textoRodape: json['textoRodape']?.toString(),
      assinatura1Label:
          json['assinatura1Label']?.toString() ?? 'Gerente Responsável',
      assinatura2Label:
          json['assinatura2Label']?.toString() ?? 'Auditor / Conferente',
      exibirDivergencias: json['exibirDivergencias'] != false,
      logoBase64: json['logoBase64']?.toString(),
    );
  }

  Map<String, dynamic> toSalvarJson() => {
        'corPrimaria': corPrimaria,
        'tituloRelatorio': tituloRelatorio,
        'subtituloRelatorio': subtituloRelatorio,
        'textoRodape': textoRodape,
        'assinatura1Label': assinatura1Label,
        'assinatura2Label': assinatura2Label,
        'exibirDivergencias': exibirDivergencias,
        'logoBase64': logoBase64,
      };
}
