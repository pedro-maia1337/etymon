import 'dart:ui';

/// Converte o `d` dos SVGs do projeto em [Path]. Aceita só o que eles usam:
/// M, L, H, V, C, A e Z, em coordenadas absolutas.
Path lerCaminho(String d) {
  final partes = RegExp(r'[MLHVCAZ]|-?(?:\d+\.?\d*|\.\d+)').allMatches(d);
  final itens = [for (final p in partes) p[0]!];
  final caminho = Path()..fillType = PathFillType.evenOdd;
  var i = 0;
  var x = 0.0, y = 0.0, inicioX = 0.0, inicioY = 0.0;
  var comando = '';
  double numero() => double.parse(itens[i++]);

  while (i < itens.length) {
    if (RegExp('[A-Z]').hasMatch(itens[i])) comando = itens[i++];
    switch (comando) {
      case 'M':
        inicioX = x = numero();
        inicioY = y = numero();
        caminho.moveTo(x, y);
        comando = 'L';
      case 'L':
        x = numero();
        y = numero();
        caminho.lineTo(x, y);
      case 'H':
        x = numero();
        caminho.lineTo(x, y);
      case 'V':
        y = numero();
        caminho.lineTo(x, y);
      case 'C':
        final x1 = numero(), y1 = numero(), x2 = numero(), y2 = numero();
        x = numero();
        y = numero();
        caminho.cubicTo(x1, y1, x2, y2, x, y);
      case 'A':
        final raio = Radius.elliptical(numero(), numero());
        final rotacao = numero();
        final maior = numero() == 1, horario = numero() == 1;
        x = numero();
        y = numero();
        caminho.arcToPoint(
          Offset(x, y),
          radius: raio,
          rotation: rotacao,
          largeArc: maior,
          clockwise: horario,
        );
      case 'Z':
        caminho.close();
        x = inicioX;
        y = inicioY;
      default:
        throw FormatException('Caminho não reconhecido', d);
    }
  }
  return caminho;
}
