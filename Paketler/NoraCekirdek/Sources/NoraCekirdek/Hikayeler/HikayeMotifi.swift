// Z8 · Hikâyeler yeni tasarımı (Atlas-Hikayeler-Claude paketi; Emre onayladı): kapakta, kitap kapaklarında, dizi
// afişinde ve kâğıtta duran ince gravür motifleri. Kaynak: paketin Kaynak/Hikayeler.js `motif(i)` ve Motifler/*.svg
// (Vermeer: inci ve deniz kabuğu, Van Gogh: yıldızlı kıvrımlar, Rembrandt: gravür). Pakette yalnız bu üç sanatçı var;
// öbür sanatçıların motifleri dönemlerinden seçilir ve bu işte aynı dille çizildi (kemer, defne, kurdele, dalga, ışık).
// Bütün çizimler 240×210'luk viewBox'ta, mutlak komutlarla (SwiftUI `Canvas` ölçekleyip çizer).
import Foundation

public enum MotifTuru: String, CaseIterable, Sendable {
    /// Vermeer: deniz kabuğu, inci dizisi (paket)
    case inci
    /// Van Gogh: kesik çizgili yıldızlı kıvrımlar, halkalar (paket)
    case yildiz
    /// Rembrandt: gravür kıvrımı, tüy ve yelpaze (paket)
    case gravur
    /// Orta Çağ: sivri kemer, gül pencere, varak noktaları
    case kemer
    /// Rönesans: defne dalı
    case defne
    /// Aydınlanma (Rokoko, Neoklasik): C ve S kıvrımlı kurdele, çiçek
    case kurdele
    /// Romantizm: dalga, köpük, bulut
    case dalga
    /// İzlenimcilik ve sonrası: ışık halkaları, fırça vuruşları
    case isik
}

/// Çizgi (stroke). `kesik`: SVG `stroke-dasharray`
public struct MotifCizgisi: Equatable, Sendable {
    public var komutlar: [YolKomutu]
    public var kesik: [Double]?

    public init(_ komutlar: [YolKomutu], kesik: [Double]? = nil) {
        self.komutlar = komutlar
        self.kesik = kesik
    }
}

/// İnci: paketteki `#pearl` geçişiyle dolu daire (cx .3, cy .3, r .7; #fffbe9 → #fae7be %42 → #937449)
public struct MotifIncisi: Equatable, Sendable {
    public var merkez: Nokta
    public var yaricap: Double

    public init(_ merkez: Nokta, _ yaricap: Double) {
        self.merkez = merkez
        self.yaricap = yaricap
    }
}

/// Bir motifin renkleri: kâğıttaki soluk hale (`--wash`) ve kâğıttaki gravürün mürekkebi (`--tone`)
public struct MotifRenkleri: Equatable, Sendable {
    public var hale: RGBA
    public var ton: RGBA

    public init(hale: RGBA, ton: RGBA) {
        self.hale = hale
        self.ton = ton
    }
}

/// 2B dönüşüm (SVG `matrix(a b c d e f)`)
public struct MotifDonusumu: Equatable, Sendable {
    public var a = 1.0, b = 0.0, c = 0.0, d = 1.0, tx = 0.0, ty = 0.0

    public init(a: Double = 1, b: Double = 0, c: Double = 0, d: Double = 1, tx: Double = 0, ty: Double = 0) {
        self.a = a; self.b = b; self.c = c; self.d = d; self.tx = tx; self.ty = ty
    }

    public static func oteleme(_ x: Double, _ y: Double) -> MotifDonusumu { MotifDonusumu(tx: x, ty: y) }

    public static func dondurme(_ derece: Double) -> MotifDonusumu {
        let r = derece * .pi / 180
        return MotifDonusumu(a: cos(r), b: sin(r), c: -sin(r), d: cos(r))
    }

    public static func olcek(_ sx: Double, _ sy: Double) -> MotifDonusumu { MotifDonusumu(a: sx, d: sy) }

