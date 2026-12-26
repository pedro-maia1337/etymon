import SwiftUI
import WidgetKit

struct Entrada: TimelineEntry {
  let date: Date
  let palavra: PalavraDoDia?
}

struct Provedor: TimelineProvider {
  func placeholder(in context: Context) -> Entrada { entrada(em: Date(), de: PalavraDoDia.todas()) }

  func getSnapshot(in context: Context, completion: @escaping (Entrada) -> Void) {
    completion(entrada(em: Date(), de: PalavraDoDia.todas()))
  }

  /// Uma entrada por dia: o sistema troca a palavra à meia-noite.
  func getTimeline(in context: Context, completion: @escaping (Timeline<Entrada>) -> Void) {
    let palavras = PalavraDoDia.todas()
    let agora = Date()
    let calendario = Calendar.current
    let hoje = calendario.startOfDay(for: agora)
    var entradas = [entrada(em: agora, de: palavras)]
    for dia in 1..<7 {
      if let data = calendario.date(byAdding: .day, value: dia, to: hoje) {
        entradas.append(entrada(em: data, de: palavras))
      }
    }
    completion(Timeline(entries: entradas, policy: .atEnd))
  }

  private func entrada(em data: Date, de palavras: [PalavraDoDia]) -> Entrada {
    guard !palavras.isEmpty else { return Entrada(date: data, palavra: nil) }
    let posicao = PalavraDoDia.posicao(em: data, total: palavras.count)
    return Entrada(date: data, palavra: palavras[posicao - 1])
  }
}

/// Seção 9.4 da bíblia, com as exceções do tema escuro.
struct Cores {
  let campo, sobreCampo, pastel: Color

  static func de(_ esquema: ColorScheme) -> Cores {
    esquema == .dark
      ? Cores(campo: cor(0x2F4D3A), sobreCampo: cor(0xE6EDE4), pastel: cor(0xA9C7AB))
      : Cores(campo: cor(0x3C5E47), sobreCampo: cor(0xF6F9F4), pastel: cor(0xD5E3D0))
  }

  private static func cor(_ hex: Int) -> Color {
    Color(
      red: Double(hex >> 16 & 0xFF) / 255,
      green: Double(hex >> 8 & 0xFF) / 255,
      blue: Double(hex & 0xFF) / 255)
  }
}

enum Fonte {
  static func garamond(_ tamanho: CGFloat) -> Font {
    .custom("EBGaramond-Regular", fixedSize: tamanho)
  }
  static func italico(_ tamanho: CGFloat) -> Font {
    .custom("EBGaramond-Italic", fixedSize: tamanho)
  }
  static func commissioner(_ tamanho: CGFloat) -> Font {
    .custom("Commissioner-Regular", fixedSize: tamanho)
  }
}

/// Seção 9.2: sulcos que se fecham nas bordas, com a letra onde engrossam.
struct Caneluras: View {
  let letra: String
  let sulcos: Int
  let alturaLetra: CGFloat
  let cor: Color

  /// Acima e abaixo da linha de base, como em `caneluras.dart`.
  private var alcance: (CGFloat, CGFloat) {
    switch letra {
    case "A": return (0.686, 0.005)
    case "J": return (0.653, 0.2)
    case "Q": return (0.664, 0.248)
    case "T": return (0.694, 0.005)
    case "Z": return (0.676, 0.005)
    default: return (0.664, 0.023)
    }
  }

  var body: some View {
    Canvas { tela, tamanho in
      let abertura = 77 * Double.pi / 180
      let raio = Double(tamanho.width) / 2 / sin(abertura)
      func borda(_ i: Int) -> CGFloat {
        CGFloat(
          Double(tamanho.width) / 2
            + raio * sin(-abertura + 2 * abertura * Double(i) / Double(sulcos)))
      }
      var fios = Path()
      var barras = Path()
      for i in 0..<sulcos {
        let centro = (borda(i) + borda(i + 1)) / 2
        let largura = (borda(i + 1) - borda(i)) * 0.62
        fios.move(to: CGPoint(x: centro, y: 0))
        fios.addLine(to: CGPoint(x: centro, y: tamanho.height))
        barras.addRect(
          CGRect(x: centro - largura / 2, y: 0, width: largura, height: tamanho.height))
      }
      tela.stroke(fios, with: .color(cor.opacity(0.32)), lineWidth: 1)
      tela.clip(to: barras)
      // A letra inteira cabe na faixa, com a cauda do Q e do J.
      let (acima, abaixo) = alcance
      let corpo = min(alturaLetra / 0.65, tamanho.height / (acima + abaixo))
      let linha = max(
        acima * corpo, min((tamanho.height + alturaLetra) / 2, tamanho.height - abaixo * corpo))
      let texto = tela.resolve(
        Text(letra).font(Fonte.garamond(corpo)).foregroundColor(cor))
      let medida = texto.measure(in: CGSize(width: 1000, height: 1000))
      let base = linha - texto.firstBaseline(in: medida)
      tela.draw(
        texto, at: CGPoint(x: (tamanho.width - medida.width) / 2, y: base), anchor: .topLeading)
    }
    .accessibilityHidden(true)
  }
}

