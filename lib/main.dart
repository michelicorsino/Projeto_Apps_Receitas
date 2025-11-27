import 'package:flutter/material.dart';
import 'pages/autenticacao/tela_autenticacao.dart';
import 'pages/home/tela_home.dart';
import 'pages/favoritos/tela_favoritos.dart';
import 'pages/perfil/tela_perfil.dart';
import 'pages/detalhe/tela_detalhe_receita.dart';

void main() {
  // Garante que o Flutter Binding esteja inicializado antes de rodar o app.
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AplicativoReceitas());
}

class AplicativoReceitas extends StatelessWidget {
  const AplicativoReceitas({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App de Receitas',
      theme: ThemeData(primarySwatch: Colors.deepOrange),
      // Define a rota inicial como a tela de autenticação.
      initialRoute: '/autenticacao',
      // Uso de Rotas Nomeadas (MaterialApp.routes) [cite: 32]
      routes: {
        '/autenticacao': (context) => const TelaAutenticacao(),
        '/inicio': (context) => const TelaInicio(),
        '/favoritos': (context) => const TelaFavoritos(),
        '/perfil': (context) => const TelaPerfil(),
        // Rota para detalhes da receita, aceitando argumentos para passagem de dados. [cite: 32]
        '/detalhe': (context) => const TelaDetalheReceita(), 
      },
    );
  }
}