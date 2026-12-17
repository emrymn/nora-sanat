// Z21: Galeri › Akımlar'da bir döneme dokununca açılan iç sayfa. Kaynak: Emre'nin AtlasDonemler paketi
// (Claude-24-08-09 › 01-Donemler, index.html). Bu dosya: dönem yazıları, renkler, çerçeve şekilleri ve SVG çizgileri.
import SwiftUI
import UIKit
import NoraCekirdek

// MARK: - Yazılar

extension YaziYuzu {
    // Z21: paketin dönem yazıları (OFL; lisansları NoraSanat/YaziTipleri/OFL-*.txt). Kayıt `Yazi.kaydet()`.
    static let grenzeGotisch = YaziYuzu(duz: "GrenzeGotisch-Regular", italik: nil, agirlikAraligi: 100...900)
    static let cinzel = YaziYuzu(duz: "Cinzel-Regular", italik: nil, agirlikAraligi: 400...900)
    static let almendra = YaziYuzu(duz: "Almendra-Regular", italik: nil, agirlikAraligi: 400...400)
    static let libreCaslonDisplay = YaziYuzu(duz: "LibreCaslonDisplay-Regular", italik: nil, agirlikAraligi: 400...400)
    static let petitFormalScript = YaziYuzu(duz: "PetitFormalScript-Regular", italik: nil, agirlikAraligi: 400...400)
    /// Yalnız eğik değişken yazı (opsz 9–144, wght 100–900); varsayılan örneği Black olduğu için ağırlık hep verilir
    static let fraunces = YaziYuzu(duz: "Fraunces-9ptBlackItalic", italik: "Fraunces-9ptBlackItalic", agirlikAraligi: 100...900,
                                   optikAraligi: 9...144)
    static let gloock = YaziYuzu(duz: "Gloock-Regular", italik: nil, agirlikAraligi: 400...400)
    /// Varsayılan örneği Thin (100); ağırlık hep verilir
    static let bigShoulders = YaziYuzu(duz: "BigShouldersDisplay-Thin", italik: nil, agirlikAraligi: 100...900)
}

/// Prototipin CSS yazı aileleri: `e` EB Garamond, `i` EB Garamond eğik, `j` Jost ve paketteki dönem yazıları (`r.font`)
enum DonemYazi {
    static func yuz(_ aile: String) -> (yuz: YaziYuzu, italik: Bool) {
        switch aile {
        case "gothic": return (.grenzeGotisch, false)
        case "cinzel": return (.cinzel, false)
        case "almendra": return (.almendra, false)
        case "librecaslondisplay": return (.libreCaslonDisplay, false)
        case "petitformalscript": return (.petitFormalScript, false)
        case "bodonimoda": return (.bodoni, false)
        case "fraunces": return (.fraunces, true)
        case "gloock": return (.gloock, false)
        case "bigshouldersdisplay": return (.bigShoulders, false)
        case "j": return (.jost, false)
        case "i": return (.ebGaramond, true)
        default: return (.ebGaramond, false)
        }
    }

    static func ui(_ aile: String, _ boyut: CGFloat, agirlik: CGFloat = 400, italik: Bool = false) -> UIFont {
        let y = yuz(aile)
        return Yazi.uiFont(y.yuz, boyut, agirlik: agirlik, italik: italik || y.italik, serifYedek: aile != "j")
    }

    /// `stil` verilirse Dinamik Yazı'yla ölçeklenir; kapak başlığı gibi ölçüsü sabit yerlerde nil
    static func font(_ aile: String, _ boyut: CGFloat, agirlik: CGFloat = 400, italik: Bool = false,
                     stil: UIFont.TextStyle? = .body) -> Font {
        let f = ui(aile, boyut, agirlik: agirlik, italik: italik)
        guard let stil else { return Font(f) }
        return Font(UIFontMetrics(forTextStyle: stil).scaledFont(for: f))
    }

