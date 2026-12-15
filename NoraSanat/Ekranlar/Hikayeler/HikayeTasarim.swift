// Z8 · Hikâyeler yeni tasarımı: ortak parçalar. Kaynak: Atlas-Hikayeler-Claude paketi (Emre onayladı; Kaynak/
// Hikayeler.css, Kaynak/Hikayeler.js, Motifler/*.svg, 01-Ana-Sayfa.jpg, 02-Raf.jpg, 03-Okuma.jpg). Paketteki HTML örnek
// verilerle çalışır; burada her şey uygulamanın kendi verisinden (HikayeDeposu) gelir.
import NoraCekirdek
import SwiftUI
import UIKit

// MARK: Yazı

/// Paketin iki yazı tipi: Newsreader (başlıklar ve okuma) ve Outfit (arayüz). Boyutlar CSS pikseli; Dinamik Yazı'yla
/// ölçeklenir.
enum HikayeYazi {
    static func uiNews(_ boyut: CGFloat, italik: Bool = false, agirlik: CGFloat = 400,
                       stil: UIFont.TextStyle = .body) -> UIFont {
        UIFontMetrics(forTextStyle: stil).scaledFont(
            for: Yazi.uiFont(YaziYuzu.newsreader, boyut, agirlik: agirlik, italik: italik, serifYedek: true))
    }

    static func news(_ boyut: CGFloat, italik: Bool = false, agirlik: CGFloat = 400,
                     stil: UIFont.TextStyle = .body) -> Font {
        Font(uiNews(boyut, italik: italik, agirlik: agirlik, stil: stil))
    }

    static func uiOutfit(_ boyut: CGFloat, agirlik: CGFloat = 400, stil: UIFont.TextStyle = .body) -> UIFont {
        UIFontMetrics(forTextStyle: stil).scaledFont(for: Yazi.uiFont(YaziYuzu.outfit, boyut, agirlik: agirlik))
    }

    static func outfit(_ boyut: CGFloat, agirlik: CGFloat = 400, stil: UIFont.TextStyle = .body) -> Font {
        Font(uiOutfit(boyut, agirlik: agirlik, stil: stil))
    }

    /// `title(i)`: son sözcüğü eğik başlık
    static func egikSonlu(_ baslik: String, _ boyut: CGFloat, stil: UIFont.TextStyle = .title1) -> Text {
        let b = HikayeTasarimi.basligiBol(baslik)
        return Text(b.on).font(news(boyut, stil: stil)) + Text(b.son).font(news(boyut, italik: true, stil: stil))
    }
}

extension View {
    /// CSS `line-height` (satır yüksekliği yazı tipinin kendi satırından küçükse satırlar sıkışır)
    func hikayeSatir(_ font: UIFont, _ oran: CGFloat) -> some View {
        let fark = font.pointSize * oran - font.lineHeight
        return lineSpacing(max(0, fark)).padding(.vertical, fark / 2)
    }
}

/// Paketin sabit renkleri
enum HikayeBoya {
    static let altin = Color(red: 0.902, green: 0.765, blue: 0.573)          // --gold #e6c392
    static let kapakYazi = Color(red: 1, green: 0.973, blue: 0.925)           // #fff8ec
    static let fildisi = Color(red: 1, green: 1, blue: 0.941)                 // ivory
    static let kapakMotif = Color(red: 0.957, green: 0.8, blue: 0.545)        // #f4cc8b
    static let kitapMotif = Color(red: 1, green: 0.855, blue: 0.592)          // #ffda97
    static let afisMotif = Color(red: 1, green: 0.898, blue: 0.675)           // #ffe5ac
    static let okuZemin = Color(red: 0.98, green: 0.941, blue: 0.863)         // #faf0dc
    static let okuYazi = Color(red: 0.2, green: 0.161, blue: 0.118)           // #33291e
    static let kural = Color(red: 0.694, green: 0.518, blue: 0.322)           // .rule #b18452
    static let buyukHarf = Color(red: 0.698, green: 0.471, blue: 0.282)       // .first:first-letter #b27848
    static let rakam = Color(red: 0.678, green: 0.443, blue: 0.267)           // #ad7144
    static let ilerleme = Color(red: 0.667, green: 0.439, blue: 0.286)        // #progress #aa7049
    static let bagCizgisi = Color(red: 0.698, green: 0.529, blue: 0.318)      // .plate div border #b28751
    static let sicakHale = Color(red: 0.878, green: 0.702, blue: 0.424)       // #e0b36c (54 saydam)
    static let kapakKoyu = Color(red: 0.137, green: 0.106, blue: 0.075)       // #hero #231b13
}

