// Z7e: Claude-Galeri 04-Konular/SVG çizimlerini (alt kenar, kemer üstü, ayraç) okumak için küçük bir SVG okuyucu.
// Yalnız paketteki çizimlerin kullandığı kadarı: `<svg viewBox>`, iç içe `<g transform="translate/rotate/scale">`,
// `<path d fill-opacity>`; yol komutları M L H V C S Q T A Z (büyük ve küçük harf).
import Foundation

public struct SVGNokta: Equatable, Sendable {
    public var x: Double
    public var y: Double
    public init(_ x: Double, _ y: Double) { self.x = x; self.y = y }
}

/// Mutlak koordinatlı, dönüşümü uygulanmış yol komutu (eğriler kübiğe çevrilir)
public enum SVGKomut: Equatable, Sendable {
    case tasi(SVGNokta)
    case cizgi(SVGNokta)
    case kubik(SVGNokta, SVGNokta, SVGNokta)
    case kapat
}

/// Bir `<path>`: komutları, dolgusu (`fill-opacity`, yoksa nil) ve en üst gruptaki sırası (çizim hareketleri için)
public struct SVGParca: Sendable {
    public let komutlar: [SVGKomut]
    public let dolgu: Double?
    public let grup: Int
}

public struct SVGCizim: Sendable {
    /// `viewBox`: x, y, genişlik, yükseklik
    public let kutu: (x: Double, y: Double, en: Double, boy: Double)
    public let parcalar: [SVGParca]

    /// Afin dönüşüm (a b c d e f; SVG matrisi)
    struct Donusum {
        var a = 1.0, b = 0.0, c = 0.0, d = 1.0, e = 0.0, f = 0.0
        func uygula(_ p: SVGNokta) -> SVGNokta { SVGNokta(a * p.x + c * p.y + e, b * p.x + d * p.y + f) }
        /// self × o (önce o uygulanır)
        func carp(_ o: Donusum) -> Donusum {
            Donusum(a: a * o.a + c * o.b, b: b * o.a + d * o.b, c: a * o.c + c * o.d, d: b * o.c + d * o.d,
                    e: a * o.e + c * o.f + e, f: b * o.e + d * o.f + f)
        }
    }

    public init?(_ metin: String) {
        guard let kutuYazi = Self.nitelik("viewBox", Self.ilkEtiket(metin, "svg") ?? "") else { return nil }
        let k = Self.sayilar(kutuYazi)
        guard k.count == 4 else { return nil }
        kutu = (k[0], k[1], k[2], k[3])
        var yigin: [Donusum] = [Donusum()]
        var derinlik = 0
        /// En üst `<g>`'nin (çizim gövdesi) içindeki doğrudan çocukların sırası
        var ustGrup = -1
        var l: [SVGParca] = []
        var i = metin.startIndex
        while let ac = metin[i...].firstIndex(of: "<") {
            guard let kapa = metin[ac...].firstIndex(of: ">") else { break }
            let etiket = String(metin[metin.index(after: ac)..<kapa])
            i = metin.index(after: kapa)
            if etiket.hasPrefix("/g") {
                derinlik -= 1
                if yigin.count > 1 { yigin.removeLast() }
                continue
            }
            let kendindenKapali = etiket.hasSuffix("/")
            if etiket.hasPrefix("g") && (etiket.count == 1 || etiket.dropFirst().first == " ") {
                if derinlik == 1 { ustGrup += 1 }
                let t = Self.nitelik("transform", etiket).map(Self.donusum) ?? Donusum()
                if !kendindenKapali {
                    yigin.append(yigin[yigin.count - 1].carp(t))
                    derinlik += 1
                }
            } else if etiket.hasPrefix("path") {
                if derinlik == 1 { ustGrup += 1 }
                guard let d = Self.nitelik("d", etiket) else { continue }
                let dolgu = Self.nitelik("fill-opacity", etiket).flatMap(Double.init)
                let t = yigin[yigin.count - 1]
                l.append(SVGParca(komutlar: Self.yol(d).map { Self.donustur($0, t) }, dolgu: dolgu, grup: max(ustGrup, 0)))
            }
        }
        parcalar = l
    }