/// C11
struct WidgetPequeno: View {
  let palavra: PalavraDoDia
  let cores: Cores

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      Caneluras(letra: palavra.inicial, sulcos: 33, alturaLetra: 38, cor: cores.pastel)
        .frame(height: 54)
      VStack(alignment: .leading, spacing: 0) {
        Text(palavra.palavra)
          .font(Fonte.garamond(22))
          .foregroundColor(cores.sobreCampo)
          .lineLimit(1)
          .minimumScaleFactor(0.7)
          .frame(height: 26)
        Text(palavra.resumo)
          .font(Fonte.italico(14))
          .foregroundColor(cores.pastel)
          .lineLimit(3)
          .minimumScaleFactor(0.8)
      }
      .padding(.horizontal, 16)
      .padding(.top, 6)
      Spacer(minLength: 0)
    }
  }
}

/// C12
struct WidgetMedio: View {
  let palavra: PalavraDoDia
  let cores: Cores

  var body: some View {
    ZStack(alignment: .topTrailing) {
      Caneluras(letra: palavra.inicial, sulcos: 27, alturaLetra: 54, cor: cores.pastel)
        .frame(width: 112, height: 76)
      VStack(alignment: .leading, spacing: 0) {
        Group {
          Text(palavra.palavra)
            .font(Fonte.garamond(32))
            .foregroundColor(cores.sobreCampo)
            .frame(height: 36)
          Text(palavra.classe)
            .font(Fonte.commissioner(14))
            .foregroundColor(cores.pastel)
            .frame(height: 20)
            .padding(.top, 2)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .padding(.trailing, 100)
        Text(palavra.resumo)
          .font(Fonte.italico(15))
          .foregroundColor(cores.sobreCampo)
          .lineLimit(1)
          .minimumScaleFactor(0.7)
          .frame(height: 20)
          .padding(.top, 4)
        Text(palavra.significado)
          .font(Fonte.garamond(14))
          .foregroundColor(cores.sobreCampo)
          .lineLimit(2)
          .minimumScaleFactor(0.8)
          .padding(.top, 2)
        Spacer(minLength: 0)
      }
      .padding(.horizontal, 16)
      .padding(.top, 16)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
  }
}

/// C16, na tela de bloqueio. Sem fundo e sem cor própria: o sistema dá o tom
/// que se lê sobre o papel de parede.
struct WidgetBloqueio: View {
  let palavra: PalavraDoDia

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      Text(palavra.palavra)
        .font(Fonte.garamond(26))
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .frame(height: 30)
      Text(palavra.resumo)
        .font(Fonte.italico(14))
        .lineLimit(2)
        .minimumScaleFactor(0.8)
    }
    .foregroundColor(.primary)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
  }
}

struct ConteudoWidget: View {
  @Environment(\.colorScheme) private var esquema
  @Environment(\.widgetFamily) private var familia
  let entrada: Entrada

  private var naTelaDeBloqueio: Bool {
    if #available(iOSApplicationExtension 16.0, *) {
      return familia == .accessoryRectangular
    }
    return false
  }

  var body: some View {
    let cores = Cores.de(esquema)
    Group {
      if let palavra = entrada.palavra {
        if naTelaDeBloqueio {
          WidgetBloqueio(palavra: palavra)
        } else if familia == .systemMedium {
          WidgetMedio(palavra: palavra, cores: cores)
        } else {
          WidgetPequeno(palavra: palavra, cores: cores)
        }
      } else {
        Color.clear
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    .fundo(naTelaDeBloqueio ? .clear : cores.campo)
    .accessibilityElement(children: .combine)
    .widgetURL(URL(string: "etymon://hoje"))
  }
}

extension View {
  /// O iOS 17 exige que o fundo do widget seja declarado à parte.
  @ViewBuilder
  func fundo(_ cor: Color) -> some View {
    if #available(iOSApplicationExtension 17.0, *) {
      containerBackground(cor, for: .widget)
    } else {
      background(cor)
    }
  }
}

@main
struct EtymonWidget: Widget {
  /// A tela de bloqueio aceita widgets a partir do iOS 16.
  private var tamanhos: [WidgetFamily] {
    if #available(iOSApplicationExtension 16.0, *) {
      return [.systemSmall, .systemMedium, .accessoryRectangular]
    }
    return [.systemSmall, .systemMedium]
  }

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "PalavraDoDia", provider: Provedor()) {
      ConteudoWidget(entrada: $0)
    }
    .configurationDisplayName("Palavra do dia")
    .supportedFamilies(tamanhos)
    .contentMarginsDisabled()
  }
}
