import 'package:flutter/material.dart';

import '../componentes/campo.dart';
import '../componentes/folha.dart';
import '../componentes/guia_widget.dart';
import '../componentes/icone.dart';
import '../componentes/linha_ajuste.dart';
import '../design/cores.dart';
import '../design/desenhos.dart';
import '../design/tipografia.dart';
import '../estado/estado_app.dart';

/// A mesma do `pubspec.yaml`; um teste compara as duas.
const versaoApp = '0.1.0';

const _temas = {
  ThemeMode.system: 'Sistema',
  ThemeMode.light: 'Claro',
  ThemeMode.dark: 'Escuro',
};

/// T6 Ajustes.
class AjustesTela extends StatelessWidget {
  const AjustesTela({super.key});

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    final estado = Escopo.de(context);
    return Scaffold(
      body: VerdeNoAlto(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CampoTitulo(titulo: 'Ajustes', comVoltar: true),
              const SizedBox(height: 12),
              LinhaAjuste.valor(
                nome: 'Aparência',
                valor: _temas[estado.modoTema]!,
                aoTocar: () => mostrarFolha<void>(
                  context,
                  titulo: 'Aparência',
                  conteudo: (_) => const _EscolhaAparencia(),
                ),
              ),
              LinhaAjuste.chave(
                nome: 'Notificação diária',
                ligada: estado.notificacaoLigada,
                aoTocar: () =>
                    estado.definirNotificacao(!estado.notificacaoLigada),
              ),
              if (estado.notificacaoBloqueada)
                _AvisoBloqueio(
                  aoAbrirAjustes: estado.notificacoes.abrirAjustesDoSistema,
                ),
              const _Rotulo('Widget'),
              LinhaAjuste.link(
                nome: 'Como adicionar o widget',
                aoTocar: () => abrirGuiaWidget(context),
              ),
              const _Rotulo('Sobre'),
              const LinhaAjuste.valor(nome: 'Versão', valor: versaoApp),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Text(
                  'Etimologias conferidas com o Wiktionary (CC BY-SA) e o '
                  'Online Etymology Dictionary.',
                  style: Tipografia.meta.copyWith(color: cores.textoSuave),
                ),
              ),
              SizedBox(height: MediaQuery.paddingOf(context).bottom),
            ],
          ),
        ),
      ),
    );
  }
}

class _Rotulo extends StatelessWidget {
  const _Rotulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 32, 24, 4),
    child: Semantics(
      header: true,
      child: Text(
        texto,
        style: Tipografia.meta.copyWith(color: Cores.de(context).textoSuave),
      ),
    ),
  );
}

/// C10, permissão negada.
class _AvisoBloqueio extends StatelessWidget {
  const _AvisoBloqueio({required this.aoAbrirAjustes});

  final VoidCallback aoAbrirAjustes;

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: cores.linha)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              'As notificações estão bloqueadas nos ajustes do celular.',
              style: Tipografia.interface.copyWith(color: cores.textoSuave),
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 52),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              backgroundColor: cores.texto,
              foregroundColor: cores.sobreVerde,
              textStyle: Tipografia.botao,
              shape: const StadiumBorder(),
            ),
            onPressed: aoAbrirAjustes,
            child: const Text('Abrir ajustes'),
          ),
        ],
      ),
    );
  }
}

/// C10, escolha de aparência. Vale na hora, sem confirmar.
class _EscolhaAparencia extends StatelessWidget {
  const _EscolhaAparencia();

  @override
  Widget build(BuildContext context) {
    final cores = Cores.de(context);
    final estado = Escopo.de(context);
    return Column(
      children: [
        for (final MapEntry(key: modo, value: nome) in _temas.entries)
          MergeSemantics(
            child: Semantics(
              inMutuallyExclusiveGroup: true,
              checked: modo == estado.modoTema,
              child: InkWell(
                highlightColor: cores.pastel,
                splashColor: Colors.transparent,
                onTap: () => estado.definirTema(modo),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 60),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: cores.linha)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          nome,
                          style: modo == estado.modoTema
                              ? Tipografia.botao.copyWith(color: cores.verde)
                              : Tipografia.interface.copyWith(
                                  color: cores.texto,
                                ),
                        ),
                      ),
                      if (modo == estado.modoTema)
                        Icone(Icones.visto, cor: cores.verde),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