// MARK: Kâğıt teması

/// Z8: Hikâyeler sekmesi uygulamanın temasının (Gece/Gündüz) yerine paketin kâğıt renkleriyle boyanır
/// (`HikayeTasarimi.kagit`): Gündüz'de `--paper` #f6efe2, Gece'de `article.night` #231e1a. Okuma ekranının ay/güneş
/// düğmesi kendi seçimini tutar. Alt ekranlar (çalar, düğmeler, görseller) bu depoyu ortamdan okur.
@MainActor
enum HikayeKagidi {
    private static var depolar: [String: TemaDeposu] = [:]

    static func depo(gece: Bool) -> TemaDeposu {
        let a = TemaDeposu.shared.ayar
        let anahtar = "\(gece)|\(a.hareket)|\(a.yazi)"
        if let d = depolar[anahtar] { return d }
        let r = HikayeTasarimi.kagit(gece: gece)
        let d = TemaDeposu(renkler: r, ayar: a, siteRengi: UIColor(r.zemin), gunduz: nil)
        depolar[anahtar] = d
        return d
    }
}

// MARK: Motif

/// Motiflerin SwiftUI yolları (bir kez hesaplanır)
private struct HikayeMotifYollari {
    let cizgiler: [(Path, [CGFloat]?)]
    let dolgu: Path
    let inciler: [CGRect]

    static let hepsi: [MotifTuru: HikayeMotifYollari] = Dictionary(uniqueKeysWithValues: MotifTuru.allCases.map { t in
        let m = HikayeMotifi.ciz(t)
        var dolgu = Path()
        for d in m.dolgular { dolgu.addPath(HikayeMotifYollari.yol(d)) }
        let inciler = m.inciler.map { i in
            CGRect(x: i.merkez.x - i.yaricap, y: i.merkez.y - i.yaricap, width: 2 * i.yaricap, height: 2 * i.yaricap)
        }
        return (t, HikayeMotifYollari(cizgiler: m.cizgiler.map { (HikayeMotifYollari.yol($0.komutlar), $0.kesik?.map { CGFloat($0) }) },
                                dolgu: dolgu, inciler: inciler))
    })

    static func yol(_ l: [YolKomutu]) -> Path {
        var p = Path()
        for k in l {
            switch k {
            case let .git(a): p.move(to: CGPoint(x: a.x, y: a.y))
            case let .cizgi(a): p.addLine(to: CGPoint(x: a.x, y: a.y))
            case let .egri(a, b, c):
                p.addCurve(to: CGPoint(x: c.x, y: c.y), control1: CGPoint(x: a.x, y: a.y), control2: CGPoint(x: b.x, y: b.y))
            case .kapat: p.closeSubpath()
            }
        }
        return p
    }
}

/// `.engraving`: 240×210'luk ince gravür (genişliğe göre ölçeklenir). Dokunmaları geçirir, ekran okuyucuda yok.
struct MotifCizim: View {
    let tur: MotifTuru
    var renk: Color
    /// SVG `stroke-width` (viewBox biriminde; .engraving .95, kitapta 1.85, kâğıtta 1.05)
    var kalinlik: CGFloat = 0.95

    private static let inci = Gradient(stops: [
        .init(color: Color(red: 1, green: 0.984, blue: 0.914), location: 0),
        .init(color: Color(red: 0.98, green: 0.906, blue: 0.745), location: 0.42),
        .init(color: Color(red: 0.576, green: 0.455, blue: 0.286), location: 1),
    ])

