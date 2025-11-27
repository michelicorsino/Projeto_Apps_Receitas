import 'package:flutter/material.dart';
import '../../services/servico_armazenamento.dart';
import '../../models/receita.dart';

// Tela de Favoritos. Uso de StatefulWidget para recarregar a lista.
class TelaFavoritos extends StatefulWidget {
  const TelaFavoritos({super.key});

  @override
  State<TelaFavoritos> createState() => _EstadoTelaFavoritos();
}

class _EstadoTelaFavoritos extends State<TelaFavoritos> {
  Future<List<Receita>>? _futuroFavoritos;
  final ServicoArmazenamento _servicoArmazenamento = ServicoArmazenamento();

  @override
  void initState() {
    super.initState();
    // Inicia o carregamento da lista de favoritos.
    _carregarFavoritos();
  }

  // Carrega a lista de receitas favoritas do SharedPreferences.
  void _carregarFavoritos() {
    // Prova de Persistência: Os dados devem permanecer após um refresh (F5).
    _futuroFavoritos = _servicoArmazenamento.carregarFavoritos();
  }

  // Remove uma receita específica dos favoritos.
  void _removerFavorito(Receita receitaParaRemover, List<Receita> listaAtual) async {
    // Simulação de CRUD (Delete)
    listaAtual.removeWhere((r) => r.idReceita == receitaParaRemover.idReceita);
    
    // Salva a lista atualizada.
    await _servicoArmazenamento.salvarFavoritos(listaAtual);
    
    // Recarrega o estado para atualizar a interface.
    setState(() {
      _carregarFavoritos();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${receitaParaRemover.nomeReceita} removida.'), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Receitas Favoritas')),
      body: FutureBuilder<List<Receita>>(
        future: _futuroFavoritos,
        builder: (context, snapshot) {
          // Gerenciando estados (loading, error, data).
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erro ao carregar favoritos: ${snapshot.error}'));
          }
          
          final favoritos = snapshot.data!;
          if (favoritos.isEmpty) {
            return const Center(child: Text('Você não tem receitas favoritas salvas.'));
          }

          // Exibe uma coleção de dados (lista) usando ListView.builder.
          return ListView.builder(
            itemCount: favoritos.length,
            itemBuilder: (ctx, i) {
              final receita = favoritos[i];
              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: NetworkImage(receita.thumbReceita),
                ),
                title: Text(receita.nomeReceita),
                trailing: IconButton( // Uso de ícones (IconButton) para exclusão.
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _removerFavorito(receita, favoritos), // Evento onPressed.
                ),
                onTap: () {
                  // Navegação e passagem de dados.
                  Navigator.of(context).pushNamed('/detalhe', arguments: receita);
                },
              );
            },
          );
        },
      ),
    );
  }
}