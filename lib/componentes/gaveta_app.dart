import 'package:flutter/material.dart';
import '../services/servico_armazenamento.dart';

// Menu lateral (Drawer) do aplicativo.
class GavetaApp extends StatelessWidget {
  const GavetaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: <Widget>[
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.deepOrange),
            child: Text('Menu do App', style: TextStyle(color: Colors.white)),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'), // Opção HOME
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushReplacementNamed('/inicio');
            },
          ),
          ListTile(
            leading: const Icon(Icons.favorite),
            title: const Text('Favoritos'), // Opção FAVORITOS
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushNamed('/favoritos');
            },
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Meu Perfil'), // Opção MEU PERFIL
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushNamed('/perfil');
            },
          ),
          
        const Divider(),
          ListTile(
            leading: const Icon(Icons.exit_to_app),
            title: const Text('Sair (Logout)'),
            onTap: () async {
              // 1. Chama o novo método 'logout()' que remove apenas a chave do usuário ativo.
              await ServicoArmazenamento().logout(); 
              
              // 2. Navega para a tela de autenticação ('/autenticacao')
              // e REMOVE todas as rotas anteriores da pilha (route) => false).
              // Isso garante que não haja mais telas de perfil ou home na memória.
              Navigator.of(context).pushNamedAndRemoveUntil('/autenticacao', (route) => false);
            },
          ),
        ],
      ),
    );
  }
}