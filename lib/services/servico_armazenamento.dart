import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart'; 
import '../models/receita.dart';
import '../models/usuario.dart';

// Serviço para gerenciar a persistência local com SharedPreferences.
class ServicoArmazenamento {
  // CHAVES NOVAS PARA MULTIPLOS PERFIS
  static const _chaveUsuarioLogado = 'usuarioLogadoAtivo'; // Armazena o NOME do usuário ativo
  static const _chaveUsuariosCadastrados = 'listaUsuariosCadastrados'; // Armazena a lista COMPLETA de todos os usuários
  static const _chaveBaseFavoritos = 'favoritos_de_'; // Chave dinâmica para favoritos

  // --- Funções de Sessão e CRUD de Usuário (Lista Global) ---

  // Salva ou atualiza o usuário na lista global e define como ativo.
  Future<void> salvarUsuario(Usuario novoUsuario) async {
    final prefs = await SharedPreferences.getInstance();
    
    // 1. Carrega todos os usuários existentes
    final String? jsonString = prefs.getString(_chaveUsuariosCadastrados);
    List<Usuario> usuarios = [];
    if (jsonString != null) {
      // jsonDecode da string para List<Usuario>
      usuarios = (jsonDecode(jsonString) as List)
          .map((json) => Usuario.fromJson(json))
          .toList();
    }
    
    // 2. Remove o usuário antigo (se já existir) e adiciona o novo/atualizado
    usuarios.removeWhere((u) => u.nomeUsuario == novoUsuario.nomeUsuario);
    usuarios.add(novoUsuario);
    
    // 3. Salva a lista completa de volta (Persistência Complexa)
    final novoJsonString = jsonEncode(usuarios.map((u) => u.toJson()).toList());
    await prefs.setString(_chaveUsuariosCadastrados, novoJsonString);
    
    // 4. Define este usuário como o ativo/logado (Persistência Simples)
    await prefs.setString(_chaveUsuarioLogado, novoUsuario.nomeUsuario);
  }

  // Carrega o usuário ativo/logado (para exibição na Home/Perfil)
  Future<Usuario?> carregarUsuarioAtivo() async {
    final prefs = await SharedPreferences.getInstance();
    final nomeUsuarioAtivo = prefs.getString(_chaveUsuarioLogado);
    if (nomeUsuarioAtivo == null) return null; // Ninguém logado

    // Carrega a lista completa de usuários cadastrados
    final String? jsonString = prefs.getString(_chaveUsuariosCadastrados);
    if (jsonString != null) {
      final List<Usuario> todosUsuarios = (jsonDecode(jsonString) as List)
          .map((json) => Usuario.fromJson(json))
          .toList();
          
      // Retorna apenas o usuário ativo
      try {
          return todosUsuarios.firstWhere(
            (u) => u.nomeUsuario == nomeUsuarioAtivo,
          );
      } catch (e) {
          return null; 
      }
    }
    return null;
  }
  
  // Função auxiliar para buscar um usuário específico (usada no login)
  Future<Usuario?> buscarUsuarioCadastrado(String nome) async {
      final prefs = await SharedPreferences.getInstance();
      final String? jsonString = prefs.getString(_chaveUsuariosCadastrados);
      
      if (jsonString != null) {
          final List<Usuario> todosUsuarios = (jsonDecode(jsonString) as List)
              .map((json) => Usuario.fromJson(json))
              .toList();
              
          try {
            return todosUsuarios.firstWhere((u) => u.nomeUsuario == nome);
          } catch (e) {
            return null;
          }
      }
      return null;
  }

  // Atualiza (Simulado CRUD: PUT)
  Future<void> atualizarUsuario(Usuario usuario) => salvarUsuario(usuario);
  
  // Exclui um usuário da lista e limpa a sessão.
  Future<void> deletarUsuario(String nomeUsuario) async {
      final prefs = await SharedPreferences.getInstance();
      
      // 1. Remove da lista de usuários cadastrados
      final String? jsonString = prefs.getString(_chaveUsuariosCadastrados);
      if (jsonString != null) {
          List<Usuario> usuarios = (jsonDecode(jsonString) as List)
              .map((json) => Usuario.fromJson(json))
              .toList();
          usuarios.removeWhere((u) => u.nomeUsuario == nomeUsuario);
          
          final novoJsonString = jsonEncode(usuarios.map((u) => u.toJson()).toList());
          await prefs.setString(_chaveUsuariosCadastrados, novoJsonString);
      }
      
      // 2. Limpa a sessão ativa
      await prefs.remove(_chaveUsuarioLogado);
      // 3. Deleta a lista de favoritos do usuário específico
      await prefs.remove('$_chaveBaseFavoritos$nomeUsuario'); 
  }

  // Verifica se há alguém logado.
  Future<bool> estaLogado() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_chaveUsuarioLogado); 
  }
  
  // Limpa a sessão ativa (usado para Logout)
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_chaveUsuarioLogado);
  }

  // --- Funções de Persistência Complexa (Lista de Favoritos) ---

  // Retorna a chave de favoritos dinâmica.
  Future<String?> _obterChaveFavoritos() async {
    final prefs = await SharedPreferences.getInstance();
    final nomeUsuarioAtivo = prefs.getString(_chaveUsuarioLogado);
    if (nomeUsuarioAtivo == null) return null;
    // CRIA A CHAVE DINÂMICA (Ex: 'favoritos_de_joao123')
    return '$_chaveBaseFavoritos$nomeUsuarioAtivo'; 
  }

  // Salva dados complexos (Lista de Receitas) na chave do usuário ativo.
  Future<void> salvarFavoritos(List<Receita> receitas) async {
    final prefs = await SharedPreferences.getInstance();
    final chave = await _obterChaveFavoritos(); // Chave dinâmica!

    if (chave != null) {
      final jsonString = jsonEncode(receitas.map((m) => m.toJson()).toList());
      await prefs.setString(chave, jsonString);
    }
  }

  // Carrega dados complexos (Lista de Receitas) da chave do usuário ativo.
  Future<List<Receita>> carregarFavoritos() async {
    final prefs = await SharedPreferences.getInstance();
    final chave = await _obterChaveFavoritos(); // Chave dinâmica!

    if (chave != null) {
      final jsonString = prefs.getString(chave);
      
      if (jsonString != null) {
        final List<dynamic> listaJson = jsonDecode(jsonString);
        return listaJson.map((json) => Receita.fromJson(json)).toList();
      }
    }
    return []; 
  }
}