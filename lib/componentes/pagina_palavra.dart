import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../dados/conteudo.dart';
import '../dados/formatos.dart';
import '../dados/palavra.dart';
import '../design/cores.dart';
import '../design/desenhos.dart';
import '../design/tipografia.dart';
import '../estado/estado_app.dart';
import '../navegacao.dart';
import '../servicos/compartilhar.dart';
import 'campo.dart';
import 'caneluras.dart';
import 'icone.dart';
import 'linha_palavra.dart';

/// O que T2 e T5 têm em comum: campo verde com a letra inscrita, C3 e C5.
class PaginaPalavra extends StatefulWidget {
  const PaginaPalavra({
    super.key,
    required this.palavra,
    required this.barra,
    this.revelar,
  });

  final Palavra palavra;

  /// Primeira linha do campo, com 48 de altura ou mais.
  final Widget barra;

  /// De 0 a 1, enquanto a letra se forma. Nulo: ela já está pronta.
  final Animation<double>? revelar;

  @override
  State<PaginaPalavra> createState() => _PaginaPalavraState();
}

class _PaginaPalavraState extends State<PaginaPalavra> {
  final _rolagem = ScrollController();
  final _campo = GlobalKey();
  double? _alturaCampo;
  late _LetraViva _letra = _LetraViva(_rolagem, widget.revelar);

  @override
  void didUpdateWidget(PaginaPalavra antiga) {
    super.didUpdateWidget(antiga);
    if (antiga.revelar == widget.revelar) return;
    _letra.dispose();
    _letra = _LetraViva(_rolagem, widget.revelar);
  }

  static const _alturaAcoes = 52.0;

  @override
  void dispose() {
    _letra.dispose();
    _rolagem.dispose();
    super.dispose();
  }

  void _medirCampo() {
    if (!mounted) return;
    final altura = _campo.currentContext?.size?.height;
    if (altura != _alturaCampo) setState(() => _alturaCampo = altura);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _medirCampo());
    final alturaCampo = _alturaCampo ?? MediaQuery.paddingOf(context).top + 521;
    final base = MediaQuery.paddingOf(context).bottom + 16;
    return LayoutBuilder(
      builder: (context, limites) {
        final fixa = limites.maxHeight - base - _alturaAcoes;
        final borda = alturaCampo - _alturaAcoes / 2;
        // Se a borda do campo passa da dobra, C5 espera por ela, para não
        // cobrir a palavra.
        double topo(double rolado) => borda > fixa
            ? math.max(fixa, borda - rolado)
            : borda + (fixa - borda) * (rolado / 160).clamp(0.0, 1.0);
        return Stack(
          children: [
            SingleChildScrollView(
              controller: _rolagem,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KeyedSubtree(
                    key: _campo,
                    child: _CampoPalavra(
                      palavra: widget.palavra,
                      barra: widget.barra,
                      letra: _letra,
                    ),
                  ),
                  _Corpo(palavra: widget.palavra),
                  // Folga para C5 não cobrir tema e origem.
                  SizedBox(height: 100 + MediaQuery.paddingOf(context).bottom),
                ],
              ),
            ),
            // Os ícones da barra de status são claros: o verde fica atrás deles.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: MediaQuery.paddingOf(context).top,
              child: ColoredBox(color: Cores.de(context).campo),
            ),
            // C5 sai da borda do campo e para perto da base, junto com o dedo.
            AnimatedBuilder(
              animation: _rolagem,
              builder: (context, child) {
                return Positioned(
                  right: 24,
                  top: topo(_rolagem.hasClients ? _rolagem.offset : 0),
                  child: child!,
                );
              },
              child: AcoesPalavra(palavra: widget.palavra),
            ),
          ],
        );
      },
    );
  }
}

/// A letra inscrita em T2 e T5: forma-se com [revelar] e, ao rolar, afina junto
/// com o dedo até virar só sulco.
class _LetraViva extends ChangeNotifier implements ValueListenable<Inscricao> {
  _LetraViva(this.rolagem, this.revelar) {
    rolagem.addListener(notifyListeners);
    revelar?.addListener(notifyListeners);
  }

  static const _some = 260.0;