    // MARK: Okuma

    static func ilkEtiket(_ s: String, _ ad: String) -> String? {
        guard let r = s.range(of: "<" + ad), let son = s[r.upperBound...].firstIndex(of: ">") else { return nil }
        return String(s[r.lowerBound..<son])
    }

    static func nitelik(_ ad: String, _ etiket: String) -> String? {
        guard let r = etiket.range(of: " " + ad + "=\"") else { return nil }
        guard let son = etiket[r.upperBound...].firstIndex(of: "\"") else { return nil }
        return String(etiket[r.upperBound..<son])
    }

    /// Metindeki sayılar (`-12.5`, `.18`, `1e-3`; "1.5.5" iki sayıdır)
    static func sayilar(_ s: String) -> [Double] {
        var o = Okuyucu(Array(s.utf8))
        var l: [Double] = []
        while let n = o.sayi() { l.append(n) }
        return l
    }

    static func donusum(_ s: String) -> Donusum {
        var t = Donusum()
        var kalan = Substring(s)
        while let ac = kalan.firstIndex(of: "("), let kapa = kalan[ac...].firstIndex(of: ")") {
            let ad = kalan[kalan.startIndex..<ac].trimmingCharacters(in: .whitespaces)
            let n = sayilar(String(kalan[kalan.index(after: ac)..<kapa]))
            var m = Donusum()
            switch ad {
            case "translate": m.e = n.first ?? 0; m.f = n.count > 1 ? n[1] : 0
            case "scale": m.a = n.first ?? 1; m.d = n.count > 1 ? n[1] : (n.first ?? 1)
            case "rotate":
                let r = (n.first ?? 0) * .pi / 180
                m.a = cos(r); m.b = sin(r); m.c = -sin(r); m.d = cos(r)
                if n.count == 3 {
                    // rotate(a, cx, cy) = translate(cx cy) rotate(a) translate(-cx -cy)
                    let git = Donusum(e: n[1], f: n[2]), don = Donusum(e: -n[1], f: -n[2])
                    m = git.carp(m).carp(don)
                }
            default: break
            }
            t = t.carp(m)
            kalan = kalan[kalan.index(after: kapa)...]
        }
        return t
    }

    static func donustur(_ k: SVGKomut, _ t: Donusum) -> SVGKomut {
        switch k {
        case .tasi(let p): return .tasi(t.uygula(p))
        case .cizgi(let p): return .cizgi(t.uygula(p))
        case .kubik(let a, let b, let c): return .kubik(t.uygula(a), t.uygula(b), t.uygula(c))
        case .kapat: return .kapat
        }
    }

