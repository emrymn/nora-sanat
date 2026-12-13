// Kaynak: Claude-Galeri 02-Akimlar/Atlas28.js (CSS: `#kitap .entry`, `.sheet`, `layouts` türleri ve `artDirection`
// sınıfları), 28-Akim.pdf. Ölçüler prototipin vw/svh birimleriyle (390 × 844 ekran).
import NoraCekirdek
import SwiftUI

/// Bir kitap sayfasının görünüşü: türün (`layouts`) temel ölçüleri, üstüne akımın özel görünüşü (`artDirection`).
struct KitapStili {
    enum Yuz { case serif, okuma, sans }
    enum Sekil: Equatable {
        case duz, daire
        /// Köşeleri eliptik dikdörtgen: üst ve alt köşelerin yarıçapı (genişliğin ve yüksekliğin oranı)
        case kemer(ust: CGSize, alt: CGSize)
        case cokgen([CGPoint])
        /// `plein`: alttan solar; `dream`: kenarlardan solar
        case altSolma, ortaSolma
    }
    enum Yukseklik: Equatable {
        /// Sayfada kalan yüksekliğin tamamı (`flex: 1`)
        case dolu
        /// Kalan yüksekliğin oranı
        case oran(CGFloat)
        /// Sabit (pt); kalan yükseklikten büyükse ona sığar
        case sabit(CGFloat)
    }
    enum Cizgi { case yok, ustAlt, sol }
    enum Zemin {
        case duz
        /// Dikey geçiş (yukarıdan aşağı)
        case dikey([Gradient.Stop])
        /// Keskin bantlar (CSS açısıyla)
        case bantlar(Double, [(CGFloat, Color)])
    }

    // Sayfa
    var kagit: Color
    var zemin: Zemin = .duz
    /// Açık yazı (koyu sayfa)
    var koyu = false
    var murekkep: Color
    var yazi: Color
    var notRengi: Color

    // Görsel
    var gorselGenislik: CGFloat
    var gorselYukseklik: Yukseklik = .dolu
    var gorselHiza: HorizontalAlignment = .center
    var gorselSolPay: CGFloat = 0
    var sekil: Sekil = .duz
    var cerceve: (renk: Color, kalinlik: CGFloat, pay: CGFloat, cift: Bool)? = nil
    var donme: Double = 0
    var olcek: CGFloat = 1
    var olcekMerkezi: UnitPoint = .center
    var odak: [Double]
    var sigdir = false

    // Başlık
    var yuz: Yuz
    var italik: Bool
    var agirlik: CGFloat = 400
    var boyut: CGFloat
    var buyukHarf = false
    var aralik: CGFloat
    var baslikRengi: Color
    var baslikOrtali = false
    /// En geniş başlık (em; `max-width: 10ch` ≈ 10 × boyutun yarısı)
    var baslikEnFazla: CGFloat? = nil
    var baslikKutusu = false
    var baslikCizgisi: Cizgi = .yok
    var baslikDikey = false
    var baslikDonme: Double = 0
    var simgeGizli = false

    // Tarih ve açıklama
    var tarihOrtali = false
    var tarihSolPay: CGFloat = 0
    var notHiza: TextAlignment = .leading
    var notSolPay: CGFloat = 0

    // Metin payları (sayfanın oranı)
    var solPay: CGFloat = 0.08
    var sagPay: CGFloat = 0.08

    var notCercevesi: Alignment {
        switch notHiza {
        case .center: return .center
        case .trailing: return .trailing
        default: return .leading
        }
    }

    static func renk(_ hex: String) -> Color { Color(RGBA(css: "#" + hex) ?? RGBA(0, 0, 0, 1)) }

