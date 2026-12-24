import 'package:etymon/dados/acervo.dart';
import 'package:etymon/servicos/notificacoes_locais.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

const _canal = MethodChannel('dexterous.com/flutter/local_notifications');
const _canalFuso = MethodChannel('flutter_timezone');

/// Faz o papel do lado nativo.
class _Celular {
  _Celular() {
    final mensageiro =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    mensageiro.setMockMethodCallHandler(_canal, (c) async {
      chamadas.add(c);
      if (quebrado) throw PlatformException(code: 'quebrado');
      return switch (c.method) {
        'initialize' => true,
        'getNotificationAppLaunchDetails' => {
          'notificationLaunchedApp': abertoPeloAviso,
        },
        'requestNotificationsPermission' ||
        'requestPermissions' ||
        'areNotificationsEnabled' => permite,
        'checkPermissions' => {'isEnabled': permite},
        _ => null,
      };
    });
    mensageiro.setMockMethodCallHandler(
      _canalFuso,
      (_) async => {'identifier': fuso},
    );
  }

  final chamadas = <MethodCall>[];
  bool permite = true;
  bool quebrado = false;
  bool abertoPeloAviso = false;
  String fuso = 'America/Sao_Paulo';

  List<Map> get programados => [
    for (final c in chamadas)
      if (c.method == 'zonedSchedule') c.arguments as Map,
  ];

  int vezes(String metodo) => chamadas.where((c) => c.method == metodo).length;
}

