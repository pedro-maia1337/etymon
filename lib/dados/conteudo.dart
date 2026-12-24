import 'dart:convert';

import 'palavra.dart';

enum TipoCategoria { tema, origem }

class Categoria {
  const Categoria(this.id, this.nome, this.tipo);

  final String id;
  final String nome;
  final TipoCategoria tipo;
}

/// Uma raiz e as palavras que vêm dela (seção 3.6 da bíblia).
class Familia {
  const Familia({
    required this.raiz,
    required this.lingua,
    required this.sentido,
    required this.palavras,
  });

  factory Familia.deJson(Map<String, dynamic> json) => Familia(
    raiz: json['raiz'] as String,
    lingua: json['lingua'] as String,
    sentido: json['sentido'] as String,
    palavras: (json['palavras'] as List).cast<String>(),
  );

  final String raiz;
  final String lingua;
  final String sentido;

  /// Na ordem da tela. Algumas podem ser futuras ou não estar no arquivo.
  final List<String> palavras;
}

/// Todo o `palavras.json`, na ordem do arquivo.
class Conteudo {
  const Conteudo({
    required this.palavras,
    required this.temas,
    required this.origens,
    this.familias = const [],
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
      familias: [
        for (final f in raiz['familias'] as List)
          Familia.deJson(f as Map<String, dynamic>),
      ],
    );
  }

  final List<Palavra> palavras;
  final List<Categoria> temas;
  final List<Categoria> origens;
  final List<Familia> familias;
}