    /// `self ∘ o`: önce `o`, sonra `self` (SVG'de `transform="self o"`)
    public func ile(_ o: MotifDonusumu) -> MotifDonusumu {
        MotifDonusumu(a: a * o.a + c * o.b, b: b * o.a + d * o.b,
                      c: a * o.c + c * o.d, d: b * o.c + d * o.d,
                      tx: a * o.tx + c * o.ty + tx, ty: b * o.tx + d * o.ty + ty)
    }

    public func uygula(_ p: Nokta) -> Nokta { Nokta(a * p.x + c * p.y + tx, b * p.x + d * p.y + ty) }

    public func uygula(_ l: [YolKomutu]) -> [YolKomutu] {
        l.map { k in
            switch k {
            case .git(let p): return .git(uygula(p))
            case .cizgi(let p): return .cizgi(uygula(p))
            case .egri(let p, let q, let r): return .egri(uygula(p), uygula(q), uygula(r))
            case .kapat: return .kapat
            }
        }
    }
}

public struct HikayeMotifi: Equatable, Sendable {
    public static let genislik = 240.0
    public static let yukseklik = 210.0

    public var cizgiler: [MotifCizgisi] = []
    /// `fill="currentColor"` şekiller (dört köşeli yıldızlar, noktalar)
    public var dolgular: [[YolKomutu]] = []
    public var inciler: [MotifIncisi] = []

    public init(cizgiler: [MotifCizgisi] = [], dolgular: [[YolKomutu]] = [], inciler: [MotifIncisi] = []) {
        self.cizgiler = cizgiler
        self.dolgular = dolgular
        self.inciler = inciler
    }

    // MARK: Seçim

    /// Paketin üç sanatçısı kendi motifiyle; öbürleri dönemlerinden (`GaleriDonem` kimlikleri: ortacag, ronesans,
    /// barok, barok2, aydinlanma, romantik, empresyonizm, postempresyonizm, modern)
    public static func tur(sanatci: String, donem: String?) -> MotifTuru {
        switch sanatci {
        case "johannes-vermeer": return .inci
        case "vincent-van-gogh": return .yildiz
        case "rembrandt-van-rijn": return .gravur
        default: break
        }
        switch donem {
        case "ortacag": return .kemer
        case "ronesans": return .defne
        case "barok": return .gravur
        case "barok2": return .inci           // Hollanda Altın Çağı ve Klasisizm: Vermeer'in dili
        case "aydinlanma": return .kurdele
        case "romantik": return .dalga
        case "empresyonizm", "modern": return .isik
        case "postempresyonizm": return .yildiz
        default: return .gravur
        }
    }

    /// Paketteki renkler (Hikayeler.js `show(i)`: `--wash`, `--tone`) ve öbür motiflerin aynı güçte karşılıkları.
    /// Paketin üç sanatçısı dışında ana ekran haleyi kapak tablosunun kendi renginden alır (`renkler(tablo:)`).
    public static func renkler(_ t: MotifTuru) -> MotifRenkleri {
        func r(_ s: String) -> RGBA { RGBA(css: s) ?? RGBA(0.5, 0.4, 0.3, 0.44) }
        switch t {
        case .inci: return MotifRenkleri(hale: r("#81a6b774"), ton: r("#345669"))
        case .yildiz: return MotifRenkleri(hale: r("#d5ac4778"), ton: r("#875b13"))
        case .gravur: return MotifRenkleri(hale: r("#bc6c4270"), ton: r("#7c401d"))
        case .kemer: return MotifRenkleri(hale: r("#caa45a70"), ton: r("#6b4a14"))
        case .defne: return MotifRenkleri(hale: r("#a3b07e70"), ton: r("#4d5b2d"))
        case .kurdele: return MotifRenkleri(hale: r("#d8a3a070"), ton: r("#7b3f47"))
        case .dalga: return MotifRenkleri(hale: r("#8fa2b870"), ton: r("#34465c"))
        case .isik: return MotifRenkleri(hale: r("#a9b6d870"), ton: r("#44507c"))
        }
    }

