import 'package:flutter/services.dart';

/// Contornos de terra para o mapa das origens: uma coluna a cada 0,25 grau de
/// longitude, com os trechos de latitude em que há terra, do norte para o sul.
/// Vêm do Natural Earth, de domínio público.
class Terra {
  const Terra(this._colunas);

  factory Terra.ler(String texto) => Terra([
    for (final coluna in texto.trim().split('|'))
      [
        if (coluna.isNotEmpty)
          for (final n in coluna.split(' ')) int.parse(n) / 10,
      ],
  ]);

  static Future<Terra>? _carregada;

  /// Lida uma vez só, na primeira vez em que um mapa aparece.
  static Future<Terra> carregar() => _carregada ??= rootBundle
      .load('assets/mapa.txt')
      .then(
        (d) => Terra.ler(
          String.fromCharCodes(
            d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes),
          ),
        ),
      );

  final List<List<double>> _colunas;

  /// Pares de latitude, o norte e o sul de cada trecho.
  List<double> em(double longitude) {
    final i = ((longitude + 180) * 4).floor();
    return i < 0 || i >= _colunas.length ? const [] : _colunas[i];
  }
}

/// Centro do mapa e quantos pixels vale um grau.
typedef Vista = ({double longitude, double latitude, double escala});

const vistaMundo = (longitude: 12.0, latitude: 12.0, escala: 1.42);

/// Para onde o mapa se aproxima em cada origem, pelo `id`.
const vistas = <String, Vista>{
  'latim': (longitude: 12.5, latitude: 42, escala: 13),
  'grego': (longitude: 23.5, latitude: 38.6, escala: 16),
  'arabe': (longitude: 46, latitude: 23, escala: 8),
  'europeias': (longitude: 12, latitude: 54, escala: 6),
  'indigenas': (longitude: -80, latitude: 8, escala: 2.1),
  'africanas': (longitude: 17, latitude: -8, escala: 4.6),
  'asiaticas': (longitude: 100, latitude: 25, escala: 3.3),
};

/// Faixa de latitude de cada origem em uma longitude. São recortes
/// aproximados; "Lugares e origem incerta" não tem um.
({double sul, double norte})? faixaDaOrigem(String id, double x) =>
    switch (id) {
      'latim' when x > 6.6 && x < 18.7 => (
        sul: x < 12 ? 38.7 : 36.5,
        norte: x < 13.8 ? 46.6 : 42.5,
      ),
      'grego' when x > 19.5 && x < 28.3 => (
        sul: 34.8,
        norte: x < 21
            ? 39.8
            : x < 26.3
            ? 41.4
            : 36.6,
      ),
      'arabe' when x > 35 && x < 60 => (sul: 12.4, norte: x < 48 ? 32.5 : 26.6),
      'europeias' when x >= -11 && x <= 40 => (
        sul: x < 3.5
            ? 36
            : x <= 6.6
            ? 42
            : x < 13.8
            ? 46.6
            : x <= 19.5
            ? 42.5
            : 41.4,
        norte: 71,
      ),
      'indigenas' when x > -170 && x < -34 => (
        // Sem o Pacífico, a oeste da América do Sul.
        sul: x < -118
            ? 15
            : x < -82
            ? 7
            : -56,
        norte: x > -73 ? 59 : 72,
      ),
      'africanas' when x > -18 && x < 52 => (
        sul: -35,
        norte: x > 42.5 ? 12 : 16,
      ),
      'asiaticas' when x > 48 && x < 150 => (
        sul: x < 60 ? 26.8 : -10,
        norte: x < 60 ? 39 : 54,
      ),
      _ => null,
    };

/// A origem de um ponto do mapa, com folga em volta para as regiões pequenas.
String? origemNoPonto(double longitude, double latitude) {
  String? achada;
  var menor = double.infinity;
  for (final MapEntry(key: id, value: vista) in vistas.entries) {
    final faixa = faixaDaOrigem(id, longitude);
    final dentro =
        faixa != null && latitude > faixa.sul && latitude < faixa.norte;
    final dx = vista.longitude - longitude, dy = vista.latitude - latitude;
    final longe = dx * dx + dy * dy;
    // Fora de todas, vale a de centro mais próximo, a até 14 graus.
    if (!dentro && longe > 14 * 14) continue;
    final distancia = dentro ? longe / 1e6 : longe;
    if (distancia < menor) {
      menor = distancia;
      achada = id;
    }
  }
  return achada;
}
