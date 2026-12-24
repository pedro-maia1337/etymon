import 'dart:convert';

import 'palavra.dart';

enum TipoCategoria { tema, origem }

class Categoria {
  const Categoria(this.id, this.nome, this.tipo);

  final String id;
  final String nome;
  final TipoCategoria tipo;
}

/// Todo o `palavras.json`, na ordem do arquivo.
class Conteudo {
  const Conteudo({
    required this.palavras,
    required this.temas,
    required this.origens,
  });

  factory Conteudo.ler(String texto) {
    final raiz = jsonDecode(texto) as Map<String, dynamic>;
    List<Categoria> categorias(String campo, TipoCategoria tipo) => [
      for (final c in raiz[campo] as List)
        Categoria(c['id'] as String, c['nome'] as String, tipo),
    ];
    return Conteudo(
      palavras: [
        for (final p in raiz['palavras'] as List)
          Palavra.deJson(p as Map<String, dynamic>),
      ],
      temas: categorias('temas', TipoCategoria.tema),
      origens: categorias('grupos_origem', TipoCategoria.origem),
    );
  }

  final List<Palavra> palavras;
  final List<Categoria> temas;
  final List<Categoria> origens;
}
