// Z21b: dönem sayfasının "Yakından bak"ı ve İncele stüdyosunun arayüzden bağımsız kuralları. Kaynak: Emre'nin
// AtlasDonemler paketi (Claude-24-08-09 › 01-Donemler) index.html: `sampleHTML`, `placeDetail`, `gallery7(4, true)` ve
// `inspectArt(0)` (`set`, `move`, `point`). Prototipteki renk ayırma aracı (`data-tech="2"`) uygulamaya alınmadı.
import Foundation

extension DonemSayfasi.Yakindan {
    /// "Ayrıntıyı büyüt"te Görüntüleyici'nin yaklaştığı kutunun görsele oranı. Prototip seçili noktaya 2,65 kat yaklaşır
    /// (`gallery7(4, true)`); Görüntüleyici kutuyu sahnenin %78'ine sığdırdığından (`noktaOdagi`, `pay`) 0,78 / 2,65 ≈ 0,3.
    public static let buyutmeKutusu = 0.3

    /// "Ayrıntıyı büyüt": Görüntüleyici'nin rehberli incelemesi için kayıt. Noktalar sayfadaki sırada kalır (açılacak
    /// nokta Görüntüleyici'ye `incelemeNokta` ile verilir). Her nokta, ortasında durduğu bir kutu olur; işaret noktanın tam
    /// üstünde kalsın diye kenara yakın noktada kutu o yönde daralır.
    /// - Parameter gorsel: Kılavuzun ait olduğu yerel görsel adı (`DonemEseri.gorsel`)
    public func inceleme(_ e: Eser, gorsel: String = "") -> AyrintiKaydi {
        let k = Self.buyutmeKutusu
        func aralik(_ yuzde: Double) -> (bas: Double, boy: Double) {
            let m = min(1, max(0, yuzde / 100))
            let yari = max(0.01, min(k / 2, m, 1 - m))
            return (min(1 - 2 * yari, max(0, m - yari)), 2 * yari)
        }
        let l = noktalar.map { n -> AyrintiNoktasi in
            let x = aralik(n.x), y = aralik(n.y)
            return AyrintiNoktasi(ad: n.ad, x: x.bas, y: y.bas, w: x.boy, h: y.boy, metin: n.not)
        }
        return AyrintiKaydi(anahtar: AyrintiKurallari.ayrintiAnahtari(e), sanatci: e.sid, baslik: e.baslik, gorsel: gorsel,
                            noktalar: l)
    }
}

extension DonemSayfasi.Inceleme {
    /// İncele stüdyosunun aracı (`data-tech`). Etkin araca yeniden dokununca hiçbiri seçili kalmaz (`yok`).
    public enum Arac: Int, Sendable, CaseIterable {
        case yok = -1
        /// "Çizgiler": kapak eserinin üzerine kılavuz çizilir
        case cizgiler = 0
        /// "Mercek": 2,65 kat büyüten yuvarlak mercek
        case mercek = 1
    }

    public static let gezdirYonergesi = "Merceği resmin üzerinde gezdir."
    public static let dokunYonergesi = "Ayrıntıları büyütmek için resme dokun."

    /// Kılavuzun SVG'si: `<svg viewBox="0 0 100 100" preserveAspectRatio="none">`, görselin üzerine gerilir
    public var kilavuzSVG: String { "<svg viewBox=\"0 0 100 100\"><path d=\"\(cizgi)\"/></svg>" }

    /// Stüdyonun alttaki notu (`set(k)`, `point(e)`): çizgilerde içgörü (yoksa kılavuzun açıklaması), mercekte seçili
    /// noktanın notu (mercek elle gezdirilirken `nokta` nil: yönerge), hiçbiri seçili değilken içgörü ya da yönerge.
    /// Kılavuz ve noktalar bu görsele uymuyorsa (`kilavuz` false: farklı kırpım ya da en-boy oranı) yalnız yönergeler.
    public func not(_ arac: Arac, nokta: Int?, kilavuz: Bool = true) -> String {
        guard kilavuz else { return arac == .mercek ? Self.gezdirYonergesi : Self.dokunYonergesi }
        switch arac {
        case .cizgiler:
            return icgoruler["0"] ?? aciklama
        case .mercek:
            guard let nokta, noktalar.indices.contains(nokta) else { return Self.gezdirYonergesi }
            return noktalar[nokta].not
        case .yok:
            return icgoruler["0"] ?? Self.dokunYonergesi
        }
    }
}

/// İncele stüdyosunun merceği (`inspectArt` › `move(a, b)`): görselin üstünde 2,65 kat büyüten yuvarlak pencere
public struct DonemMercegi: Sendable {
    public static let buyutme = 2.65

    /// Merceğin çapı (pt)
    public let boy: Double
    /// Merceğin ortası (alanın sol üstünden, pt); mercek alanın dışına taşmaz
    public let merkez: (x: Double, y: Double)
    /// Büyütülmüş görselin merceğin sol üstüne göre kayması (pt, sıfır ya da eksi)
    public let kayma: (x: Double, y: Double)

    /// - Parameters:
    ///   - nokta: Merceğin baktığı yer, görselin sol üstünden yüzde (0–100'e kırpılır)
    ///   - alan: Görselin ekrandaki boyu (pt)
    public init(nokta: (x: Double, y: Double), alan: (w: Double, h: Double)) {
        let w = max(0, alan.w), h = max(0, alan.h)
        let s = min(w * 0.49, h * 0.85, 152)
        let xx = min(100, max(0, nokta.x)) * w / 100, yy = min(100, max(0, nokta.y)) * h / 100
        boy = s
        merkez = (max(s / 2, min(w - s / 2, xx)), max(s / 2, min(h - s / 2, yy)))
        let b = DonemMercegi.buyutme
        kayma = (min(0, max(s - w * b, s / 2 - xx * b)), min(0, max(s - h * b, s / 2 - yy * b)))
    }
}
