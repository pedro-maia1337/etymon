import 'dart:io';

import 'package:etymon/componentes/caneluras.dart';
import 'package:etymon/dados/calendario.dart';
import 'package:etymon/dados/palavra.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final palavras = lerPalavras(File('palavras.json').readAsStringSync());

  test('palavras.json tem 365 palavras, com o id igual à posição', () {
    expect(palavras, hasLength(365));
    for (var i = 0; i < palavras.length; i++) {
      expect(palavras[i].id, i + 1);
    }
  });

  group('palavra do dia', () {
    int posicao(DateTime d) => posicaoHoje(d, 365);

    test('na estreia é saudade, e continua sendo até a meia-noite', () {
      expect(palavras[posicao(DateTime(2027, 1, 1)) - 1].palavra, 'saudade');
      expect(posicao(DateTime(2027, 1, 1, 23, 59)), 31);
      expect(posicao(DateTime(2027, 1, 2)), 32);
    });

    test('antes da estreia também é saudade', () {
      expect(posicao(DateTime(2026, 12, 24)), 31);
    });

    test('depois da última, recomeça do início', () {
      expect(posicao(DateTime(2027, 12, 1)), 365);
      expect(posicao(DateTime(2027, 12, 2)), 1);
    });
  });

  test('a inicial inscrita é sempre uma letra de A a Z', () {
    expect(inicialInscrita('época'), 'E');
    for (final p in palavras) {
      expect(
        inicialInscrita(p.palavra),
        matches(r'^[A-Z]$'),
        reason: p.palavra,
      );
    }
  });
}
