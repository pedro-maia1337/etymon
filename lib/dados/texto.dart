/// Minúsculas e sem acentos, com o mesmo número de caracteres do original:
/// assim, a posição de um trecho encontrado vale nos dois textos.
String normalizar(String texto) {
  final saida = StringBuffer();
  for (final unidade in texto.split('')) {
    final letra = unidade.toLowerCase();
    final unica = letra.length == 1 ? letra : unidade;
    saida.write(_semAcento[unica] ?? unica);
  }
  return saida.toString();
}

/// Onde [busca] aparece em [texto], sem diferenciar acentos nem maiúsculas.
/// Nulo quando não aparece ou quando a busca está vazia.
({int inicio, int fim})? encontrarTrecho(String texto, String busca) {
  final alvo = normalizar(busca.trim());
  if (alvo.isEmpty) return null;
  final inicio = normalizar(texto).indexOf(alvo);
  return inicio < 0 ? null : (inicio: inicio, fim: inicio + alvo.length);
}

const _semAcento = {
  'à': 'a',
  'á': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'ç': 'c',
  'è': 'e',
  'é': 'e',
  'ê': 'e',
  'ë': 'e',
  'ì': 'i',
  'í': 'i',
  'î': 'i',
  'ï': 'i',
  'ñ': 'n',
  'ò': 'o',
  'ó': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ù': 'u',
  'ú': 'u',
  'û': 'u',
  'ü': 'u',
  'ý': 'y',
  'ā': 'a',
  'ă': 'a',
  'ē': 'e',
  'ĕ': 'e',
  'ī': 'i',
  'ĭ': 'i',
  'ō': 'o',
  'ŏ': 'o',
  'š': 's',
  'ū': 'u',
  'ŭ': 'u',
  'ŷ': 'y',
  'ḗ': 'e',
  'ṓ': 'o',
};