  final ScrollController rolagem;
  final Animation<double>? revelar;

  @override
  Inscricao get value {
    final rolado = rolagem.hasClients ? rolagem.offset : 0.0;
    final resta = 1 - (rolado / _some).clamp(0.0, 1.0);
    final t = revelar?.value ?? 1;
    return Inscricao((x) => resta * Inscricao.revelar(t, x));
  }

  @override
  void dispose() {
    rolagem.removeListener(notifyListeners);
    revelar?.removeListener(notifyListeners);
    super.dispose();
  }
}

/// Itens 1 a 3 de C3, no campo verde.
class _CampoPalavra extends StatelessWidget {
  const _CampoPalavra({
    required this.palavra,
    required this.barra,
    required this.letra,
  });

  final Palavra palavra;
  final Widget barra;
  final ValueListenable<Inscricao> letra;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    return Campo(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          barra,
          const SizedBox(height: 5),
          Caneluras.letra(
            palavra: palavra.palavra,
            sulcos: 55,
            altura: 250,
            alturaLetra: 238,
            inscricao: letra,
            cor: cores.pastelNoCampo,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 40),
            child: ConstrainedBox(
              // O campo tem a mesma altura com palavra curta ou longa.
              constraints: const BoxConstraints(minHeight: 164),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    romano(palavra.id),
                    semanticsLabel: '${palavra.id}',
                    style: Tipografia.leitura.copyWith(
                      color: cores.pastelNoCampo,
                    ),
                  ),
                  Semantics(
                    header: true,
                    child: _PalavraGrande(palavra.palavra),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    palavra.classe,
                    style: Tipografia.meta.copyWith(color: cores.pastelNoCampo),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Item 2 de C3, em uma linha. Ocupa a largura do texto, até 108 de corpo.
class _PalavraGrande extends StatelessWidget {
  const _PalavraGrande(this.palavra);

  final String palavra;

  static const _maior = 108.0;

  @override
  Widget build(BuildContext context) {
    final estilo = Tipografia.palavra.copyWith(
      color: Cores.de(context).sobreCampo,
    );
    // Com o texto do sistema ampliado, palavras curtas podem passar de 108.
    final maior = math.max(
      _maior,
      MediaQuery.textScalerOf(context).scale(estilo.fontSize!),
    );
    return LayoutBuilder(
      builder: (context, limites) {
        final medidor = TextPainter(
          text: TextSpan(text: palavra, style: estilo),
          textDirection: TextDirection.ltr,
        )..layout();
        final largura = medidor.width;
        medidor.dispose();
        final cabe = estilo.fontSize! * (limites.maxWidth - 2) / largura;
        return Text(
          palavra,
          maxLines: 1,
          softWrap: false,
          textScaler: TextScaler.noScaling,
          style: estilo.copyWith(fontSize: math.min(maior, cabe)),
        );
      },
    );
  }
}

/// Itens 4 a 9 de C3.
class _Corpo extends StatelessWidget {
  const _Corpo({required this.palavra});

  final Palavra palavra;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    final acervo = Escopo.de(context).acervo;
    final leitura = Tipografia.leitura.copyWith(color: cores.texto);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 24,
        children: [
          Text(
            palavra.resumo,
            style: Tipografia.resumo.copyWith(color: cores.texto),
          ),
          Text(palavra.significado, style: leitura),
          if (palavra.etimo case final etimo?)
            Text(etimo, style: Tipografia.etimo.copyWith(color: cores.verde)),
          Text(palavra.historia, style: leitura),
          if (palavra.relacionadas.isNotEmpty) _Relacionadas(palavra),
          _Separados(
            itens: [
              _LinkCategoria(acervo.temaDe(palavra)),
              _LinkCategoria(acervo.origemDe(palavra)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Item 8 de C3. As palavras já liberadas abrem T5; as outras são só texto.
class _Relacionadas extends StatelessWidget {
  const _Relacionadas(this.palavra);

  final Palavra palavra;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    final acervo = Escopo.de(context).acervo;
    final ligadas = [for (final r in palavra.relacionadas) ?acervo.liberada(r)];
    final citadas = [
      for (final r in palavra.relacionadas)
        if (acervo.liberada(r) == null) r,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Relacionadas',
          style: Tipografia.meta.copyWith(color: cores.textoSuave),
        ),
        const SizedBox(height: 4),
        for (final p in ligadas) LinhaPalavra(p),
        if (ligadas.isNotEmpty && citadas.isNotEmpty)
          const SizedBox(height: 12),
        if (citadas.isNotEmpty)
          _Separados(
            itens: [
              for (final r in citadas)
                Text(
                  r,
                  style: Tipografia.leitura.copyWith(color: cores.texto),
                  textWidthBasis: TextWidthBasis.longestLine,
                ),
            ],
          ),
        if (acervo.familiaDe(palavra) case final familia?)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: _LinkFamilia(familia, palavra),
          ),
      ],
    );
  }
}

class _LinkFamilia extends StatelessWidget {
  const _LinkFamilia(this.familia, this.palavra);

  final Familia familia;
  final Palavra palavra;

  @override
  Widget build(BuildContext context) {
    final verde = Cores.de(context).verde;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: EdgeInsets.zero,
          foregroundColor: verde,
          textStyle: Tipografia.botao,
          shape: const RoundedRectangleBorder(),
        ),
        onPressed: () => abrirFamilia(context, familia, palavra),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            Flexible(child: Text('Ver a família de ${familia.raiz}')),
            Icone(Icones.seta, cor: verde),
          ],
        ),
      ),
    );
  }
}

