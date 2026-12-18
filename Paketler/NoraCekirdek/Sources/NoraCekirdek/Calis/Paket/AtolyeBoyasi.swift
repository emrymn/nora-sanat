// Z22c · Atölye'nin boyası: Atlas-Claude-Dore Calis.html `paint()`, `resetLab`, `intro`, `labPaths`, `point`,
// `slideLab`, `tilt` ve `stageLab`'ın karşılığı. Arayüzden bağımsız (RGBA bayt dizisi); ekran görüntüyü küçültüp
// buradan geçirir, çizgileri (`katman`) kendisi çizer. Renk işlemleri prototiple aynı formüller; kâhin örnekleri
// Testler/calis/atolye_kahin.mjs ile prototipin kodundan alındı (Tests/.../Ornekler/calis/atolye_ornekleri.json).
import Foundation

/// `paint()` içindeki `type`
public enum AtolyeTuru: String, CaseIterable, Sendable {
    // Biçim (resmin bir bölümü ya da yeniden dizilişi)
    case close, pan, distance, grid, trace, axis, stretch, wave, glass, soft
    // Renk ve ışık
    case gold, beam, shadow, pool, window, fog, mist, earth, pastel, gray, sat, warm, heat, print, edge

    /// `resetLab()`: kaydırıcının başlangıcı
    public var baslangic: Double {
        switch self {
        case .grid, .axis: return 0.5
        case .stretch, .close, .wave, .print, .edge, .glass: return 0
        case .trace: return 0.04
        case .distance: return 1
        case .soft: return 0.25
        default: return 0.5
        }
    }

    /// `intro()`: giriş hareketinin başı ve sonu (1,55 sn, kosinüs)
    public var giris: (bas: Double, son: Double) {
        let son: Double
        switch self {
        case .grid, .axis: son = 0.5
        case .distance: son = 0.26
        case .close: son = 0.47
        case .trace: son = 0.68
        case .print: son = 0.55
        case .gold: son = 0.52
        case .beam: son = 0.73
        case .soft: son = 0.62
        default: son = 0.61
        }
        let bas: Double = self == .grid ? 0.17 : self == .distance ? 1 : 0
        return (bas, son)
    }

    /// Kaydırıcının telefon eğimiyle de sürülebildiği tür (`type==='gold'`)
    public var egimli: Bool { self == .gold }
}

/// Bir RGBA görüntü (satır satır, piksel başına 4 bayt)
public struct AtolyeTuvali: Equatable, Sendable {
    public var en: Int
    public var boy: Int
    public var piksel: [UInt8]

    public init(en: Int, boy: Int, piksel: [UInt8]) {
        self.en = en
        self.boy = boy
        self.piksel = piksel
    }
}

/// Resmin üstüne çizilen çizgiler (`line`, `pin`, büyütecin halkası); koordinatlar 0…1
public struct AtolyeKatmani: Equatable, Sendable {
    public struct Cizgi: Equatable, Sendable {
        public var noktalar: [[Double]]
        public var saydamlik: Double
        /// Kalınlık, 390 genişliğe göre (`size*w/390`)
        public var kalinlik: Double

        public init(noktalar: [[Double]], saydamlik: Double, kalinlik: Double) {
            self.noktalar = noktalar; self.saydamlik = saydamlik; self.kalinlik = kalinlik
        }
    }

    public var cizgiler: [Cizgi] = []
    /// İğne (`pin`): yarıçapı resmin eninin %1,8'i
    public var igne: [Double]?
    /// Büyütecin halkası: [merkez x, merkez y, yarıçap (resmin eninin kesri)]
    public var halka: [Double]?

    public init(cizgiler: [Cizgi] = [], igne: [Double]? = nil, halka: [Double]? = nil) {
        self.cizgiler = cizgiler; self.igne = igne; self.halka = halka
    }
}

public enum AtolyeBoyasi {
    /// Tabanın en uzun kenarı (prototipte 960; ekranda kaydırırken her karede yeniden boyandığı için daha küçük)
    public static let tabanKenari = 640

    public static func sinirla(_ v: Double, _ a: Double = 0, _ b: Double = 1) -> Double { min(b, max(a, v)) }

    /// `Uint8ClampedArray` ataması: 0…255, yarımda çifte yuvarlama
    @inline(__always)
    public static func bayt(_ v: Double) -> UInt8 {
        guard v > 0 else { return 0 }
        guard v < 255 else { return 255 }
        let f = v.rounded(.down)
        let d = v - f
        if d < 0.5 { return UInt8(f) }
        if d > 0.5 { return UInt8(f + 1) }
        return UInt8(Int(f) % 2 == 0 ? f : f + 1)
    }

