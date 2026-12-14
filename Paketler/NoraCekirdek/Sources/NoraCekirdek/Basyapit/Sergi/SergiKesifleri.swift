// Kaynak: Emre'nin yüklediği Basyapitlar-Claude.zip (Kaynak.html `labs`, `addStudy`, `mount`, `.mirror .work` CSS
// değişkenleri, `.night.on`, `.activeStudy .zoomable`; Kesifler.mp4, Yeni-Kesifler.mp4, Yansimalar.mp4). Sitede yok (Z14b).
// Koordinatlar görselin kendi alanına oranla (0…1); arayüz gerçek görsel boyutuyla ölçekler.
import Foundation

/// Sergideki on bir keşif
public enum SergiKesfi: String, Sendable, CaseIterable {
    /// Kurulu bölümlerin keşifleri (`mount`, aynalar)
    case ayna, palet, dalga, gokyuzu, altin, perspektif
    /// `labs`: tematik bölümlerdeki keşifler
    case sihirliKare, mevsimler, buyutec, atasozleri, yaratilis

    /// Satırın keşfi: kurulu bölümlerde stile göre, tematik bölümlerde içindeki esere göre
    public static func bul(_ s: SergiSatiri, folyoda: Bool) -> SergiKesfi? {
        if !folyoda {
            switch s.stil {
            case .mirror: return .ayna
            case .sun: return .palet
            case .print: return .dalga
            case .night: return .gokyuzu
            case .gold: return .altin
            case .arch: return .perspektif
            default: break
            }
        }
        for k in [SergiKesfi.sihirliKare, .mevsimler, .buyutec, .atasozleri, .yaratilis] {
            if let a = k.eser, s.eserler.contains(where: { BasyapitSergisi.yalin($0) == a }) { return k }
        }
        return nil
    }

    /// `labs` anahtarı (tematik bölüm keşfinin eseri)
    public var eser: String? {
        switch self {
        case .sihirliKare: return BasyapitSergisi.anahtarlar[165]
        case .mevsimler: return BasyapitSergisi.anahtarlar[27]
        case .buyutec: return BasyapitSergisi.anahtarlar[133]
        case .atasozleri: return BasyapitSergisi.anahtarlar[159]
        case .yaratilis: return BasyapitSergisi.anahtarlar[30]
        default: return nil
        }
    }

    /// Mevsimler keşfinin ikinci eseri (Hasat Zamanı)
    public static let hasat = BasyapitSergisi.anahtarlar[177]

    /// Düğmenin yazısı (kapalıyken)
    public var baslik: String {
        switch self {
        case .ayna: return "Aynalara yaklaş"
        case .palet: return "Bir renge dokun, tabloda nerede kullanıldığını gör."
        case .dalga: return "Dalganın izini sür"
        case .gokyuzu: return "Gökyüzlerini karşılaştır"
        case .altin: return "Altın varağı ışıldat"
        case .perspektif: return "Kaçış noktasını bul"
        case .sihirliKare: return "Sihirli kareyi çöz"
        case .mevsimler: return "Mevsimleri karşılaştır"
        case .buyutec: return "Renkleri büyüt"
        case .atasozleri: return "Gizli atasözlerini bul"
        case .yaratilis: return "Parmaklara yaklaş"
        }
    }

    /// Düğmenin yazısı (açıkken)
    public func kapat(sakin: Bool) -> String {
        switch self {
        case .ayna, .gokyuzu: return "Tablolara dön"
        case .dalga, .perspektif: return "Çizgileri gizle"
        case .altin: return sakin ? "Işığı kapat" : "Işığı durdur"
        case .yaratilis: return "Tabloya dön"
        case .palet: return ""
        default: return "Keşfi kapat"
        }
    }

    /// `#jump` "Yeni keşifler" seçenekleri
    public static let atlamalar: [SergiKesfi] = [.sihirliKare, .mevsimler, .buyutec, .atasozleri, .yaratilis]
}

/// Bir görselin yakınlaşması: `transform: translate(dx, dy) scale(olcek)`, `transform-origin: (ox, oy)`; kaymalar görselin
/// kendi boyutuna oranla
public struct KesifYakinlik: Equatable, Sendable {
    public let olcek, ox, oy, dx, dy: Double
    public init(olcek: Double, ox: Double = 0.5, oy: Double = 0.5, dx: Double = 0, dy: Double = 0) {
        self.olcek = olcek; self.ox = ox; self.oy = oy; self.dx = dx; self.dy = dy
    }

    /// Görseldeki (u, v) noktasının dönüşümden sonraki yeri (görsele oranla)
    public func uygula(_ u: Double, _ v: Double) -> (Double, Double) {
        (ox + (u - ox) * olcek + dx, oy + (v - oy) * olcek + dy)
    }
}

