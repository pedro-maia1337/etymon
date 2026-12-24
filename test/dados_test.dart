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

  test('palavras.json tem 365 palavras, com o id igual à posição', () {
    expect(conteudo.palavras, hasLength(365));
    for (final (i, p) in conteudo.palavras.indexed) {
      expect(p.id, i + 1);
    }
  });

  group('acervo', () {
    test('na estreia e antes dela, saudade e 31 liberadas', () {
      for (final a in [em(2026, 12, 24), em(2026, 12, 16)]) {
        expect(a.palavraDoDia.palavra, 'saudade');
        expect(a.liberadas, hasLength(31));
        expect(dataCurta(a.dataDe(a.palavraDoDia)), '24 de dezembro');
        expect(dataCurta(a.dataDe(a.liberadas[2])), '22 de dezembro');
      }
    });

    test('cada dia libera mais uma, e a data das antigas não muda', () {
      final a = em(2026, 12, 25);
      expect(a.palavraDoDia.id, 32);
      expect(a.liberadas, hasLength(32));
      expect(a.dataDe(conteudo.palavras[30]), DateTime(2026, 12, 24));
    });

    test('depois da última, recomeça do início com todas liberadas', () {
      expect(em(2027, 11, 23).palavraDoDia.id, 365);
      final a = em(2027, 11, 24);
      expect(a.palavraDoDia.id, 1);
      expect(a.liberadas, hasLength(365));
      expect(a.liberadas[1].id, 365);
      expect(a.dataDe(a.palavraDoDia), DateTime(2027, 11, 24));
    });

    test('quantidades da estreia iguais às da seção 4 da bíblia', () {
      final a = em(2026, 12, 24);
      expect(
        [for (final c in a.temas) a.daCategoria(c).length],
        [3, 2, 4, 2, 2, 3, 4, 3, 2, 3, 3],
      );
      expect(a.origens.map((c) => c.id), isNot(contains('africanas')));
      expect(
        [for (final c in a.origens) a.daCategoria(c).length],
        [13, 11, 2, 2, 1, 1, 1],
      );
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
    expect([31, 29, 365].map(romano), ['XXXI', 'XXIX', 'CCCLXV']);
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
