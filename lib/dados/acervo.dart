import 'dart:math';

import 'calendario.dart';
import 'conteudo.dart';
import 'palavra.dart';
import 'texto.dart';

/// O que já foi liberado em um certo dia (seção 3 da bíblia). As telas só
/// conhecem as palavras por aqui: as futuras nunca aparecem.
class Acervo {
  Acervo(this.conteudo, DateTime agora)
    : hoje = DateTime(agora.year, agora.month, agora.day),
      _posicao = posicaoHoje(agora, conteudo.palavras.length) {
    final total = conteudo.palavras.length;
    final quantas = min(
      liberadasNoLancamento + diasDesdeLancamento(agora),
      total,
    );
    liberadas = [
      for (var i = 0; i < quantas; i++)
        conteudo.palavras[(_posicao - 1 - i) % total],
    ];
  }

  final Conteudo conteudo;
  final DateTime hoje;
  final int _posicao;

  /// Da mais recente para a mais antiga, com a de hoje no topo.
  late final List<Palavra> liberadas;

  Palavra get palavraDoDia => liberadas.first;

  late final Map<String, Palavra> _porNome = {
    for (final p in liberadas) p.palavra.toLowerCase(): p,
  };

  /// A palavra citada em outra, se já foi liberada. As futuras e as que não
  /// existem no arquivo dão nulo, sem diferença entre elas (seção 3.2).
  Palavra? liberada(String nome) => _porNome[nome.toLowerCase()];

  Familia? familiaDe(Palavra palavra) {
    for (final f in conteudo.familias) {
      if (f.palavras.contains(palavra.palavra)) return f;
    }
    return null;
  }

  /// Dia em que a palavra foi publicada pela última vez.
  DateTime dataDe(Palavra palavra) {
    final atras = (_posicao - palavra.id) % conteudo.palavras.length;
    // Antes do lançamento, a de hoje mostra a data da estreia.
    final base = hoje.isBefore(dataLancamento) ? dataLancamento : hoje;
    return DateTime(base.year, base.month, base.day - atras);
  }

  /// Procura em `palavra` e `etimo`. Com a busca vazia, devolve todas.
  List<Palavra> buscar(String busca) => busca.trim().isEmpty
      ? liberadas
      : [
          for (final p in liberadas)
            if (encontrarTrecho(p.palavra, busca) != null ||
                encontrarTrecho(p.etimo ?? '', busca) != null)
              p,
        ];

  List<Palavra> daCategoria(Categoria categoria) => [
    for (final p in liberadas)
      if (categoria.id ==
          (categoria.tipo == TipoCategoria.tema ? p.tema : p.grupoOrigem))
        p,
  ];

  /// Só as categorias com alguma palavra liberada, na ordem do arquivo.
  late final List<Categoria> temas = _comPalavras(conteudo.temas);
  late final List<Categoria> origens = _comPalavras(conteudo.origens);

  List<Categoria> _comPalavras(List<Categoria> categorias) =>
      categorias.where((c) => daCategoria(c).isNotEmpty).toList();

  Categoria temaDe(Palavra palavra) =>
      conteudo.temas.firstWhere((c) => c.id == palavra.tema);

  Categoria origemDe(Palavra palavra) =>
      conteudo.origens.firstWhere((c) => c.id == palavra.grupoOrigem);
}