void main() {
  final id = {for (final p in conteudo.palavras) p.palavra: p.id};

  group('agenda', () {
    test('60 dias seguidos, às 8:00, com a palavra de cada dia', () {
      final agenda = agendaDeAvisos(conteudo, DateTime(2026, 12, 24, 7, 59));
      expect(agenda, hasLength(60));
      expect(agenda.first.quando, DateTime(2026, 12, 24, 8));
      expect(agenda.first.titulo, 'saudade');
      expect(agenda.first.corpo, conteudo.palavras[30].resumo);
      expect(agenda.last.quando, DateTime(2027, 2, 21, 8));
      expect(
        [for (final a in agenda) id[a.titulo]],
        [for (var i = 31; i <= 90; i++) i],
      );
    });

    test('a partir das 8:00, começa amanhã', () {
      for (final agora in [
        DateTime(2026, 12, 24, 8),
        DateTime(2026, 12, 24, 23, 59),
      ]) {
        final agenda = agendaDeAvisos(conteudo, agora);
        expect(agenda, hasLength(60));
        expect(agenda.first.quando, DateTime(2026, 12, 25, 8));
        expect(id[agenda.first.titulo], 32);
      }
    });

    test('recomeça do início depois da última palavra', () {
      // A posição 365 sai 334 dias depois da estreia.
      final agenda = agendaDeAvisos(conteudo, DateTime(2026, 12, 24 + 334, 6));
      expect(id[agenda[0].titulo], 365);
      expect(id[agenda[1].titulo], 1);
      expect(id[agenda[2].titulo], 2);
    });

    test('antes do lançamento, repete a palavra da estreia', () {
      final agenda = agendaDeAvisos(conteudo, DateTime(2026, 12, 22, 6));
      expect([for (final a in agenda.take(4)) id[a.titulo]], [31, 31, 31, 32]);
      expect(agenda[2].quando, DateTime(2026, 12, 24, 8));
    });
  });

  group('serviço', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    final acervo = Acervo(conteudo, estreia);
    late _Celular celular;
    late DateTime agora;
    late NotificacoesLocais servico;

    setUp(() {
      AndroidFlutterLocalNotificationsPlugin.registerWith();
      celular = _Celular();
      agora = estreia;
      servico = NotificacoesLocais(relogio: () => agora);
    });
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test(
      'Android: programa às 8:00 no fuso do celular, sem hora exata',
      () async {
        expect(await servico.ligar(acervo), isTrue);
        expect(celular.programados, hasLength(60));
        final primeiro = celular.programados.first;
        expect(primeiro['title'], conteudo.palavras[31].palavra);
        expect(primeiro['body'], conteudo.palavras[31].resumo);
        expect(primeiro['timeZoneName'], 'America/Sao_Paulo');
        expect(primeiro['scheduledDateTime'], '2026-12-25T08:00:00');
        final detalhes = primeiro['platformSpecifics'] as Map;
        expect(detalhes['scheduleMode'], 'inexactAllowWhileIdle');
        expect(
          (celular.chamadas.first.arguments as Map)['defaultIcon'],
          'ic_aviso',
        );
        expect({for (final p in celular.programados) p['id']}, hasLength(60));
      },
    );

    test('fuso desconhecido: o instante continua certo', () async {
      celular.fuso = 'Marte/Olympus';
      expect(await servico.ligar(acervo), isTrue);
      final p = celular.programados.first;
      expect(
        DateTime.parse('${p['scheduledDateTime']}Z'),
        DateTime(2026, 12, 25, 8).toUtc(),
      );
    });

    test('só refaz a agenda se o dia ou o fuso mudar', () async {
      await servico.ligar(acervo);
      await servico.reprogramar(acervo);
      expect(celular.programados, hasLength(60));
      agora = DateTime(2026, 12, 25, 9);
      await servico.reprogramar(acervo);
      expect(celular.programados, hasLength(120));
      celular.fuso = 'Europe/Lisbon';
      await servico.reprogramar(acervo);
      expect(celular.programados, hasLength(180));
      expect(celular.programados.last['timeZoneName'], 'Europe/Lisbon');
    });

    test('sem permissão, não programa nada', () async {
      celular.permite = false;
      expect(await servico.ligar(acervo), isFalse);
      expect(await servico.reprogramar(acervo), isFalse);
      expect(await servico.permitida(), isFalse);
      celular.permite = true;
      expect(await servico.permitida(), isTrue);
      expect(celular.programados, isEmpty);
    });

    test('desligar durante a programação não deixa avisos', () async {
      final ligando = servico.ligar(acervo);
      await servico.desligar();
      await ligando;
      expect(celular.chamadas.last.method, 'cancelAllPendingNotifications');
    });

    test('iOS: só pede a permissão ao ligar', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      IOSFlutterLocalNotificationsPlugin.registerWith();
      await servico.iniciar(aoTocar: () {});
      await servico.reprogramar(acervo);
      expect(celular.vezes('requestPermissions'), 0);
      final abertura = celular.chamadas.first.arguments as Map;
      expect(abertura['requestAlertPermission'], isFalse);
      expect(abertura['requestSoundPermission'], isFalse);
      expect(abertura['requestBadgePermission'], isFalse);
      expect(celular.programados, hasLength(60));

      expect(await servico.ligar(acervo), isTrue);
      expect(celular.vezes('requestPermissions'), 1);
    });

    test('toque no aviso, com o app aberto ou fechado', () async {
      var toques = 0;
      celular.abertoPeloAviso = true;
      await servico.iniciar(aoTocar: () => toques++);
      expect(toques, 1);
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
            _canal.name,
            _canal.codec.encodeMethodCall(
              const MethodCall('didReceiveNotificationResponse', {
                'notificationId': 0,
                'notificationResponseType': 0,
              }),
            ),
            (_) {},
          );
      expect(toques, 2);
    });

    test(
      'falha do plugin não derruba a abertura, e ligar tenta de novo',
      () async {
        celular.quebrado = true;
        await servico.iniciar(aoTocar: () {});
        expect(await servico.reprogramar(acervo), isTrue);
        await expectLater(
          servico.ligar(acervo),
          throwsA(isA<PlatformException>()),
        );
        celular.quebrado = false;
        expect(await servico.ligar(acervo), isTrue);
        expect(celular.programados, hasLength(60));
      },
    );
  });
}