    var body: some View {
        Canvas { ctx, boyut in
            guard let m = HikayeMotifYollari.hepsi[tur] else { return }
            let o = boyut.width / HikayeMotifi.genislik
            ctx.scaleBy(x: o, y: o)
            for (p, kesik) in m.cizgiler {
                var stil = StrokeStyle(lineWidth: kalinlik, lineCap: .round, lineJoin: .round)
                if let kesik { stil.dash = kesik }
                ctx.stroke(p, with: .color(renk), style: stil)
            }
            ctx.fill(m.dolgu, with: .color(renk))
            for k in m.inciler {
                let daire = Path(ellipseIn: k)
                ctx.fill(daire, with: .radialGradient(Self.inci, center: CGPoint(x: k.minX + 0.3 * k.width, y: k.minY + 0.3 * k.height),
                                                      startRadius: 0, endRadius: 0.7 * k.width))
                ctx.stroke(daire, with: .color(renk), lineWidth: kalinlik)
            }
        }
        .aspectRatio(HikayeMotifi.genislik / HikayeMotifi.yukseklik, contentMode: .fit)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// `@keyframes ink`: saydamdan ve (7, 4) pt ötesinden yerine, 1,25 sn ease-out
struct MurekkepEtkisi: ViewModifier {
    let t: Double
    func body(content: Content) -> some View {
        content.opacity(t).offset(x: 7 * (1 - t), y: 4 * (1 - t))
    }
}

extension AnyTransition {
    /// Yeni motif mürekkep gibi belirir, eskisi solar
    static var murekkep: AnyTransition {
        .asymmetric(insertion: .modifier(active: MurekkepEtkisi(t: 0), identity: MurekkepEtkisi(t: 1)), removal: .opacity)
    }
}

extension Animation {
    /// `animation: ink 1.25s ease-out`
    static let murekkep = Animation.easeOut(duration: 1.25)
    /// `@keyframes reveal`: 1,35 sn cubic-bezier(.18, .75, .25, 1)
    static let kapakAcilisi = Animation.timingCurve(0.18, 0.75, 0.25, 1, duration: 1.35)
}

/// İlk görünüşte bir kez mürekkep gibi belirir (ilk çizimde geçiş oynamadığı için)
struct IlkMurekkep: ViewModifier {
    let etkin: Bool
    @State private var t = 0.0
    func body(content: Content) -> some View {
        content.modifier(MurekkepEtkisi(t: etkin ? t : 1))
            .onAppear {
                guard etkin, t == 0 else { return }
                withAnimation(.murekkep) { t = 1 }
            }
    }
}

/// CSS `radial-gradient(ellipse rx ry at x y, renk, transparent)`
struct ElipsHale: View {
    let renk: Color
    let merkez: CGPoint
    let rx: CGFloat
    let ry: CGFloat

    var body: some View {
        RadialGradient(colors: [renk, renk.opacity(0)], center: .center, startRadius: 0, endRadius: max(1, rx))
            .frame(width: 2 * max(1, rx), height: 2 * max(1, rx))
            .scaleEffect(x: 1, y: ry / max(1, rx))
            .position(merkez)
    }
}

/// `#paper`: kapağın altındaki kâğıt: sağ üstte kapak hikâyesinin soluk halesi (`--wash`), solda sıcak hale ve iki
/// soluk gravür (`--tone`). Kapak değişince hale ve gravürler birlikte değişir (1,25 sn).
struct HikayeKagitZemini: View {
    let anahtar: String
    let tur: MotifTuru
    let renk: MotifRenkleri

    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketAz

    var body: some View {
        let gece = tema.renkler.koyu
        let azHareket = HareketAzaltildi.mi(sistemHareketAz, tema)
        GeometryReader { g in
            let w = g.size.width
            // Paketteki sayfa kısa; uzun sayfada haleler ve ikinci gravür üst bölgeye göre yerleşir
            let h = min(g.size.height, 900)
            ZStack(alignment: .topLeading) {
                Color(tema.renkler.zemin)
                ZStack(alignment: .topLeading) {
                    ElipsHale(renk: Color(renk.hale, gece ? 0.62 : 1), merkez: CGPoint(x: 0.9 * w, y: 0), rx: 0.7 * w, ry: 0.56 * h)
                    ElipsHale(renk: HikayeBoya.sicakHale.opacity(gece ? 0.16 : 0.33), merkez: CGPoint(x: 0, y: 0.56 * h),
                              rx: 0.74 * w, ry: 0.49 * h)
                }
                .id("hale-\(anahtar)")
                .transition(.opacity)

                ZStack(alignment: .topLeading) {
                    gravur(w).opacity(gece ? 0.3 : 0.26)
                        .offset(x: w - 0.75 * w + 0.13 * w, y: -39)
                    gravur(w).rotationEffect(.degrees(154)).opacity(gece ? 0.19 : 0.16)
                        .offset(x: -0.27 * w, y: 0.31 * h)
                }
                .id("gravur-\(anahtar)")
                .transition(.murekkep)
            }
            .animation(azHareket ? nil : .murekkep, value: anahtar)
        }
        .clipped()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// `#paper .engraving`: genişlik %75, `mask-image: linear-gradient(155deg, transparent 20%, #000 62%)`
    private func gravur(_ w: CGFloat) -> some View {
        MotifCizim(tur: tur, renk: Color(renk.ton), kalinlik: 1.05)
            .frame(width: 0.75 * w)
            .mask {
                LinearGradient(stops: [.init(color: .clear, location: 0.2), .init(color: .black, location: 0.62)],
                               startPoint: UnitPoint(x: 0.289, y: 0.047), endPoint: UnitPoint(x: 0.711, y: 0.953))
            }
    }
}

// MARK: Düğmeler

/// `main header button`: kapağın üstünde 42'lik koyu buzlu cam daire, ince açık kenar
struct HikayeKapakDugmesi: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(HikayeBoya.kapakYazi)
            .frame(width: 42, height: 42)
            .background {
                ZStack {
                    Circle().fill(.ultraThinMaterial).environment(\.colorScheme, .dark)
                    Circle().fill(Color(red: 0.098, green: 0.09, blue: 0.063).opacity(0.28))
                    Circle().strokeBorder(Color.white.opacity(0.2), lineWidth: 1)
                }
            }
            .frame(width: 44, height: 44)
            .contentShape(Circle())
            .opacity(configuration.isPressed ? 0.65 : 1)
    }
}

/// `header button`: kâğıdın üstünde 42'lik soluk daire (`#331e0b0a`)
struct HikayeKagitDugmesi: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { Govde(configuration: configuration) }

