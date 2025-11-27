import 'package:flutter/material.dart';
import '../../models/receita.dart';
import '../../services/servico_armazenamento.dart';

// Tela para exibir os detalhes de uma Receita.
// Uso de StatefulWidget para gerenciar o estado do botão Favoritar.
class TelaDetalheReceita extends StatefulWidget {
  const TelaDetalheReceita({super.key});

  @override
  State<TelaDetalheReceita> createState() => _EstadoTelaDetalheReceita();
}

class _EstadoTelaDetalheReceita extends State<TelaDetalheReceita> {
  final ServicoArmazenamento _servicoArmazenamento = ServicoArmazenamento();
  bool _estaFavoritada = false;
  Receita? _receita;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Recupera a Receita passada como argumento na navegação.
    // (Passagem de dados entre telas via arguments)
    final receita = ModalRoute.of(context)?.settings.arguments as Receita?;
    if (receita != null) {
      _receita = receita;
      _checarStatusFavorito();
    }
  }

  // Verifica se a receita atual já está na lista de favoritos.
  void _checarStatusFavorito() async {
    final favoritos = await _servicoArmazenamento.carregarFavoritos();
    setState(() {
      _estaFavoritada = favoritos.any((r) => r.idReceita == _receita!.idReceita);
    });
  }

  // Adiciona ou remove a receita da lista de favoritos (Persistência Complexa).
  void _alternarFavorito() async {
    if (_receita == null) return;

    final favoritos = await _servicoArmazenamento.carregarFavoritos();
    
    if (_estaFavoritada) {
      // Remover: Simulado de CRUD (Delete) na lista local.
      favoritos.removeWhere((r) => r.idReceita == _receita!.idReceita);
      _mostrarSnackbar('Receita removida dos favoritos.', Colors.red);
    } else {
      // Adicionar: Simulado de CRUD (Create) na lista local.
      favoritos.add(_receita!);
      _mostrarSnackbar('Receita adicionada aos favoritos!', Colors.green);
    }

    // Salva a lista atualizada no SharedPreferences (jsonEncode/jsonDecode).
    await _servicoArmazenamento.salvarFavoritos(favoritos);

    setState(() {
      _estaFavoritada = !_estaFavoritada;
    });
  }
  
  void _mostrarSnackbar(String mensagem, Color cor) {
     ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensagem), backgroundColor: cor),
      );
  }

  @override
  Widget build(BuildContext context) {
    if (_receita == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalhe da Receita')),
        body: const Center(child: Text('Receita não encontrada.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_receita!.nomeReceita),
        actions: [
          // Uso de ícones (IconButton) e eventos (onPressed).
          IconButton(
            icon: Icon(
              _estaFavoritada ? Icons.favorite : Icons.favorite_border,
              color: Colors.red,
            ),
            onPressed: _alternarFavorito,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column( // Uso de Column.
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Image.network(_receita!.thumbReceita, fit: BoxFit.cover, height: 250, width: double.infinity),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                _receita!.nomeReceita,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'Esta é uma descrição detalhada simulada para a receita. No projeto completo, você faria outra chamada à API para obter os ingredientes e as instruções.',
                style: TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}