    /// JS `Math.round`
    @inline(__always)
    static func yuvarla(_ v: Double) -> Int { Int((v + 0.5).rounded(.down)) }

    // MARK: Kaydırıcı

    /// `intro()`: giriş hareketinin f anındaki değeri (f: 0…1)
    public static func girisDegeri(_ tur: AtolyeTuru, f: Double) -> Double {
        let (bas, son) = tur.giris
        let k = sinirla(f)
        return bas + (son - bas) * (0.5 - 0.5 * cos(k * .pi))
    }

    /// `tilt(e)`: telefonun yana eğimi (derece) → kaydırıcı
    public static func egimDegeri(gamma: Double) -> Double { sinirla(0.5 + gamma / 60) }

    /// `point(t)`: iz yolunun t noktası (Catmull-Rom)
    public static func izNoktasi(_ yol: [[Double]], _ t: Double) -> [Double] {
        guard yol.count > 1 else { return yol.first ?? [0.5, 0.5] }
        let v = t * Double(yol.count - 1)
        let i = min(yol.count - 2, max(0, Int(v.rounded(.down))))
        let f = v - Double(i)
        return [0, 1].map { (j: Int) -> Double in
            let p = yol[max(i - 1, 0)][j], q = yol[i][j], r = yol[i + 1][j], s = yol[min(yol.count - 1, i + 2)][j]
            return q + 0.5 * f * (r - p + f * (2 * p - 5 * q + 4 * r - s + f * (3 * (q - r) + s - p)))
        }
    }

    /// `slideLab(e)`: resme dokunulan yer → kaydırıcı. İz sürmede yolun en yakın noktası, ötekilerde x.
    public static func dokunusDegeri(_ tur: AtolyeTuru, x: Double, y: Double, iz: [[Double]]?) -> Double {
        guard tur == .trace, let iz, iz.count > 1 else { return sinirla(x) }
        var enIyi = Double.infinity, yer = 0.0
        for i in 0...120 {
            let p = izNoktasi(iz, Double(i) / 120)
            let d = (p[0] - x) * (p[0] - x) + (p[1] - y) * (p[1] - y)
            if d < enIyi { enIyi = d; yer = Double(i) / 120 }
        }
        return yer
    }

    // MARK: Biçim

    /// `zoom(x,y,z)`: tuvale çizilen bölge [x, y, en, boy] (0…1)
    public static func yakinBolge(x: Double, y: Double, z: Double) -> [Double] {
        let a = 1 / max(z, 1e-6)
        return [sinirla(x - a / 2, 0, 1 - a), sinirla(y - a / 2, 0, 1 - a), a, a]
    }

    /// Biçim türlerinin bölgesi (yakınlaşanlar); öbür türlerde nil (bütün resim)
    public static func bolge(_ tur: AtolyeTuru, t: Double, sira: Int, yakin: [Double]?) -> [Double]? {
        switch tur {
        case .close:
            guard let c = yakin, c.count >= 3 else { return nil }
            return yakinBolge(x: c[0] / 100, y: c[1] / 100, z: 1 + t * (c[2] - 1))
        case .pan:
            let p: [Double] = sira == 8 ? [0.22 + 0.55 * t, 0.33, 2.42] : sira == 17 ? [0.26 + t * 0.49, 0.61, 2.1] : [0.35 + t * 0.25, 0.47, 3.1]
            return yakinBolge(x: p[0], y: p[1], z: p[2])
        case .distance:
            return yakinBolge(x: 0.61, y: 0.53, z: 1 + (1 - t) * 2.8)
        case .soft:
            return yakinBolge(x: 0.49, y: 0.34, z: 2.24)
        default:
            return nil
        }
    }

    /// Çizgiler ve iğne (`line`, `pin`), büyütecin halkası
    public static func katman(_ tur: AtolyeTuru, t: Double, iz: [[Double]]?) -> AtolyeKatmani {
        var k = AtolyeKatmani()
        switch tur {
        case .grid:
            let v = [0.14 + 0.72 * t, 0.435]
            for i in -5...5 { k.cizgiler.append(.init(noktalar: [v, [0.5 + Double(i) * 0.26, 1]], saydamlik: 0.8, kalinlik: 1.2)) }
            for j in 1..<7 {
                let y = 0.435 + 0.565 / (1 + Double(j) * 0.56)
                k.cizgiler.append(.init(noktalar: [[0, y], [1, y]], saydamlik: 0.57, kalinlik: 1))
            }
            k.igne = v
        case .trace:
            guard let iz, iz.count > 1 else { break }
            let n = (0..<120).map { izNoktasi(iz, Double($0) * t / 119) }
            k.cizgiler = [.init(noktalar: n, saydamlik: 0.22, kalinlik: 7), .init(noktalar: n, saydamlik: 0.97, kalinlik: 1.7)]
            k.igne = izNoktasi(iz, t)
        case .axis:
            k.cizgiler = [.init(noktalar: [[t, 0], [t, 1]], saydamlik: 0.95, kalinlik: 1)]
            k.igne = [t, 0.5]
        case .glass:
            k.halka = [0.5, 0.37, 0.34]
        default:
            break
        }
        return k
    }

