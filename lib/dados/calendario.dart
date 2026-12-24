import 'dart:math';

/// Data provisória, a mesma do dia simulado na seção 10 da bíblia.
/// A definitiva ainda está em aberto (seção 11).
final dataLancamento = DateTime(2027, 1, 1);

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
