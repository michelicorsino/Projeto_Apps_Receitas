//import 'dart:convert';

// Classe modelo (PODO) para representar uma Receita da API. [cite: 33]
class Receita {
  final String idReceita;
  final String nomeReceita;
  final String thumbReceita;

  Receita({
    required this.idReceita,
    required this.nomeReceita,
    required this.thumbReceita,
  });

  // Método fromJson para desserialização (conversão de Map<String, dynamic> para objeto Receita). [cite: 33]
  factory Receita.fromJson(Map<String, dynamic> json) {
    return Receita(
      idReceita: json['idMeal'] ?? '',
      nomeReceita: json['strMeal'] ?? '',
      thumbReceita: json['strMealThumb'] ?? '',
    );
  }

  // Método toJson para serialização (conversão de objeto Receita para Map<String, dynamic>).
  // Necessário para salvar a lista de favoritos no SharedPreferences via jsonEncode. [cite: 23, 33]
  Map<String, dynamic> toJson() {
    return {
      'idMeal': idReceita,
      'strMeal': nomeReceita,
      'strMealThumb': thumbReceita,
    };
  }
}