    /// `d` niteliğini mutlak komutlara çevirir
    static func yol(_ d: String) -> [SVGKomut] {
        var o = Okuyucu(Array(d.utf8))
        var l: [SVGKomut] = []
        var simdi = SVGNokta(0, 0), bas = SVGNokta(0, 0)
        var sonKontrol: SVGNokta?
        var sonIkinci: SVGNokta?
        var komut: UInt8 = 0
        while true {
            if let c = o.harf() { komut = c } else if o.bitti { break } else if komut == 0 { break }
            let goreli = komut >= 97
            let k = goreli ? komut - 32 : komut
            func n() -> Double? { o.sayi() }
            func p(_ x: Double, _ y: Double) -> SVGNokta { goreli ? SVGNokta(simdi.x + x, simdi.y + y) : SVGNokta(x, y) }
            var kubikKontrol: SVGNokta?
            var ikinciKontrol: SVGNokta?
            switch k {
            case UInt8(ascii: "M"):
                guard let x = n(), let y = n() else { return l }
                simdi = p(x, y); bas = simdi
                l.append(.tasi(simdi))
                komut = goreli ? UInt8(ascii: "l") : UInt8(ascii: "L")
            case UInt8(ascii: "L"):
                guard let x = n(), let y = n() else { return l }
                simdi = p(x, y)
                l.append(.cizgi(simdi))
            case UInt8(ascii: "H"):
                guard let x = n() else { return l }
                simdi = SVGNokta(goreli ? simdi.x + x : x, simdi.y)
                l.append(.cizgi(simdi))
            case UInt8(ascii: "V"):
                guard let y = n() else { return l }
                simdi = SVGNokta(simdi.x, goreli ? simdi.y + y : y)
                l.append(.cizgi(simdi))
            case UInt8(ascii: "C"):
                guard let x1 = n(), let y1 = n(), let x2 = n(), let y2 = n(), let x = n(), let y = n() else { return l }
                let a = p(x1, y1), b = p(x2, y2), c = p(x, y)
                l.append(.kubik(a, b, c)); simdi = c; kubikKontrol = b
            case UInt8(ascii: "S"):
                guard let x2 = n(), let y2 = n(), let x = n(), let y = n() else { return l }
                let a = sonKontrol.map { SVGNokta(2 * simdi.x - $0.x, 2 * simdi.y - $0.y) } ?? simdi
                let b = p(x2, y2), c = p(x, y)
                l.append(.kubik(a, b, c)); simdi = c; kubikKontrol = b
            case UInt8(ascii: "Q"):
                guard let x1 = n(), let y1 = n(), let x = n(), let y = n() else { return l }
                let q = p(x1, y1), c = p(x, y)
                l.append(ikinci(simdi, q, c)); simdi = c; ikinciKontrol = q
            case UInt8(ascii: "T"):
                guard let x = n(), let y = n() else { return l }
                let q = sonIkinci.map { SVGNokta(2 * simdi.x - $0.x, 2 * simdi.y - $0.y) } ?? simdi
                let c = p(x, y)
                l.append(ikinci(simdi, q, c)); simdi = c; ikinciKontrol = q
            case UInt8(ascii: "A"):
                guard let rx = n(), let ry = n(), let aci = n(), let buyuk = o.bayrak(), let yon = o.bayrak(),
                      let x = n(), let y = n() else { return l }
                let c = p(x, y)
                l.append(contentsOf: yay(simdi, c, rx: rx, ry: ry, aci: aci, buyuk: buyuk, yon: yon))
                simdi = c
            case UInt8(ascii: "Z"):
                l.append(.kapat); simdi = bas
                komut = 0
            default:
                return l
            }
            sonKontrol = kubikKontrol
            sonIkinci = ikinciKontrol
            if komut == 0 && o.bitti { break }
        }
        return l
    }

    static func ikinci(_ a: SVGNokta, _ q: SVGNokta, _ c: SVGNokta) -> SVGKomut {
        .kubik(SVGNokta(a.x + 2 / 3 * (q.x - a.x), a.y + 2 / 3 * (q.y - a.y)),
               SVGNokta(c.x + 2 / 3 * (q.x - c.x), c.y + 2 / 3 * (q.y - c.y)), c)
    }

