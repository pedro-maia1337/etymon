import 'package:flutter/material.dart';

import '../design/cores.dart';
import '../design/tipografia.dart';

/// Folha inferior com título (C9 e a escolha de aparência). Fecha ao arrastar
/// ou tocar fora.
Future<T?> mostrarFolha<T>(
  BuildContext context, {
  required String titulo,
  required Widget Function(BuildContext) conteudo,
}) {
  final cores = Cores.de(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: cores.superficie,
    barrierColor: cores.veu,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      final cores = Cores.de(context);
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          12,
          24,
          24 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: cores.linha,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Semantics(
              header: true,
              child: Text(
                titulo,
                style: Tipografia.etimo.copyWith(color: cores.texto),
              ),
            ),
            const SizedBox(height: 12),
            conteudo(context),
          ],
        ),
      );
    },
  );
}
