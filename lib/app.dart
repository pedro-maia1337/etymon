import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'dados/palavra.dart';
import 'design/cores.dart';
import 'telas/boas_vindas_tela.dart';

class EtymonApp extends StatelessWidget {
  const EtymonApp({super.key, required this.palavraDoDia});

  final Palavra palavraDoDia;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'etymon',
      debugShowCheckedModeBanner: false,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: _tema(Brightness.light, Cores.claro),
      darkTheme: _tema(Brightness.dark, Cores.escuro),
      home: BoasVindasTela(palavraDoDia: palavraDoDia),
    );
  }

  static ThemeData _tema(Brightness brilho, Cores cores) => ThemeData(
    brightness: brilho,
    fontFamily: 'Commissioner',
    scaffoldBackgroundColor: cores.fundo,
    colorScheme: ColorScheme.fromSeed(
      seedColor: cores.verde,
      brightness: brilho,
      primary: cores.verde,
      onPrimary: cores.sobreVerde,
      surface: cores.superficie,
      onSurface: cores.texto,
    ),
  );
}
