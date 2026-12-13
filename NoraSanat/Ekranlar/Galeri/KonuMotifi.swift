// Kaynak: Claude-Galeri 04-Konular (motifs.js `draw`, motifs.css, gestures.js `ink`, folio.js `unfold`). Z7e.
// Paketteki SVG çizimleri (`KonuMotifleri`, `SVGCizim`) Canvas'ta çizilir: çizgiler `pathLength=1` ile baştan sona
// çizilir (`trimmedPath`), gruplar kendi kutularının çevresinde döner, büyür, kayar. Çizimler dokunmaya ve
// erişilebilirlik ağacına kapalı.
import NoraCekirdek
import SwiftUI

/// Bir çizimin SwiftUI yolları (bir kez okunur; yalnız ana iş parçacığında, görünümlerin gövdesinden)
enum MotifYollari {
    struct Parca {
        let yol: Path
        let dolgu: Double?
        let grup: Int
    }

    struct Cizim {
        let kutu: CGRect
        let parcalar: [Parca]
        /// En üst gruptaki her çocuğun kutusu (dönüş merkezleri için; `transform-box: fill-box`)
        let gruplar: [Int: CGRect]
    }

    private static var onbellek: [String: Cizim] = [:]

    static func cizim(_ svg: String) -> Cizim? {
        if let c = onbellek[svg] { return c }
        guard let s = SVGCizim(svg) else { return nil }
        var parcalar: [Parca] = []
        var gruplar: [Int: CGRect] = [:]
        for p in s.parcalar {
            var yol = Path()
            for k in p.komutlar {
                switch k {
                case .tasi(let n): yol.move(to: CGPoint(x: n.x, y: n.y))
                case .cizgi(let n): yol.addLine(to: CGPoint(x: n.x, y: n.y))
                case .kubik(let a, let b, let n):
                    yol.addCurve(to: CGPoint(x: n.x, y: n.y), control1: CGPoint(x: a.x, y: a.y), control2: CGPoint(x: b.x, y: b.y))
                case .kapat: yol.closeSubpath()
                }
            }
            parcalar.append(Parca(yol: yol, dolgu: p.dolgu, grup: p.grup))
            let r = yol.boundingRect
            gruplar[p.grup] = gruplar[p.grup].map { $0.union(r) } ?? r
        }
        let c = Cizim(kutu: CGRect(x: s.kutu.x, y: s.kutu.y, width: s.kutu.en, height: s.kutu.boy), parcalar: parcalar, gruplar: gruplar)
        onbellek[svg] = c
        return c
    }
}

/// Bir yolun ya da grubun o anki durumu (CSS `translate`, `scale`, `rotate`, `opacity`; dönüş merkezi kutuya göre)
struct MotifDurumu {
    var dx: CGFloat = 0
    var dy: CGFloat = 0
    var olcekX: CGFloat = 1
    var olcekY: CGFloat = 1
    var aci: Double = 0
    var opaklik: Double = 1
    var merkez = UnitPoint.center

    static let yerinde = MotifDurumu()
}

/// Motifin hareketi: `zaman` (ms) verilince her parça için çizim ilerlemesi ve dönüşüm; nil son durum
struct MotifHareketi {
    /// Çizginin çizilmesi (`strokeDashoffset 1 → 0` ve `opacity 0 → 1`): gecikme + min(i, sinir) × adım, süre
    var gecikme: Double = 0
    var adim: Double = 13
    var sinir = 22
    var sure: Double = 780
    var cizilir = true
    /// Grup ya da tek yol dönüşümü: (yolun sırası, grubu, zaman) → durum
    var donusum: ((Int, Int, Double) -> MotifDurumu)? = nil
    /// Çizimi yukarıdan (`inset(0 0 100%)`) ya da aşağıdan (`inset(100% 0 0)`) açma: zaman → görünen dikey aralık
    /// (yüksekliğin oranı olarak baş ve son)
    var ortu: ((Double) -> (bas: Double, son: Double))? = nil
}

