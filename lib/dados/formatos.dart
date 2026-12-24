const _dias = [
  'Segunda-feira',
  'Terça-feira',
  'Quarta-feira',
  'Quinta-feira',
  'Sexta-feira',
  'Sábado',
  'Domingo',
];

const _meses = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

/// "1º de janeiro", sem o ano.
String dataCurta(DateTime data) =>
    '${data.day == 1 ? '1º' : data.day} de ${_meses[data.month - 1]}';

/// "Sexta-feira, 1º de janeiro", sem o ano.
String dataLonga(DateTime data) =>
    '${_dias[data.weekday - 1]}, ${dataCurta(data)}';

/// "1 palavra", "4 palavras".
String quantidadePalavras(int n) => n == 1 ? '1 palavra' : '$n palavras';

String romano(int numero) {
  const valores = {
    500: 'D',
    400: 'CD',
    100: 'C',
    90: 'XC',
    50: 'L',
    40: 'XL',
    10: 'X',
    9: 'IX',
    5: 'V',
    4: 'IV',
    1: 'I',
  };
  var resto = numero;
  final saida = StringBuffer();
  valores.forEach((valor, letras) {
    while (resto >= valor) {
      saida.write(letras);
      resto -= valor;
    }
  });
  return saida.toString();
}
