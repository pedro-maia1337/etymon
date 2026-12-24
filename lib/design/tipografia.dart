import 'package:flutter/painting.dart';

/// Estilos de texto da seção 9.5 da bíblia. A cor é definida por quem usa.
abstract final class Tipografia {
  static const garamond = 'EB Garamond';

  static const titulo = TextStyle(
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

  static const palavra = TextStyle(
    fontFamily: garamond,
    fontSize: 64,
    height: 68 / 64,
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
