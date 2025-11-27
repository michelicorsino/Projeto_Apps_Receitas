// This is a basic Flutter widget test.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// CORREÇÃO 1: Importa o arquivo principal.dart
import 'package:projeto_final_receitas/main.dart'; 

void main() {
  testWidgets('Verifica se o app inicia na tela de autenticação', (WidgetTester tester) async {
    
    // CORREÇÃO 2: Constrói o widget AplicativoReceitas.
    await tester.pumpWidget(const AplicativoReceitas());

    // Aguarda a navegação inicial para a tela de autenticação.
    await tester.pumpAndSettle(); 

    // 3. Verificação: Procura por elementos da TelaAutenticacao.
    
    // Verifica se o título "Login" está na tela.
    expect(find.text('Login'), findsOneWidget); 
    
    // Verifica se o botão principal "Entrar" está na tela.
    expect(find.byType(ElevatedButton), findsOneWidget); 
    expect(find.text('Entrar'), findsOneWidget);
    
    // Verifica se o TextField de Nome de Usuário está presente.
    expect(find.byType(TextField), findsNWidgets(2)); 
  });
}