    /// CSS `h2:first-letter{color: var(--gold)}`: ilk harf renkli
    static func ilkHarfli(_ metin: String, _ renk: Color) -> Text {
        guard let ilk = metin.first else { return Text(metin) }
        return Text(String(ilk)).foregroundStyle(renk) + Text(String(metin.dropFirst()))
    }

    /// CSS satır yüksekliği (`font: 19.5px/1.39`): yazının kendi satırından artanı satır arası olur
    static func satirArasi(_ aile: String, _ boyut: CGFloat, _ satir: CGFloat) -> CGFloat {
        max(0, satir - ui(aile, boyut).lineHeight)
    }
}

// MARK: - Renkler

/// `--ink`, `--bg`, `--gold`, palet (`--hue1`, `--hue2`) ve zeminin yıkamaları (`--washA`, `--washB`)
struct DonemRenkleri {
    let murekkep: RGBA
    let zemin: RGBA
    let altin: RGBA
    let palet: [RGBA]
    let yikamaA: RGBA
    let yikamaB: RGBA

    init(_ r: DonemSayfasi.Renk) {
        func c(_ s: String?, _ y: RGBA) -> RGBA { s.flatMap { RGBA(css: $0) } ?? y }
        murekkep = c(r.murekkep, RGBA(0.3, 0.2, 0.16))
        zemin = c(r.zemin, RGBA(0.94, 0.89, 0.79))
        altin = c(r.altin, RGBA(0.57, 0.38, 0.2))
        palet = r.palet.compactMap { RGBA(css: $0) }
        yikamaA = c(r.yikama.first, altin)
        yikamaB = c(r.yikama.last, altin)
    }

    var ton1: RGBA { palet.first ?? altin }
    var ton2: RGBA { palet.last ?? altin }

    /// CSS `color-mix(in srgb, a p, b)`
    static func karisim(_ a: RGBA, _ p: Double, _ b: RGBA) -> RGBA {
        RGBA(a.r * p + b.r * (1 - p), a.g * p + b.g * (1 - p), a.b * p + b.b * (1 - p), a.a * p + b.a * (1 - p))
    }

    /// `color-mix(in srgb, a p, transparent)`
    static func saydam(_ a: RGBA, _ p: Double) -> RGBA { RGBA(a.r, a.g, a.b, a.a * p) }

    static func css(_ s: String?, _ yedek: RGBA = RGBA(0, 0, 0)) -> RGBA { s.flatMap { RGBA(css: $0) } ?? yedek }
}

// MARK: - Çerçeve şekilleri

/// Prototipin `border-radius` biçimleri (ölçülerde): kose, elips, `kemer:<dikey %>` (`50% 50% 0 0 / y% y% 0 0`),
/// `kubbe:<üst px>:<alt px>`, `yuvarlak:<px>`, `koseler:<sol üst>:<sağ üst>:<sağ alt>:<sol alt>`, leke (`55% 45% 64% 36%`, İzlenimcilik)
struct DonemKenarSekli: InsettableShape {
    let bicim: String
    var iceri: CGFloat = 0

    func inset(by amount: CGFloat) -> DonemKenarSekli {
        var s = self
        s.iceri += amount
        return s
    }

    func path(in alan: CGRect) -> Path {
        let r = alan.insetBy(dx: iceri, dy: iceri)
        guard r.width > 0, r.height > 0 else { return Path() }
        let parca = bicim.split(separator: ":")
        let n = parca.dropFirst().compactMap { Double($0) }.map { CGFloat($0) }
        switch parca.first.map(String.init) ?? "" {
        case "elips":
            return Path(ellipseIn: r)
        case "kemer":
            let y = r.height * (n.first ?? 37) / 100
            return Self.yuvarlak(r, [(r.width / 2, y), (r.width / 2, y), (0, 0), (0, 0)])
        case "kubbe":
            let a = n.first ?? 55, b = n.count > 1 ? n[1] : 5
            return Self.yuvarlak(r, [(a, a), (a, a), (b, b), (b, b)])
        case "yuvarlak":
            let a = n.first ?? 4
            return Self.yuvarlak(r, [(a, a), (a, a), (a, a), (a, a)])
        case "koseler" where n.count == 4:
            return Self.yuvarlak(r, n.map { ($0, $0) })
        case "leke":
            let w = r.width, h = r.height
            return Self.yuvarlak(r, [(0.55 * w, 0.55 * h), (0.45 * w, 0.45 * h), (0.64 * w, 0.64 * h), (0.36 * w, 0.36 * h)])
        default:
            return Path(r)
        }
    }