struct MotifCizimi: View {
    let svg: String
    let renk: Color
    var kalinlik: CGFloat = 0.95
    var zaman: Double? = nil
    var hareket = MotifHareketi()

    var body: some View {
        let c = MotifYollari.cizim(svg)
        Canvas(opaque: false, rendersAsynchronously: false) { ctx, boy in
            guard let c, c.kutu.width > 0 else { return }
            let o = min(boy.width / c.kutu.width, boy.height / c.kutu.height)
            ctx.translateBy(x: (boy.width - c.kutu.width * o) / 2, y: (boy.height - c.kutu.height * o) / 2)
            if let z = zaman, let ortu = hareket.ortu {
                let a = ortu(z)
                ctx.clip(to: Path(CGRect(x: -boy.width, y: boy.height * a.bas, width: boy.width * 3,
                                         height: boy.height * max(0, a.son - a.bas))))
            }
            ctx.scaleBy(x: o, y: o)
            ctx.translateBy(x: -c.kutu.minX, y: -c.kutu.minY)
            let cizgi = StrokeStyle(lineWidth: kalinlik, lineCap: .round, lineJoin: .round)
            for (i, p) in c.parcalar.enumerated() {
                var ilerleme = 1.0
                var d = MotifDurumu.yerinde
                if let z = zaman {
                    if hareket.cizilir {
                        ilerleme = KonuAlbumu.asama(z, gecikme: hareket.gecikme + Double(min(i, hareket.sinir)) * hareket.adim,
                                                    sure: hareket.sure)
                    }
                    if let f = hareket.donusum { d = f(i, p.grup, z) }
                }
                guard ilerleme > 0, d.opaklik > 0 else { continue }
                var yol = ilerleme < 1 ? p.yol.trimmedPath(from: 0, to: ilerleme) : p.yol
                if d.dx != 0 || d.dy != 0 || d.olcekX != 1 || d.olcekY != 1 || d.aci != 0 {
                    let k = c.gruplar[p.grup] ?? p.yol.boundingRect
                    let m = CGPoint(x: k.minX + k.width * d.merkez.x, y: k.minY + k.height * d.merkez.y)
                    let t = CGAffineTransform(translationX: m.x + d.dx, y: m.y + d.dy)
                        .rotated(by: d.aci * .pi / 180)
                        .scaledBy(x: d.olcekX, y: d.olcekY)
                        .translatedBy(x: -m.x, y: -m.y)
                    yol = yol.applying(t)
                }
                let saydam = ilerleme * d.opaklik
                if let dolgu = p.dolgu {
                    var dolguYolu = p.yol
                    if d.dx != 0 || d.dy != 0 || d.olcekX != 1 || d.olcekY != 1 || d.aci != 0 {
                        let k = c.gruplar[p.grup] ?? p.yol.boundingRect
                        let m = CGPoint(x: k.minX + k.width * d.merkez.x, y: k.minY + k.height * d.merkez.y)
                        dolguYolu = dolguYolu.applying(CGAffineTransform(translationX: m.x + d.dx, y: m.y + d.dy)
                            .rotated(by: d.aci * .pi / 180).scaledBy(x: d.olcekX, y: d.olcekY).translatedBy(x: -m.x, y: -m.y))
                    }
                    ctx.fill(dolguYolu, with: .color(renk.opacity(dolgu * saydam)))
                }
                ctx.stroke(yol, with: .color(renk.opacity(saydam)), style: cizgi)
            }
        }
        .aspectRatio(c.map { $0.kutu.width / max($0.kutu.height, 1) } ?? 2, contentMode: .fit)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// gestures.js `ink(root, k, first)` ve folio.js `unfold`: başlığa özgü hareketler
enum KonuMurekkebi {
    private static func a(_ z: Double, _ g: Double, _ s: Double) -> Double { KonuAlbumu.asama(z, gecikme: g, sure: s) }

    /// İki duraklı anahtar kare (`from → offset → to`), `offset` ara noktada
    private static func ucDurak(_ t: Double, _ bas: Double, _ ara: Double, _ son: Double, orta: Double = 0.5) -> Double {
        t < orta ? bas + (ara - bas) * (t / orta) : ara + (son - ara) * ((t - orta) / (1 - orta))
    }

    /// Kapağın üstündeki kemer çizimi (`.filigree`): çizgiler + başlığın kendi hareketi
    static func kemer(_ k: Int, ilk: Bool, grupSayisi: Int) -> MotifHareketi {
        var h = MotifHareketi(gecikme: ilk ? 190 : 85, adim: 13, sinir: 22, sure: 780)
        switch k {
        case 0:
            // Yapraklar saplarından açılır (scale .18, rotate -32°, alt orta merkez)
            h.donusum = { _, g, z in
                let t = KonuMurekkebi.a(z, 180 + Double(g % 12) * 48, 620)
                return MotifDurumu(olcekX: 0.18 + 0.82 * t, olcekY: 0.18 + 0.82 * t, aci: -32 * (1 - t), merkez: UnitPoint(x: 0.5, y: 0.9))
            }
        case 1:
            // Son dokuz grup (yıldızlar) büyüyüp yerine oturur
            h.donusum = { _, g, z in
                let j = g - (grupSayisi - 9)
                guard j >= 0 else { return .yerinde }
                let t = KonuMurekkebi.a(z, 260 + Double(j) * 78, 640)
                let s = KonuMurekkebi.ucDurak(t, 0.25, 1.42, 1, orta: 0.58)
                return MotifDurumu(olcekX: s, olcekY: s)
            }
        case 2:
            // Kemer ve aslan: gruplar parıldar (0 → 1 → .42 → 1)
            h.donusum = { _, g, z in
                let t = KonuMurekkebi.a(z, 150 + Double(g) * 26, 560)
                let o = t < 1 / 3 ? t * 3 : (t < 2 / 3 ? 1 - (t - 1 / 3) * 3 * 0.58 : 0.42 + (t - 2 / 3) * 3 * 0.58)
                return MotifDurumu(opaklik: o)
            }
        case 3:
            // İlk on grup (güller) sol üstten süzülür
            h.donusum = { _, g, z in
                guard g < 10 else { return .yerinde }
                let t = KonuMurekkebi.a(z, 110 + Double(g) * 60, 1080)
                return MotifDurumu(dx: KonuMurekkebi.ucDurak(t, -13, 3, 0), dy: KonuMurekkebi.ucDurak(t, -12, -5, 0), opaklik: min(1, t * 2))
            }
        case 4:
            // Perdeler: iki yan grup içe kayar, kalanlar yukarıdan uzar
            h.donusum = { _, g, z in
                if g < 2 {
                    let t = KonuMurekkebi.a(z, 90, 1050)
                    return MotifDurumu(dx: (g == 1 ? -54 : 54) * (1 - t))
                }
                let t = KonuMurekkebi.a(z, 110, 950)
                return MotifDurumu(olcekY: 1.9 - 0.9 * t, merkez: UnitPoint(x: 0.5, y: 0))
            }
        default:
            // Kum saati: çizim yukarıdan aşağı açılır
            h.ortu = { z in (0, KonuMurekkebi.a(z, 0, 970)) }
        }
        return h
    }

    /// Kapakta alt kenar (`.lower`): çizgiler; Azizler'de aşağıdan açılır, Mitoloji'de dalgalar kayar
    static func alt(_ k: Int, ilk: Bool) -> MotifHareketi {
        var h = MotifHareketi(gecikme: ilk ? 190 : 85, adim: 13, sinir: 22, sure: 780)
        if k == 2 { h.ortu = { z in (1 - KonuMurekkebi.a(z, 0, 970), 1) } }
        if k == 3 {
            h.donusum = { i, _, z in
                guard i < 11 else { return .yerinde }
                let t = KonuMurekkebi.a(z, Double(i) * 45, 1320)
                return MotifDurumu(dx: KonuMurekkebi.ucDurak(t, -10, 4, 0), dy: KonuMurekkebi.ucDurak(t, 6, -3, 0))
            }
        }
        return h
    }

    /// İç sayfanın başlığındaki oyma (`.engraving`): 720 ms çizgiler, Mitoloji'de dalgalar, Tarih'te perdeler kayar
    static func oyma(_ k: Int) -> MotifHareketi {
        var h = MotifHareketi(gecikme: 90, adim: 14, sinir: 18, sure: 720)
        if k == 3 {
            h.donusum = { i, _, z in
                guard i < 11 else { return .yerinde }
                let t = KonuMurekkebi.a(z, Double(i) * 24, 970)
                return MotifDurumu(dx: KonuMurekkebi.ucDurak(t, -15, 5, 0), dy: KonuMurekkebi.ucDurak(t, 8, -2, 0))
            }
        }
        if k == 4 {
            h.donusum = { _, _, z in MotifDurumu(dx: -21 * (1 - KonuMurekkebi.a(z, 100, 710))) }
        }
        return h
    }
}

/// `arrow`: `M2 9h24m-7-6q2 4 7 6-5 2-7 6` (28 × 18)
struct AlbumOku: Shape {
    func path(in r: CGRect) -> Path {
        let x = r.width / 28, y = r.height / 18
        var p = Path()
        p.move(to: CGPoint(x: 2 * x, y: 9 * y))
        p.addLine(to: CGPoint(x: 26 * x, y: 9 * y))
        p.move(to: CGPoint(x: 19 * x, y: 3 * y))
        p.addQuadCurve(to: CGPoint(x: 26 * x, y: 9 * y), control: CGPoint(x: 21 * x, y: 7 * y))
        p.addQuadCurve(to: CGPoint(x: 19 * x, y: 15 * y), control: CGPoint(x: 21 * x, y: 11 * y))
        return p
    }
}

/// `.line`: iki yanda solan çizgi, ortada ayraç
struct AyracCizgisi<Orta: View>: View {
    let renk: RGBA
    var aralik: CGFloat = 13
    @ViewBuilder let orta: () -> Orta

    var body: some View {
        HStack(spacing: aralik) {
            LinearGradient(colors: [Color(renk, 0), Color(renk)], startPoint: .leading, endPoint: .trailing).frame(height: 1)
            orta()
            LinearGradient(colors: [Color(renk), Color(renk, 0)], startPoint: .leading, endPoint: .trailing).frame(height: 1)
        }
        .accessibilityHidden(true)
    }
}

/// CSS `radial-gradient(ellipse RX% RY% at X% Y%, renk, transparent SON%)` katmanları
struct Hale: View {
    struct Leke {
        let renk: RGBA
        let opaklik: Double
        let rx, ry, x, y: CGFloat
        var son: CGFloat = 1
    }

    let lekeler: [Leke]

    var body: some View {
        Canvas { ctx, boy in
            for l in lekeler {
                let rx = max(boy.width * l.rx, 1), ry = max(boy.height * l.ry, 1)
                let m = CGPoint(x: boy.width * l.x, y: boy.height * l.y)
                var c = ctx
                c.translateBy(x: m.x, y: m.y)
                c.scaleBy(x: 1, y: ry / rx)
                let g = Gradient(stops: [.init(color: Color(l.renk, l.opaklik), location: 0),
                                         .init(color: Color(l.renk, 0), location: l.son)])
                let kutu = CGRect(x: -rx, y: -rx, width: rx * 2, height: rx * 2)
                c.fill(Path(ellipseIn: kutu), with: .radialGradient(g, center: .zero, startRadius: 0, endRadius: rx))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
