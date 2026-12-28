class ClienteResumo {
  const ClienteResumo({
    required this.id,
    required this.nome,
    required this.cnpj,
    required this.status,
  });

  final String id;
  final String nome;
  final String? cnpj;
  final String status;

  factory ClienteResumo.fromJson(Map<String, dynamic> json) {
    return ClienteResumo(
      id: json['id']?.toString() ?? '',
      nome: json['nome']?.toString() ?? '',
      cnpj: json['cnpj']?.toString(),
      status: json['status']?.toString() ?? 'ATIVO',
    );
  }
}

class UsuarioClienteResumo {
  const UsuarioClienteResumo({
    required this.usuarioId,
    required this.nome,
    required this.cpf,
    required this.email,
    required this.perfil,
    required this.status,
  });

  final String usuarioId;
  final String nome;
  final String? cpf;
  final String email;
  final String perfil;
  final String status;

  bool get estaAtivo => status.toUpperCase() == 'ATIVO';

  factory UsuarioClienteResumo.fromJson(Map<String, dynamic> json) {
    return UsuarioClienteResumo(
      usuarioId: json['usuarioId']?.toString() ?? '',
      nome: json['nome']?.toString() ?? '',
      cpf: json['cpf']?.toString(),
      email: json['email']?.toString() ?? '',
      perfil: json['perfil']?.toString() ?? 'OPERADOR',
      status: json['status']?.toString() ?? 'ATIVO',
    );
  }
}
