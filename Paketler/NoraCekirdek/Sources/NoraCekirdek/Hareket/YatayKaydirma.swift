import Foundation

/// Kartları yana kaydırma kuralları (Z11b): Çalış'ın dönem kapağı ve başlığı, Galeri › Başyapıtlar'ın öne çıkanları.
/// Dikey hareket sayfanın kaydırmasına kalır; yatay hareket parmağı izler, bırakınca bir adım atılır ya da geri döner.
public enum YatayKaydirma {
    /// Hareketin yönü: dikeyse false, yataysa true, henüz belli değilse nil (`KonuAlbumu.yonu` ile aynı eşikler)
    public static func yonu(dx: Double, dy: Double) -> Bool? {
        if abs(dy) > 8 && abs(dy) > abs(dx) { return false }
        if abs(dx) < 8 { return nil }
        return abs(dx) >= abs(dy)
    }

    /// Bırakınca adım: sola (fark < 0) +1 sonraki, sağa −1 önceki, yetmezse 0. Eşik 44 pt ya da genişliğin %12'si
    /// (hangisi büyükse); kısa ama hızlı itişte parmağın tahmini bitiş yeri sayılır (aynı yöndeyse).
    public static func adim(fark: Double, tahmini: Double, genislik: Double) -> Int {
        let esik = max(44, genislik * 0.12)
        let v: Double
        if abs(fark) >= esik {
            v = fark
        } else if fark == 0 || (tahmini < 0) == (fark < 0) {
            v = tahmini
        } else {
            v = 0
        }
        guard abs(v) >= esik else { return 0 }
        return v < 0 ? 1 : -1
    }

    /// Sürüklerken içeriğin kayması: parmağın yarısı, en çok genişliğin %30'u
    public static func kayma(fark: Double, genislik: Double) -> Double {
        let sinir = max(1, genislik * 0.3)
        return max(-sinir, min(sinir, fark * 0.5))
    }
}

/// Yana kaydırılan bir düğmede, parmak kalkınca gelen "dokunma"yı yok sayar (Z11b). SwiftUI'da düğme, parmak düğmenin
/// içinde kaldıkça sürüklemeden sonra da eylemini çalıştırıyordu: kaydırınca kart açılıyordu (Çalış'ta ders, Konular'da
/// albüm, Başyapıtlar'da ayrıntı). Kaydırma sürerken ve bittikten sonra `bekleme` boyunca dokunma geçersizdir.
/// Sürükleme hiç bitmezse (sistem iptal ederse) kilit `eskime`den sonra kendiliğinden kalkar.
public struct DokunmaSuzgeci: Equatable, Sendable {
    public static let bekleme: TimeInterval = 0.35
    public static let eskime: TimeInterval = 1.0
    public private(set) var suruyor = false
    public private(set) var son: Date?

    public init() {}

    /// Yatay sürükleme sürüyor
    public mutating func kaydiriyor(_ an: Date = Date()) {
        suruyor = true
        son = an
    }

    /// Sürükleme bitti
    public mutating func bitti(_ an: Date = Date()) {
        suruyor = false
        son = an
    }

    /// Bu anda gelen dokunma düğmenin eylemini çalıştırsın mı
    public func gecerli(_ an: Date = Date()) -> Bool {
        guard let son else { return true }
        let gecen = an.timeIntervalSince(son)
        return gecen > (suruyor ? Self.eskime : Self.bekleme)
    }
}
