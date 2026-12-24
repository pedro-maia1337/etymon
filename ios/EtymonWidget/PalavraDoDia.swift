import Foundation

/// Parte da palavra que cabe nos widgets. Lê o mesmo palavras.json do app.
struct PalavraDoDia: Decodable {
  let palavra: String
  let classe: String
  let resumo: String
  let significado: String

  /// Primeira letra, em maiúscula e sem acento.
  var inicial: String {
    String(palavra.prefix(1))
      .folding(options: .diacriticInsensitive, locale: Locale(identifier: "pt_BR"))
      .uppercased()
  }

  /// A mesma de lib/dados/calendario.dart; um teste confere.
  private static let lancamento = DateComponents(year: 2026, month: 12, day: 24)

  /// Contas de dias em UTC, para o horário de verão não errar por um.
  private static let utc: Calendar = {
    var calendario = Calendar(identifier: .gregorian)
    calendario.timeZone = TimeZone(secondsFromGMT: 0)!
    return calendario
  }()

  /// Seção 3.1 da bíblia. Antes do lançamento, vale a palavra da estreia.
  static func posicao(em data: Date, total: Int) -> Int {
    var local = Calendar(identifier: .gregorian)
    local.timeZone = .current
    let hoje = utc.date(from: local.dateComponents([.year, .month, .day], from: data))!
    let inicio = utc.date(from: lancamento)!
    let dias = max(0, utc.dateComponents([.day], from: inicio, to: hoje).day!)
    return (30 + dias) % total + 1
  }

  static func todas() -> [PalavraDoDia] {
    struct Arquivo: Decodable { let palavras: [PalavraDoDia] }
    guard
      let url = Bundle.main.url(forResource: "palavras", withExtension: "json"),
      let dados = try? Data(contentsOf: url),
      let arquivo = try? JSONDecoder().decode(Arquivo.self, from: dados)
    else { return [] }
    return arquivo.palavras
  }
}
