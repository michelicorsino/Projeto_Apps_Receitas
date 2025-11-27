import 'package:flutter/material.dart';
import '../../services/servico_armazenamento.dart';
import '../../models/usuario.dart';

// Tela de Login/Cadastro. [cite_start]Uso de StatefulWidget. [cite: 32]
class TelaAutenticacao extends StatefulWidget { 
  const TelaAutenticacao({super.key});

  @override
  State<TelaAutenticacao> createState() => _EstadoTelaAutenticacao();
}

class _EstadoTelaAutenticacao extends State<TelaAutenticacao> {
  final _controladorNomeUsuario = TextEditingController(); 
  final _controladorSenha = TextEditingController(); 
  final ServicoArmazenamento _servicoArmazenamento = ServicoArmazenamento();
  bool _estaLogando = true; // Alterna entre Login e Cadastro

  @override
  void initState() {
    super.initState();
    _checarStatusLogin();
  }

  // Verifica se o usuário já está logado.
  Future<void> _checarStatusLogin() async {
    if (await _servicoArmazenamento.estaLogado()) {
      if (mounted) {
        // Redireciona para a tela inicial.
        Navigator.of(context).pushReplacementNamed('/inicio');
      }
    }
  }


  void _submeterFormulario() async {
      if (_controladorNomeUsuario.text.isEmpty || _controladorSenha.text.isEmpty) {
        _mostrarSnackbar('Preencha todos os campos!');
        return;
      }

      final usuario = Usuario(
        nomeUsuario: _controladorNomeUsuario.text,
        senha: _controladorSenha.text,
      );

      if (_estaLogando) {
        // 1. Busca o usuário na lista global de cadastros
        final usuarioSalvo = await _servicoArmazenamento.buscarUsuarioCadastrado(usuario.nomeUsuario); 
        
        if (usuarioSalvo != null && usuarioSalvo.senha == usuario.senha) {
          // 2. Se logou, salva o usuário salvo como o ATIVO (isso define a chave de favoritos)
          await _servicoArmazenamento.salvarUsuario(usuarioSalvo); 
          if (mounted) {
              Navigator.of(context).pushReplacementNamed('/inicio');
          }
        } else {
          _mostrarSnackbar('Usuário ou senha inválidos.');
        }
      } else {
        // Lógica de Cadastro (salva novo usuário na lista global e o define como ativo)
        await _servicoArmazenamento.salvarUsuario(usuario); 
        _mostrarSnackbar('Cadastro realizado! Entrando...');
        if (mounted) {
            Navigator.of(context).pushReplacementNamed('/inicio');
        }
      }
  }

  void _mostrarSnackbar(String mensagem) {
     ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensagem)),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_estaLogando ? 'Login' : 'Cadastro')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              TextField(
                controller: _controladorNomeUsuario,
                decoration: const InputDecoration(labelText: 'Nome de Usuário'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _controladorSenha,
                decoration: const InputDecoration(labelText: 'Senha'),
                obscureText: true,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submeterFormulario, 
                child: Text(_estaLogando ? 'Entrar' : 'Cadastrar'),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () {
                  // Alterna entre as telas de login e cadastro
                  setState(() {
                    _estaLogando = !_estaLogando;
                  });
                },
                child: Text(_estaLogando ? 'Não tem conta? Cadastre-se' : 'Já tem conta? Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}