/// Keşiflerin ölçüleri ve kuralları
public enum KesifOlculeri {
    /// `.mirror .work`: iki ayna (Arnolfini, Nedimeler)
    public static let aynalar = [KesifYakinlik(olcek: 4.6, ox: 0.505, oy: 0.30, dx: -0.005, dy: 0.20),
                                 KesifYakinlik(olcek: 5.9, ox: 0.42, oy: 0.565, dx: 0.08, dy: -0.065)]
    /// `.night.on`: Çığlık üstten 2.85, Yıldızlı Gece sağ üstten 2.03
    public static let gokyuzleri = [KesifYakinlik(olcek: 2.85, ox: 0.5, oy: 0), KesifYakinlik(olcek: 2.03, ox: 0.68, oy: 0)]
    /// Âdem'in Yaratılışı: parmakların arası (`transform-origin: 37.7% 45%`, `scale(5.7)`)
    public static let yaratilis = KesifYakinlik(olcek: 5.7, ox: 0.377, oy: 0.45)

    /// Felemenk Atasözleri: üç ayrıntı (çatı, mavi pelerin, çukur) ve sekme adları
    public static let atasozuNoktalari: [(Double, Double)] = [(0.19, 0.16), (0.46, 0.76), (0.53, 0.94)]
    public static let atasozuAdlari = ["Çatı", "Mavi pelerin", "Çukur"]
    /// `translate((.5 − x)·k, max((1 − k)/2, (.5 − y)·k)) scale(k)`, k = 3.2 (alt kenar boş kalmaz)
    public static func atasozu(_ i: Int) -> KesifYakinlik {
        let (x, y) = atasozuNoktalari[max(0, min(atasozuNoktalari.count - 1, i))]
        let k = 3.2
        return KesifYakinlik(olcek: k, dx: (0.5 - x) * k, dy: max((1 - k) * 0.5, (0.5 - y) * k))
    }

    /// Büyüteç (Seurat): görselin genişliğinin %39'u, 3.6 kat. `x`, `y` 0…1; `oran` görselin en / boy oranı.
    /// Dönüş: camın sol üst köşesi (görselin en ve boyuna oranla), camın içindeki görselin genişliği ve konumu (camın
    /// genişliğine oranla; dikeyde camın yüksekliği de genişliği kadar).
    public static func buyutec(x: Double, y: Double, oran: Double) -> (camX: Double, camY: Double, icEn: Double, icX: Double, icY: Double) {
        let z = 3.6, cap = 0.39
        let x = min(1, max(0, x)), y = min(1, max(0, y))
        let camX = x * (1 - cap)
        let dikey = cap * oran                // camın yüksekliği / görselin yüksekliği
        let camY = y * (1 - dikey)
        let icEn = z / cap
        let icX = 0.5 - (cap / 2 + (1 - cap) * x) * z / cap
        let icY = 0.5 - (dikey * 0.5 + (1 - dikey) * y) * z / dikey
        return (camX, camY, icEn, icX, icY)
    }

    /// `labels`: Bruegel'in iki tablosu arasındaki çizgi (yüzde) ve VoiceOver değeri
    public static func mevsimDegeri(_ yuzde: Double) -> String { "Kış yüzde \(Int(min(100, max(0, yuzde)).rounded()))" }

    /// Büyük Dalga'yı izleyen çizgiler (400 × 274)
    public static let dalgaIzleri = ["M3 162C53 214 100 195 120 125C127 88 153 59 181 80", "M1 205C66 206 107 187 125 131C140 85 145 82 174 92",
                                     "M392 177Q267 260 193 182C130 115 165 43 201 71", "M396 191C303 255 202 222 169 164",
                                     "M159 203Q195 284 316 239"]
    /// Atina Okulu'nun perspektif çizgileri (600 × 400) ve kaçış noktası (259, 251)
    public static let perspektifIzleri = ["M120 44L259 251L408 49", "M42 400L259 251L499 400", "M8 105L259 251L589 59",
                                          "M196 400L259 251L342 400"]
    public static let kacisNoktasi = (x: 259.0, y: 251.0)

    /// Klimt'in altınında ışıltılar (yüzde) ve gecikmeleri (`0.3 + (x + y·.4)·.018` sn)
    public static let isiltilar: [(Double, Double)] = [(31, 22), (41, 37), (34, 61), (56, 25), (61, 52), (68, 62), (48, 75)]
    public static func isiltiGecikmesi(_ x: Double, _ y: Double) -> Double { 0.3 + (x + y * 0.4) * 0.018 }
}

