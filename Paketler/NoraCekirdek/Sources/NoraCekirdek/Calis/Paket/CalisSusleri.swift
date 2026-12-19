// Çalış ana sayfası (Atlas-Calis-Claude, Calis.html `period()` › `#rays`): dönemin gövdesindeki süs. Kapağın altındaki
// kenar (dolgu + iki çizgi, bazı dönemlerde çerçeve şeridi), soluk oyma deseni (`.etch`) ve ortadaki ışık süsü (`.beam`).
// Yollar `Testler/calis/susler.mjs` ile prototipin kendi işlevinden düzleştirildi (viewBox 390 × 530, üstü −26 pt).
import Foundation

public struct CalisSusleri: Decodable, Sendable {
    public struct Donem: Decodable, Sendable {
        public struct Dolgu: Decodable, Sendable {
            public let d: String
            public let saydam: Double
        }

        public let k: Int
        /// Kenarın üstü kapağa taşar, altı zeminle doldurulur (`fill: var(--bg)`)
        public let dolgu: String
        /// `.etch`: %26 saydam, aşağı doğru eriyen desen
        public let oyma: [String]
        /// Oymadaki dolu yollar (yalnız Barok'un ışık huzmesi)
        public let oymaDolgu: [Dolgu]
        /// Kenarın iki çizgisi ve çerçeve şeridi
        public let kenar: [String]
        /// `.beam`: kenarın ortasındaki çiçek (5 sn ileri geri parıldar)
        public let isik: [String]
    }

    public let viewBox: [Double]
    /// Süsün gövdeye göre üstü (`#rays{inset:-26px 0 0}`)
    public let ust: Double
    public let donemler: [Donem]

    public static let hepsi: CalisSusleri? = {
        guard let url = Bundle.module.url(forResource: "calis_susler", withExtension: "json"),
              let d = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(CalisSusleri.self, from: d)
    }()

    /// Paketteki dönemin süsü (`sira`, db.json sırası)
    public static func donem(_ sira: Int) -> Donem? {
        hepsi?.donemler.first { $0.k == sira }
    }
}

/// Çalış ana sayfasının ölçü ve yazı kuralları (Calis.html `period()`, `show()`; ikinci stil sayfası)
public enum CalisAnaDuzeni {
    /// `.hero h2` yazı boyu: Gotik, Rokoko ve Ukiyo-e 62; Ekspresyonizm 49; ada göre 32 / 34 / 43 (390 pt genişlikte)
    public static func baslikBoyu(sira: Int, ad: String) -> Double {
        if [0, 12, 19].contains(sira) { return 62 }
        if sira == 23 { return 49 }
        return ad.count > 23 ? 32 : ad.count > 14 ? 34 : 43
    }

    /// Ukiyo-e kapakta kısa adıyla
    public static func kapakAdi(sira: Int, akim: String) -> String { sira == 19 ? "Ukiyo-e" : akim }

    /// `.label`: "Y. 1600–1680" (CSS büyük harf, Türkçe)
    public static func ustYazi(_ tarih: String) -> String { tarih.uppercased(with: Locale(identifier: "tr")) }

    /// `.meta`: "Caravaggio  ·  13 sanatçı"
    public static func kunye(ressam: String, sanatci: Int) -> String {
        ressam.isEmpty ? "\(sanatci) sanatçı" : "\(ressam)  ·  \(sanatci) sanatçı"
    }

    /// `curve`: görsellerin kavisi (CSS border-radius); dönüş [sol üst, sağ üst, sağ alt, sol alt] × (yatay, dikey) yüzde
    /// ya da pt. `kemer` 50 % 50 % 2px 2px / 42 % 42 % 2px 2px, `oval` 50 %, `kare` 1px …
    public enum Kavis: String, Sendable {
        case kemer, kare, oval, egri, basik, dalgali
    }

    /// Başlık yazısı: Gotik, Prerafaelitler `almendra`; Ekspresyonizm `bigshouldersdisplay` büyük harf; Rokoko, Romantizm,
    /// Empresyonizm `Newsreader-Italic`; öbürleri Newsreader
    public static func birimYazisi(sira: Int) -> String {
        switch sira {
        case 0, 15: return "almendra"
        case 23: return "bigshouldersdisplay"
        case 12, 14, 18: return "Newsreader-Italic"
        default: return "Newsreader"
        }
    }
}
