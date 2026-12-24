import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _canal = MethodChannel('etymon/widget');

/// Abre o pedido do sistema para adicionar C11. Falso onde ele não existe: no
/// iOS e em algumas telas iniciais do Android.
Future<bool> pedirWidget() async {
  try {
    return await _canal.invokeMethod<bool>('adicionar') ?? false;
  } on MissingPluginException {
    return false;
  } on PlatformException catch (erro) {
    debugPrint('Pedido de widget falhou: $erro');
    return false;
  }
}

/// [abrirHoje] é chamado no toque no widget com o app já aberto.
void ouvirWidget(VoidCallback abrirHoje) =>
    _canal.setMethodCallHandler((chamada) async {
      if (chamada.method == 'abrirHoje') abrirHoje();
    });
