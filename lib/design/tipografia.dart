import 'package:flutter/painting.dart';

/// Estilos de texto da seção 9.5 da bíblia. A cor é definida por quem usa.
abstract final class Tipografia {
  static const garamond = 'EB Garamond';

  /// Se alguma letra de [texto] desce abaixo da linha de base.
  static bool temCauda(String texto) => texto.contains(RegExp('[gjpqç]'));

  static const titulo = TextStyle(
    fontFamily: garamond,
    fontSize: 76,
    height: 80 / 76,
    fontWeight: FontWeight.w400,
    letterSpacing: -.015 * 76,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Categorias de nome longo, em T8.
  static const tituloLongo = TextStyle(
    fontFamily: garamond,
    fontSize: 56,
    height: 58 / 56,
    fontWeight: FontWeight.w400,
    letterSpacing: -.015 * 56,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Origens de nome mais longo, em T10.
  static const tituloMenor = TextStyle(
    fontFamily: garamond,
    fontSize: 40,
    height: 44 / 40,
    fontWeight: FontWeight.w400,
    letterSpacing: -.015 * 40,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Nome do app em T1 e números de C9.
  static const abertura = TextStyle(
    fontFamily: garamond,
    fontSize: 48,
    height: 52 / 48,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const fraseBoasVindas = TextStyle(
    fontFamily: garamond,
    fontStyle: FontStyle.italic,
    fontSize: 26,
    height: 34 / 26,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const botao = TextStyle(
    fontFamily: 'Commissioner',
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const palavraWidgetPequeno = TextStyle(
    fontFamily: garamond,
    fontSize: 22,
    height: 26 / 22,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const resumoWidgetPequeno = TextStyle(
    fontFamily: garamond,
    fontStyle: FontStyle.italic,
    fontSize: 14,
    height: 18 / 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Cresce ou diminui até a largura do texto; ver PaginaPalavra.
  static const palavra = TextStyle(
    fontFamily: garamond,
    fontSize: 64,
    height: 1.02,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const etimo = TextStyle(
    fontFamily: garamond,
    fontSize: 32,
    height: 38 / 32,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const resumo = TextStyle(
    fontFamily: garamond,
    fontStyle: FontStyle.italic,
    fontSize: 22,
    height: 30 / 22,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Palavras de T9: as liberadas e as só citadas.
  static const ramo = TextStyle(
    fontFamily: garamond,
    fontSize: 34,
    height: 38 / 34,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const ramoCitado = TextStyle(
    fontFamily: garamond,
    fontSize: 24,
    height: 30 / 24,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const item = TextStyle(
    fontFamily: garamond,
    fontSize: 28,
    height: 32 / 28,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const resumoLista = TextStyle(
    fontFamily: garamond,
    fontStyle: FontStyle.italic,
    fontSize: 17,
    height: 24 / 17,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const leitura = TextStyle(
    fontFamily: garamond,
    fontSize: 19,
    height: 30 / 19,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const interface = TextStyle(
    fontFamily: 'Commissioner',
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const meta = TextStyle(
    fontFamily: 'Commissioner',
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const aba = TextStyle(
    fontFamily: 'Commissioner',
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );
}
