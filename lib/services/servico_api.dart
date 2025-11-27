import 'dart:convert';
import 'package:http/http.dart' as http; 
import '../models/receita.dart';

// Serviço responsável por buscar dados da API TheMealDB.
class ServicoApi {
  static const String _urlBase = 'https://www.themealdb.com/api/json/v1/1/';

  // Retorna uma lista de objetos Receita.
  Future<List<Receita>> buscarReceitasPorPrimeiraLetra(String letra) async {
    final resposta = await http.get(Uri.parse('${_urlBase}search.php?f=$letra'));

    if (resposta.statusCode == 200) {
      // Decodifica a string JSON da resposta.
      final jsonResposta = jsonDecode(resposta.body);
      
      if (jsonResposta['meals'] != null) {
        return (jsonResposta['meals'] as List)
            .map((jsonReceita) => Receita.fromJson(jsonReceita))
            .toList();
      }
      return [];
    } else {
      // Lança uma exceção em caso de erro na requisição.
      throw Exception('Falha ao carregar as receitas: ${resposta.statusCode}');
    }
  }
}