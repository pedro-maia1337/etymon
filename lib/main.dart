import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'dados/conteudo.dart';
import 'estado/estado_app.dart';
import 'servicos/notificacoes_locais.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final (texto, preferencias) = await (
    rootBundle.loadString('palavras.json'),
    SharedPreferences.getInstance(),
  ).wait;
  runApp(
    EtymonApp(
      estado: EstadoApp(
        conteudo: Conteudo.ler(texto),
        preferencias: preferencias,
        notificacoes: NotificacoesLocais(),
      ),
    ),
  );
}
