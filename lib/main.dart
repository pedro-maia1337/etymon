import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'dados/calendario.dart';
import 'dados/palavra.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final palavras = lerPalavras(await rootBundle.loadString('palavras.json'));
  final posicao = posicaoHoje(DateTime.now(), palavras.length);
  runApp(EtymonApp(palavraDoDia: palavras[posicao - 1]));
}