/// Dürer'in sihirli karesi (Melencolia I)
public enum SihirliKare {
    public static let sayilar = [16, 3, 2, 13, 5, 10, 11, 8, 9, 6, 7, 12, 4, 15, 14, 1]
    public enum Kip: Int, Sendable, CaseIterable { case satir, sutun, capraz
        public var ad: String { ["Satır", "Sütun", "Çapraz"][rawValue] }
    }

    /// Yanan hücreler: seçilen hücrenin satırı, sütunu ya da köşegeni (hücre ana köşegene yakınsa ana, değilse ters)
    public static func yanan(_ kip: Kip, _ secim: Int) -> [Int] {
        let sx = secim % 4, sy = secim / 4
        return (0..<16).filter { j in
            let x = j % 4, y = j / 4
            switch kip {
            case .satir: return y == sy
            case .sutun: return x == sx
            case .capraz: return abs(sx - sy) < 2 ? x == y : x + y == 3
            }
        }
    }

    /// "16 + 3 + 2 + 13 = 34"
    public static func toplam(_ kip: Kip, _ secim: Int) -> String {
        let l = yanan(kip, secim).map { sayilar[$0] }
        return l.map(String.init).joined(separator: " + ") + " = " + String(l.reduce(0, +))
    }

    /// VoiceOver: "1. satır, 2. sütun, 3"
    public static func etiket(_ i: Int) -> String { "\(i / 4 + 1). satır, \(i % 4 + 1). sütun, \(sayilar[i])" }
}

/// Görselin pikselleri üzerinde keşif boyamaları (RGBA, satır satır, önceden çarpılmamış)
public enum PikselBoyama {
    /// Monet'nin paleti: renk ve açıklaması
    public static let tonlar: [(renk: String, ad: String)] = [
        ("#202d2b", "Öndeki teknenin koyu gövdesi"), ("#526d72", "Limanın puslu silueti"),
        ("#7d9391", "Suyun üzerindeki mavi yeşil ışık"), ("#b09281", "Ufkun üzerindeki sıcak sis"),
        ("#db5838", "Güneş ve sudaki turuncu yansıması"),
    ]

    /// Seçilen tona yakın pikseller aydınlanır, öbürleri kararır: `src·(.46 + .79·h) + 23·h`. Turuncu (son ton) kırmızının
    /// yeşil ve maviden farkıyla; öbürlerinde uzaklık 47'nin altındaysa (19'un altında tam), belirgin kırmızılar hariç.
    public static func palet(_ src: [UInt8], ton: Int) -> [UInt8] {
        guard tonlar.indices.contains(ton) else { return src }
        let h = tonlar[ton].renk.dropFirst()
        let v = Int(h, radix: 16) ?? 0
        let tr = Double((v >> 16) & 0xFF), tg = Double((v >> 8) & 0xFF), tb = Double(v & 0xFF)
        var out = src
        var j = 0
        while j + 3 < src.count {
            let r = Double(src[j]), g = Double(src[j + 1]), b = Double(src[j + 2])
            var hit: Double
            if ton == 4 {
                hit = min(1, max(0, (r - g - 21) / 35)) * min(1, max(0, (r - b - 35) / 35))
            } else {
                let d = ((r - tr) * (r - tr) + (g - tg) * (g - tg) + (b - tb) * (b - tb)).squareRoot()
                hit = max(0, min(1, (47 - d) / 28))
                if r - g > 44 { hit = 0 }
            }
            for k in 0..<3 {
                let x = Double(src[j + k]) * (0.46 + 0.79 * hit) + hit * 23
                out[j + k] = UInt8(min(255, max(0, x.rounded())))
            }
            j += 4
        }
        return out
    }

    /// Klimt'in altın varağı: figürlerin bölgesinde (x .266…(.64 + .14y), y .08….82) sarı-altın pikseller
    /// (kırmızı − mavi > 55, yeşil > 108) görünür kalır; saydamlık `(r − 118)·2.2`
    public static func altin(_ src: [UInt8], en: Int, boy: Int) -> [UInt8] {
        var out = src
        guard en > 0, boy > 0 else { return out }
        for i in 0..<(en * boy) {
            let j = i * 4
            guard j + 3 < src.count else { break }
            let x = Double(i % en) / Double(en), y = Double(i / en) / Double(boy)
            let r = Int(src[j]), g = Int(src[j + 1]), b = Int(src[j + 2])
            let icinde = x > 0.266 && x < 0.64 + y * 0.14 && y < 0.82 && y > 0.08 && r - b > 55 && g > 108
            out[j + 3] = icinde ? UInt8(min(255, max(0, ((Double(r) - 118) * 2.2).rounded()))) : 0
        }
        return out
    }
}
