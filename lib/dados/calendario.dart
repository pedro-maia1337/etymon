import 'dart:math';

/// Decisão D21 da bíblia. Os widgets nativos repetem esta data.
final dataLancamento = DateTime(2026, 12, 24);

/// Palavras já liberadas no dia do lançamento: 30 de cada tema (D23). São as
/// posições 1 a 31 e, por a sequência ser circular, as 299 do fim do arquivo.
const liberadasNoLancamento = 330;

/// Dias inteiros desde o lançamento, na data local do aparelho. Antes do
/// lançamento, vale zero. O UTC evita erro de um dia no horário de verão.
int diasDesdeLancamento(DateTime agora) {
  final hoje = DateTime.utc(agora.year, agora.month, agora.day);
  final inicio = DateTime.utc(
    dataLancamento.year,
    dataLancamento.month,
    dataLancamento.day,
  );
  return max(0, hoje.difference(inicio).inDays);
}

/// Posição da palavra do dia, a partir de 1 (seção 3.1 da bíblia).
int posicaoHoje(DateTime agora, int total) =>
    (30 + diasDesdeLancamento(agora)) % total + 1;