    /// Kapak tablosunun baskın renginden (`TabloRenkleri.cift` birinci): hale aynı renk, paketteki gibi ~%44 saydam;
    /// mürekkep aynı rengin yarı koyusu
    public static func renkler(tablo c: RGBA) -> MotifRenkleri {
        MotifRenkleri(hale: RGBA(c.r, c.g, c.b, 0.44), ton: RGBA(c.r * 0.5, c.g * 0.5, c.b * 0.5, 1))
    }

    /// Paketin kendi renklerini taşıyan sanatçılar (öbürleri tablodan)
    public static func paketRengiVar(_ sanatci: String) -> Bool {
        ["johannes-vermeer", "vincent-van-gogh", "rembrandt-van-rijn"].contains(sanatci)
    }

    // MARK: Çizim

    public static func ciz(_ t: MotifTuru) -> HikayeMotifi {
        switch t {
        case .inci: return inci()
        case .yildiz: return yildizli()
        case .gravur: return gravur()
        case .kemer: return kemer()
        case .defne: return defne()
        case .kurdele: return kurdele()
        case .dalga: return dalga()
        case .isik: return isik()
        }
    }

    private static func yol(_ d: String) -> [YolKomutu] { SVGYolu.komutlar(d: d) }

    private static func daire(_ x: Double, _ y: Double, _ r: Double) -> [YolKomutu] {
        SVGYolu.komutlar(isaretleme: "<circle cx=\"\(x)\" cy=\"\(y)\" r=\"\(r)\"/>")
    }

    /// `star(x,y,r)`: dört köşeli parıltı, `translate(x y) scale(r/10)`
    static func yildiz(_ x: Double, _ y: Double, _ r: Double) -> [YolKomutu] {
        let m = MotifDonusumu.oteleme(x, y).ile(.olcek(r / 10, r / 10))
        return m.uygula(yol("M0 -12 Q1 -1 8 0 Q1 1 0 12 Q-1 1 -8 0 Q-1 -1 0 -12"))
    }

    /// Kübik Bézier üstünde nokta ve teğet açısı (derece)
    static func bezier(_ p0: Nokta, _ p1: Nokta, _ p2: Nokta, _ p3: Nokta, _ t: Double) -> (Nokta, Double) {
        let u: Double = 1 - t
        let k0: Double = u * u * u
        let k1: Double = 3 * u * u * t
        let k2: Double = 3 * u * t * t
        let k3: Double = t * t * t
        let x: Double = k0 * p0.x + k1 * p1.x + k2 * p2.x + k3 * p3.x
        let y: Double = k0 * p0.y + k1 * p1.y + k2 * p2.y + k3 * p3.y
        let t0: Double = 3 * u * u
        let t1: Double = 6 * u * t
        let t2: Double = 3 * t * t
        let dx: Double = t0 * (p1.x - p0.x) + t1 * (p2.x - p1.x) + t2 * (p3.x - p2.x)
        let dy: Double = t0 * (p1.y - p0.y) + t1 * (p2.y - p1.y) + t2 * (p3.y - p2.y)
        return (Nokta(x, y), atan2(dy, dx) * 180 / .pi)
    }

