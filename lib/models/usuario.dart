// lib/modelos/usuario.dart

class Usuario {
  String nomeUsuario;
  String senha;
  // Alterado para armazenar a foto como String Base64 para persistência na Web/SharedPreferences.
  String? fotoBase64; 

  Usuario({required this.nomeUsuario, required this.senha, this.fotoBase64});

  // Converte o objeto Usuário para JSON (Map).
  Map<String, dynamic> toJson() => {
        'nomeUsuario': nomeUsuario,
        'senha': senha,
        'fotoBase64': fotoBase64, // Campo atualizado
      };

  // Cria um objeto Usuário a partir de um JSON (Map).
  factory Usuario.fromJson(Map<String, dynamic> json) => Usuario(
        nomeUsuario: json['nomeUsuario'],
        senha: json['senha'],
        fotoBase64: json['fotoBase64'], // Campo atualizado
      );
}