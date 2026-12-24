import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

import '../dados/palavra.dart';
import '../dados/texto.dart';
import '../nome.dart';

/// Texto da seção 3.5 da bíblia.
String textoCompartilhado(Palavra p) =>
    '${p.palavra} (${p.classe})\n${p.resumo}\n\n${p.historia}\n\n$nomeDoApp';

Future<void> compartilhar(Palavra palavra) =>
    SharePlus.instance.share(ShareParams(text: textoCompartilhado(palavra)));

Future<void> compartilharImagem(Palavra palavra, Uint8List png) =>
    SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(png, mimeType: 'image/png')],
        fileNameOverrides: [nomeDaImagem(palavra)],
      ),
    );

/// Sem acentos, que alguns aplicativos trocam por outros sinais.
String nomeDaImagem(Palavra palavra) =>
    'etymon-${normalizar(palavra.palavra)}.png';
