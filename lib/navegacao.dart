import 'package:flutter/material.dart';

import 'dados/conteudo.dart';
import 'dados/palavra.dart';
import 'telas/acaso_tela.dart';
import 'telas/ajustes_tela.dart';
import 'telas/categoria_tela.dart';
import 'telas/detalhe_tela.dart';
import 'telas/familia_tela.dart';
import 'telas/mapa_tela.dart';

final navegador = GlobalKey<NavigatorState>();

Future<void> _abrir(BuildContext context, Widget tela) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => tela));

/// T5
Future<void> abrirDetalhe(BuildContext context, Palavra palavra) =>
    _abrir(context, DetalheTela(palavra: palavra));

/// T5, com uma palavra sorteada.
Future<void> abrirAcaso(BuildContext context) =>
    _abrir(context, const AcasoTela());

/// T6
Future<void> abrirAjustes(BuildContext context) =>
    _abrir(context, const AjustesTela());

/// T9, a partir de uma das palavras da família.
Future<void> abrirFamilia(
  BuildContext context,
  Familia familia,
  Palavra palavra,
) => _abrir(context, FamiliaTela(familia: familia, origem: palavra));

/// T10
Future<void> abrirMapa(BuildContext context) =>
    _abrir(context, const MapaTela());

/// T8
Future<void> abrirCategoria(BuildContext context, Categoria categoria) =>
    _abrir(context, CategoriaTela(categoria: categoria));
