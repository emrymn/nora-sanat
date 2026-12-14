// Kaynak: Atlas-Ders-Eser-Claude paketi, 01-Ders (Ders.css `main`, `main.quiz`, `.decor`, `.track`, `small`, `.next`,
// `--ease`, `@keyframes engrave/etch/lift`; Ders.js `decor`, `track`). Sitede yok; Z9. Kurallar `DersTasarimi`'nde.
//
// Yolculuk dersinin (bölüm turu) tanıtım ve soru ekranlarının ortak parçaları: kâğıt zemin, renkler, yazı yüzleri,
// süs (çizilerek gelir), ilerleme çizgisi, dolu düğme ve eser detayının açılışı. Tasarım açık kâğıt üzerinde; Gece
// temasında da sayfa basılı kâğıt olarak açık kalır (Galeri › Akımlar ve Konular gibi).
import NoraCekirdek
import SwiftUI

/// Ders ekranlarının renkleri (Ders.css)
enum DersRenk {
    static func c(_ hex: String) -> Color { Color(RGBA(css: hex)!) }
    /// `--ink` tanıtımda kahverengi; soruda (son katman) aynı aile, biraz koyu
    static let murekkep = c("#75482c")
    static let soruMurekkep = c("#644531")
    static let yazi = c("#352a23")
    static let alt = c("#564131")
    static let altin = c("#976d42")
    static let cerceve = c("#996735")
    static let cizgi = c("#936e493b")
    static let iz = c("#8766443b")
    static let dugmeYazi = c("#fff8e9")
    static let kemer = c("#895d2d")
    static let kemerSecili = c("#996213")
    static let ikinci = c("#78502f")
    static let dogru = c("#306149")
    static let dogruSik = c("#28563e")
    static let yanlis = c("#98412c")
    static let yanlisSik = c("#953e29")
    static let muhurDogru = c("#38634e")
    static let muhurYanlis = c("#9a4938")
    static let muhurKenar = c("#fff3da")
    static let susSoru = c("#85643a")
}

/// Yazı yüzleri: Bodoni Moda (ad), Newsreader (italik satırlar ve metin), Outfit (etiket ve düğme); Dinamik Yazı'yla
enum DersYazi {
    private static func f(_ y: YaziYuzu, _ b: CGFloat, agirlik: CGFloat = 400, italik: Bool = false, stil: UIFont.TextStyle) -> Font {
        Font(UIFontMetrics(forTextStyle: stil).scaledFont(for: Yazi.uiFont(y, b, agirlik: agirlik, italik: italik, serifYedek: y.italikVar)))
    }
    static func bodoni(_ b: CGFloat, italik: Bool = false) -> Font { f(.bodoni, b, italik: italik, stil: .largeTitle) }
    static func news(_ b: CGFloat, italik: Bool = false, stil: UIFont.TextStyle = .body) -> Font { f(.newsreader, b, italik: italik, stil: stil) }
    static func outfit(_ b: CGFloat, agirlik: CGFloat = 400, stil: UIFont.TextStyle = .subheadline) -> Font {
        f(.outfit, b, agirlik: agirlik, stil: stil)
    }
}

/// `--ease: cubic-bezier(.2,.78,.2,1)`
extension Animation {
    static func ders(_ sure: Double, gecikme: Double = 0) -> Animation {
        .timingCurve(0.2, 0.78, 0.2, 1, duration: sure).delay(gecikme)
    }
}

/// `main` (tanıtım) ve `main.quiz` zemini: üstte yıkama, çapraz kâğıt geçişi
struct DersZemini: View {
    let soru: Bool