/// Itens na mesma linha, com um interponto entre eles.
class _Separados extends StatelessWidget {
  const _Separados({required this.itens});

  final List<Widget> itens;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 10,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      // O interponto acompanha o item anterior: nunca começa uma linha.
      for (final item in itens.take(itens.length - 1))
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            Flexible(child: item),
            Interponto(cor: Cores.de(context).controle),
          ],
        ),
      itens.last,
    ],
  );
}

class _LinkCategoria extends StatelessWidget {
  const _LinkCategoria(this.categoria);

  final Categoria categoria;

  @override
  Widget build(BuildContext context) => TextButton(
    style: TextButton.styleFrom(
      minimumSize: const Size(48, 48),
      padding: EdgeInsets.zero,
      foregroundColor: Cores.de(context).verde,
      textStyle: Tipografia.botao,
      shape: const RoundedRectangleBorder(),
    ),
    onPressed: () => abrirCategoria(context, categoria),
    child: Text(categoria.nome, textWidthBasis: TextWidthBasis.longestLine),
  );
}

/// C5 Ações: favoritar e compartilhar.
class AcoesPalavra extends StatelessWidget {
  const AcoesPalavra({super.key, required this.palavra});

  final Palavra palavra;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    final estado = Escopo.de(context);
    final favorita = estado.ehFavorita(palavra);
    final semMovimento = MediaQuery.disableAnimationsOf(context);
    return Material(
      color: cores.texto,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.5,
        child: SizedBox(
          height: 52,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                button: true,
                toggled: favorita,
                child: InkWell(
                  onTap: () => estado.alternarFavorita(palavra),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Row(
                      spacing: 10,
                      children: [
                        TweenAnimationBuilder(
                          tween: Tween(end: favorita ? 1.0 : 0.0),
                          duration: Duration(
                            milliseconds: semMovimento ? 0 : 150,
                          ),
                          builder: (context, cheio, _) => Stack(
                            children: [
                              Icone(Icones.favoritos, cor: cores.sobreVerde),
                              Opacity(
                                opacity: cheio,
                                child: Icone(
                                  Icones.favoritos,
                                  cor: cores.marcadorCheio,
                                  cheio: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          favorita ? 'Favoritada' : 'Favoritar',
                          style: Tipografia.botao.copyWith(
                            color: cores.sobreVerde,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Container(width: 1, height: 20, color: cores.controle),
              Semantics(
                button: true,
                label: 'Compartilhar',
                child: Tooltip(
                  message: 'Compartilhar',
                  excludeFromSemantics: true,
                  child: InkWell(
                    onTap: () => compartilhar(palavra),
                    child: SizedBox(
                      width: 58,
                      height: 52,
                      child: Center(
                        child: Icone(
                          Icones.compartilhar,
                          cor: cores.sobreVerde,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
