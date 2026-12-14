// Z13 · Bugün yeni tasarımı ("Bugün · Ton"): ortak renkler, yazılar ve küçük parçalar. Kaynak: Bugun-Ton-Claude.zip
// (Bugun-Ton.html CSS'i; Claude-Bugun-Ton.txt: gövde #e2d8c9, vurgular #e1bb82, imza #ecc997).
import NoraCekirdek
import SwiftUI
import UIKit

/// Yürüyüş her temada koyu (resmin üstünde): `.bugun-yuruyus` yerel renkleri. Paylaş kartı ve hikâye köprüsü de kullanır.
enum YurRenk {
  /// `--yur-yazi: #ebe5da`
  static let yazi = Color(.sRGB, red: 235 / 255, green: 229 / 255, blue: 218 / 255)
  /// `--yur-ikincil: #cfc7bc`
  static let ikincil = Color(.sRGB, red: 207 / 255, green: 199 / 255, blue: 188 / 255)
  /// `rgba(235, 229, 218, a)`
  static func acik(_ a: Double) -> Color { yazi.opacity(a) }
  /// `rgba(18, 17, 16, a)`: perde, buğu, üst şerit
  static func zemin(_ a: Double) -> Color { Color(.sRGB, red: 18 / 255, green: 17 / 255, blue: 16 / 255, opacity: a) }
  /// `rgba(24, 22, 20, a)`: cam kartlar
  static func cam(_ a: Double) -> Color { Color(.sRGB, red: 24 / 255, green: 22 / 255, blue: 20 / 255, opacity: a) }
  /// `rgba(201, 163, 92, a)`: pirinç çizgiler
  static func pirinc(_ a: Double) -> Color { Color(.sRGB, red: 201 / 255, green: 163 / 255, blue: 92 / 255, opacity: a) }
  static func hex(_ s: String) -> Color { Color(RGBA(css: s) ?? RGBA(0, 0, 0), 1) }
}

/// Tasarımın renkleri. Bugün her temada koyu (tablo önde).
enum TonRenk {
  static func hex(_ s: String, _ a: Double = 1) -> Color { Color(RGBA(css: s) ?? RGBA(0, 0, 0), a) }
  /// `--gold`
  static let altin = hex("#f1cc89")
  /// `--ivory`
  static let fildisi = hex("#fff7e7")
  /// `--coal` (sayfanın zemini)
  static let komur = hex("#1b1713")
  /// `#stage` zemini
  static let sahne = hex("#191512")
  static let govde = hex(BugunTonu.govde)
  static let vurgu = hex(BugunTonu.vurgu)
  static let imza = hex(BugunTonu.imza)
  /// Notların metni
  static let not = hex("#e8ddca")
  /// "Resmin içinde gezin"
  static let davet = hex("#f8e8d0")
  /// Menü yaprağı (`dialog`)
  static let yaprak = hex("#f8f0e1")
  static let yaprakYazi = hex("#34291f")
  static let yaprakVurgu = hex("#864722")
  static let yaprakCizgi = hex("#786443", 0x44 / 255)
}

/// Bodoni Moda (adlar), Newsreader (başlıklar, metin), Outfit (arayüz)
enum TonYazi {
  static func uiBodoni(_ b: CGFloat, italik: Bool = false) -> UIFont {
    Yazi.uiFont(YaziYuzu.bodoni, b, italik: italik, serifYedek: true)
  }
  static func bodoni(_ b: CGFloat) -> Font { Font(uiBodoni(b)) }
  static func uiNews(_ b: CGFloat, italik: Bool = false, stil: UIFont.TextStyle = .body) -> UIFont {
    HikayeYazi.uiNews(b, italik: italik, stil: stil)
  }
  static func news(_ b: CGFloat, italik: Bool = false, stil: UIFont.TextStyle = .body) -> Font {
    HikayeYazi.news(b, italik: italik, stil: stil)
  }
  static func outfit(_ b: CGFloat, agirlik: CGFloat = 400) -> Font { HikayeYazi.outfit(b, agirlik: agirlik) }
}