    var body: some View {
        GeometryReader { g in
            ZStack {
                LinearGradient(stops: soru
                               ? [.init(color: DersRenk.c("#e6ded3"), location: 0), .init(color: DersRenk.c("#f8f1e4"), location: 0.68),
                                  .init(color: DersRenk.c("#efe2cd"), location: 1)]
                               : [.init(color: DersRenk.c("#ece2d2"), location: 0), .init(color: DersRenk.c("#faf4e9"), location: 0.68),
                                  .init(color: DersRenk.c("#f0e3cf"), location: 1)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                EllipticalGradient(colors: [DersRenk.c(soru ? "#b2ac9e" : "#ccb086"), .clear], center: .center,
                                   startRadiusFraction: 0, endRadiusFraction: 0.5)
                    .frame(width: g.size.width * (soru ? 2.1 : 2), height: g.size.height * (soru ? 1.02 : 0.88))
                    .position(x: g.size.width / 2, y: g.size.height * (soru ? 0.29 : 0.21))
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// `.decor`: tablonun arkasındaki süs; tanıtımda dallar çizilerek (1,48 sn), soruda taç yaprakları dönerek (1,65 sn) gelir
struct DersSusu: View {
    let soru: Bool
    let sakin: Bool
    @State private var bas: Date?

    init(soru: Bool, sakin: Bool) {
        self.soru = soru
        self.sakin = sakin
        _bas = State(initialValue: sakin ? nil : Date())
    }

    var body: some View {
        let renk = soru ? DersRenk.susSoru : DersRenk.murekkep
        TimelineView(.animation(paused: bas == nil)) { ctx in
            let ms = bas.map { ctx.date.timeIntervalSince($0) * 1000 }
            let t = ms.map { min(1, max(0, $0 / 1650)) } ?? 1
            let e = KonuAlbumu.bezier(t, 0.2, 0.78, 0.2, 1)
            MotifCizimi(svg: DersTasarimi.sus(soru: soru), renk: renk, kalinlik: 0.65,
                        zaman: soru ? nil : ms,
                        hareket: MotifHareketi(gecikme: 0, adim: 0, sinir: 0, sure: 1480))
                .opacity((soru ? 0.26 : 0.32) * (soru ? e : 1))
                .rotationEffect(.degrees(soru ? -12 * (1 - e) : 0))
                .scaleEffect(soru ? 0.93 + 0.07 * e : 1)
        }
        .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.3),
                                     .init(color: .black, location: 0.7), .init(color: .clear, location: 1)],
                             startPoint: .top, endPoint: .bottom))
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onAppear {
            guard !sakin else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.7) { bas = nil }
        }
    }
}

/// `.track`: ince parçalı ilerleme çizgisi
struct DersCizgisi: View {
    let konum: Int
    let toplam: Int
    let genislik: CGFloat
    var renk = DersRenk.murekkep

    var body: some View {
        HStack(spacing: 4) {
            ForEach(Array(DersTasarimi.cizgi(konum, toplam).enumerated()), id: \.offset) { _, dolu in
                Rectangle().fill(dolu ? renk : DersRenk.iz).frame(height: 2)
            }
        }
        .frame(width: genislik)
        .accessibilityHidden(true)
    }
}

/// `small`: büyük harfli küçük etiket (Outfit 500, 10,5, aralık 2)
struct DersEtiketi: View {
    let yazi: String
    var renk = DersRenk.murekkep
    var boyut: CGFloat = 10.5

    var body: some View {
        Text(yazi.uppercased(with: Locale(identifier: "tr_TR")))
            .font(DersYazi.outfit(boyut, agirlik: 500, stil: .caption2))
            .tracking(boyut * 0.19)
            .foregroundStyle(renk)
    }
}

/// `.next`: kahverengi dolu düğme, ok
struct DersDugmesi: View {
    let yazi: String
    var kisa = false
    var genis = false
    var renk = DersRenk.murekkep
    var okKaymasi: CGFloat = 0
    let eylem: () -> Void

    var body: some View {
        Button(action: eylem) {
            HStack(spacing: 18) {
                Text(yazi).font(DersYazi.outfit(15, stil: .body)).lineLimit(1).minimumScaleFactor(0.8)
                DersOku().stroke(style: StrokeStyle(lineWidth: 1.55, lineCap: .round, lineJoin: .round))
                    .frame(width: 21, height: 21)
                    .offset(x: okKaymasi)
            }
            .foregroundStyle(DersRenk.dugmeYazi)
            .padding(.horizontal, kisa ? 15 : 20)
            .frame(maxWidth: genis ? .infinity : nil)
            .frame(height: kisa ? 46 : 52)
            .background(Capsule().fill(renk))
            .contentShape(Capsule())
        }
        .buttonStyle(DersBasma())
    }
}

/// `button:active{opacity:.72}`
struct DersBasma: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.72 : 1)
    }
}

/// `M3 12h17m-7-7 7 7-7 7` (24 × 24)
struct DersOku: Shape {
    func path(in r: CGRect) -> Path {
        let s = min(r.width, r.height) / 24
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: r.minX + x * s, y: r.minY + y * s) }
        var y = Path()
        y.move(to: p(3, 12)); y.addLine(to: p(20, 12))
        y.move(to: p(13, 5)); y.addLine(to: p(20, 12)); y.addLine(to: p(13, 19))
        return y
    }
}

