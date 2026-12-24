import 'package:flutter/material.dart';

import 'folha.dart';

/// C9 Guia do widget.
Future<void> abrirGuiaWidget(BuildContext context) => mostrarFolha<void>(
  context,
  titulo: 'Como adicionar o widget',
  conteudo: (context) => const SizedBox.shrink(),
);