    /// Köşeleri eliptik dikdörtgen (sol üst, sağ üst, sağ alt, sol alt); taşan yarıçaplar CSS'teki gibi küçültülür
    static func yuvarlak(_ r: CGRect, _ k0: [(CGFloat, CGFloat)]) -> Path {
        let ust = k0[0].0 + k0[1].0, alt = k0[3].0 + k0[2].0, sol = k0[0].1 + k0[3].1, sag = k0[1].1 + k0[2].1
        var f: CGFloat = 1
        if ust > r.width { f = min(f, r.width / ust) }
        if alt > r.width { f = min(f, r.width / alt) }
        if sol > r.height { f = min(f, r.height / sol) }
        if sag > r.height { f = min(f, r.height / sag) }
        let k = k0.map { (x: $0.0 * f, y: $0.1 * f) }
        let c: CGFloat = 0.5523
        var p = Path()
        p.move(to: CGPoint(x: r.minX + k[0].x, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX - k[1].x, y: r.minY))
        p.addCurve(to: CGPoint(x: r.maxX, y: r.minY + k[1].y),
                   control1: CGPoint(x: r.maxX - k[1].x + c * k[1].x, y: r.minY),
                   control2: CGPoint(x: r.maxX, y: r.minY + k[1].y - c * k[1].y))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - k[2].y))
        p.addCurve(to: CGPoint(x: r.maxX - k[2].x, y: r.maxY),
                   control1: CGPoint(x: r.maxX, y: r.maxY - k[2].y + c * k[2].y),
                   control2: CGPoint(x: r.maxX - k[2].x + c * k[2].x, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX + k[3].x, y: r.maxY))
        p.addCurve(to: CGPoint(x: r.minX, y: r.maxY - k[3].y),
                   control1: CGPoint(x: r.minX + k[3].x - c * k[3].x, y: r.maxY),
                   control2: CGPoint(x: r.minX, y: r.maxY - k[3].y + c * k[3].y))
        p.addLine(to: CGPoint(x: r.minX, y: r.minY + k[0].y))
        p.addCurve(to: CGPoint(x: r.minX + k[0].x, y: r.minY),
                   control1: CGPoint(x: r.minX, y: r.minY + k[0].y - c * k[0].y),
                   control2: CGPoint(x: r.minX + k[0].x - c * k[0].x, y: r.minY))
        p.closeSubpath()
        return p
    }
}

/// CSS `border` / `outline`: düz ya da çift (`double`: iki ince çizgi, arası boş). `disari` verilirse çerçevenin
/// dışına çizilir (`outline-offset`).
struct DonemKenarCizgisi: View {
    let cift: Bool
    let kalinlik: CGFloat
    let renk: Color
    let bicim: String
    var disari: CGFloat? = nil

    init(kenar: DonemSayfasi.Gorunus.Kenar, bicim: String, disari: CGFloat? = nil) {
        self.init(cift: kenar.tur == "cift", kalinlik: CGFloat(kenar.kalinlik), renk: Color(DonemRenkleri.css(kenar.renk)),
                  bicim: bicim, disari: disari)
    }

    init(cift: Bool = false, kalinlik: CGFloat, renk: Color, bicim: String, disari: CGFloat? = nil) {
        self.cift = cift
        self.kalinlik = kalinlik
        self.renk = renk
        self.bicim = bicim
        self.disari = disari
    }

