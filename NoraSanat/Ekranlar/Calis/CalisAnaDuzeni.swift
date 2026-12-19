// Çalış ana sayfasının yeni gövdesi (Atlas-Calis-Claude paketi, 00-CLAUDE.md; Calis.html / Calis-Kaynak.txt ikinci stil
// sayfası ve `period()`, `show()`, `syncStudy()`, `studioTile()`; Onizleme/AnaSayfa.jpg). Kapağın altında dönemin zemini,
// kenar süsü (`#rays`: dolgu, soluk oyma deseni, kenar çizgileri, parıldayan ışık), üç birim (Gör · Öğren · Atölye) dönemin
// düzeninde (`hall` üç sütun, `folio` büyük sol + iki satır, `wave` geniş üst + iki küçük), "Dersin sonunda harita sınavı"
// satırı ve Günlük tekrar kartı. Birimlerin açıklamaları gerçek veriden: Gör `routeSummary` (N eser · M ayrıntı), Öğren
// "N ders", Atölye aracın adı (`toolsByEra[k][0]`). Kurallar ve ölçüler `CalisAnaDuzeni`'nde (NoraCekirdek), süs yolları
// `calis_susler.json`'da (Testler/calis/susler.mjs).
import NoraCekirdek
import SwiftUI
import UIKit

// MARK: - Yazılar

/// Paketin yazı aileleri (`--display` ve birim başlıkları): Bodoni Moda ve Newsreader adlarıyla, öbürleri dönem yazıları
enum CalisYazi {
    static func ui(_ aile: String, _ boyut: CGFloat) -> UIFont {
        switch aile {
        case "BodoniModa-Italic": return Yazi.uiFont(.bodoni, boyut, italik: true, serifYedek: true)
        case "BodoniModa": return Yazi.uiFont(.bodoni, boyut, serifYedek: true)
        case "Newsreader-Italic": return Yazi.uiFont(.newsreader, boyut, italik: true, serifYedek: true)
        case "Newsreader": return Yazi.uiFont(.newsreader, boyut, serifYedek: true)
        default: return DonemYazi.ui(aile, boyut)
        }
    }

    /// `stil` verilirse Dinamik Yazı'yla ölçeklenir; kapak başlığı gibi sabit ölçülü yerlerde nil
    static func font(_ aile: String, _ boyut: CGFloat, stil: UIFont.TextStyle? = nil) -> Font {
        let f = ui(aile, boyut)
        guard let stil else { return Font(f) }
        return Font(UIFontMetrics(forTextStyle: stil).scaledFont(for: f))
    }
}

// MARK: - Görsellerin kavisi (`--curve`) ve Gotik kemer

/// CSS `border-radius` (köşe başına yatay ve dikey yarıçap, taşarsa hepsi aynı oranda küçülür) ya da Gotik'in sivri kemeri
/// (`[data-k="0"] .visual{clip-path:polygon(…)}`)
struct KavisSekli: Shape {
    enum Bicim: Equatable {
        case kavis(CalisAnaDuzeni.Kavis?)
        /// Gotik: sivri kemer çokgeni
        case gotikKemer
        /// Gotik'in iç çizgisi (`border-radius: 50% 50% 0 0 / 37% 37% 0 0`)
        case gotikIc
    }

    var bicim: Bicim

