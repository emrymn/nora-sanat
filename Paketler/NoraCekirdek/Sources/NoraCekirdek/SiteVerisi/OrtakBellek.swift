// Z10b: aynı anahtarla kurulan değer (sitenin kataloğu) bütün örneklerde ortak.
import Foundation

/// Bir anahtar için kurulmuş değeri `omur` boyunca saklar; aynı anda gelen istekler tek kurulumu bekler.
/// `SiteVerisi.katalog` bunu kullanır: önceden her ekran (`SiteVerisi()` örneği) kataloğu kendisi indirip kuruyor
/// ve bellekte ayrı bir kopyasını tutuyordu (Galeri, Bugün, Ben, Yolculuk, Hikâyeler, sayaçlar, tema, Spotlight).
public actor OrtakBellek<Deger: Sendable> {
    private var kayitlar: [String: (zaman: Date, deger: Deger)] = [:]
    private var surenler: [String: Task<Deger, Error>] = [:]

    public init() {}

    /// Tazeyse saklanan; değilse `kur` (aynı anahtarla süren bir kurulum varsa onu bekler). `zorla`: saklanana ve
    /// süren kuruluma bakmadan yeniden kur. Hata saklanmaz; bir sonraki istek yeniden dener.
    public func deger(_ anahtar: String, omur: TimeInterval, zorla: Bool = false,
                      kur: @escaping @Sendable () async throws -> Deger) async throws -> Deger {
        if !zorla {
            if let k = kayitlar[anahtar], Date().timeIntervalSince(k.zaman) < omur { return k.deger }
            if let s = surenler[anahtar] { return try await s.value }
        }
        let t = Task { try await kur() }
        surenler[anahtar] = t
        defer { if surenler[anahtar] == t { surenler[anahtar] = nil } }
        let d = try await t.value
        kayitlar[anahtar] = (Date(), d)
        return d
    }

    /// Saklananı unutur (bir sonraki istek yeniden kurar)
    public func unut(_ anahtar: String) {
        kayitlar[anahtar] = nil
    }
}