    /// `vw`: sayfa genişliğinin yüzdesi; `vh`: ekran yüksekliğinin yüzdesi
    static func kur(_ s: AkimKitabi.Sayfa, sira i: Int, ad: String, vw: CGFloat, vh: CGFloat) -> KitapStili {
        let ink = renk(s.murekkep)
        let cift = AkimKitabi.cift(i)
        let yuzu = AkimKitabi.baslikYuzu(i)
        // `.title{color:var(--ink)}`, metin `#231f1c`, açıklama `#453e38`
        var st = KitapStili(kagit: renk(s.kagit), murekkep: ink, yazi: renk("231f1c"), notRengi: renk("453e38"),
                            gorselGenislik: CGFloat(s.genislik), odak: [50, s.odak * 100],
                            yuz: yuzu == .okuma ? .okuma : .serif, italik: yuzu == .serifItalik,
                            boyut: min(CGFloat(AkimKitabi.baslikBoyu(ad, ekran: Double(vw * 100))), 6.9 * vh),
                            aralik: -0.035, baslikRengi: ink)

        switch s.tur {
        case .kenar:
            st.gorselHiza = cift ? .leading : .trailing
            if cift { st.solPay = 0.14 }
        case .yuvarlak:
            st.sekil = .daire
            st.olcek = 1.025
            st.tarihOrtali = true
            st.baslikOrtali = true
            st.simgeGizli = true
            st.notHiza = .center
            st.solPay = 0.05
            st.sagPay = 0.05
        case .baslik:
            // `.headingPage .sheet>.heading .title`: Newsreader, min(10.5vw, 5.5svh)
            st.yuz = .okuma
            st.italik = false
            st.boyut = min(10.5 * vw, 5.5 * vh)
        case .kapak:
            st.koyu = true
            st.kagit = renk("12100b")
            st.boyut = min(11 * vw, 5.7 * vh)
            st.baslikEnFazla = 10
        case .genis:
            st.gorselYukseklik = .sabit(69 * vw)
        case .portre:
            break
        }
        if i == 0 && s.tur == .kenar { st.olcek = 1.26; st.olcekMerkezi = UnitPoint(x: 0.5, y: 0.45) }
        if s.tur == .kapak {
            st.yazi = renk("fff9ea")
            st.notRengi = renk("fff9ea")
            st.baslikRengi = renk("fff9ea")
        }
        if ad == "Maniyerizm" { st.boyut = 9.4 * vw }
        if ad == "Post-Empresyonizm" { st.boyut = 8.1 * vw }

        guard let yon = s.yon else { return st }
        switch yon {
        case .laguna:
            st.zemin = .dikey([.init(color: renk("edf0ec"), location: 0.45), .init(color: renk("d1dfda"), location: 1)])
            st.gorselGenislik = 1
            st.gorselYukseklik = .sabit(81 * vw)
            st.italik = true
            st.baslikEnFazla = 12
            st.notHiza = .trailing
        case .elongated:
            st.zemin = .bantlar(90, [(0.68, renk("e6d7c9")), (1, renk("eaded4"))])
            st.gorselGenislik = 0.65
            st.gorselHiza = .leading
            st.baslikDikey = true
        case .chiaroscuro:
            st.gorselGenislik = 1
            st.odak = [61, 50]
            st.italik = true
            st.yuz = .serif
            st.boyut = min(9 * vw, 4.8 * vh)
            st.baslikEnFazla = nil
        case .still:
            st.koyu = true
            st.kagit = renk("24211d")
            st.yazi = renk("eee6d6")
            st.notRengi = renk("eee6d6")
            st.baslikRengi = renk("eee6d6")
            st.gorselGenislik = 0.82
            st.gorselYukseklik = .sabit(60 * vw)
            st.cerceve = (renk("e6d9bd").opacity(0.33), 1, 8, false)
        case .flemish:
            st.gorselGenislik = 1
            st.sekil = .cokgen([CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 0), CGPoint(x: 1, y: 0.85), CGPoint(x: 0, y: 1)])
            st.tarihSolPay = 0.45
            st.solPay = 0.07
            st.sagPay = 0.07
        case .window:
            st.gorselHiza = .leading
            st.gorselSolPay = 0.08
            st.gorselGenislik = 0.69
            st.sekil = .kemer(ust: CGSize(width: 0.5, height: 0.31), alt: .zero)
            st.boyut = min(9 * vw, 5 * vh)
            st.italik = true
            st.solPay = 0.08
        case .classical:
            st.baslikOrtali = true
            st.yuz = .serif
            st.italik = false
            st.boyut = 7.3 * vw
            st.buyukHarf = true
            st.aralik = 0.04
            st.gorselYukseklik = .sabit(66 * vw)
            st.gorselGenislik = 0.88
            st.cerceve = (renk("30445e"), 1, 5, false)
            st.notHiza = .center
        case .ceiling:
            st.sekil = .daire
            st.gorselGenislik = 0.85
            st.notHiza = .center
            st.yuz = .serif
            st.italik = true
            st.boyut = min(7.8 * vw, 4.4 * vh)
        case .rocaille:
            st.gorselGenislik = 0.86
            st.sekil = .kemer(ust: CGSize(width: 0.45, height: 0.40), alt: CGSize(width: 0.07, height: 0.08))
            st.yuz = .serif
            st.italik = true
            st.boyut = min(14 * vw, 7 * vh)
            st.baslikOrtali = true
            st.notHiza = .center
        case .temple:
            st.gorselGenislik = 0.94
            st.gorselYukseklik = .sabit(68 * vw)
            st.sekil = .cokgen([CGPoint(x: 0, y: 0.19), CGPoint(x: 0.5, y: 0), CGPoint(x: 1, y: 0.19), CGPoint(x: 1, y: 1),
                                CGPoint(x: 0, y: 1)])
            st.baslikCizgisi = .ustAlt
            st.yuz = .serif
            st.italik = false
            st.boyut = 7.7 * vw
            st.buyukHarf = true
            st.aralik = 0
        case .storm:
            st.kagit = renk("171210")
            st.sigdir = true
            st.odak = [50, 50]
            st.notRengi = renk("ede1d4")
            st.boyut = min(11 * vw, 6 * vh)
            st.baslikEnFazla = nil
        case .botanical:
            st.gorselGenislik = 0.58
            st.sekil = .kemer(ust: CGSize(width: 0.48, height: 0.23), alt: .zero)
            st.cerceve = (renk("365c47").opacity(0.4), 1, 6, false)
            st.yuz = .serif
            st.italik = true
            st.boyut = 9 * vw
        case .salon:
            st.gorselGenislik = 0.95
            st.gorselHiza = .trailing
            st.gorselYukseklik = .sabit(69 * vw)
            st.odak = [15, 50]
            st.boyut = min(9 * vw, 5 * vh)
            st.sagPay = 0.22
        case .valley:
            st.zemin = .bantlar(180, [(0.5, renk("e4ebdf")), (1, renk("d5d4bd"))])
            st.gorselGenislik = 1
            st.gorselYukseklik = .sabit(67 * vw)
            st.yuz = .okuma
            st.italik = true
            st.boyut = 9 * vw
        case .plein:
            st.zemin = .dikey([.init(color: renk("dae7ec"), location: 0), .init(color: renk("f1e5d9"), location: 1)])
            st.gorselYukseklik = .oran(0.89)
            st.gorselHiza = .trailing
            st.sekil = .altSolma
            st.yuz = .serif
            st.italik = true
            st.boyut = 9.6 * vw
            st.baslikRengi = renk("405d85")
        case .print:
            st.gorselGenislik = 0.78
            st.gorselHiza = .leading
            st.odak = [19, 50]
            st.baslikDikey = true
            st.boyut = min(5.7 * vw, 3.2 * vh)
            st.yuz = .serif
            st.italik = false
        case .canvas:
            st.gorselGenislik = 0.96
            st.gorselHiza = .leading
            st.boyut = 8 * vw
            st.baslikEnFazla = nil
        case .dream:
            st.gorselGenislik = 1
            st.sekil = .ortaSolma
            st.baslikOrtali = true
            st.yuz = .serif
            st.italik = true
            st.boyut = min(11 * vw, 6 * vh)
            st.notHiza = .center
        case .vienna:
            st.gorselGenislik = 0.71
            st.cerceve = (renk("897136"), 1, 5, true)
            st.yuz = .sans
            st.italik = false
            st.boyut = 6.2 * vw
            st.buyukHarf = true
            st.aralik = 0.05
        case .anxiety:
            st.gorselGenislik = 0.86
            st.sekil = .cokgen([CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 0.04), CGPoint(x: 0.94, y: 0.96), CGPoint(x: 0, y: 1)])
            st.yuz = .sans
            st.italik = false
            st.agirlik = 700
            st.boyut = 7 * vw
            st.buyukHarf = true
            st.aralik = 0
        case .planes:
            st.zemin = .bantlar(155, [(0.36, renk("e5e3db")), (0.55, renk("c5c0b6")), (1, renk("eeeae3"))])
            st.gorselGenislik = 1
            st.gorselYukseklik = .sabit(55 * vw)
            st.yuz = .sans
            st.italik = false
            st.agirlik = 700
            st.boyut = 13 * vw
        case .collage:
            st.gorselGenislik = 0.85
            st.gorselYukseklik = .oran(0.94)
            st.donme = -4
            st.baslikDonme = 3
            st.baslikKutusu = true
            st.yuz = .sans
            st.italik = false
            st.agirlik = 700
            st.boyut = 11 * vw
        case .surreal:
            st.gorselGenislik = 0.8
            st.sekil = .kemer(ust: CGSize(width: 0.5, height: 0.3), alt: .zero)
            st.baslikOrtali = true
            st.notHiza = .center
            st.italik = true
        case .postwar:
            st.gorselGenislik = 1
            st.gorselYukseklik = .sabit(53 * vw)
            st.baslikCizgisi = .sol
            st.yuz = .sans
            st.italik = false
            st.agirlik = 600
            st.boyut = 7.2 * vw
            st.aralik = 0
            st.notSolPay = 0.23
        }
        return st
    }

    /// Başlığın yazı tipi
    func font(_ boyut: CGFloat) -> Font {
        switch yuz {
        case .serif: return Yazi.serif(boyut, agirlik: agirlik, italik: italik, stil: .largeTitle)
        case .okuma: return Yazi.okuma(boyut, agirlik: agirlik, italik: italik, stil: .largeTitle)
        case .sans: return Yazi.sans(boyut, agirlik: agirlik, italik: italik, stil: .largeTitle)
        }
    }
}