    func path(in r: CGRect) -> Path {
        if bicim == .gotikKemer {
            let n: [(CGFloat, CGFloat)] = [(0, 1), (0, 0.34), (0.04, 0.24), (0.13, 0.16), (0.5, 0), (0.87, 0.16), (0.96, 0.24),
                                           (1, 0.34), (1, 1)]
            var p = Path()
            p.addLines(n.map { CGPoint(x: r.minX + $0.0 * r.width, y: r.minY + $0.1 * r.height) })
            p.closeSubpath()
            return p
        }
        let w = r.width, h = r.height
        var k: [CGSize]   // sol üst, sağ üst, sağ alt, sol alt
        switch bicim {
        case .gotikIc:
            k = [CGSize(width: w * 0.5, height: h * 0.37), CGSize(width: w * 0.5, height: h * 0.37), .zero, .zero]
        case .kavis(.kemer):
            k = [CGSize(width: w * 0.5, height: h * 0.42), CGSize(width: w * 0.5, height: h * 0.42),
                 CGSize(width: 2, height: 2), CGSize(width: 2, height: 2)]
        case .kavis(.oval):
            k = Array(repeating: CGSize(width: w / 2, height: h / 2), count: 4)
        case .kavis(.egri):
            k = [0.65, 0.35, 0.55, 0.45].map { CGSize(width: w * $0, height: h * $0) }
        case .kavis(.basik):
            k = [CGSize(width: w * 0.5, height: h * 0.15), CGSize(width: w * 0.5, height: h * 0.15), .zero, .zero]
        case .kavis(.dalgali):
            k = [CGSize(width: w * 0.45, height: h * 0.12), CGSize(width: w * 0.55, height: h * 0.17),
                 CGSize(width: w * 0.49, height: h * 0.11), CGSize(width: w * 0.51, height: h * 0.15)]
        default:
            k = Array(repeating: CGSize(width: 1, height: 1), count: 4)
        }
        // CSS: bir kenardaki yarıçaplar toplamı kenarı aşarsa hepsi aynı oranda küçülür
        let oranlar = [w / max(0.001, k[0].width + k[1].width), w / max(0.001, k[3].width + k[2].width),
                       h / max(0.001, k[0].height + k[3].height), h / max(0.001, k[1].height + k[2].height)]
        let f = min(1, oranlar.min() ?? 1)
        k = k.map { CGSize(width: $0.width * f, height: $0.height * f) }
        let c: CGFloat = 0.5523
        let x0 = r.minX, y0 = r.minY, x1 = r.maxX, y1 = r.maxY
        var p = Path()
        p.move(to: CGPoint(x: x0 + k[0].width, y: y0))
        p.addLine(to: CGPoint(x: x1 - k[1].width, y: y0))
        p.addCurve(to: CGPoint(x: x1, y: y0 + k[1].height),
                   control1: CGPoint(x: x1 - k[1].width * (1 - c), y: y0),
                   control2: CGPoint(x: x1, y: y0 + k[1].height * (1 - c)))
        p.addLine(to: CGPoint(x: x1, y: y1 - k[2].height))
        p.addCurve(to: CGPoint(x: x1 - k[2].width, y: y1),
                   control1: CGPoint(x: x1, y: y1 - k[2].height * (1 - c)),
                   control2: CGPoint(x: x1 - k[2].width * (1 - c), y: y1))
        p.addLine(to: CGPoint(x: x0 + k[3].width, y: y1))
        p.addCurve(to: CGPoint(x: x0, y: y1 - k[3].height),
                   control1: CGPoint(x: x0 + k[3].width * (1 - c), y: y1),
                   control2: CGPoint(x: x0, y: y1 - k[3].height * (1 - c)))
        p.addLine(to: CGPoint(x: x0, y: y0 + k[0].height))
        p.addCurve(to: CGPoint(x: x0 + k[0].width, y: y0),
                   control1: CGPoint(x: x0, y: y0 + k[0].height * (1 - c)),
                   control2: CGPoint(x: x0 + k[0].width * (1 - c), y: y0))
        p.closeSubpath()
        return p
    }
}

// MARK: - Kenar süsü (`#rays`)

/// Bir dönemin süs yolları (viewBox 390 × 530); bir kez ayrıştırılır
@MainActor
enum CalisSusYollari {
    struct Cizim {
        let dolgu: Path
        let oyma: Path
        let oymaDolgu: [(yol: Path, saydam: Double)]
        let kenar: Path
        let isik: Path
    }

    private static var onbellek: [Int: Cizim] = [:]

    static func cizim(_ sira: Int) -> Cizim? {
        if let c = onbellek[sira] { return c }
        guard let s = CalisSusleri.donem(sira) else { return nil }
        let c = Cizim(dolgu: yol([s.dolgu]), oyma: yol(s.oyma),
                      oymaDolgu: s.oymaDolgu.map { (yol: yol([$0.d]), saydam: $0.saydam) },
                      kenar: yol(s.kenar), isik: yol(s.isik))
        onbellek[sira] = c
        return c
    }

