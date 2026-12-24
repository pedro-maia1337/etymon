import 'dart:io';

import 'package:etymon/dados/calendario.dart';
import 'package:etymon/estado/estado_app.dart';
import 'package:etymon/telas/ajustes_tela.dart';
import 'package:etymon/telas/hoje_tela.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

void main() {
  setUpAll(carregarFontes);

  testWidgets('o toque no widget abre T2, de onde a pessoa estiver', (
    tester,
  ) async {
    final estado = await abrirApp(tester, tela: const AjustesTela());
    estado.irPara(Aba.favoritos);
    await tester.pumpAndSettle();
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'etymon/widget',
      const StandardMethodCodec().encodeMethodCall(
        const MethodCall('abrirHoje'),
      ),
      (_) {},
    );
    await tester.pumpAndSettle();
    expect(find.byType(AjustesTela), findsNothing);
    expect(estado.aba, Aba.hoje);
    expect(find.byType(HojeTela).hitTestable(), findsOneWidget);
  });

  test('app e widgets contam a partir do mesmo dia', () {
    final d = dataLancamento;
    final kotlin = File(
      'android/app/src/main/kotlin/io/github/pedromaia1337/etymon/'
      'PalavraDoDia.kt',
    ).readAsStringSync();
    final swift = File(
      'ios/EtymonWidget/PalavraDoDia.swift',
    ).readAsStringSync();
    expect(kotlin, contains('LocalDate.of(${d.year}, ${d.month}, ${d.day})'));
    expect(
      swift,
      contains('year: ${d.year}, month: ${d.month}, day: ${d.day}'),
    );
  });
}