    // MARK: Boya

    /// `paint()`: tabanın üstüne denemenin t değerindeki hâli. `sira`: dönemin db.json sırası (`pan` için).
    public static func boya(_ taban: AtolyeTuvali, tur: AtolyeTuru, t: Double, sira: Int = 0, yakin: [Double]? = nil) -> AtolyeTuvali {
        let w = taban.en, h = taban.boy
        guard w > 0, h > 0, taban.piksel.count >= w * h * 4 else { return taban }
        var cikti = taban
        if let b = bolge(tur, t: t, sira: sira, yakin: yakin) {
            cikti = yakinlas(taban, b)
            if tur != .soft { return cikti }
        }
        switch tur {
        case .grid, .trace, .close, .pan, .distance:
            return cikti
        case .axis:
            return aynala(taban, t: t)
        case .stretch:
            return esnet(taban, t: t)
        case .wave:
            return dalgalandir(taban, t: t)
        case .glass:
            return buyutec(taban, t: t)
        case .soft:
            return yumusat(cikti, t: t)
        default:
            renk(&cikti, taban: taban, tur: tur, t: t)
            return cikti
        }
    }

    /// Çift doğrusal örnek (tuval dışı kenara yapışır)
    @inline(__always)
    static func ornek(_ p: UnsafeBufferPointer<UInt8>, _ w: Int, _ h: Int, _ x: Double, _ y: Double, _ c: Int) -> Double {
        let xx = min(Double(w - 1), max(0, x)), yy = min(Double(h - 1), max(0, y))
        let x0 = Int(xx), y0 = Int(yy)
        let x1 = min(w - 1, x0 + 1), y1 = min(h - 1, y0 + 1)
        let fx = xx - Double(x0), fy = yy - Double(y0)
        let a = Double(p[(y0 * w + x0) * 4 + c]), b = Double(p[(y0 * w + x1) * 4 + c])
        let d = Double(p[(y1 * w + x0) * 4 + c]), e = Double(p[(y1 * w + x1) * 4 + c])
        return (a * (1 - fx) + b * fx) * (1 - fy) + (d * (1 - fx) + e * fx) * fy
    }

    /// `zoom()`: bölge tuvali doldurur
    static func yakinlas(_ t: AtolyeTuvali, _ b: [Double]) -> AtolyeTuvali {
        let w = t.en, h = t.boy
        var o = [UInt8](repeating: 255, count: w * h * 4)
        t.piksel.withUnsafeBufferPointer { p in
            let sx = b[0] * Double(w), sy = b[1] * Double(h), a = b[2], d = b[3]
            for Y in 0..<h {
                let y = sy + (Double(Y) + 0.5) * d - 0.5
                for X in 0..<w {
                    let x = sx + (Double(X) + 0.5) * a - 0.5
                    let j = (Y * w + X) * 4
                    for c in 0..<3 { o[j + c] = bayt(ornek(p, w, h, x, y, c)) }
                }
            }
        }
        return AtolyeTuvali(en: w, boy: h, piksel: o)
    }

    /// `axis`: sağ yan, sol yanın aynası (çizgi t'de)
    static func aynala(_ t0: AtolyeTuvali, t: Double) -> AtolyeTuvali {
        let w = t0.en, h = t0.boy
        var o = t0.piksel
        let sinir = Double(w) * t
        for Y in 0..<h {
            for X in 0..<w where Double(X) + 0.5 >= sinir {
                let kaynak = w - 1 - X
                for c in 0..<3 { o[(Y * w + X) * 4 + c] = t0.piksel[(Y * w + kaynak) * 4 + c] }
            }
        }
        return AtolyeTuvali(en: w, boy: h, piksel: o)
    }

