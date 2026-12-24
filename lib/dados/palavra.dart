/// Uma palavra de `palavras.json` (seção 4 da bíblia), só com o que o app usa.
class Palavra {
  const Palavra({
    required this.id,
    required this.palavra,
    required this.classe,
    required this.tema,
    required this.significado,
    required this.grupoOrigem,
    required this.etimo,
    required this.resumo,
    required this.historia,
    required this.relacionadas,
  });

  factory Palavra.deJson(Map<String, dynamic> json) => Palavra(
    id: json['id'] as int,
    palavra: json['palavra'] as String,
    classe: json['classe'] as String,
    tema: json['tema'] as String,
    significado: json['significado'] as String,
    grupoOrigem: json['grupo_origem'] as String,
    etimo: json['etimo'] as String?,
    resumo: json['resumo'] as String,
    historia: json['historia'] as String,
    relacionadas: (json['relacionadas'] as List).cast<String>(),
  );

  /// Posição na ordem de publicação, a partir de 1.
  final int id;
  final String palavra;
  final String classe;
  final String tema;
  final String significado;
  final String grupoOrigem;
  final String? etimo;
  final String resumo;
  final String historia;
  final List<String> relacionadas;
}
