// Z4q (yeni, sitede yok): indirme hatalarının kısa Türkçe nedeni. Bugün "Günün tablosu yüklenemedi" deyip nedenini
// söylemiyordu; telefonda eski kopya hatayı gizlediği için simülatörde neyin inmediği anlaşılamıyordu.
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public enum AgHatasi {
    /// HTTP durumu (200 dışı) için neden
    public static func neden(durum: Int) -> String {
        switch durum {
        case 401, 403: return "Sunucu erişimi reddetti (HTTP \(durum))"
        case 404: return "Dosya sunucuda yok (HTTP 404)"
        case 429: return "Sunucu çok istek dedi (HTTP 429)"
        case 500...599: return "Sunucu hatası (HTTP \(durum))"
        default: return "Sunucu beklenmeyen cevap verdi (HTTP \(durum))"
        }
    }

    /// İndirme hatası için neden (URLError, GorselDeposu ya da SiteVerisi hatası)
    public static func neden(_ hata: Error) -> String {
        if let h = hata as? GorselDeposu.Hata {
            switch h {
            case .yanit(let d): return neden(durum: d)
            case .bos: return "Sunucu boş dosya gönderdi"
            }
        }
        if let h = hata as? SiteVerisi.Hata, case .yok(let f) = h { return "\(f) indirilemedi" }
        guard let u = hata as? URLError else { return "\(hata)" }
        switch u.code {
        case .notConnectedToInternet, .dataNotAllowed: return "İnternet bağlantısı yok"
        case .timedOut: return "Sunucu zamanında cevap vermedi"
        case .cannotFindHost, .dnsLookupFailed: return "Adres bulunamadı (DNS)"
        case .cannotConnectToHost: return "Sunucuya bağlanılamadı"
        case .networkConnectionLost: return "Bağlantı yarıda koptu"
        case .secureConnectionFailed, .serverCertificateUntrusted, .serverCertificateHasBadDate,
             .serverCertificateNotYetValid, .serverCertificateHasUnknownRoot, .clientCertificateRejected:
            return "Güvenli bağlantı kurulamadı (sertifika)"
        case .appTransportSecurityRequiresSecureConnection: return "Güvensiz (http) adres engellendi"
        case .cancelled: return "İndirme iptal edildi"
        default: return "Ağ hatası (kod \(u.code.rawValue))"
        }
    }

    /// "sunucu: neden" (adresin sunucusu varsa)
    public static func neden(_ hata: Error, adres: URL?) -> String {
        let n = neden(hata)
        guard let h = adres?.host, !h.isEmpty else { return n }
        return "\(h): \(n)"
    }
}
