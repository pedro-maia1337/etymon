import 'package:etymon/dados/acervo.dart';
import 'package:etymon/estado/estado_app.dart';
import 'package:etymon/servicos/notificacoes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoio.dart';

class _Bloqueadas extends SemNotificacoes {
  const _Bloqueadas();

  @override
  Future<bool> ligar(Acervo acervo) async => false;
}

void main() {
  test('favoritos: a mais recente primeiro, e ficam guardados', () async {
    final estado = await criarEstado();
    final [a, b, ...] = estado.acervo.liberadas;
    estado
      ..alternarFavorita(a)
      ..alternarFavorita(b);
    expect(estado.favoritas, [b, a]);

    final outro = EstadoApp(
      conteudo: conteudo,
      preferencias: await SharedPreferences.getInstance(),
      relogio: () => estreia,
    );
    expect(outro.favoritas, [b, a]);
    outro.alternarFavorita(b);
    expect(outro.favoritas, [a]);
  });

  test('a virada do dia troca a palavra', () async {
    var agora = estreia;
    final estado = await criarEstado(relogio: () => agora);
    var avisos = 0;
    estado.addListener(() => avisos++);
    estado.atualizarDia();
    expect(avisos, 0);
    agora = DateTime(2026, 12, 25);
    estado.atualizarDia();
    expect(avisos, 1);
    expect(estado.acervo.palavraDoDia.id, 32);
  });

  test('sem permissão, a notificação volta para desligada', () async {
    final estado = await criarEstado(notificacoes: const _Bloqueadas());
    await estado.definirNotificacao(true);
    expect(estado.notificacaoLigada, isFalse);
    expect(estado.notificacaoBloqueada, isTrue);
  });

  test('tema guardado', () async {
    final estado = await criarEstado(guardado: {'tema': 'dark'});
    expect(estado.modoTema, ThemeMode.dark);
  });
}
