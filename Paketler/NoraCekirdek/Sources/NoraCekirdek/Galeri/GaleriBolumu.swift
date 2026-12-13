// Kaynak: Claude-Galeri paketi 01-Menu (Claude.txt, nav.js `openGallery`, nav.css `#switcher`, BolumSec.jpg, Menu.mp4)
// ve 04-Konular/ClaudeAlbum.txt ("Galeri menüsündeki açıklama 'Aynı konu, farklı sanatçılar'"). Sitede yok; uygulamaya özel (Z7a).
import Foundation

/// Galeri'nin dört bölümü. Sıra hem menüdeki sıradır hem `rawValue` (eski `GaleriUst.Bolum` ile aynı).
public enum GaleriBolumu: Int, CaseIterable, Hashable, Sendable {
    case akimlar, basyapitlar, konular, zaman

    public var ad: String { ["Akımlar", "Başyapıtlar", "Konular", "Zaman"][rawValue] }

    /// Menüdeki alt satır. Sayılar gerçek veriden (Başyapıtlar: yakın okuma sayısı).
    /// Konular'ın açıklaması albüm revizyonunda "Aynı konu, farklı sanatçılar" oldu (ClaudeAlbum.txt).
    public func not(eserSayisi: Int) -> String {
        switch self {
        case .akimlar: return "Sanat dönemleri"
        case .basyapitlar: return "\(eserSayisi) eser"
        case .konular: return "Aynı konu, farklı sanatçılar"
        case .zaman: return "Yıllara göre sanatçılar"
        }
    }
}

/// Menüde bir satıra dokununca ne olur (Claude.txt: "Dışarıya, seçili satıra ya da kapatma simgesine dokununca menü kapansın.
/// Her bölümde son konumu koru.")
public enum GaleriMenuSecimi: Equatable, Sendable {
    /// Yalnız menü kapanır
    case kapat
    /// Seçili bölümün içindeyken (ayrıntı sayfasında) seçili satır: bölümün başına dönülür
    case basaDon
    /// Başka bölüme geçilir; o bölümün son konumu geri gelir
    case gec(GaleriBolumu)

    public static func karar(secili: GaleriBolumu, dokunulan: GaleriBolumu?, derinlik: Int) -> GaleriMenuSecimi {
        guard let d = dokunulan else { return .kapat }
        if d != secili { return .gec(d) }
        return derinlik > 0 ? .basaDon : .kapat
    }
}

/// Her bölümün son konumu (açık ayrıntı sayfaları). Bölümden çıkarken yol saklanır, dönünce geri verilir.
public struct GaleriBolumHafizasi<Yol: Hashable> {
    public private(set) var yollar: [GaleriBolumu: [Yol]] = [:]
    public init() {}

    /// `kaynak` bölümünün şimdiki yolunu saklar, `hedef` bölümün saklı yolunu verir (yoksa boş: bölümün başı)
    public mutating func gec(_ kaynak: GaleriBolumu, yol: [Yol], hedef: GaleriBolumu) -> [Yol] {
        yollar[kaynak] = yol
        return yollar[hedef] ?? []
    }

    /// Bir bölümün saklı yolunu unutur (ör. adresle başka sayfaya gidilince)
    public mutating func unut(_ b: GaleriBolumu) { yollar[b] = nil }
}
