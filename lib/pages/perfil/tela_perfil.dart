// lib/telas/perfil/tela_perfil.dart

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // Necessário para Uint8List
import 'dart:convert'; // Necessário para conversão Base64
import 'package:image_picker/image_picker.dart'; // Pacote para selecionar imagem
import '../../services/servico_armazenamento.dart';
import '../../models/usuario.dart';

class TelaPerfil extends StatefulWidget {
  const TelaPerfil({super.key});

  @override
  State<TelaPerfil> createState() => _EstadoTelaPerfil();
}

class _EstadoTelaPerfil extends State<TelaPerfil> {
  Usuario? _usuarioAtual;
  final _controladorNomeUsuario = TextEditingController();
  final _controladorSenha = TextEditingController();
  final ServicoArmazenamento _servicoArmazenamento = ServicoArmazenamento();
  bool _estaEditando = false;
  Uint8List? _fotoBytes; // Variável para manter a foto em memória

  @override
  void initState() {
    super.initState();
    _carregarUsuario();
  }

  // Carrega os dados do usuário e converte a foto Base64 para exibição.
  void _carregarUsuario() async {
    final usuario = await _servicoArmazenamento.carregarUsuarioAtivo();
    if (usuario != null) {
      // Converte a string Base64 de volta para bytes (Uint8List)
      Uint8List? bytes;
      if (usuario.fotoBase64 != null) {
        bytes = base64Decode(usuario.fotoBase64!);
      }
      
      setState(() {
        _usuarioAtual = usuario;
        _controladorNomeUsuario.text = usuario.nomeUsuario;
        _controladorSenha.text = usuario.senha;
        _fotoBytes = bytes; // Define os bytes para o widget Image.memory
      });
    }
  }

  void _alternarEdicao() {
    setState(() {
      _estaEditando = !_estaEditando;
    });
  }

  // Novo método: Seleciona e converte a foto para Base64 (CRUD - Create/Update).
  Future<void> _selecionarEConverterFoto() async {
    if (!_estaEditando) return; 

    final picker = ImagePicker();
    // Usa ImageSource.gallery, que funciona na Web.
    final XFile? imagem = await picker.pickImage(source: ImageSource.gallery);

    if (imagem != null) {
      // Lê o arquivo como bytes.
      final bytes = await imagem.readAsBytes();
      
      setState(() {
        _fotoBytes = bytes;
      });
      
      // Converte os bytes para Base64 e salva no modelo (para persistência).
      _usuarioAtual?.fotoBase64 = base64Encode(bytes);
    }
  }
  
  // Novo método: Remove a foto do perfil (CRUD - Delete da foto).
  void _deletarFoto() {
    if (_usuarioAtual == null) return;
    
    setState(() {
      _fotoBytes = null;
    });
    // Remove a string Base64 do modelo
    _usuarioAtual!.fotoBase64 = null;
    _salvarAlteracoes(mostrarSnackbar: true, manterEdicao: true); // Salva a alteração
  }

  // Salva as alterações, incluindo a foto Base64.
  void _salvarAlteracoes({bool mostrarSnackbar = true, bool manterEdicao = false}) async {
    if (_usuarioAtual == null) return;

    // Atualiza dados do formulário
    _usuarioAtual!.nomeUsuario = _controladorNomeUsuario.text;
    _usuarioAtual!.senha = _controladorSenha.text;
    
    // Simulação de CRUD (Update/PUT).
    await _servicoArmazenamento.atualizarUsuario(_usuarioAtual!);
    
    if (!manterEdicao) {
       _alternarEdicao();
    }
   
    if (mostrarSnackbar) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Perfil atualizado com sucesso!')),
        );
    }
  }

  // lib/telas/perfil/tela_perfil.dart

  void _deletarConta() async {
      if (_usuarioAtual == null) return;
      
      // Simulação de CRUD (Delete do perfil).
      // Passa o nome para remover da lista global de usuários.
      await _servicoArmazenamento.deletarUsuario(_usuarioAtual!.nomeUsuario); 
      
      // Volta para a tela de Login/Cadastro.
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/autenticacao', (route) => false);
      }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meu Perfil'),
        actions: [
          IconButton(
            icon: Icon(_estaEditando ? Icons.save : Icons.edit),
            // Chama _salvarAlteracoes() ao clicar em Salvar
            onPressed: _estaEditando ? () => _salvarAlteracoes() : _alternarEdicao,
          ),
        ],
      ),
      body: _usuarioAtual == null
          ? const Center(child: Text('Carregando dados do perfil...'))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView( 
                child: Column(
                  children: <Widget>[
                    Center(
                      child: Stack( // Uso de Stack para sobrepor botões na foto
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.grey,
                            // Exibe a imagem salva usando MemoryImage com os bytes.
                            backgroundImage: _fotoBytes != null 
                                ? MemoryImage(_fotoBytes!) 
                                : null,
                            child: _fotoBytes == null && !_estaEditando
                                ? const Icon(Icons.person, size: 50, color: Colors.white)
                                : null,
                          ),
                          // Botão para adicionar/trocar foto (CRUD - Create/Update)
                          if (_estaEditando)
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: InkWell(
                                onTap: _selecionarEConverterFoto,
                                child: const CircleAvatar(
                                  radius: 18,
                                  backgroundColor: Colors.deepOrange,
                                  child: Icon(Icons.camera_alt, size: 18, color: Colors.white),
                                ),
                              ),
                            ),
                          // Botão para deletar foto (CRUD - Delete da foto)
                          if (_estaEditando && _fotoBytes != null)
                            Positioned(
                              top: 0,
                              right: 0,
                              child: InkWell(
                                onTap: _deletarFoto,
                                child: const CircleAvatar(
                                  radius: 12,
                                  backgroundColor: Colors.red,
                                  child: Icon(Icons.close, size: 12, color: Colors.white),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    // Campos de texto
                    TextField(
                      controller: _controladorNomeUsuario,
                      decoration: const InputDecoration(labelText: 'Nome de Usuário'),
                      enabled: _estaEditando,
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _controladorSenha,
                      decoration: const InputDecoration(labelText: 'Senha'),
                      obscureText: true,
                      enabled: _estaEditando,
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.delete_forever),
                      label: const Text('Excluir Conta'),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      onPressed: _deletarConta,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}