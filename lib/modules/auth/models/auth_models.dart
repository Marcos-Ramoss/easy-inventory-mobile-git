import 'dart:convert';

class LoginRequest {
  const LoginRequest({
    required this.email,
    required this.senha,
  });

  final String email;
  final String senha;

  Map<String, dynamic> toJson() => {
        'email': email.trim(),
        'senha': senha,
      };
}

class UsuarioResumo {
  const UsuarioResumo({
    required this.id,
    required this.nome,
    required this.email,
    required this.perfil,
  });

  final String id;
  final String nome;
  final String email;
  final String perfil;

  factory UsuarioResumo.fromJson(Map<String, dynamic> json) {
    return UsuarioResumo(
      id: json['id']?.toString() ?? '',
      nome: json['nome']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      perfil: json['perfil']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nome': nome,
        'email': email,
        'perfil': perfil,
      };

  String toJsonString() => jsonEncode(toJson());

  factory UsuarioResumo.fromJsonString(String raw) {
    return UsuarioResumo.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}

class LoginResponse {
  const LoginResponse({
    required this.token,
    required this.tipo,
    required this.expiraEmMs,
    required this.usuario,
  });

  final String token;
  final String tipo;
  final int expiraEmMs;
  final UsuarioResumo usuario;

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: json['token']?.toString() ?? '',
      tipo: json['tipo']?.toString() ?? 'Bearer',
      expiraEmMs: (json['expiraEmMs'] as num?)?.toInt() ?? 0,
      usuario: UsuarioResumo.fromJson(
        (json['usuario'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }
}