    /// Paket · Vermeer (`i===0`): döndürülmüş deniz kabuğu (15 kaburga, ağzında inci), iki kıvrım, 25 incilik dizi
    static func inci() -> HikayeMotifi {
        var m = HikayeMotifi()
        let kabuk = MotifDonusumu.oteleme(155, 125).ile(.dondurme(19))
        let kaburga = yol("M0 0 Q-7 -47 -7 -78 Q0 -93 7 -78 Q8 -48 0 0 M0 -15 L-3 -77 M0 -32 Q4 -60 3 -76")
        for j in 0..<15 {
            let k = Double(j - 7)
            let d = kabuk.ile(.dondurme(k * 10)).ile(.olcek(1, 1 - 0.006 * k * k))
            m.cizgiler.append(MotifCizgisi(d.uygula(kaburga)))
        }
        m.cizgiler.append(MotifCizgisi(kabuk.uygula(yol("M-32 -17 Q-42 6 -10 1 Q0 12 10 1 Q42 6 32 -17 M-35 -14 Q0 -3 35 -14"))))
        m.inciler.append(MotifIncisi(kabuk.uygula(Nokta(0, -16)), 12))
        m.cizgiler.append(MotifCizgisi(yol("M242 83 C215 215 66 84 28 210 M244 76 C193 202 62 73 3 203")))
        for j in 0..<25 {
            // Paketteki formül olduğu gibi (`242*u**3+645*t*u*u+198*t*t*u+28*t**3`)
            let t: Double = Double(j) / 24
            let u: Double = 1 - t
            let a: Double = u * u * u, b: Double = t * u * u, c: Double = t * t * u, d: Double = t * t * t
            let x: Double = 242 * a + 645 * b + 198 * c + 28 * d
            let y: Double = 83 * a + 645 * b + 252 * c + 210 * d
            m.inciler.append(MotifIncisi(Nokta(x, y), 2.1 + 2 * sin(t * 3.14)))
        }
        m.dolgular += [yildiz(83, 69, 8), yildiz(104, 32, 5), yildiz(181, 168, 6)]
        return m
    }

    /// Paket · Van Gogh (`i===1`): 13 kesik çizgili kıvrım, 6 kesik halka, 6 yıldız
    static func yildizli() -> HikayeMotifi {
        var m = HikayeMotifi()
        for j in 0..<13 {
            let f = Double(j)
            let d = "M-8 \(155 + f * 4) C60 \(45 + f * 8) 111 \(208 + f * 3) 189 \(132 + f * 3) "
                + "C261 57 149 \(-5 + f * 4) 116 \(68 + f * 3) C91 126 176 134 174 87 Q171 64 149 79"
            m.cizgiler.append(MotifCizgisi(yol(d), kesik: [Double(4 + j % 5), 4, 15, 3]))
        }
        for j in 0..<6 {
            m.cizgiler.append(MotifCizgisi(daire(68, 74, 12 + Double(j) * 3), kesik: [6, 3]))
        }
        m.dolgular += [yildiz(68, 74, 13), yildiz(151, 91, 10), yildiz(214, 32, 9), yildiz(97, 19, 5),
                       yildiz(113, 177, 10), yildiz(30, 109, 6)]
        return m
    }

    /// Paket · Rembrandt (`else`): gravür kıvrımı, 16 tüy, 9 yapraklı yelpaze, 2 yıldız
    static func gravur() -> HikayeMotifi {
        var m = HikayeMotifi()
        m.cizgiler.append(MotifCizgisi(yol(
            "M27 183 C88 117 189 187 188 119 C187 80 113 98 144 129 C174 155 244 92 188 54 C148 26 88 90 142 89 "
                + "C158 88 157 66 144 71 M27 187 C92 124 213 189 193 110 M132 120 C163 179 262 85 188 50 "
                + "M191 51 Q160 7 115 38 Q93 51 112 59 Q127 56 116 47")))
        for j in 0..<16 {
            let f = Double(j)
            let d = MotifDonusumu.oteleme(49 + f * 5, 163 - f * 1.5).ile(.dondurme(-48 + f * 4))
            m.cizgiler.append(MotifCizgisi(d.uygula(yol("M0 0 Q-16 -8 -6 -\(22 + Double(j % 5) * 3) Q9 -9 0 0 M0 0 L-5 -19"))))
        }
        for j in 0..<9 {
            let d = MotifDonusumu.oteleme(195, 98).ile(.dondurme(Double(j) * 13 - 55))
            m.cizgiler.append(MotifCizgisi(d.uygula(yol("M0 0 Q28 -13 42 0 Q21 11 0 0 M0 0 L34 0"))))
        }
        m.dolgular += [yildiz(87, 84, 7), yildiz(155, 117, 6)]
        return m
    }

