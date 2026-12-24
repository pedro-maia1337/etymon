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
}
