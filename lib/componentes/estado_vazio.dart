import 'package:flutter/material.dart';

import '../design/cores.dart';
import '../design/tipografia.dart';

/// C8 Estado vazio.
class EstadoVazio extends StatelessWidget {
  const EstadoVazio({
    super.key,
    required this.titulo,
    required this.orientacao,
  });

  final String titulo;
  final String orientacao;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(titulo, style: Tipografia.item.copyWith(color: cores.texto)),
          const SizedBox(height: 8),
          Text(
            orientacao,
            style: Tipografia.interface.copyWith(color: cores.textoSuave),
          ),
        ],
      ),
    );
  }
}