/// `M5 5l14 14M19 5 5 19` (24 × 24)
struct DersCarpi: Shape {
    func path(in r: CGRect) -> Path {
        let s = min(r.width, r.height) / 24
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: r.minX + x * s, y: r.minY + y * s) }
        var y = Path()
        y.move(to: p(5, 5)); y.addLine(to: p(19, 19))
        y.move(to: p(19, 5)); y.addLine(to: p(5, 19))
        return y
    }
}

/// `@keyframes lift`: alttan süzülerek belirme (gecikmeli); hareket azaltılmışsa hemen
struct DersBelirme: ViewModifier {
    let gorunur: Bool
    var kayma: CGFloat = 10

    func body(content: Content) -> some View {
        content.opacity(gorunur ? 1 : 0).offset(y: gorunur ? 0 : kayma)
    }
}

extension View {
    func dersBelirme(_ gorunur: Bool, kayma: CGFloat = 10) -> some View { modifier(DersBelirme(gorunur: gorunur, kayma: kayma)) }
}

// MARK: Eser detayı

/// Dersten eser detayı: tanıtımda sanatçının gösterilen eserleri, soruda yalnız sorulan eser (yanıttan önce gizli)
struct DersEserAcilisi: Identifiable {
    let eserler: [Eser]
    let sira: Int
    let sanatci: String
    let akim: String
    let gizli: Bool
    let kaynak: CGRect?
    let donusAdi: String
    let id = UUID()
}

extension View {
    /// Ortak eser detayı (Z5d), tam ekran örtü, saydam zemin; kapanınca aynı esere, soruya ve yanıt durumuna dönülür
    func dersEserDetayi(_ acilis: Binding<DersEserAcilisi?>, model: PekistirmeModeli, tema: TemaDeposu) -> some View {
        fullScreenCover(item: acilis) { a in
            if let k = model.katalog {
                EserDetayi(eserler: a.eserler, baslangic: a.sira, sanatci: a.sanatci, akim: a.akim,
                           resim: EserGorselKaynagi(katalog: k, kotuler: model.ilerleme?.kotuGorseller ?? [:]),
                           kaynak: a.kaynak, gizli: a.gizli, donusAdi: a.donusAdi,
                           kapat: { animasyonsuz { acilis.wrappedValue = nil } })
                    .environment(tema)
                    .presentationBackground(.clear)
            }
        }
    }
}

/// `.art img`: kutuya kırpılmadan sığan tablo, yalnız tablonun kendisi gölgeli (`box-shadow: 0 11px 22px -7px`,
/// `0 1px 4px`); yüklenemezse `hata` (soruda başka eser istenir)
struct DersTablosu: View {
    let url: URL?
    var yedek: URL?
    let kutu: CGSize
    var hata: () -> Void = {}
    @Environment(\.displayScale) private var olcek
    @State private var resim: UIImage?
    @State private var olmadi = false

    var body: some View {
        ZStack {
            if let resim {
                let oran = resim.size.width / max(1, resim.size.height)
                let h = min(kutu.height, kutu.width / max(oran, 0.01))
                Image(uiImage: resim).resizable().aspectRatio(contentMode: .fit)
                    .frame(width: h * oran, height: h)
                    .clipShape(RoundedRectangle(cornerRadius: 2))
                    .shadow(color: DersRenk.c("#311c1973"), radius: 2, y: 1)
                    .shadow(color: DersRenk.c("#271b1291"), radius: 9, y: 9)
                    .transition(.opacity)
            } else {
                Text(olmadi ? "Görsel yüklenemedi." : "")
                    .font(DersYazi.news(15, italik: true)).foregroundStyle(DersRenk.alt)
            }
        }
        .frame(width: kutu.width, height: kutu.height)
        .task(id: url) {
            resim = nil
            olmadi = false
            let piksel = Int((max(kutu.height, kutu.width) * olcek).rounded(.up))
            var r = await GorselCozucu.shared.resim(url, piksel: piksel)
            if r == nil, let yedek { r = await GorselCozucu.shared.resim(yedek, piksel: piksel) }
            guard !Task.isCancelled else { return }
            if let r { resim = r } else { olmadi = true; hata() }
        }
    }
}
