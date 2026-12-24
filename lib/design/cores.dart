import 'package:flutter/material.dart';

/// Cores da seção 9.4 da bíblia, com as exceções do tema escuro.
class Cores {
  const Cores._({
    required this.fundo,
    required this.superficie,
    required this.pastel,
    required this.linha,
    required this.controle,
    required this.campo,
    required this.verde,
    required this.sobreVerde,
    required this.texto,
    required this.textoSuave,
    required this.pastelNoCampo,
    required this.sobreCampo,
    required this.quadroWidget,
    required this.quadroIcone,
    required this.botaoNoCampo,
    required this.sobreBotaoNoCampo,
    required this.marcadorCheio,
    required this.veu,
    required this.blocoEscuro,
    required this.sobreBlocoEscuro,
    required this.figuraBlocoEscuro,
    required this.blocoClaro,
  });

  final Color fundo;
  final Color superficie;
  final Color pastel;
  final Color linha;
  final Color controle;
  final Color campo;
  final Color verde;
  final Color sobreVerde;
  final Color texto;
  final Color textoSuave;

  /// `pastel` e `sobreVerde` quando usados sobre [campo].
  final Color pastelNoCampo;
  final Color sobreCampo;

  /// Quadro que mostra o widget em T1.
  final Color quadroWidget;
  final Color quadroIcone;

  /// "Adicionar widget" em T1.
  final Color botaoNoCampo;
  final Color sobreBotaoNoCampo;

  /// C5, quando favoritada.
  final Color marcadorCheio;

  /// Véu atrás das folhas.
  final Color veu;

  /// Blocos de C13. O bloco verde usa as cores de [campo]; no claro, o nome
  /// fica em [texto] e a figura em [verde].
  final Color blocoEscuro;
  final Color sobreBlocoEscuro;
  final Color figuraBlocoEscuro;
  final Color blocoClaro;

  static Cores de(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? escuro : claro;

  static const claro = Cores._(
    fundo: Color(0xFFEAF1E7),
    superficie: Color(0xFFF6F9F4),
    pastel: Color(0xFFD5E3D0),
    linha: Color(0xFFBFD0BB),
    controle: Color(0xFF6F8B75),
    campo: Color(0xFF3C5E47),
    verde: Color(0xFF3C5E47),
    sobreVerde: Color(0xFFF6F9F4),
    texto: Color(0xFF1E2B22),
    textoSuave: Color(0xFF506056),
    pastelNoCampo: Color(0xFFD5E3D0),
    sobreCampo: Color(0xFFF6F9F4),
    quadroWidget: Color(0xFFD5E3D0),
    quadroIcone: Color(0xFFEAF1E7),
    botaoNoCampo: Color(0xFFF6F9F4),
    sobreBotaoNoCampo: Color(0xFF3C5E47),
    marcadorCheio: Color(0xFFD5E3D0),
    veu: Color(0x8F1E2B22),
    blocoEscuro: Color(0xFF1E2B22),
    sobreBlocoEscuro: Color(0xFFF6F9F4),
    figuraBlocoEscuro: Color(0xFFD5E3D0),
    blocoClaro: Color(0xFFD5E3D0),
  );

  static const escuro = Cores._(
    fundo: Color(0xFF141C17),
    superficie: Color(0xFF1C2620),
    pastel: Color(0xFF29372E),
    linha: Color(0xFF3A4A40),
    controle: Color(0xFF6F8A76),
    campo: Color(0xFF2F4D3A),
    verde: Color(0xFFA9C7AB),
    sobreVerde: Color(0xFF141C17),
    texto: Color(0xFFE6EDE4),
    textoSuave: Color(0xFFA6B6A9),
    pastelNoCampo: Color(0xFFA9C7AB),
    sobreCampo: Color(0xFFE6EDE4),
    quadroWidget: Color(0xFF1C2620),
    quadroIcone: Color(0xFF29372E),
    botaoNoCampo: Color(0xFFE6EDE4),
    sobreBotaoNoCampo: Color(0xFF141C17),
    marcadorCheio: Color(0xFF3C5E47),
    veu: Color(0xAD080C09),
    blocoEscuro: Color(0xFFA9C7AB),
    sobreBlocoEscuro: Color(0xFF141C17),
    figuraBlocoEscuro: Color(0xFF141C17),
    blocoClaro: Color(0xFF1C2620),
  );
}
