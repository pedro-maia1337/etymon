import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../componentes/campo.dart';
import '../componentes/icone.dart';
import '../dados/conteudo.dart';
import '../dados/palavra.dart';
import '../design/cores.dart';
import '../design/tipografia.dart';
import '../estado/estado_app.dart';
import '../navegacao.dart';

/// T9 Família: os sulcos descem da raiz e se dividem até cada palavra.
class FamiliaTela extends StatefulWidget {
  const FamiliaTela({super.key, required this.familia, required this.origem});

  final Familia familia;

  /// De onde a pessoa veio. O toque nela volta.
  final Palavra origem;

  @override
  State<FamiliaTela> createState() => _FamiliaTelaState();
}

class _FamiliaTelaState extends State<FamiliaTela>
    with SingleTickerProviderStateMixin {
  late final _crescer = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );
  late final _curva = CurvedAnimation(parent: _crescer, curve: Curves.easeOut);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _crescer.value = 1;
    } else if (_crescer.isDismissed) {
      _crescer.forward();
    }
  }

  @override
  void dispose() {
    _curva.dispose();
    _crescer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    final acervo = Escopo.de(context).acervo;
    final familia = widget.familia;
    final liberadas = [
      for (final nome in familia.palavras) ?acervo.liberada(nome),
    ];
    final citadas = [
      for (final nome in familia.palavras)
        if (acervo.liberada(nome) == null) nome,
    ];
    final feixes = [
      for (final _ in liberadas) _Feixe.liberada,
      for (final _ in citadas) _Feixe.citada,
    ];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // A tela é toda verde: os ícones da base também são claros.
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: cores.campo,
        body: VerdeNoAlto(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + 24,
            ),
            child: Campo(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const BarraVoltar(texto: 'Família'),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 10,
                      children: [
                        TituloCampo(familia.raiz),
                        Text(
                          '${familia.lingua}, ${familia.sentido}',
                          style: Tipografia.resumo.copyWith(
                            color: cores.pastelNoCampo,
                          ),
                        ),
                      ],
                    ),
                  ),
                  for (final (i, feixe) in feixes.indexed)
                    CustomPaint(
                      painter: _RamoPainter(
                        feixes: feixes,
                        indice: i,
                        centro: _centro(context, i, feixe),
                        cor: cores.pastelNoCampo,
                        crescer: _curva,
                      ),
                      child: feixe == _Feixe.liberada
                          ? _Liberada(
                              liberadas[i],
                              acima: _acima(i),
                              atual: liberadas[i].id == widget.origem.id,
                            )
                          : _Citada(citadas[i - liberadas.length]),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// O primeiro ramo precisa de altura para a curva.
  static double _acima(int indice) => indice == 0 ? 46 : 44;

  /// Altura em que o feixe encontra o nome, no meio das letras minúsculas.
  static double _centro(BuildContext context, int indice, _Feixe feixe) {
    final escala = MediaQuery.textScalerOf(context);
    return feixe == _Feixe.liberada
        ? _acima(indice) + escala.scale(34) * 38 / 34 * .56
        : _Citada.margem + escala.scale(24) * 30 / 24 * .56;
  }
}

/// Quantos sulcos levam a uma palavra, e como são.
enum _Feixe {
  liberada(5, 3, 1),
  citada(2, 1, .75);

  const _Feixe(this.sulcos, this.traco, this.opacidade);

  final int sulcos;
  final double traco;
  final double opacidade;
}

const _inicioNome = 150.0;

class _Liberada extends StatelessWidget {
  const _Liberada(this.palavra, {required this.acima, required this.atual});

  final Palavra palavra;
  final double acima;
  final bool atual;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    return Padding(
      padding: EdgeInsets.only(left: _inicioNome, top: acima, right: 20),
      child: MergeSemantics(
        child: Semantics(
          button: true,
          selected: atual,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              highlightColor: cores.pastelNoCampo.withValues(alpha: .24),
              splashColor: Colors.transparent,
              onTap: () => atual
                  ? Navigator.of(context).pop()
                  : abrirDetalhe(context, palavra),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        spacing: 8,
                        children: [
                          Text(
                            palavra.palavra,
                            style: Tipografia.ramo.copyWith(
                              color: cores.sobreCampo,
                            ),
                          ),
                          if (atual) Interponto(cor: cores.pastelNoCampo),
                        ],
                      ),
                    ),
                    // Afasta a cauda de p e g do resumo.
                    const SizedBox(height: 3),
                    Text(
                      palavra.resumo,
                      style: Tipografia.resumoLista.copyWith(
                        height: 22 / 17,
                        color: cores.pastelNoCampo,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Citada extends StatelessWidget {
  const _Citada(this.nome);

  static const margem = 16.0;

  final String nome;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: _inicioNome, top: margem, right: 20),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          nome,
          style: Tipografia.ramoCitado.copyWith(
            color: Cores.de(context).pastelNoCampo,
          ),
        ),
      ),
    ),
  );
}

/// A parte do tronco ao lado de uma palavra: o feixe dela, que vira para a
/// direita, e os das seguintes, que continuam descendo.
class _RamoPainter extends CustomPainter {
  _RamoPainter({
    required this.feixes,
    required this.indice,
    required this.centro,
    required this.cor,
    required this.crescer,
  }) : super(repaint: crescer);

  final List<_Feixe> feixes;
  final int indice;
  final double centro;
  final Color cor;
  final Animation<double> crescer;

  static const _passo = 5.0;
  static const _esquerda = 24.0;

  @override
  void paint(Canvas canvas, Size size) {
    // Cada linha cresce depois da anterior.
    final parte = (crescer.value * feixes.length - indice).clamp(0.0, 1.0);
    if (parte == 0) return;
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width, size.height * parte));

    // O primeiro ramo sai do lado direito do tronco.
    final restantes = feixes.skip(indice).fold(0, (n, f) => n + f.sulcos);
    var x = _esquerda + restantes * _passo - _passo / 2;
    for (var i = indice; i < feixes.length; i++) {
      final feixe = feixes[i];
      final tinta = Paint()
        ..color = cor.withValues(alpha: feixe.opacidade)
        ..strokeWidth = feixe.traco
        ..style = PaintingStyle.stroke;
      final meio = (feixe.sulcos - 1) / 2;
      for (var s = 0; s < feixe.sulcos; s++, x -= _passo) {
        if (i > indice) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), tinta);
          continue;
        }
        final y = centro + (s - meio) * _passo;
        final raio = math.min(10 + s * _passo, y);
        canvas.drawPath(
          Path()
            ..moveTo(x, 0)
            ..lineTo(x, y - raio)
            ..arcToPoint(
              Offset(x + raio, y),
              radius: Radius.circular(raio),
              clockwise: false,
            )
            ..lineTo(_inicioNome - 12, y),
          tinta,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_RamoPainter antigo) =>
      antigo.indice != indice ||
      antigo.centro != centro ||
      antigo.cor != cor ||
      antigo.feixes.length != feixes.length;
}