    /// Orta Çağ: iki iç içe sivri kemer, iki lanset, gül pencere, kemer boyunca varak noktaları
    static func kemer() -> HikayeMotifi {
        var m = HikayeMotifi()
        m.cizgiler += [
            MotifCizgisi(yol("M44 214 L44 128 Q44 52 132 14 Q220 52 220 128 L220 214")),
            MotifCizgisi(yol("M60 214 L60 130 Q60 66 132 32 Q204 66 204 130 L204 214")),
            MotifCizgisi(yol("M132 214 L132 132")),
            MotifCizgisi(yol("M60 134 Q60 98 96 80 Q132 98 132 134 M132 134 Q132 98 168 80 Q204 98 204 134")),
            MotifCizgisi(daire(96, 106, 9)),
            MotifCizgisi(daire(168, 106, 9)),
            MotifCizgisi(daire(132, 64, 15)),
        ]
        for (dx, dy) in [(7.0, 0.0), (-7.0, 0.0), (0.0, 7.0), (0.0, -7.0)] {
            m.cizgiler.append(MotifCizgisi(daire(132 + dx, 64 + dy, 6.5), kesik: [3, 2]))
        }
        // Dış kemerin iki yayı boyunca varak noktaları
        for j in 1..<10 {
            let t: Double = Double(j) / 10
            let u: Double = 1 - t
            let a: Double = u * u, b: Double = 2 * u * t, c: Double = t * t
            let y: Double = a * 128 + b * 52 + c * 14
            let solX: Double = a * 44 + b * 44 + c * 132
            let sagX: Double = a * 220 + b * 220 + c * 132
            m.dolgular += [daire(solX - 6, y + 2, 1.7), daire(sagX + 6, y + 2, 1.7)]
        }
        m.dolgular += [yildiz(22, 40, 7), yildiz(226, 22, 5), yildiz(132, 64, 5)]
        return m
    }

    /// Rönesans: kurdeleyle bağlı defne dalı; yapraklar dal boyunca iki yana, uçlara doğru küçülür
    static func defne() -> HikayeMotifi {
        var m = HikayeMotifi()
        let egriler: [(Nokta, Nokta, Nokta, Nokta)] = [
            (Nokta(8, 196), Nokta(70, 170), Nokta(120, 190), Nokta(176, 128)),
            (Nokta(176, 128), Nokta(206, 94), Nokta(214, 60), Nokta(236, 30)),
        ]
        m.cizgiler.append(MotifCizgisi(yol("M8 196 C70 170 120 190 176 128 C206 94 214 60 236 30")))
        m.cizgiler.append(MotifCizgisi(yol("M8 196 C-2 186 2 172 14 178 C24 184 18 200 6 204 M8 196 C20 206 34 204 30 194")))
        let yaprak = yol("M0 0 Q7 -11 0 -24 Q-7 -11 0 0 M0 -3 L0 -21")
        var n = 0
        for (ei, e) in egriler.enumerated() {
            let adet = ei == 0 ? 9 : 6
            for j in 0..<adet {
                let t = (Double(j) + 0.6) / Double(adet)
                let (p, aci) = bezier(e.0, e.1, e.2, e.3, t)
                let yan: Double = n % 2 == 0 ? 1 : -1
                let genel = Double(n) / 14
                let boy = 0.72 + 0.38 * sin(.pi * min(1, genel))
                let d = MotifDonusumu.oteleme(p.x, p.y).ile(.dondurme(aci + yan * 52 + 90)).ile(.olcek(boy, boy))
                m.cizgiler.append(MotifCizgisi(d.uygula(yaprak)))
                if n % 3 == 1 {
                    let r = (aci - yan * 90) * .pi / 180
                    m.dolgular.append(daire(p.x + 7 * cos(r), p.y + 7 * sin(r), 2.4))
                }
                n += 1
            }
        }
        m.dolgular += [yildiz(200, 150, 7), yildiz(110, 60, 5)]
        return m
    }

