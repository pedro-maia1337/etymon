import 'package:flutter/material.dart';

import '../design/cores.dart';
import '../design/desenhos.dart';
import '../design/tipografia.dart';
import 'icone.dart';

/// C7 Campo de busca, sobre o campo verde.
class CampoBusca extends StatefulWidget {
  const CampoBusca({super.key, required this.controle, required this.aoMudar});

  final TextEditingController controle;

  /// Chamado quando a pessoa digita ou limpa.
  final VoidCallback aoMudar;

  @override
  State<CampoBusca> createState() => _CampoBuscaState();
}

class _CampoBuscaState extends State<CampoBusca> {
  static const _dica = 'Buscar uma palavra';

  final _foco = FocusNode();

  @override
  void dispose() {
    _foco.dispose();
    super.dispose();
  }

  void _limpar() {
    widget.controle.clear();
    widget.aoMudar();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_foco, widget.controle]),
    builder: (context, _) {
      final cores = Cores.de(context);
      final preenchido = widget.controle.text.isNotEmpty;
      final claro = preenchido || _foco.hasFocus;
      return Semantics(
        // Com texto, a dica some e o campo ficaria sem nome.
        label: preenchido ? _dica : null,
        child: TextField(
          controller: widget.controle,
          focusNode: _foco,
          onChanged: (_) => widget.aoMudar(),
          onTapOutside: (_) => _foco.unfocus(),
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: TextInputAction.search,
          textAlignVertical: TextAlignVertical.center,
          cursorColor: cores.verde,
          style: Tipografia.interface.copyWith(color: cores.texto),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: claro
                ? cores.superficie
                : cores.pastelNoCampo.withValues(alpha: .16),
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(100)),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.fromLTRB(0, 14, 18, 14),
            hintText: _dica,
            hintMaxLines: 2,
            maintainHintSize: false,
            hintStyle: Tipografia.interface.copyWith(
              color: claro ? cores.textoSuave : cores.sobreCampo,
            ),
            prefixIconConstraints: const BoxConstraints(),
            prefixIcon: Padding(
              // O TextField já deixa 4 entre o ícone e o texto.
              padding: const EdgeInsets.only(left: 18, right: 8),
              child: Icone(
                Icones.buscar,
                cor: claro ? cores.verde : cores.sobreCampo,
              ),
            ),
            suffixIconConstraints: const BoxConstraints(),
            suffixIcon: preenchido ? _BotaoLimpar(aoTocar: _limpar) : null,
          ),
        ),
      );
    },
  );
}

class _BotaoLimpar extends StatelessWidget {
  const _BotaoLimpar({required this.aoTocar});

  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    return Padding(
      padding: const EdgeInsets.only(right: 2),
      child: IconButton(
        tooltip: 'Limpar',
        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
        onPressed: aoTocar,
        icon: DecoratedBox(
          decoration: BoxDecoration(
            color: cores.pastel,
            shape: BoxShape.circle,
          ),
          child: SizedBox.square(
            dimension: 24,
            child: Center(
              child: Icone(Icones.limpar, cor: cores.verde, tamanho: 20),
            ),
          ),
        ),
      ),
    );
  }
}