    /// `stretch`: her satır sinüsle kayan bir satırdan
    static func esnet(_ t0: AtolyeTuvali, t: Double) -> AtolyeTuvali {
        let w = t0.en, h = t0.boy
        var o = t0.piksel
        t0.piksel.withUnsafeBufferPointer { p in
            for Y in 0..<h {
                let f = Double(Y) / Double(h)
                let sy = (f + 0.034 * t * sin(f * 2 * .pi)) * Double(h)
                for X in 0..<w {
                    for c in 0..<3 { o[(Y * w + X) * 4 + c] = bayt(ornek(p, w, h, Double(X), sy, c)) }
                }
            }
        }
        return AtolyeTuvali(en: w, boy: h, piksel: o)
    }

    /// `wave`: her sütun aşağı yukarı kayar ve uzar
    static func dalgalandir(_ t0: AtolyeTuvali, t: Double) -> AtolyeTuvali {
        let w = t0.en, h = t0.boy
        var o = t0.piksel
        let H = Double(h)
        t0.piksel.withUnsafeBufferPointer { p in
            for X in 0..<w {
                let kay = H * 0.067 * t * sin(Double(X) / Double(w) * 10)
                let ust = -H * 0.07 * t + kay, olcek = 1 + 0.14 * t
                for Y in 0..<h {
                    let ys = (Double(Y) + 0.5 - ust) / olcek - 0.5
                    guard ys >= -0.5, ys < H - 0.5 else { continue }
                    for c in 0..<3 { o[(Y * w + X) * 4 + c] = bayt(ornek(p, w, h, Double(X), ys, c)) }
                }
            }
        }
        return AtolyeTuvali(en: w, boy: h, piksel: o)
    }

    /// `glass`: koyu örtü, ortada dışbükey cam
    static func buyutec(_ t0: AtolyeTuvali, t: Double) -> AtolyeTuvali {
        let w = t0.en, h = t0.boy
        var o = t0.piksel
        // #100902a0 örtü
        let a = Double(0xa0) / 255, ort: [Double] = [0x10, 0x09, 0x02]
        for i in 0..<(w * h) {
            for c in 0..<3 { o[i * 4 + c] = bayt(Double(t0.piksel[i * 4 + c]) * (1 - a) + ort[c] * a) }
        }
        let r = 0.34 * Double(w), ox = 0.5 * Double(w), oy = 0.37 * Double(h)
        var y = Int((oy - r).rounded(.down))
        while Double(y) < oy + r {
            var x = Int((ox - r).rounded(.down))
            while Double(x) < ox + r {
                defer { x += 1 }
                guard x >= 0, x < w, y >= 0, y < h else { continue }
                let dx = (Double(x) - ox) / r, dy = (Double(y) - oy) / r, f = dx * dx + dy * dy
                guard f <= 1 else { continue }
                let s = 0.36 + 0.64 * f * t
                let sy = yuvarla(oy + dy * s * r), sx = yuvarla(ox + dx * s * r)
                guard sx >= 0, sx < w, sy >= 0, sy < h else { continue }
                for c in 0..<3 { o[(y * w + x) * 4 + c] = t0.piksel[(sy * w + sx) * 4 + c] }
            }
            y += 1
        }
        return AtolyeTuvali(en: w, boy: h, piksel: o)
    }

    /// `soft`: yakınlaştırılmış resmin ortası bulanıklaşır (t küçükken keskinleşir)
    static func yumusat(_ t0: AtolyeTuvali, t: Double) -> AtolyeTuvali {
        let w = t0.en, h = t0.boy
        let kw = max(1, yuvarla(Double(w) / 9)), kh = max(1, yuvarla(Double(h) / 9))
        // 1/9'a küçült (blok ortalaması), sonra çift doğrusal büyüt
        var kucuk = [UInt8](repeating: 255, count: kw * kh * 4)
        for Y in 0..<kh {
            for X in 0..<kw {
                let x0 = X * w / kw, x1 = max(x0 + 1, (X + 1) * w / kw), y0 = Y * h / kh, y1 = max(y0 + 1, (Y + 1) * h / kh)
                var top = [0.0, 0.0, 0.0]
                for yy in y0..<min(h, y1) { for xx in x0..<min(w, x1) { for c in 0..<3 { top[c] += Double(t0.piksel[(yy * w + xx) * 4 + c]) } } }
                let n = Double(max(1, (min(h, y1) - y0) * (min(w, x1) - x0)))
                for c in 0..<3 { kucuk[(Y * kw + X) * 4 + c] = bayt(top[c] / n) }
            }
        }
        var o = t0.piksel
        kucuk.withUnsafeBufferPointer { k in
            for Y in 0..<h {
                let y = Double(Y) / Double(h)
                let ky = (Double(Y) + 0.5) * Double(kh) / Double(h) - 0.5
                for X in 0..<w {
                    let x = Double(X) / Double(w)
                    let f = sinirla(1.4 - pow((x - 0.5) / 0.46, 2) - pow((y - 0.53) / 0.38, 2)) * (2.3 * t - 1.32)
                    let kx = (Double(X) + 0.5) * Double(kw) / Double(w) - 0.5
                    let j = (Y * w + X) * 4
                    for c in 0..<3 {
                        let a = Double(t0.piksel[j + c])
                        o[j + c] = bayt(a + f * (ornek(k, kw, kh, kx, ky, c) - a))
                    }
                }
            }
        }
        return AtolyeTuvali(en: w, boy: h, piksel: o)
    }

