import 'package:app_settings/app_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as fusos;
import 'package:timezone/timezone.dart' as tz;

import '../dados/acervo.dart';
import '../dados/conteudo.dart';
import 'notificacoes.dart';

const _hora = 8;

/// O iOS aceita até 64 avisos programados.
const _dias = 60;

/// [quando] é a hora local do celular, sem fuso.
typedef Aviso = ({DateTime quando, String titulo, String corpo});

/// Um aviso por dia, às 8:00, com a palavra daquele dia. Se já passou das 8:00
/// em [agora], começa amanhã.
List<Aviso> agendaDeAvisos(Conteudo conteudo, DateTime agora) {
  final hoje = DateTime(agora.year, agora.month, agora.day, _hora);
  final primeiro = agora.isBefore(hoje) ? 0 : 1;
  return [
    for (var i = primeiro; i < primeiro + _dias; i++)
      _avisoDe(
        conteudo,
        DateTime(agora.year, agora.month, agora.day + i, _hora),
      ),
  ];
}

Aviso _avisoDe(Conteudo conteudo, DateTime quando) {
  final palavra = Acervo(conteudo, quando).palavraDoDia;
  return (quando: quando, titulo: palavra.palavra, corpo: palavra.resumo);
}

/// Avisos programados no próprio celular, sem servidor.
class NotificacoesLocais implements Notificacoes {
  NotificacoesLocais({this.relogio = DateTime.now});

  final DateTime Function() relogio;
  final _plugin = FlutterLocalNotificationsPlugin();

  void Function()? _aoTocar;
  bool _pronto = false;

  /// Fuso e primeiro dia da última agenda, para não refazê-la à toa.
  (String, DateTime)? _programado;

  /// Os pedidos rodam um de cada vez: desligar no meio de uma programação não
  /// pode deixar avisos para trás.
  Future<void> _fila = Future.value();

  Future<T> _naFila<T>(Future<T> Function() tarefa) {
    final resultado = _fila.then((_) => tarefa());
    _fila = resultado.then<void>((_) {}, onError: (Object _) {});
    return resultado;
  }

  @override
  Future<void> iniciar({required void Function() aoTocar}) {
    _aoTocar = aoTocar;
    return _naFila(() async {
      try {
        await _preparar();
        final abertura = await _plugin.getNotificationAppLaunchDetails();
        if (abertura?.didNotificationLaunchApp ?? false) aoTocar();
      } catch (erro) {
        debugPrint('Notificações indisponíveis: $erro');
      }
    });
  }

  @override
  Future<bool> ligar(Acervo acervo) => _naFila(() async {
    await _preparar();
    if (!await _pedirPermissao()) return false;
    await _programar(acervo.conteudo);
    return true;
  });

  @override
  Future<bool> reprogramar(Acervo acervo) => _naFila(() async {
    try {
      await _preparar();
      if (!await _temPermissao()) {
        await _cancelar();
        return false;
      }
      await _programar(acervo.conteudo);
    } catch (erro) {
      debugPrint('Avisos não renovados: $erro');
    }
    return true;
  });

  @override
  Future<void> desligar() => _naFila(() async {
    await _preparar();
    await _cancelar();
  });

  @override
  Future<bool> permitida() => _naFila(() async {
    try {
      await _preparar();
      return await _temPermissao();
    } catch (erro) {
      debugPrint('Permissão não consultada: $erro');
      return false;
    }
  });

  @override
  Future<void> abrirAjustesDoSistema() =>
      AppSettings.openAppSettings(type: AppSettingsType.notification);

  Future<void> _preparar() async {
    if (_pronto) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_aviso'),
        // A permissão só é pedida em [ligar].
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (_) => _aoTocar?.call(),
    );
    fusos.initializeTimeZones();
    _pronto = true;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation();

  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation();

  Future<bool> _pedirPermissao() async {
    final permitiu =
        await _android?.requestNotificationsPermission() ??
        await _ios?.requestPermissions(alert: true, sound: true) ??
        false;
    return permitiu && await _temPermissao();
  }

  Future<bool> _temPermissao() async =>
      await _android?.areNotificationsEnabled() ??
      (await _ios?.checkPermissions())?.isEnabled ??
      false;

  Future<void> _cancelar() async {
    _programado = null;
    await _plugin.cancelAllPendingNotifications();
  }

  Future<void> _programar(Conteudo conteudo) async {
    final fuso = await _fusoDoCelular();
    final agenda = agendaDeAvisos(conteudo, relogio());
    final chave = (fuso?.name ?? '', agenda.first.quando);
    if (chave == _programado) return;

    await _cancelar();
    for (final (id, aviso) in agenda.indexed) {
      final q = aviso.quando;
      await _plugin.zonedSchedule(
        id: id,
        title: aviso.titulo,
        body: aviso.corpo,
        scheduledDate: fuso == null
            ? tz.TZDateTime.from(q, tz.UTC)
            : tz.TZDateTime(fuso, q.year, q.month, q.day, q.hour),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails('diaria', 'Notificação diária'),
          iOS: DarwinNotificationDetails(),
        ),
        // Sem alarme exato, que exigiria outra permissão no Android.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
    _programado = chave;
  }

  /// Nulo se o celular usar um nome que a base de fusos não conhece.
  Future<tz.Location?> _fusoDoCelular() async {
    try {
      final fuso = await FlutterTimezone.getLocalTimezone();
      return tz.getLocation(fuso.identifier);
    } catch (_) {
      return null;
    }
  }
}
