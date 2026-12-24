import 'package:flutter/material.dart';

import '../design/cores.dart';
import '../design/tipografia.dart';

/// Folha inferior com título (C9 e a escolha de aparência). Fecha ao arrastar
/// ou tocar fora.
Future<T?> mostrarFolha<T>(
  BuildContext context, {
  required String titulo,
  required Widget Function(BuildContext) conteudo,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  // O fundo fica em [_Folha], para acompanhar a troca de tema com ela aberta.
  backgroundColor: Colors.transparent,
  elevation: 0,
  barrierColor: Cores.de(context).veu,
  builder: (context) => _Folha(titulo: titulo, conteudo: conteudo),
);

class _Folha extends StatelessWidget {
  const _Folha({required this.titulo, required this.conteudo});

  final String titulo;
  final Widget Function(BuildContext) conteudo;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    return ConstrainedBox(
      // Sempre sobra véu acima da folha, para fechá-la com um toque.
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .9,
      ),
      child: Material(
        color: cores.superficie,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Stack(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      0,
                      24,
                      24 + MediaQuery.viewPaddingOf(context).bottom,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            titulo,
                            style: Tipografia.etimo.copyWith(
                              color: cores.texto,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Builder(builder: conteudo),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // Fora da rolagem: por aqui a folha sempre pode ser arrastada.
            Container(
              height: 48,
              color: Colors.transparent,
              alignment: Alignment.topCenter,
              padding: const EdgeInsets.only(top: 12),
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: cores.linha,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
