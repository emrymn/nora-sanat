// Kaynak: ChatGPT animasyon önerisi (Atlas-Cerceve.js, Atlas-Galeri.js, "Harita hareketleri" walker/atmosphere/passage;
// 2026-12-12). Web prototipinin zaman eğrileri ve kare değerleri; SwiftUI tarafı yalnız bunları çizer.
import Foundation

/// CSS `cubic-bezier(x1, y1, x2, y2)`: zaman (0…1) → ilerleme
public struct KubikEgri: Sendable, Equatable {
    public let x1, y1, x2, y2: Double
    public init(_ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double) { self.x1 = x1; self.y1 = y1; self.x2 = x2; self.y2 = y2 }

    private func bez(_ t: Double, _ a: Double, _ b: Double) -> Double {
        let u = 1 - t
        return 3 * u * u * t * a + 3 * u * t * t * b + t * t * t
    }

    public func deger(_ x: Double) -> Double {
        if x <= 0 { return 0 }
        if x >= 1 { return 1 }
        // x(t) tekdüze artar: ikiye bölme (24 adım ~1e-7 hassasiyet)
        var alt = 0.0, ust = 1.0, t = x
        for _ in 0..<24 {
            let v = bez(t, x1, x2)
            if abs(v - x) < 1e-7 { break }
            if v < x { alt = t } else { ust = t }
            t = (alt + ust) / 2
        }
        return bez(t, y1, y2)
    }

    /// Sitenin ortak eğrileri
    public static let belir = KubikEgri(0.2, 0.72, 0.25, 1)
    public static let galeri = KubikEgri(0.22, 0.72, 0.22, 1)
}

public enum Hareket {
    /// `s(k, a, b)`: a…b arasında yumuşak basamak (smoothstep)
    public static func basamak(_ k: Double, _ a: Double, _ b: Double) -> Double {
        let u = min(1, max(0, (k - a) / (b - a)))
        return u * u * (3 - 2 * u)
    }

    /// Doğrusal ara değer, `t` 0…1'e kırpılır
    public static func ara(_ a: Double, _ b: Double, _ t: Double) -> Double { a + (b - a) * min(1, max(0, t)) }
}

/// Atlas-Cerceve: seçilen bölüm penceresinin açılışı (890 ms). Eser ince bir çerçevede hafif eğik belirir (%29'a dek),
/// sonra pencere yerine oturur ve kırpım kapaktan bütün pencereye açılır.
public enum CerceveAcilisi {
    public static let sure = 0.89
    public static let solmaSuresi = 0.18
    /// Haritadaki durak etiketi pencere açılırken söner
    public static let etiketSuresi = 0.135

    public struct Kare: Equatable, Sendable {
        public var opaklik: Double
        public var kayma: Double
        /// derece
        public var egim: Double
        /// üst, sağ, alt, sol
        public var kirpim: (Double, Double, Double, Double)
        public var kose: Double
        /// Kapağın yaldız halkası
        public var halka: Double

        public init(opaklik: Double, kayma: Double, egim: Double, kirpim: (Double, Double, Double, Double), kose: Double, halka: Double) {
            self.opaklik = opaklik; self.kayma = kayma; self.egim = egim; self.kirpim = kirpim; self.kose = kose; self.halka = halka
        }

        public static func == (a: Kare, b: Kare) -> Bool {
            a.opaklik == b.opaklik && a.kayma == b.kayma && a.egim == b.egim && a.kose == b.kose && a.halka == b.halka
                && a.kirpim.0 == b.kirpim.0 && a.kirpim.1 == b.kirpim.1 && a.kirpim.2 == b.kirpim.2 && a.kirpim.3 == b.kirpim.3
        }
    }

    private static let giris = KubikEgri(0.16, 0.82, 0.2, 1)
    private static let yerlesme = KubikEgri(0.48, 0, 0.19, 1)

    /// `t`: geçen süre / 890 ms. `panel` ve `kapak` pencere içindeki yerler (x, y, en, boy).
    public static func kare(_ t: Double, panel: (en: Double, boy: Double), kapak: (x: Double, y: Double, en: Double, boy: Double)) -> Kare {
        let yol = min(195, max(0, panel.boy / 2 - kapak.y - kapak.boy / 2))
        let cerceve = (kapak.y - 5, panel.en - kapak.x - kapak.en - 5, panel.boy - kapak.y - kapak.boy - 5, kapak.x - 5)
        let halka = t < 0.45 ? 1 : max(0, 1 - (t - 0.45) / 0.55)
        if t < 0.29 {
            let u = giris.deger(t / 0.29)
            return Kare(opaklik: u, kayma: yol + 32 - 32 * u, egim: -4 + 2.3 * u, kirpim: cerceve, kose: 18, halka: halka)
        }
        let u = yerlesme.deger((t - 0.29) / 0.71)
        let k = 1 - u
        return Kare(opaklik: 1, kayma: yol * k, egim: -1.7 * k,
                    kirpim: (cerceve.0 * k, cerceve.1 * k, cerceve.2 * k, cerceve.3 * k), kose: 18 + 10 * u, halka: halka)
    }

    /// İçerik sırayla belirir (ms; her biri 245 ms, aynı sınıftakiler 35 ms arayla)
    public enum Oge: Sendable {
        case ust, ad, yildiz, basla, kapat, tutamak, liste(Int)
        public var gecikme: Double {
            switch self {
            case .ust: return 0.390
            case .ad: return 0.425
            case .yildiz: return 0.480
            case .basla: return 0.515
            case .tutamak: return 0.570
            case .kapat: return 0.605
            case .liste(let i): return 0.605 + 0.035 * Double(i)
            }
        }
        public var kayma: Double {
            switch self {
            case .ust, .ad: return 7
            case .yildiz: return 5
            case .basla: return 9
            case .liste: return 10
            case .kapat, .tutamak: return 0
            }
        }
    }
    public static let ogeSuresi = 0.245
}

/// Haritadaki tek parça yolcunun salınımı (`walker`): başı ve sonu durulan dört adım; 390 birim en için en çok 2,6
/// birim yukarı ve 0,019 radyan eğim.
public enum YolcuSalinimi {
    /// `k`: yürüyüşün ilerlemesi (0…1). Dönüş: (yukarı kayma, radyan eğim), 390 genişlik biriminde
    public static func deger(_ k: Double) -> (dy: Double, egim: Double) {
        let k = min(1, max(0, k))
        let yuruyus = sin(Double.pi * k).squareRoot()
        let adim = 2 * Double.pi * 4 * k
        return (-yuruyus * 2.6 * abs(sin(adim)), 0.019 * yuruyus * sin(adim))
    }
}

/// Dönem geçişi (`passage`): elle seçimde 2,18 sn, gösteride 3,16 sn. Kamera aynı ölçekte dikey kayar, yeni dönemin
/// adı ortada kısa süre görünür.
public enum DonemGecisi {
    public static let elle = 2.18
    public static let gosteri = 3.16
    /// Kameranın ilerlemesi (üç yumuşak basamağın toplamı)
    public static func ilerleme(_ k: Double) -> Double {
        0.41 * Hareket.basamak(k, 0, 0.48) + 0.18 * Hareket.basamak(k, 0.19, 0.81) + 0.41 * Hareket.basamak(k, 0.52, 1)
    }
    /// Dönem adının görünürlüğü
    public static func adOpakligi(_ k: Double) -> Double {
        Hareket.basamak(k, 0.12, 0.38) * (1 - Hareket.basamak(k, 0.62, 0.88))
    }
}