    private struct Govde: View {
        let configuration: Configuration
        @Environment(TemaDeposu.self) private var tema
        var body: some View {
            configuration.label
                .foregroundStyle(Color(tema.renkler.murekkep))
                .frame(width: 42, height: 42)
                .background(Circle().fill(Color(tema.renkler.ustDugme)))
                .frame(width: 44, height: 44)
                .contentShape(Circle())
                .opacity(configuration.isPressed ? 0.65 : 1)
        }
    }
}

// MARK: Küçük parçalar

/// `small`: 500 10,5 px Outfit, büyük harf, 2,3 px aralık
struct HikayeKucukYazi: View {
    let metin: String
    var renk: Color? = nil
    var boyut: CGFloat = 10.5
    var aralik: CGFloat = 2.3
    @Environment(TemaDeposu.self) private var tema

    var body: some View {
        Text(metin.uppercased(with: Locale(identifier: "tr_TR")))
            .font(HikayeYazi.outfit(boyut, agirlik: 500, stil: .caption2))
            .tracking(aralik)
            .foregroundStyle(renk ?? Color(tema.renkler.pirinc))
    }
}

/// `.rule`: iki kısa çizgi arasında ✧
struct HikayeKurali: View {
    @Environment(TemaDeposu.self) private var tema

    var body: some View {
        HStack(spacing: 13) {
            Rectangle().fill(Color(tema.renkler.notrKenar)).frame(width: 42, height: 1)
            Text("✧").font(HikayeYazi.outfit(17)).foregroundStyle(HikayeBoya.kural)
            Rectangle().fill(Color(tema.renkler.notrKenar)).frame(width: 42, height: 1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 26)
        .accessibilityHidden(true)
    }
}

/// `.row`: bölüm başlığı (Newsreader 28) ve sağda küçük bağlantı ya da sayı
struct HikayeBolumBasi<Sag: View>: View {
    let baslik: String
    @ViewBuilder var sag: () -> Sag
    @Environment(TemaDeposu.self) private var tema

