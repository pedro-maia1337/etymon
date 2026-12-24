import '../dados/acervo.dart';

/// Notificação diária (F7).
abstract interface class Notificacoes {
  /// Prepara o serviço. [aoTocar] é chamado quando a pessoa toca em um aviso,
  /// inclusive quando o toque é o que abre o app.
  Future<void> iniciar({required void Function() aoTocar});

  /// Pede a permissão, se preciso, e programa os avisos. Devolve `false` se a
  /// pessoa ou o sistema não permitir, e lança um erro se a programação falhar.
  Future<bool> ligar(Acervo acervo);

  /// Refaz os avisos dos próximos dias, sem pedir permissão. Devolve `false`
  /// se a permissão tiver sido retirada.
  Future<bool> reprogramar(Acervo acervo);

  Future<void> desligar();

  /// Se o celular permite avisos agora. Não pede nada à pessoa.
  Future<bool> permitida();

  Future<void> abrirAjustesDoSistema();
}

/// Não faz nada. Usada nos testes.
class SemNotificacoes implements Notificacoes {
  const SemNotificacoes();

  @override
  Future<void> iniciar({required void Function() aoTocar}) async {}

  @override
  Future<bool> ligar(Acervo acervo) async => true;

  @override
  Future<bool> reprogramar(Acervo acervo) async => true;

  @override
  Future<void> desligar() async {}

  @override
  Future<bool> permitida() async => true;

  @override
  Future<void> abrirAjustesDoSistema() async {}
}
