import 'package:flutter/material.dart';
import '../models/receita.dart';

// Componente reutilizável para exibir uma receita. (Stateless)
class CartaoReceita extends StatelessWidget {
  final Receita receita;
  const CartaoReceita({required this.receita, super.key});

  @override
  Widget build(BuildContext context) {
    return Card( // Uso de Card. [cite: 32]
      elevation: 4,
      child: InkWell(
        onTap: () {
          // Navegação e passagem de dados (via arguments). [cite: 32]
          Navigator.of(context).pushNamed('/detalhe', arguments: receita);
        },
        child: Column( // Uso de Column. [cite: 32]
          children: [
            Expanded( // Uso de Expanded. [cite: 32]
              child: Image.network(
                receita.thumbReceita,
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            ), 
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                receita.nomeReceita,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}