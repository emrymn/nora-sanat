// Kaynak: Claude-Galeri paketi 03-Basyapitlar (Claude.txt, master.jpg, detail.jpg, motion.js, opening.js "Başyapıtlar"
// bölümü) ve 04-Konular/folioTemplate (`draw()` Başyapıtlar dalı, `.gallery`, `.meta`, `.hero`). Sitede yok (Z7c).
import Foundation

/// Başyapıtlar vitrininin arayüzden bağımsız kuralları: arama, sıra, ızgaradaki hizalar, ayrıntı notu.
public enum BasyapitVitrini {
    /// Türkçe küçük harf, aksansız, "ı" → "i" (`norm()`: toLocaleLowerCase('tr') + NFD + aksanları at)
    public static func duz(_ s: String) -> String {
        let tr = Locale(identifier: "tr_TR")
        return s.lowercased(with: tr).folding(options: .diacriticInsensitive, locale: tr).replacingOccurrences(of: "ı", with: "i")
    }

    /// Arama eserin adında, özgün adında ve sanatçının adında (`norm(d[1]+' '+d[2]).includes(term)`); boş sorgu hepsi
    public static func ara(_ l: [Basyapit], _ sorgu: String, sanatciAdi: (String) -> String) -> [Basyapit] {
        let q = duz(sorgu.trimmingCharacters(in: .whitespacesAndNewlines))
        guard !q.isEmpty else { return l }
        return l.filter { duz([$0.baslik, $0.ozgun, sanatciAdi($0.sanatci)].joined(separator: " ")).contains(q) }
    }

    /// "Tüm Eserler" sırası: eserin bilinirliği (çok → az), eşitlerde verideki sıra
    public static func sirala(_ l: [Basyapit], bilinirlik: (Basyapit) -> Int) -> [Basyapit] {
        l.enumerated().sorted { a, b in
            let x = bilinirlik(a.element), y = bilinirlik(b.element)
            return x == y ? a.offset < b.offset : x > y
        }.map(\.element)
    }

    /// Izgaranın başlığı: aramada "Sonuçlar", dönem seçiliyse dönemin adı, değilse "Tüm Eserler"
    public static func baslik(sorgu: String, donemAdi: String?) -> String {
        if !sorgu.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return "Sonuçlar" }
        return donemAdi ?? "Tüm Eserler"
    }

    /// `.gallery a:nth-child(4n+2), :nth-child(4n+3) { align-self: center }`: dörtlü öbekte 2. ve 3. eser satırında ortada
    public static func ortalanir(_ i: Int) -> Bool { i % 4 == 1 || i % 4 == 2 }

    /// Ayrıntıdaki kısa not: yakın okumanın ilk "bak" ipucu; yoksa özetin ilk cümlesi; ikisi de yoksa nil
    public static func not(_ b: Basyapit) -> String? {
        if let ilk = b.bak.map({ $0.trimmingCharacters(in: .whitespacesAndNewlines) }).first(where: { !$0.isEmpty }) { return ilk }
        let ozet = b.ozet.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !ozet.isEmpty else { return nil }
        if let son = ozet.firstIndex(where: { ".!?".contains($0) }) { return String(ozet[...son]) }
        return ozet
    }

    /// Öne çıkanlarda bir adım (oklar ya da 50 pt kaydırma): başa/sona sarar
    public static func adim(_ i: Int, _ fark: Int, adet: Int) -> Int {
        guard adet > 0 else { return 0 }
        return ((i + fark) % adet + adet) % adet
    }
}