    /// SVG yayı (uç noktalı) → kübik eğriler (SVG 1.1 F.6.5)
    static func yay(_ a: SVGNokta, _ b: SVGNokta, rx rx0: Double, ry ry0: Double, aci: Double, buyuk: Bool, yon: Bool) -> [SVGKomut] {
        var rx = abs(rx0), ry = abs(ry0)
        guard rx > 0, ry > 0, a != b else { return [.cizgi(b)] }
        let fi = aci * .pi / 180, cf = cos(fi), sf = sin(fi)
        let dx = (a.x - b.x) / 2, dy = (a.y - b.y) / 2
        let x1 = cf * dx + sf * dy, y1 = -sf * dx + cf * dy
        let lam = x1 * x1 / (rx * rx) + y1 * y1 / (ry * ry)
        if lam > 1 { rx *= lam.squareRoot(); ry *= lam.squareRoot() }
        let pay = rx * rx * ry * ry - rx * rx * y1 * y1 - ry * ry * x1 * x1
        let payda = rx * rx * y1 * y1 + ry * ry * x1 * x1
        var kat = (max(0, pay / payda)).squareRoot()
        if buyuk == yon { kat = -kat }
        let cx1 = kat * rx * y1 / ry, cy1 = -kat * ry * x1 / rx
        let cx = cf * cx1 - sf * cy1 + (a.x + b.x) / 2, cy = sf * cx1 + cf * cy1 + (a.y + b.y) / 2
        func aciOf(_ ux: Double, _ uy: Double, _ vx: Double, _ vy: Double) -> Double {
            let s = ux * vy - uy * vx >= 0 ? 1.0 : -1.0
            let d = (ux * vx + uy * vy) / ((ux * ux + uy * uy).squareRoot() * (vx * vx + vy * vy).squareRoot())
            return s * acos(min(1, max(-1, d)))
        }
        let t1 = aciOf(1, 0, (x1 - cx1) / rx, (y1 - cy1) / ry)
        var dt = aciOf((x1 - cx1) / rx, (y1 - cy1) / ry, (-x1 - cx1) / rx, (-y1 - cy1) / ry)
        if !yon && dt > 0 { dt -= 2 * .pi }
        if yon && dt < 0 { dt += 2 * .pi }
        let parca = max(1, Int((abs(dt) / (.pi / 2)).rounded(.up)))
        let adim = dt / Double(parca)
        let k = 4.0 / 3 * tan(adim / 4)
        func nokta(_ t: Double) -> SVGNokta {
            SVGNokta(cx + rx * cos(t) * cf - ry * sin(t) * sf, cy + rx * cos(t) * sf + ry * sin(t) * cf)
        }
        func turev(_ t: Double) -> SVGNokta {
            SVGNokta(-rx * sin(t) * cf - ry * cos(t) * sf, -rx * sin(t) * sf + ry * cos(t) * cf)
        }
        var l: [SVGKomut] = []
        var t = t1
        for i in 0..<parca {
            let p0 = nokta(t), p3 = i == parca - 1 ? b : nokta(t + adim)
            let d0 = turev(t), d3 = turev(t + adim)
            l.append(.kubik(SVGNokta(p0.x + k * d0.x, p0.y + k * d0.y), SVGNokta(p3.x - k * d3.x, p3.y - k * d3.y), p3))
            t += adim
        }
        return l
    }
}

/// Yol metnini okur: harfler, sayılar ve yay bayrakları
struct Okuyucu {
    let b: [UInt8]
    var i = 0
    init(_ b: [UInt8]) { self.b = b }

    var bitti: Bool {
        mutating get {
            atla()
            return i >= b.count
        }
    }

    mutating func atla() {
        while i < b.count, b[i] == 32 || b[i] == 44 || b[i] == 9 || b[i] == 10 || b[i] == 13 { i += 1 }
    }

    mutating func harf() -> UInt8? {
        atla()
        guard i < b.count else { return nil }
        let c = b[i]
        guard (c >= 65 && c <= 90) || (c >= 97 && c <= 122), c != UInt8(ascii: "e"), c != UInt8(ascii: "E") else { return nil }
        i += 1
        return c
    }

    mutating func bayrak() -> Bool? {
        atla()
        guard i < b.count, b[i] == 48 || b[i] == 49 else { return nil }
        i += 1
        return b[i - 1] == 49
    }

    mutating func sayi() -> Double? {
        atla()
        let bas = i
        if i < b.count, b[i] == 45 || b[i] == 43 { i += 1 }
        var rakam = false, nokta = false
        while i < b.count {
            let c = b[i]
            if c >= 48 && c <= 57 { rakam = true; i += 1 } else if c == 46 && !nokta { nokta = true; i += 1 } else { break }
        }
        guard rakam else { i = bas; return nil }
        if i < b.count, b[i] == 101 || b[i] == 69 {
            var j = i + 1
            if j < b.count, b[j] == 45 || b[j] == 43 { j += 1 }
            if j < b.count, b[j] >= 48 && b[j] <= 57 {
                i = j
                while i < b.count, b[i] >= 48 && b[i] <= 57 { i += 1 }
            }
        }
        return Double(String(decoding: b[bas..<i], as: UTF8.self))
    }
}