    /// Renk ve ışık türleri (`paint()`'in piksel döngüsü). `taban`: özgün resim (`lab.data`; baskıda komşu pikseller)
    static func renk(_ o: inout AtolyeTuvali, taban: AtolyeTuvali, tur: AtolyeTuru, t: Double) {
        let w = o.en, h = o.boy, n = w * h * 4
        let veri = taban.piksel
        let kagit: [Double] = [242, 226, 192], mavi: [Double] = [24, 52, 73]
        o.piksel.withUnsafeMutableBufferPointer { a in
            var j = 0
            while j < n {
                defer { j += 4 }
                let p = j / 4
                let x = Double(p % w) / Double(w), y = Double(p / w) / Double(h)
                let r = Double(a[j]), v = Double(a[j + 1]), u = Double(a[j + 2])
                let L = 0.299 * r + 0.587 * v + 0.114 * u
                var gain = 1.0, sat = 1.0, add = 0.0, temp = 0.0
                switch tur {
                case .gold:
                    let m = sinirla((v - u - 5) / 38) * sinirla((r - u) / 35) * sinirla((L - 64) / 84)
                    let d = x + 0.24 * y - 1.42 * t + 0.1
                    let parilti = m * (exp(-d * d * 48) * 0.77 + exp(-d * d * 510) * 0.31)
                    a[j] = bayt(r + (255 - r) * parilti * 1.5)
                    a[j + 1] = bayt(v + (237 - v) * parilti)
                    a[j + 2] = bayt(u + (167 - u) * parilti)
                    continue
                case .beam:
                    let d = x - t + 0.6 * (y - 0.48)
                    gain = 0.46 + 1.7 * exp(-d * d * 13)
                    temp = 10 * (gain - 0.75)
                case .shadow:
                    gain = pow((L + 7) / 262, t * 1.6 - 0.55)
                case .pool:
                    gain = 0.59 + 1.1 * exp(-(pow(x - 0.48 - 0.1 * t, 2) + pow(y - 0.72 + 0.17 * t, 2)) * 31)
                case .window:
                    gain = 0.42 + t * 1.7 * (1 - x * 0.63)
                    temp = t * 12
                case .fog:
                    let f = sinirla((y - 0.14) * 4) * sinirla((0.9 - y) * 6) * sinirla(L / 110)
                    gain = 1 - 0.78 * t * f
                    add = 180 * t * f
                case .mist:
                    gain = 1 - 0.6 * t * sinirla((240 - L) / 78)
                    temp = -23 * t
                case .earth:
                    sat = 0.1 + t * 1.4
                    temp = 20 * t
                case .pastel:
                    sat = 1.35 - 0.88 * t
                    gain = 1 - 0.34 * t
                    add = 108 * t
                    temp = t * 5
                case .gray:
                    sat = 1 - t
                case .sat:
                    sat = 0.12 + 1.58 * t
                case .warm:
                    temp = (t - 0.5) * 69
                case .heat:
                    temp = (t - 0.5) * 175 * sinirla(1.6 - 2.7 * y)
                case .print, .edge:
                    let ix = min(j + 8, n - 4), iy = min(j + 8 * w, n - 4)
                    let ink = sinirla((abs(v - Double(veri[ix + 1])) + abs(v - Double(veri[iy + 1]))) / 82)
                    let f = tur == .edge ? t : 1 - sinirla((t - (L < 115 ? 0.61 : 0.1)) * 2.65)
                    for c in 0..<3 {
                        a[j + c] = bayt(Double(a[j + c]) * (1 - f) + f * (kagit[c] * (1 - ink) + mavi[c] * ink))
                    }
                    continue
                default:
                    break
                }
                a[j] = bayt(((r - L) * sat + L) * gain + add + temp)
                a[j + 1] = bayt(((v - L) * sat + L) * gain + add + temp * 0.14)
                a[j + 2] = bayt(((u - L) * sat + L) * gain + add - temp)
            }
        }
    }
}