    var body: some View {
        let w = kalinlik
        let sekil = DonemKenarSekli(bicim: bicim).inset(by: disari.map { -($0 + w) } ?? 0)
        if cift {
            let ince = max(1, (w / 3).rounded())
            ZStack {
                sekil.strokeBorder(renk, lineWidth: ince)
                sekil.inset(by: w - ince).strokeBorder(renk, lineWidth: ince)
            }
            .allowsHitTesting(false)
        } else {
            sekil.strokeBorder(renk, lineWidth: w).allowsHitTesting(false)
        }
    }
}

/// CSS `skew()`: ortasından eğer (`x` yatay, `y` dikey derece)
struct DonemEgim: GeometryEffect {
    var x: Double = 0
    var y: Double = 0

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(x, y) }
        set { x = newValue.first; y = newValue.second }
    }

    func effectValue(size: CGSize) -> ProjectionTransform {
        guard x != 0 || y != 0 else { return ProjectionTransform() }
        let c = CGFloat(tan(x * .pi / 180)), b = CGFloat(tan(y * .pi / 180))
        return ProjectionTransform(CGAffineTransform(a: 1, b: b, c: c, d: 1, tx: -c * size.height / 2, ty: -b * size.width / 2))
    }
}

extension View {
    /// Ölçülen kenar (yoksa hiçbir şey)
    func donemKenari(_ k: DonemSayfasi.Gorunus.Kenar?, _ bicim: String, disari: CGFloat? = nil) -> some View {
        overlay { if let k { DonemKenarCizgisi(kenar: k, bicim: bicim, disari: disari) } }
    }
}

// MARK: - SVG çizgileri

/// Dönemin süsleri (`DonemCizimleri`): SVG yolları çizgi olarak. `uzat`: `preserveAspectRatio="none"` (kapak süsü);
/// `ilerleme`: çizginin ne kadarı çizildi (`inscribe`).
struct DonemCizgisi: View {
    let svg: String
    let renk: Color
    var kalinlik: CGFloat = 1
    var uzat = false
    var ilerleme: Double = 1

    var body: some View {
        let c = MotifYollari.cizim(svg)
        Canvas(opaque: false, rendersAsynchronously: false) { ctx, boy in
            guard let c, c.kutu.width > 0, c.kutu.height > 0, ilerleme > 0 else { return }
            let sx = boy.width / c.kutu.width, sy = boy.height / c.kutu.height
            let o = min(sx, sy)
            if uzat {
                ctx.scaleBy(x: sx, y: sy)
            } else {
                ctx.translateBy(x: (boy.width - c.kutu.width * o) / 2, y: (boy.height - c.kutu.height * o) / 2)
                ctx.scaleBy(x: o, y: o)
            }
            ctx.translateBy(x: -c.kutu.minX, y: -c.kutu.minY)
            let cizgi = StrokeStyle(lineWidth: kalinlik, lineCap: .round, lineJoin: .round)
            for p in c.parcalar {
                let yol = ilerleme < 1 ? p.yol.trimmedPath(from: 0, to: ilerleme) : p.yol
                ctx.stroke(yol, with: .color(renk), style: cizgi)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// `ornament()`: bölümler arasındaki süs (320 × 28, `.borderArt`: altın, %84, genişliğin %87'si)
struct DonemBolumSusu: View {
    let o: DonemOrtami

    var body: some View {
        DonemCizgisi(svg: DonemCizimleri.sus(o.sayfa, o.sekiller), renk: Color(o.renk.altin), kalinlik: 0.9)
            .aspectRatio(320 / 28, contentMode: .fit)
            .opacity(0.84)
            // 390 pt'de 293.8 pt (folyonun %87'si); Rokoko'da %67
            .containerRelativeFrame(.horizontal) { w, _ in w * (o.sayfa.sira == 15 ? 0.58 : 0.753) }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 34)
    }
}