    static func yol(_ dler: [String]) -> Path {
        var p = Path()
        for d in dler {
            for k in SVGYolu.komutlar(d: d) {
                switch k {
                case let .git(a): p.move(to: CGPoint(x: a.x, y: a.y))
                case let .cizgi(a): p.addLine(to: CGPoint(x: a.x, y: a.y))
                case let .egri(a, b, c):
                    p.addCurve(to: CGPoint(x: c.x, y: c.y), control1: CGPoint(x: a.x, y: a.y), control2: CGPoint(x: b.x, y: b.y))
                case .kapat: p.closeSubpath()
                }
            }
        }
        return p
    }
}

/// `#rays svg`: genişliğe yayılır (390 → ekran), çizgi kalınlığı .9; oyma 1,6 sn'de yukarı kayarak belirir (%26, aşağı
/// doğru erir), ışık 5 sn ileri geri parıldar (.35 ↔ .9, ±6 pt). Hareket azaltılmışsa ikisi de durur.
struct CalisSusu: View {
    let sira: Int
    let renk: PaketRenkleri
    let hareketAz: Bool
    @State private var oymaAcik = false
    @State private var isikIleri = false

    var body: some View {
        GeometryReader { g in
            if let c = CalisSusYollari.cizim(sira) {
                let s = g.size.width / 390
                let tf = CGAffineTransform(scaleX: s, y: s)
                let boy = 530 * s
                ZStack(alignment: .topLeading) {
                    Canvas { ctx, _ in
                        ctx.fill(c.dolgu.applying(tf), with: .color(renk.zemin))
                    }
                    Canvas { ctx, _ in
                        ctx.stroke(c.oyma.applying(tf), with: .color(renk.cizgi), lineWidth: 0.9 * s)
                        for d in c.oymaDolgu {
                            ctx.fill(d.yol.applying(tf), with: .color(renk.cizgi.opacity(d.saydam)))
                        }
                    }
                    .mask(
                        LinearGradient(stops: [.init(color: .black, location: 0.15),
                                               .init(color: .black.opacity(0.33), location: 0.55),
                                               .init(color: .clear, location: 0.89)],
                                       startPoint: .top, endPoint: .bottom)
                    )
                    .opacity(oymaAcik || hareketAz ? 0.26 : 0)
                    .offset(y: oymaAcik || hareketAz ? 0 : 9)
                    Canvas { ctx, _ in
                        ctx.stroke(c.kenar.applying(tf), with: .color(renk.cizgi), lineWidth: 0.9 * s)
                    }
                    Canvas { ctx, _ in
                        ctx.stroke(c.isik.applying(tf), with: .color(renk.cizgi), lineWidth: 0.9 * s)
                    }
                    .opacity(hareketAz ? 1 : (isikIleri ? 0.9 : 0.35))
                    .offset(x: hareketAz ? 0 : (isikIleri ? 6 : -6))
                }
                .frame(width: g.size.width, height: boy, alignment: .topLeading)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onAppear {
            guard !hareketAz else { return }
            withAnimation(.easeOut(duration: 1.6)) { oymaAcik = true }
            withAnimation(.easeInOut(duration: 5).repeatForever(autoreverses: true)) { isikIleri = true }
        }
    }
}

// MARK: - Birimler (`.units`)

/// Bir birimin görseli: Gör kapak eserine yakın bakış (`--xy` merceği), Öğren dönemin sanatçısının portresi, Atölye
/// atölyenin eseri (üstünde parıltı)
struct CalisBirimGorseli {
    enum Tur { case mercek, portre, atolye }
    let tur: Tur
    let url: URL?
    /// Mercek: [x, y, yakınlık]; portre ve atölye: odak [x, y]
    var odak: [Double] = [50, 50]
    var yakinlik: Double = 1
}

struct CalisBirimleri: View {
    struct Birim {
        let adim: DersAdimi
        let baslik: String
        let alt: String
        let gorsel: CalisBirimGorseli
        let bitti: Bool
    }

    let donem: CalisDonemi
    let birimler: [Birim]
    let renk: PaketRenkleri
    /// Gövdenin iç genişliği (ekranın %90'ı) ve ekranın boyu
    let en: CGFloat
    let ekranBoyu: CGFloat
    let acik: Bool
    let hareketAz: Bool
    let sec: (DersAdimi) -> Void
    @State private var gorundu = false

    private var sira: Int { donem.sira }
    private var dar: Bool { en / 0.9 <= 360 }
    private var kavis: KavisSekli.Bicim {
        sira == 0 ? .gotikKemer : .kavis(CalisAnaDuzeni.Kavis(rawValue: donem.gorunus.kavis))
    }

    /// `.units{height:clamp(243px,30dvh,298px);padding-top:18px}`
    private var izgara: CGFloat { min(298, max(243, ekranBoyu * 0.3)) - 18 }

    var body: some View {
        Group {
            switch donem.gorunus.duzen {
            case "folio": folio
            case "wave": dalga
            default: salon
            }
        }
        .frame(width: en, height: izgara)
        .padding(.top, 18)
        .onAppear {
            if hareketAz { gorundu = true } else { DispatchQueue.main.async { gorundu = true } }
        }
    }

    // `hall`: üç sütun (aralık %6), ortadaki 9 pt yukarıda ve uzun; her birimin üstünde ✦
    private var salon: some View {
        let ara = en * 0.06
        let sutun = (en - 2 * ara) / 3
        let boy = min(155, max(112, ekranBoyu * 0.15))
        let ortaBoy = min(171, max(130, ekranBoyu * 0.17))
        return HStack(alignment: .center, spacing: ara) {
            ForEach(Array(birimler.prefix(3).enumerated()), id: \.offset) { i, b in
                dugme(i, b) {
                    sutunBirimi(i, b, gorselEn: sutun, gorselBoy: i == 1 ? ortaBoy : boy, ara: 11, altMin: 32)
                        .frame(width: sutun, height: izgara)
                        .overlay(alignment: .top) {
                            Text("✦")
                                .font(.system(size: 16))
                                .foregroundStyle(renk.cizgi)
                                .shadow(color: Color(red: 33 / 255, green: 14 / 255, blue: 4 / 255), radius: 2, y: 1)
                                .offset(y: -2)
                                .accessibilityHidden(true)
                        }
                }
                .offset(y: i == 1 ? -9 : 0)
            }
        }
    }

    // `folio`: solda iki satır boyu büyük birim (%42), sağda satır düzeninde iki birim; ilkinin altında çizgi
    private var folio: some View {
        let ara = en * 0.07
        let sol = en * 0.42
        let sag = en - sol - ara
        let satir = (izgara - 16) / 2
        return HStack(alignment: .center, spacing: ara) {
            if let b = birimler.first {
                dugme(0, b) {
                    sutunBirimi(0, b, gorselEn: sol, gorselBoy: izgara * 0.75, ara: 11, altMin: 0, baslikBoyu: dar ? 22 : 25)
                        .frame(width: sol, height: izgara)
                }
            }
            VStack(spacing: 16) {
                ForEach(Array(birimler.dropFirst().prefix(2).enumerated()), id: \.offset) { j, b in
                    let i = j + 1
                    dugme(i, b) {
                        satirBirimi(i, b, en: sag, boy: i == 1 ? satir - 13 : satir)
                            .padding(.bottom, i == 1 ? 13 : 0)
                            .frame(width: sag, height: satir, alignment: .top)
                            .overlay(alignment: .bottom) {
                                if i == 1 { Rectangle().fill(renk.cizgi.opacity(0.45)).frame(height: 1) }
                            }
                    }
                }
            }
            .frame(width: sag, height: izgara)
        }
    }

    // `wave`: üstte iki sütun boyu geniş birim (görsel solda, ok sağ üstte), altta oval Öğren ve alçak Atölye
    private var dalga: some View {
        let ust = izgara * 0.47
        let alt = izgara - ust - 15
        let ara = en * 0.06
        let sutun = (en - ara) / 2
        return VStack(spacing: 15) {
            if let b = birimler.first {
                dugme(0, b) {
                    HStack(spacing: 22) {
                        gorsel(0, b, en: en * 0.53, boy: ust * 0.9)
                        metin(b, hiza: .leading, altMin: 0)
                            .frame(maxWidth: 125, alignment: .leading)
                        Spacer(minLength: 0)
                    }
                    .frame(width: en, height: ust)
                    .overlay(alignment: .topTrailing) {
                        if !dar {
                            KutuSekli(komutlar: SVGYolu.komutlar(d: DonemCizimi.ok), kutu: CGSize(width: 28, height: 18))
                                .stroke(style: StrokeStyle(lineWidth: 1.45, lineCap: .round, lineJoin: .round))
                                .foregroundStyle(renk.cizgi)
                                .frame(width: 22, height: 14)
                                .padding(.top, 4)
                                .accessibilityHidden(true)
                        }
                    }
                }
            }
            HStack(alignment: .center, spacing: ara) {
                ForEach(Array(birimler.dropFirst().prefix(2).enumerated()), id: \.offset) { j, b in
                    let i = j + 1
                    dugme(i, b) {
                        sutunBirimi(i, b, gorselEn: i == 1 ? 89 : sutun, gorselBoy: i == 1 ? 78 : 76, ara: 7, altMin: 0)
                            .frame(width: sutun, height: alt)
                    }
                }
            }
        }
    }

    // MARK: Parçalar

    private func dugme<I: View>(_ i: Int, _ b: Birim, @ViewBuilder icerik: () -> I) -> some View {
        Button {
            sec(b.adim)
        } label: {
            icerik()
                .contentShape(Rectangle())
        }
        .buttonStyle(BirimBasisi())
        .disabled(!acik)
        .opacity(gorundu ? 1 : 0)
        .offset(y: gorundu ? 0 : 11)
        .animation(hareketAz ? nil : .easeOut(duration: 0.48).delay([0, 0.09, 0.17][min(i, 2)]), value: gorundu)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(b.baslik), \(b.alt)\(b.bitti ? ", tamam" : "")")
        .accessibilityHint(acik ? "\(b.baslik) adımını açar" : "Dönem açılınca başlar")
        .accessibilityIdentifier("calis-birim-\(b.adim.rawValue)")
    }

    private func sutunBirimi(_ i: Int, _ b: Birim, gorselEn: CGFloat, gorselBoy: CGFloat, ara: CGFloat, altMin: CGFloat,
                             baslikBoyu: CGFloat = 26) -> some View {
        VStack(spacing: ara) {
            gorsel(i, b, en: gorselEn, boy: gorselBoy)
            metin(b, hiza: .center, altMin: altMin, baslikBoyu: baslikBoyu)
        }
    }

    /// `.folio .unit:not(:first-child)`: görsel %40, yazı solda
    private func satirBirimi(_ i: Int, _ b: Birim, en: CGFloat, boy: CGFloat) -> some View {
        let gEn = (en - 14) * 0.4
        return HStack(spacing: 14) {
            gorsel(i, b, en: gEn, boy: boy * 0.85)
            metin(b, hiza: .leading, altMin: 0, baslikBoyu: dar ? 22 : 25)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(height: boy)
    }

    private func metin(_ b: Birim, hiza: HorizontalAlignment, altMin: CGFloat, baslikBoyu: CGFloat = 26) -> some View {
        let aile = CalisAnaDuzeni.birimYazisi(sira: sira)
        let buyukHarf = sira == 23
        let yazi = hiza == .center ? TextAlignment.center : .leading
        return VStack(alignment: hiza, spacing: 3) {
            Text(buyukHarf ? b.baslik.uppercased(with: Locale(identifier: "tr")) : b.baslik)
                .font(CalisYazi.font(aile, baslikBoyu, stil: .title2))
                .tracking(buyukHarf ? 0.8 : -0.5)
                .foregroundStyle(renk.metin)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(b.alt)
                .font(Yazi.giris(dar ? 12 : 13, stil: .caption1))
                .foregroundStyle(renk.metin.opacity(0.89))
                .multilineTextAlignment(yazi)
                .lineLimit(3)
                .minimumScaleFactor(0.85)
                .frame(minHeight: altMin, alignment: .top)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private func gorsel(_ i: Int, _ b: Birim, en gEn: CGFloat, boy gBoy: CGFloat) -> some View {
        // Dalga düzeninde Öğren ovaldir (89 × 78)
        let bicim: KavisSekli.Bicim = donem.gorunus.duzen == "wave" && i == 1 ? .kavis(.oval) : kavis
        let gotik = sira == 0
        let cerceve: (renk: Color, kalinlik: CGFloat)? = sira == 19
            ? (renk: Color(red: 1, green: 241 / 255, blue: 207 / 255), kalinlik: 3)
            : sira == 22 ? (renk: renk.cizgi, kalinlik: 3) : nil
        ZStack {
            if gotik {
                // `[data-k="0"] .visual{background:var(--trim);padding:2px}`
                KavisSekli(bicim: bicim).fill(renk.cizgi)
            }
            resim(i, b, en: gEn - (gotik ? 4 : 0), boy: gBoy - (gotik ? 4 : 0))
                .clipShape(KavisSekli(bicim: bicim))
            if let cerceve {
                KavisSekli(bicim: bicim)
                    .stroke(cerceve.renk, lineWidth: cerceve.kalinlik * 2)
                    .clipShape(KavisSekli(bicim: bicim))
            }
            if donem.gorunus.duzen == "hall" {
                // `.hall .visual:after`: içte 3 pt'lik ince altın çizgi
                KavisSekli(bicim: gotik ? .gotikIc : bicim)
                    .stroke(Color(red: 251 / 255, green: 231 / 255, blue: 170 / 255).opacity(0.54), lineWidth: 1)
                    .padding(3.5)
            }
            if b.bitti {
                Image(systemName: "checkmark")
                    .font(.system(size: 8, weight: .heavy))
                    .foregroundStyle(renk.zemin)
                    .frame(width: 17, height: 17)
                    .background(Circle().fill(renk.cizgi))
                    .frame(width: gEn, height: gBoy, alignment: .topTrailing)
                    .offset(x: 5, y: -5)
            }
        }
        .frame(width: gEn, height: gBoy)
        .background {
            if !gotik {
                // `outline:1px solid var(--trim);outline-offset:3px;box-shadow:0 5px 12px #10080136`
                KavisSekli(bicim: bicim)
                    .fill(renk.zemin)
                    .shadow(color: Color(red: 16 / 255, green: 8 / 255, blue: 1 / 255).opacity(0.21), radius: 6, y: 5)
            }
        }
        .overlay {
            if !gotik {
                KavisSekli(bicim: bicim)
                    .stroke(renk.cizgi, lineWidth: 1)
                    .padding(-3.5)
            }
        }
        .rotationEffect(.degrees(sira == 23 && i == 0 ? -3 : 0))
    }

    @ViewBuilder
    private func resim(_ i: Int, _ b: Birim, en gEn: CGFloat, boy gBoy: CGFloat) -> some View {
        let g = b.gorsel
        switch g.tur {
        case .mercek:
            // `.lens img`: translate((50 − x)%, (50 − y)%) scale(z), dönüş noktası x% y%
            let x = g.odak[0], y = g.odak[1]
            UzakGorsel(url: g.url, icerik: .fill, odak: [x, y])
                .frame(width: gEn, height: gBoy)
                .scaleEffect(g.yakinlik, anchor: UnitPoint(x: x / 100, y: y / 100))
                .offset(x: (50 - x) / 100 * gEn, y: (50 - y) / 100 * gBoy)
                .frame(width: gEn, height: gBoy)
                .clipped()
        case .portre:
            // `[data-k="3|14|19"] .portrait img{filter:contrast(1.35) brightness(.88)}`
            let sert = [3, 14, 19].contains(sira)
            UzakGorsel(url: g.url, icerik: .fill, odak: g.odak)
                .frame(width: gEn, height: gBoy)
                .contrast(sert ? 1.35 : 1)
                .brightness(sert ? -0.12 : 0)
                .clipped()
        case .atolye:
            ZStack {
                UzakGorsel(url: g.url, icerik: .fill, odak: g.odak)
                    .frame(width: gEn, height: gBoy)
                    .clipped()
                // `.labicon:before`: çapraz parıltı
                LinearGradient(stops: [.init(color: .clear, location: 0.23),
                                       .init(color: Color(red: 1, green: 237 / 255, blue: 167 / 255).opacity(0.27), location: 0.48),
                                       .init(color: .clear, location: 0.7)],
                               startPoint: UnitPoint(x: 0.07, y: 0.25), endPoint: UnitPoint(x: 0.93, y: 0.75))
                    .allowsHitTesting(false)
            }
            .frame(width: gEn, height: gBoy)
        }
    }
}

/// `.unit:active{transform:scale(.985)}`
private struct BirimBasisi: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - Kilit satırı ve Günlük tekrar

/// `.lock`: iki yanında çizgi, kilit simgesi ve "Dersin sonunda harita sınavı" (ders bitince harita sınavının daveti)
struct CalisKilitSatiri: View {
    let yazi: String
    let acik: Bool
    let renk: PaketRenkleri
    let eylem: () -> Void

    private static let kilit = SVGYolu.komutlar(isaretleme:
        #"<rect x="5" y="10" width="14" height="11" rx="2"/><path d="M8 10V6a4 4 0 0 1 8 0v4M12 15v2"/>"#)
    private static let harita = SVGYolu.komutlar(d: "M3 6l6-3 6 3 6-3v15l-6 3-6-3-6 3zM9 3v15M15 6v15")

    var body: some View {
        Button(action: eylem) {
            HStack(spacing: 8) {
                Rectangle().fill(renk.cizgi.opacity(0.45)).frame(height: 1)
                SimgeSekli(komutlar: acik ? Self.harita : Self.kilit)
                    .stroke(style: StrokeStyle(lineWidth: 1.45, lineCap: .round, lineJoin: .round))
                    .frame(width: 15, height: 17)
                Text(yazi)
                    .font(Yazi.giris(12, stil: .caption1))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .layoutPriority(1)
                Rectangle().fill(renk.cizgi.opacity(0.45)).frame(height: 1)
            }
            .foregroundStyle(renk.metin.opacity(0.89))
            .frame(minHeight: 53)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("calis-harita-satiri")
    }
}

/// `.review`: eğik üç küçük eser, "Günlük tekrar", "N kart · M dk" ve ok
struct CalisTekrarKarti: View {
    let kartlar: [URL?]
    let alt: String
    let renk: PaketRenkleri
    let eylem: () -> Void

    var body: some View {
        Button(action: eylem) {
            HStack(spacing: 15) {
                ZStack {
                    ForEach(Array(kartlar.prefix(3).enumerated()), id: \.offset) { j, url in
                        let aci: Double = j == 0 ? -14 : (j == 1 ? 13 : 0)
                        let x: CGFloat = j == 0 ? -6 : (j == 1 ? 6 : 0)
                        UzakGorsel(url: url, icerik: .fill)
                            .frame(width: 29, height: 38)
                            .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 3, style: .continuous)
                                .strokeBorder(Color(red: 1, green: 251 / 255, blue: 241 / 255), lineWidth: 1.5))
                            .shadow(color: Color(red: 24 / 255, green: 17 / 255, blue: 17 / 255).opacity(0.28), radius: 3, y: 2)
                            .rotationEffect(.degrees(aci), anchor: .bottom)
                            .offset(x: x)
                    }
                }
                .frame(width: 54, height: 46)
                .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Günlük tekrar")
                        .font(Yazi.okuma(21, stil: .title3))
                        .tracking(-0.3)
                        .foregroundStyle(renk.metin)
                    Text(alt)
                        .font(Yazi.giris(13, stil: .caption1))
                        .foregroundStyle(renk.metin.opacity(0.89))
                        .lineLimit(2)
                }
                Spacer(minLength: 4)
                KutuSekli(komutlar: SVGYolu.komutlar(d: DonemCizimi.ok), kutu: CGSize(width: 28, height: 18))
                    .stroke(style: StrokeStyle(lineWidth: 1.45, lineCap: .round, lineJoin: .round))
                    .foregroundStyle(renk.cizgi)
                    .frame(width: 22, height: 14)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(Color(RGBA.cssKarisimi(renk.zeminRGBA, renk.cizgiRGBA, 0.14)))
            )
            .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).strokeBorder(renk.cizgi.opacity(0.45), lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(BirimBasisi())
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("karisik-dugme")
    }
}

extension RGBA {
    /// CSS `color-mix(in srgb, a (1 − oran), b oran)`
    static func cssKarisimi(_ a: RGBA, _ b: RGBA, _ oran: Double) -> RGBA {
        RGBA(a.r + (b.r - a.r) * oran, a.g + (b.g - a.g) * oran, a.b + (b.b - a.b) * oran, 1)
    }
}
