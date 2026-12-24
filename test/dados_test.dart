import 'package:etymon/componentes/caneluras.dart';
import 'package:etymon/dados/acervo.dart';
import 'package:etymon/dados/formatos.dart';
import 'package:etymon/dados/texto.dart';
import 'package:etymon/design/caminho.dart';
import 'package:etymon/design/desenhos.dart';
import 'package:etymon/servicos/compartilhar.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

void main() {
  Acervo em(int ano, int mes, int dia) =>
      Acervo(conteudo, DateTime(ano, mes, dia, 23, 59));

  test('palavras.json tem 695 palavras, com o id igual à posição', () {
    expect(conteudo.palavras, hasLength(695));
    for (final (i, p) in conteudo.palavras.indexed) {
      expect(p.id, i + 1);
    }
    expect({for (final p in conteudo.palavras) p.palavra}, hasLength(695));
  });

  test('os textos cabem nos limites da seção 4 da bíblia', () {
    for (final p in conteudo.palavras) {
      expect(p.palavra.length, lessThanOrEqualTo(13), reason: p.palavra);
      expect(p.significado.length, lessThanOrEqualTo(91), reason: p.palavra);
      expect(p.resumo.length, lessThanOrEqualTo(53), reason: p.palavra);
      expect(p.historia.length, lessThanOrEqualTo(463), reason: p.palavra);
    }
  });

  group('acervo', () {
    test('na estreia e antes dela, saudade e 330 liberadas', () {
      for (final a in [em(2026, 12, 24), em(2026, 12, 16)]) {
        expect(a.palavraDoDia.palavra, 'saudade');
        expect(a.liberadas, hasLength(330));
        expect(dataCurta(a.dataDe(a.palavraDoDia)), '24 de dezembro');
        expect(dataCurta(a.dataDe(a.liberadas[2])), '22 de dezembro');
        // Antes da posição 1 vêm as do fim do arquivo.
        expect(a.liberadas[31].id, 695);
        expect(a.liberadas.last.id, 397);
        expect(dataCurta(a.dataDe(a.liberadas.last)), '29 de janeiro');
      }
    });

    test('cada dia libera mais uma, e a data das antigas não muda', () {
      final a = em(2026, 12, 25);
      expect(a.palavraDoDia.id, 32);
      expect(a.liberadas, hasLength(331));
      expect(a.dataDe(conteudo.palavras[30]), DateTime(2026, 12, 24));
    });

    test('há palavra nova todos os dias por um ano', () {
      final vistas = {for (final p in em(2026, 12, 24).liberadas) p.id};
      for (var dia = 1; dia <= 365; dia++) {
        expect(vistas.add(em(2026, 12, 24 + dia).palavraDoDia.id), isTrue);
      }
      expect(vistas, hasLength(695));
      expect(em(2027, 12, 24).palavraDoDia.palavra, 'véspera');
      expect(em(2027, 12, 25).palavraDoDia.palavra, 'natal');
    });

    test('depois da última, recomeça do início com todas liberadas', () {
      expect(em(2026, 12, 24 + 664).palavraDoDia.id, 695);
      final a = em(2026, 12, 24 + 665);
      expect(a.palavraDoDia.id, 1);
      expect(a.liberadas, hasLength(695));
      expect(a.liberadas[1].id, 695);
      expect(a.dataDe(a.palavraDoDia), DateTime(2026, 12, 24 + 665));
    });

    test('quantidades da estreia iguais às da seção 4 da bíblia', () {
      final a = em(2026, 12, 24);
      expect([
        for (final c in a.temas) a.daCategoria(c).length,
      ], List.filled(11, 30));
      expect(
        [for (final c in a.origens) a.daCategoria(c).length],
        [133, 78, 15, 41, 18, 15, 17, 13],
      );
    });

    test('categoria sem palavra liberada não aparece', () {
      final a = Acervo(semAfricanas(), estreia);
      expect(a.origens, hasLength(7));
      expect(a.origens.map((c) => c.id), isNot(contains('africanas')));
    });

    test('a busca ignora acentos e maiúsculas e não acha palavras futuras', () {
      final a = em(2026, 12, 24);
      expect(a.buscar(' MAGOA ').single.palavra, 'mágoa');
      expect(a.buscar('solit').first.palavra, 'saudade');
      expect(a.buscar('azeite'), isEmpty);
      expect(a.buscar('  '), a.liberadas);
    });
  });

  test('normalizar mantém o tamanho em todo o conteúdo', () {
    for (final p in conteudo.palavras) {
      for (final t in [p.palavra, p.etimo ?? '', p.resumo]) {
        expect(normalizar(t), hasLength(t.length));
      }
    }
    expect(encontrarTrecho('a mágoa', 'MAGO'), (inicio: 2, fim: 6));
  });

  test('datas, quantidades e romanos', () {
    expect(dataLonga(DateTime(2027)), 'Sexta-feira, 1º de janeiro');
    expect(dataLonga(DateTime(2026, 12, 30)), 'Quarta-feira, 30 de dezembro');
    expect(quantidadePalavras(1), '1 palavra');
    expect([31, 29, 365, 444, 695].map(romano), [
      'XXXI',
      'XXIX',
      'CCCLXV',
      'CDXLIV',
      'DCXCV',
    ]);
  });

  test('texto compartilhado', () {
    final p = conteudo.palavras[30];
    expect(
      textoCompartilhado(p),
      'saudade (substantivo feminino)\n${p.resumo}\n\n${p.historia}\n\netymon',
    );
  });

  test('todos os desenhos e iniciais são válidos', () {
    for (final d in [...figuras.values, ...iconesOrigem.values]) {
      expect(lerCaminho(d).getBounds().isEmpty, isFalse);
    }
    expect(figuras.keys, containsAll(conteudo.temas.map((c) => c.id)));
    expect(iconesOrigem.keys, containsAll(conteudo.origens.map((c) => c.id)));
    for (final p in conteudo.palavras) {
      expect(inicialInscrita(p.palavra), matches(r'^[A-Z]$'));
    }
  });
}