/// Sayfanın zemini: düz kâğıt, dikey geçiş ya da açılı keskin bantlar (CSS `linear-gradient(<açı>deg, a p1, b p1 p2…)`)
struct KitapZemini: View {
    let stil: KitapStili

    var body: some View {
        switch stil.zemin {
        case .duz:
            stil.kagit
        case .dikey(let duraklar):
            LinearGradient(stops: duraklar, startPoint: .top, endPoint: .bottom)
        case .bantlar(let aci, let bantlar):
            GeometryReader { g in
                let u = Self.uclar(aci, g.size)
                LinearGradient(stops: Self.duraklar(bantlar), startPoint: u.0, endPoint: u.1)
            }
        }
    }

    /// CSS açısı: 0deg yukarı, saat yönünde; çizginin uzunluğu |w·sin| + |h·cos|
    static func uclar(_ aci: Double, _ b: CGSize) -> (UnitPoint, UnitPoint) {
        let r = aci * .pi / 180
        let dx = CGFloat(sin(r)), dy = CGFloat(-cos(r))
        let yari = (abs(b.width * dx) + abs(b.height * dy)) / 2
        let w = max(b.width, 1), h = max(b.height, 1)
        return (UnitPoint(x: (b.width / 2 - dx * yari) / w, y: (b.height / 2 - dy * yari) / h),
                UnitPoint(x: (b.width / 2 + dx * yari) / w, y: (b.height / 2 + dy * yari) / h))
    }

