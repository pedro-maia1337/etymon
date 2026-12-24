import 'package:share_plus/share_plus.dart';

import '../dados/palavra.dart';

/// Texto da seção 3.5 da bíblia.
String textoCompartilhado(Palavra p) =>
    '${p.palavra} (${p.classe})\n${p.resumo}\n\n${p.historia}\n\netymon';

Future<void> compartilhar(Palavra palavra) =>
    SharePlus.instance.share(ShareParams(text: textoCompartilhado(palavra)));
