import 'dart:ui' as ui;

import 'package:etymon/componentes/caneluras.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

/// Faixas em que a letra aparece: altura e altura da letra.
const _faixas = [(250.0, 238.0), (54.0, 38.0), (202.0, 181.8), (76.0, 54.0)];

/// Meio da tinta da letra na parte de baixo da faixa, de 0 a 1.
Future<double> _meioDaBase(String palavra, (double, double) faixa) async {
  final (altura, alturaLetra) = faixa;
  final gravador = ui.PictureRecorder();
  Caneluras.letra(
    palavra: palavra,
    sulcos: 55,
    altura: altura,
    alturaLetra: alturaLetra,
    cor: Colors.white,
  ).pintar(Canvas(gravador), Size(390, altura));
  final imagem = await gravador.endRecording().toImage(390, altura.toInt());
  final bytes = (await imagem.toByteData())!;
  var soma = 0, pontos = 0;
  for (var y = (altura * .9).round(); y < altura; y++) {
    for (var x = 0; x < 390; x++) {
      // Os fios têm 32% de opacidade; só a letra passa disso.
      if (bytes.getUint8((y * 390 + x) * 4 + 3) < 200) continue;
      soma += x;
      pontos++;
    }
  }
  return pontos == 0 ? .5 : soma / pontos / 390;
}

void main() {
  setUpAll(carregarFontes);

  // Cortado na faixa, o Q parece um O e o J parece um I.
  testWidgets('a cauda do Q e a do J cabem na faixa', (tester) async {
    await tester.runAsync(() async {
      for (final faixa in _faixas) {
        final motivo = '$faixa';
        expect(
          await _meioDaBase('quimera', faixa),
          greaterThan(.54),
          reason: motivo,
        );
        expect(
          await _meioDaBase('jeans', faixa),
          lessThan(.48),
          reason: motivo,
        );
      }
    });
  });
}