    var body: some View {
        HStack(alignment: .lastTextBaseline, spacing: 10) {
            Text(baslik)
                .font(HikayeYazi.news(28, stil: .title1))
                .tracking(-0.85)
                .foregroundStyle(Color(tema.renkler.murekkep))
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            sag()
        }
    }
}

/// `#all`: "Tümü →" (Outfit 13, pirinç)
struct HikayeTumuDugmesi: View {
    var yazi = "Tümü"
    let eylem: () -> Void
    @Environment(TemaDeposu.self) private var tema

    var body: some View {
        Button(action: eylem) {
            HStack(spacing: 4) {
                Text(yazi).font(HikayeYazi.outfit(13))
                HikayeIkon(simge: .sag, boyut: 17, kalinlik: 1.55)
            }
            .foregroundStyle(Color(tema.renkler.pirinc))
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: Kitap

/// `.book`: rafta bir sanatçı hikâyesi: kapak eseri, sırt gölgesi, üstte ad (eğik ad, büyük soyad), altta süre, sağ altta
/// sanatçının motifi
struct HikayeKitabi: View {
    let hikaye: SanatciHikayesi
    let genislik: CGFloat
    /// `font: clamp(22px, 6.4vw, 31px)` için ekran genişliği
    let ekran: CGFloat
    let ac: (String) -> Void

    @State private var depo = HikayeDeposu.shared

    var body: some View {
        let s = depo.satir(hikaye)
        let ad = HikayeTasarimi.kitapAdi(depo.sanatciAdi(hikaye.ilgiliSanatcilar.first ?? hikaye.id))
        let yukseklik = genislik / 0.72
        let boy = HikayeTasarimi.olcekli(Double(ekran), enAz: 22, vw: 6.4, enCok: 31)
        let sekil = UnevenRoundedRectangle(topLeadingRadius: 3, bottomLeadingRadius: 3, bottomTrailingRadius: 6,
                                           topTrailingRadius: 6, style: .continuous)
        Button { ac(hikaye.id) } label: {
            ZStack(alignment: .top) {
                HikayeBoya.kapakKoyu
                UzakGorsel(url: s.kapak, icerik: .fill, yedek: s.kapakYedek, odak: HikayeDeposu.shared.kapakOdagi(s, varsayilan: [50, 30]))
                    .frame(width: genislik, height: yukseklik)
                    .clipped()
                LinearGradient(stops: [.init(color: Color(red: 0.067, green: 0.055, blue: 0.035).opacity(0.73), location: 0),
                                       .init(color: .clear, location: 0.58),
                                       .init(color: Color(red: 0.063, green: 0.051, blue: 0.035).opacity(0.67), location: 1)],
                               startPoint: .top, endPoint: .bottom)
                LinearGradient(stops: [.init(color: .black.opacity(0.44), location: 0),
                                       .init(color: .clear, location: 0.03),
                                       .init(color: .white.opacity(0.2), location: 0.05),
                                       .init(color: .black.opacity(0.4), location: 0.06),
                                       .init(color: .clear, location: 0.09)],
                               startPoint: .leading, endPoint: .trailing)
                MotifCizim(tur: depo.motif(hikaye), renk: HikayeBoya.kitapMotif, kalinlik: 1.85)
                    .frame(width: genislik * 0.54)
                    .opacity(0.61)
                    .frame(width: genislik, height: yukseklik, alignment: .bottomTrailing)
                    .offset(x: genislik * 0.09)
                VStack(spacing: 5) {
                    if !ad.ust.isEmpty {
                        Text(ad.ust).font(HikayeYazi.news(boy * 0.66, italik: true, stil: .title3))
                    }
                    Text(ad.alt).font(HikayeYazi.news(boy, stil: .title2))
                        .minimumScaleFactor(0.6)
                }
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .foregroundStyle(HikayeBoya.fildisi)
                .shadow(color: .black.opacity(0.45), radius: 3, y: 1)
                .padding(.top, yukseklik * 0.1)
                .padding(.leading, genislik * 0.11)
                .padding(.trailing, genislik * 0.06)
                .frame(width: genislik)
                VStack(spacing: 6) {
                    Spacer(minLength: 0)
                    if let y = depo.yer(hikaye.id), y.yarim {
                        Capsule().fill(Color.white.opacity(0.25)).frame(width: genislik * 0.42, height: 2)
                            .overlay(alignment: .leading) {
                                Capsule().fill(HikayeBoya.altin).frame(width: genislik * 0.42 * min(1, max(0, y.oran)), height: 2)
                            }
                    }
                    HikayeKucukYazi(metin: "\(s.okumaDk) dk", renk: HikayeBoya.fildisi, boyut: 9)
                }
                .padding(.bottom, yukseklik * 0.07)
                .frame(width: genislik, height: yukseklik)
            }
            .frame(width: genislik, height: yukseklik)
            .clipShape(sekil)
            .overlay(sekil.stroke(Color(red: 0.914, green: 0.773, blue: 0.506).opacity(0.4), lineWidth: 1))
            .shadow(color: Color(red: 0.208, green: 0.137, blue: 0.043).opacity(0.42), radius: 6, y: 8)
            .shadow(color: Color(red: 0.161, green: 0.086, blue: 0.016).opacity(0.4), radius: 1, y: 1)
            .contentShape(sekil)
        }
        .buttonStyle(HikayeBasma())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(s.sanatci): \(hikaye.baslik), \(s.okumaDk) dakika okuma")
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("hikaye-\(hikaye.id)")
    }
}

/// `button:active { opacity: .65 }`
struct HikayeBasma: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.65 : 1)
    }
}

/// Yatay kitap rafı (`#books`): 17 aralık, yanlarda kenar payı, kitaplar başa hizalanır
struct HikayeKitapRafi: View {
    let hikayeler: [SanatciHikayesi]
    let kenar: CGFloat
    let ekran: CGFloat
    let ac: (String) -> Void

