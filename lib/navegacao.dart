import 'package:flutter/material.dart';

import 'dados/conteudo.dart';
import 'dados/palavra.dart';
import 'telas/ajustes_tela.dart';
import 'telas/categoria_tela.dart';
import 'telas/detalhe_tela.dart';

final navegador = GlobalKey<NavigatorState>();

Future<void> _abrir(BuildContext context, Widget tela) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => tela));

/// T5
Future<void> abrirDetalhe(BuildContext context, Palavra palavra) =>
    _abrir(context, DetalheTela(palavra: palavra));

/// T6
Future<void> abrirAjustes(BuildContext context) =>
    _abrir(context, const AjustesTela());

/// T8
Future<void> abrirCategoria(BuildContext context, Categoria categoria) =>
    _abrir(context, CategoriaTela(categoria: categoria));
