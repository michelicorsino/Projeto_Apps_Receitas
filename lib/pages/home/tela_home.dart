import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // Para Uint8List
import 'dart:convert'; // Para base64Decode

import '../../services/servico_api.dart';
import '../../models/receita.dart';
import '../../componentes/gaveta_app.dart';
import '../../componentes/cartao_receita.dart';
import '../../services/servico_armazenamento.dart';

// A tela é Stateful para carregar o nome e a foto do usuário.
class TelaInicio extends StatefulWidget {
  const TelaInicio({super.key});

  @override
  State<TelaInicio> createState() => _EstadoTelaInicio();
}

class _EstadoTelaInicio extends State<TelaInicio> {
  String _primeiroNome = 'Visitante';
  Uint8List? _fotoBytes; // Variável para armazenar os bytes da foto
  final ServicoArmazenamento _servicoArmazenamento = ServicoArmazenamento();

  @override
  void initState() {
    super.initState();
    _carregarNomeUsuario();
  }

  // Carrega o usuário, extrai o primeiro nome e converte a foto Base64.
  void _carregarNomeUsuario() async {
    final usuario = await _servicoArmazenamento.carregarUsuarioAtivo();
    if (usuario != null) {
      final nomeCompleto = usuario.nomeUsuario;
      final partesNome = nomeCompleto.split(' ');
      
      Uint8List? bytes;
      // Se houver foto Base64 salva, converte para bytes.
      if (usuario.fotoBase64 != null) {
        bytes = base64Decode(usuario.fotoBase64!);
      }

      setState(() {
        _primeiroNome = partesNome.isNotEmpty ? partesNome.first : nomeCompleto;
        _fotoBytes = bytes; // Armazena os bytes da foto para exibição
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Uso de Row na propriedade title para alinhar a foto e o texto.
        title: Row(
          mainAxisSize: MainAxisSize.min, // Ocupa apenas o espaço necessário
          children: [
            // 1. Exibir a foto do perfil (CircleAvatar)
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.white,
              // Usa a foto se _fotoBytes existir, senão usa um ícone padrão.
              backgroundImage: _fotoBytes != null 
                  ? MemoryImage(_fotoBytes!) 
                  : null,
              child: _fotoBytes == null
                  ? const Icon(Icons.person, size: 20, color: Colors.deepOrange)
                  : null,
            ),
            const SizedBox(width: 8),
            // 2. Exibir o texto de saudação.
            Text('Olá, $_primeiroNome!'),
          ],
        ),
        // O restante dos elementos da AppBar (como o Drawer)
      ), 
      drawer: const GavetaApp(), 
      body: FutureBuilder<List<Receita>>( 
        future: ServicoApi().buscarReceitasPorPrimeiraLetra('b'),
        builder: (context, snapshot) {
          // ... (o restante da lógica do FutureBuilder)
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erro ao carregar receitas: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Nenhuma receita encontrada.'));
          }

          final receitas = snapshot.data!;

          return GridView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: receitas.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 3 / 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (ctx, i) {
              return CartaoReceita(receita: receitas[i]); 
            },
          );
        },
      ),
    );
  }
}