extension View {
  /// CSS `line-height`: yazı tipinin kendi satır yüksekliğinden farkı (dar satırda eksi pay)
  func tonSatir(_ f: UIFont, _ satir: CGFloat) -> some View {
    let fark = satir - f.lineHeight
    return lineSpacing(max(0, fark)).padding(.vertical, fark / 2)
  }
}

/// `small`: Outfit 500 10.5, 2.3 aralık, büyük harf
struct TonEtiket: View {
  let metin: String
  var renk: Color = TonRenk.altin
  var aralik: CGFloat = 2.3
  var boyut: CGFloat = 10.5
  init(_ metin: String, renk: Color = TonRenk.altin, aralik: CGFloat = 2.3, boyut: CGFloat = 10.5) {
    self.metin = metin
    self.renk = renk
    self.aralik = aralik
    self.boyut = boyut
  }
  var body: some View {
    Text(metin.uppercased(with: Locale(identifier: "tr_TR")))
      .font(TonYazi.outfit(boyut, agirlik: 500)).tracking(aralik).foregroundStyle(renk)
  }
}

/// `.orn`: ✧, küçük başlık ve ince çizgi
struct TonSus: View {
  let metin: String
  var renk: Color = TonRenk.altin
  var body: some View {
    HStack(spacing: 10) {
      Text("✧").font(TonYazi.news(16)).accessibilityHidden(true)
      TonEtiket(metin, renk: renk)
      Rectangle().fill(renk.opacity(0.5)).frame(width: 60, height: 1).accessibilityHidden(true)
    }
    .foregroundStyle(renk)
    .accessibilityElement(children: .combine)
    .accessibilityAddTraits(.isHeader)
  }
}

/// Prototipin çizgi simgeleri (24 × 24 SVG yolları; `paths`)
enum TonSimge: String {
  case kaydet = "M6 3h12v18l-6-5-6 5z"
  case dinle = "M3 15v-3a9 9 0 0 1 18 0v3M3 13h4v8H5q-2 0-2-2zM21 13h-4v8h2q2 0 2-2z"
  case genislet = "M3 9V3h6m6 0h6v6m0 6v6h-6m-6 0H3v-6"
  case asagi = "M6 9l6 6 6-6"
  case yukari = "M6 15l6-6 6 6"
  case sag = "M4 12h16l-7-7m7 7-7 7"
  case ikiYon = "M2 12h20m-6-6 6 6-6 6M8 6l-6 6 6 6"
  case ses = "M3 9h4l6-5v16l-6-5H3zM16 8q4 4 0 8m3-11q6 7 0 14"
  case kapat = "M5 5l14 14M5 19 19 5"
  case daha = "M4 12h.5m7.5 0h.5m7.5 0h.5"
}

struct TonIkon: View {
  let simge: TonSimge
  var boyut: CGFloat = 21
  var dolu: Color? = nil
  var body: some View {
    if simge == .daha {
      // `more`: üç kalın nokta
      HStack(spacing: boyut * 0.24) {
        ForEach(0..<3, id: \.self) { _ in Circle().frame(width: boyut * 0.14, height: boyut * 0.14) }
      }
      .frame(width: boyut, height: boyut)
      .accessibilityHidden(true)
    } else {
      cizim
    }
  }

  private var cizim: some View {
    let yol = Path { p in
      for k in SVGYolu.komutlar(d: simge.rawValue) { TonIkon.ekle(k, &p) }
    }
    let olcek = boyut / 24
    return ZStack {
      if let dolu { yol.fill(dolu) }
      yol.stroke(style: StrokeStyle(lineWidth: simge == .daha ? 3 : 1.5, lineCap: .round, lineJoin: .round))
    }
    .scaleEffect(olcek, anchor: .topLeading)
    .frame(width: boyut, height: boyut, alignment: .topLeading)
    .accessibilityHidden(true)
  }

  static func ekle(_ k: YolKomutu, _ p: inout Path) {
    switch k {
    case let .git(a): p.move(to: CGPoint(x: a.x, y: a.y))
    case let .cizgi(a): p.addLine(to: CGPoint(x: a.x, y: a.y))
    case let .egri(a, b, c):
      p.addCurve(to: CGPoint(x: c.x, y: c.y), control1: CGPoint(x: a.x, y: a.y), control2: CGPoint(x: b.x, y: b.y))
    case .kapat: p.closeSubpath()
    }
  }
}