    /// Aydınlanma: C ve S kıvrımlı kurdele, iki beş yapraklı çiçek (ortaları inci)
    static func kurdele() -> HikayeMotifi {
        var m = HikayeMotifi()
        m.cizgiler += [
            MotifCizgisi(yol("M14 196 C40 150 96 176 126 150 C156 124 138 92 112 102 C92 110 100 136 120 130 C132 126 130 112 120 114")),
            MotifCizgisi(yol("M126 150 C166 176 220 150 222 108 C224 72 188 62 176 84 C166 102 186 114 196 102")),
            MotifCizgisi(yol("M150 40 C176 18 214 30 206 56 C200 74 178 70 184 56")),
            MotifCizgisi(yol("M20 200 C48 160 98 184 130 156"), kesik: [2, 4]),
        ]
        let yaprak = yol("M0 0 Q6 -7 0 -15 Q-6 -7 0 0")
        for (x, y) in [(60.0, 88.0), (204.0, 172.0)] {
            for j in 0..<5 {
                let d = MotifDonusumu.oteleme(x, y).ile(.dondurme(Double(j) * 72))
                m.cizgiler.append(MotifCizgisi(d.uygula(yaprak)))
            }
            m.inciler.append(MotifIncisi(Nokta(x, y), 3.2))
        }
        m.dolgular += [yildiz(100, 40, 6), yildiz(228, 132, 5)]
        return m
    }

    /// Romantizm: dalga katmanları (tekleri kesik), kıvrılan dalga tepesi, bulut, köpük
    static func dalga() -> HikayeMotifi {
        var m = HikayeMotifi()
        for j in 0..<9 {
            let f = Double(j)
            let d = "M-10 \(150 + f * 7) C40 \(112 + f * 6) 84 \(188 + f * 5) 132 \(148 + f * 5) "
                + "S210 \(108 + f * 6) 252 \(146 + f * 6)"
            m.cizgiler.append(MotifCizgisi(yol(d), kesik: j % 2 == 1 ? [14, 5] : nil))
        }
        m.cizgiler += [
            MotifCizgisi(yol("M150 112 C170 70 236 72 230 112 C226 140 190 140 192 118 C194 104 212 104 212 116")),
            MotifCizgisi(yol("M40 60 C46 44 66 44 70 56 C76 46 94 48 94 62 C104 62 106 76 94 78 L44 78 C32 78 30 62 40 60")),
        ]
        for j in 0..<9 {
            let f = Double(j)
            m.dolgular.append(daire(152 + f * 9, 104 - sin(f) * 6, 1.5))
        }
        m.dolgular += [yildiz(30, 30, 6), yildiz(124, 24, 8), yildiz(200, 40, 5)]
        return m
    }

    /// İzlenimcilik: kesik ışık halkaları, kısa ışınlar, fırça vuruşları
    static func isik() -> HikayeMotifi {
        var m = HikayeMotifi()
        for j in 0..<5 {
            m.cizgiler.append(MotifCizgisi(daire(176, 62, 12 + Double(j) * 7), kesik: [3, 6]))
        }
        for j in 0..<10 {
            let a = Double(j) * 36 * .pi / 180
            m.cizgiler.append(MotifCizgisi(yol("M\(176 + cos(a) * 50) \(62 + sin(a) * 50) L\(176 + cos(a) * 62) \(62 + sin(a) * 62)")))
        }
        let vurus = yol("M0 0 Q6 -3 12 0")
        for j in 0..<30 {
            let f = Double(j)
            let x = 20 + Double(j % 6) * 36 + 8 * sin(f * 1.7)
            let y = 116 + Double(j / 6) * 20 + 6 * cos(f * 2.3)
            let d = MotifDonusumu.oteleme(x, y).ile(.dondurme(-20 + 30 * sin(f * 0.9)))
            m.cizgiler.append(MotifCizgisi(d.uygula(vurus)))
        }
        m.dolgular += [yildiz(60, 40, 7), yildiz(110, 72, 5), yildiz(176, 62, 6)]
        return m
    }
}
