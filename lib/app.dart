import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'design/cores.dart';
import 'estado/estado_app.dart';
import 'navegacao.dart';
import 'nome.dart';
import 'servicos/widget_inicial.dart';
import 'telas/boas_vindas_tela.dart';
import 'telas/casca.dart';

class EtymonApp extends StatefulWidget {
  const EtymonApp({super.key, required this.estado});

  final EstadoApp estado;

  @override
  State<EtymonApp> createState() => _EtymonAppState();
}

class _EtymonAppState extends State<EtymonApp> with WidgetsBindingObserver {
  Timer? _meiaNoite;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _esperarMeiaNoite();
    ouvirWidget(_abrirHoje);
    widget.estado.notificacoes
        .iniciar(aoTocar: _abrirHoje)
        .then((_) => widget.estado.renovarNotificacoes());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _meiaNoite?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    widget.estado
      ..atualizarDia()
      ..renovarNotificacoes();
    _esperarMeiaNoite();
  }

  void _esperarMeiaNoite() {
    final agora = widget.estado.relogio();
    final amanha = DateTime(agora.year, agora.month, agora.day + 1);
    _meiaNoite?.cancel();
    _meiaNoite = Timer(amanha.difference(agora), () {
      widget.estado.atualizarDia();
      _esperarMeiaNoite();
    });
  }

  /// O toque na notificação ou no widget abre T2, de onde a pessoa estiver.
  void _abrirHoje() {
    navegador.currentState?.popUntil((rota) => rota.isFirst);
    widget.estado.irPara(Aba.hoje);
  }

  @override
  Widget build(BuildContext context) => Escopo(
    estado: widget.estado,
    child: Builder(
      builder: (context) {
        final estado = Escopo.de(context);
        return MaterialApp(
          title: nomeDoApp,
          navigatorKey: navegador,
          debugShowCheckedModeBanner: false,
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: _tema(Brightness.light, Cores.claro),
          darkTheme: _tema(Brightness.dark, Cores.escuro),
          themeMode: estado.modoTema,
          // O alto de todas as telas é verde: barra de status sempre clara.
          builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: Colors.transparent,
              systemNavigationBarIconBrightness:
                  Theme.of(context).brightness == Brightness.dark
                  ? Brightness.light
                  : Brightness.dark,
            ),
            child: child!,
          ),
          home: estado.boasVindasVistas
              ? const Casca()
              : const BoasVindasTela(),
        );
      },
    ),
  );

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