    var body: some View {
        let g = CGFloat(HikayeTasarimi.kitapGenisligi(ekran: Double(ekran)))
        ScrollView(.horizontal) {
            LazyHStack(alignment: .top, spacing: 17) {
                ForEach(hikayeler) { h in
                    HikayeKitabi(hikaye: h, genislik: g, ekran: ekran, ac: ac)
                }
            }
            .scrollTargetLayout()
            .padding(.horizontal, kenar)
            .padding(.top, 17)
            .padding(.bottom, 23)
        }
        .scrollTargetBehavior(.viewAligned)
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
    }
}

// MARK: Satır

/// `.item`: 62×81 kapak, üstte küçük satır (sanatçı · süre, "Devam et · %34"), Newsreader 21 başlık, sağda ok
struct HikayeSatirOgesi: View {
    let kapak: URL?
    var yedek: URL? = nil
    /// Kırpma odağı (eserin odağı; yoksa [50, 28])
    var odak: [Double]? = nil
    let ust: String
    let baslik: String
    var ilerleme: Double? = nil
    var kimlik: String? = nil
    let eylem: () -> Void

    @Environment(TemaDeposu.self) private var tema

    var body: some View {
        let r = tema.renkler
        Button(action: eylem) {
            HStack(spacing: 15) {
                UzakGorsel(url: kapak, icerik: .fill, yedek: yedek, odak: odak ?? [50, 28])
                    .frame(width: 62, height: 81)
                    .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
                VStack(alignment: .leading, spacing: 7) {
                    HikayeKucukYazi(metin: ust, boyut: 9, aralik: 1.35)
                        .lineLimit(1)
                    Text(baslik)
                        .font(HikayeYazi.news(21, stil: .title3))
                        .hikayeSatir(HikayeYazi.uiNews(21, stil: .title3), 1.12)
                        .foregroundStyle(Color(r.murekkep))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    if let ilerleme {
                        HikayeCizgi(oran: ilerleme, yukseklik: 2).padding(.top, 2)
                    }
                }
                Spacer(minLength: 0)
                HikayeIkon(simge: .sag, boyut: 21, kalinlik: 1.55)
                    .foregroundStyle(Color(r.murekkep2))
            }
            .padding(.vertical, 14)
            .overlay(alignment: .bottom) { Rectangle().fill(Color(r.notrKenar)).frame(height: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(HikayeBasma())
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(kimlik ?? "")
    }
}

// MARK: Dizi afişi

/// `.banner`: hikâye dizisinin afişi (170 pt, sepya eser, eğik ad, sağ altta motif)
struct HikayeDiziAfisi: View {
    let dizi: Dizi
    let ac: (String) -> Void

    @State private var depo = HikayeDeposu.shared

    var body: some View {
        let kapak = depo.diziKapaklari(dizi, enCok: 1, genislik: 1000).first
        let ilerleme = depo.diziIlerleme(dizi)
        Button { ac(dizi.id) } label: {
            ZStack(alignment: .bottomLeading) {
                HikayeBoya.kapakKoyu
                // `filter: sepia(.3) brightness(.7)`
                UzakGorsel(url: kapak?.url, icerik: .fill, yedek: kapak?.yedek, odak: depo.eserOdagi(kapak?.eser, varsayilan: [50, 35]))
                    .saturation(0.76)
                    .colorMultiply(Color(red: 0.74, green: 0.68, blue: 0.58))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()
                LinearGradient(colors: [.clear, Color(red: 0.141, green: 0.075, blue: 0.035).opacity(0.87)],
                               startPoint: .top, endPoint: .bottom)
                GeometryReader { g in
                    MotifCizim(tur: depo.motif(dizi: dizi), renk: HikayeBoya.afisMotif)
                        .frame(width: g.size.width * 0.44)
                        .opacity(0.48)
                        .frame(width: g.size.width, height: g.size.height * 0.98, alignment: .bottomTrailing)
                }
                HStack(alignment: .bottom, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        HikayeKucukYazi(metin: "\(ilerleme.toplam) bölüm", renk: HikayeBoya.fildisi.opacity(0.82), boyut: 9.5)
                        Text(dizi.ad)
                            .font(HikayeYazi.news(38, italik: true, stil: .title1))
                            .lineLimit(1)
                            .minimumScaleFactor(0.55)
                    }
                    Spacer(minLength: 0)
                    HikayeIkon(simge: .sag, boyut: 21, kalinlik: 1.55)
                        .padding(.bottom, 8)
                }
                .foregroundStyle(.white)
                .padding(22)
                if ilerleme.baslandi {
                    GeometryReader { g in
                        Rectangle().fill(HikayeBoya.altin)
                            .frame(width: g.size.width * min(1, max(0, ilerleme.oran)), height: 2)
                            .frame(maxHeight: .infinity, alignment: .bottom)
                    }
                }
            }
            .frame(height: 170)
            .frame(maxWidth: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
        }
        .buttonStyle(HikayeBasma())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Hikâye dizisi: \(dizi.ad), \(ilerleme.toplam) bölüm")
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("dizi-\(dizi.id)")
    }
}

/// Sayfa başlığı (`aside header`): geri, ortada başlık, sağda boşluk; kâğıt zeminli, yapışkan
struct HikayeSayfaBasi: View {
    let baslik: String
    let geri: () -> Void
    var geriEtiketi = "Geri"
    @Environment(TemaDeposu.self) private var tema

    var body: some View {
        HStack(spacing: 8) {
            Button(action: geri) { HikayeIkon(simge: .geri, boyut: 21, kalinlik: 1.55) }
                .buttonStyle(HikayeKagitDugmesi())
                .accessibilityLabel(geriEtiketi)
            Text(baslik)
                .font(HikayeYazi.news(22, stil: .title2))
                .foregroundStyle(Color(tema.renkler.murekkep))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)
            Color.clear.frame(width: 44, height: 44)
        }
        .padding(.horizontal, 14)
        .padding(.top, 4)
        .padding(.bottom, 8)
        .background(Color(tema.renkler.zemin).ignoresSafeArea(edges: .top))
    }
}