    static func duraklar(_ bantlar: [(CGFloat, Color)]) -> [Gradient.Stop] {
        var l: [Gradient.Stop] = []
        var onceki: CGFloat = 0
        for (s, c) in bantlar {
            l.append(Gradient.Stop(color: c, location: onceki))
            l.append(Gradient.Stop(color: c, location: s))
            onceki = s
        }
        return l
    }
}

/// Köşeleri eliptik dikdörtgen (CSS `border-radius: a% a% b% b% / c% c% d% d%`)
struct EliptikKose: Shape {
    var ust: CGSize
    var alt: CGSize

    func path(in r: CGRect) -> Path {
        let ux = min(ust.width, 0.5) * r.width, uy = min(ust.height, 0.5) * r.height
        let ax = min(alt.width, 0.5) * r.width, ay = min(alt.height, 0.5) * r.height
        let k: CGFloat = 0.5523
        var p = Path()
        p.move(to: CGPoint(x: r.minX + ux, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX - ux, y: r.minY))
        p.addCurve(to: CGPoint(x: r.maxX, y: r.minY + uy), control1: CGPoint(x: r.maxX - ux + ux * k, y: r.minY),
                   control2: CGPoint(x: r.maxX, y: r.minY + uy - uy * k))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - ay))
        p.addCurve(to: CGPoint(x: r.maxX - ax, y: r.maxY), control1: CGPoint(x: r.maxX, y: r.maxY - ay + ay * k),
                   control2: CGPoint(x: r.maxX - ax + ax * k, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX + ax, y: r.maxY))
        p.addCurve(to: CGPoint(x: r.minX, y: r.maxY - ay), control1: CGPoint(x: r.minX + ax - ax * k, y: r.maxY),
                   control2: CGPoint(x: r.minX, y: r.maxY - ay + ay * k))
        p.addLine(to: CGPoint(x: r.minX, y: r.minY + uy))
        p.addCurve(to: CGPoint(x: r.minX + ux, y: r.minY), control1: CGPoint(x: r.minX, y: r.minY + uy - uy * k),
                   control2: CGPoint(x: r.minX + ux - ux * k, y: r.minY))
        p.closeSubpath()
        return p
    }
}

/// CSS `clip-path: polygon(...)` (noktalar 0…1)
struct Cokgen: Shape {
    let noktalar: [CGPoint]

    func path(in r: CGRect) -> Path {
        var p = Path()
        guard let ilk = noktalar.first else { return p }
        p.move(to: CGPoint(x: r.minX + ilk.x * r.width, y: r.minY + ilk.y * r.height))
        for n in noktalar.dropFirst() { p.addLine(to: CGPoint(x: r.minX + n.x * r.width, y: r.minY + n.y * r.height)) }
        p.closeSubpath()
        return p
    }
}

/// Görselin biçimi (`KitapStili.Sekil`) tek bir şekil olarak: kırpma ve çerçeve aynı yolu izler
struct KitapSekli: Shape {
    let sekil: KitapStili.Sekil

    func path(in r: CGRect) -> Path {
        switch sekil {
        case .daire: return Ellipse().path(in: r)
        case .kemer(let u, let a): return EliptikKose(ust: u, alt: a).path(in: r)
        case .cokgen(let l): return Cokgen(noktalar: l).path(in: r)
        case .duz, .altSolma, .ortaSolma: return Rectangle().path(in: r)
        }
    }
}
