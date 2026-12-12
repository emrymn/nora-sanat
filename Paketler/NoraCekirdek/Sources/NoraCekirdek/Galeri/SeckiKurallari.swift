// Kaynak: Atlas-Sanatci paketi (Claude-Atlas-Sanatci.txt, sanatçı sayfası prototipi: `.vgakis` seçki, `.vgarsiv` tüm
// eserler kataloğu `diz()`) — sitede henüz yok; Z5b.
import Foundation

/// Sanatçı sayfasındaki eser seçkisi ve "Tümü" kataloğunun arayüzden bağımsız kuralları
public enum SeckiKurallari {
    /// Seçkide en çok kaç eser (prototip: "01 / 05")
    public static let seckiBoyu = 5

    /// Seçki: görseli olan en bilinen eserler (bilinirlik sırası). Dönen değerler `eserler` içindeki sıralardır;
    /// görüntüleyici eserin kataloğun tamamındaki yerinden açılır.
    public static func secki(_ eserler: [Eser], enCok: Int = seckiBoyu, gorselVar: (Eser) -> Bool = { !$0.gorseller.isEmpty }) -> [Int] {
        let sira = Dictionary(eserler.enumerated().map { ($1.anahtar, $0) }, uniquingKeysWith: { a, _ in a })
        return Array(Temsil.bilinirlikSirasi(eserler).filter(gorselVar).compactMap { sira[$0.anahtar] }.prefix(enCok))
    }

    /// "01 / 05"
    public static func sayac(_ i: Int, _ n: Int) -> String { iki(i + 1) + " / " + iki(n) }

    private static func iki(_ n: Int) -> String { n < 10 ? "0\(n)" : "\(n)" }

    /// Seçki alt satırı: "1889 · MoMA, New York"; müze yoksa yalnız tarih, ikisi de yoksa boş
    public static func altSatir(_ e: Eser) -> String {
        [e.tarih, e.muze].map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }.joined(separator: " · ")
    }

    /// `diz()`: ad + tarih içinde arama (Türkçe küçük harf), istenirse yıla göre (yılı olmayanlar sona; eşitlerde önerilen
    /// sıra korunur). Dönen değerler `eserler` içindeki sıralardır.
    public static func katalog(_ eserler: [Eser], arama: String, yilaGore: Bool) -> [Int] {
        let tr = Locale(identifier: "tr_TR")
        let filtre = arama.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(with: tr)
        var l = eserler.indices.filter { i in
            filtre.isEmpty || (eserler[i].gorunenAd + " " + eserler[i].tarih).lowercased(with: tr).contains(filtre)
        }
        if yilaGore {
            l = l.enumerated().sorted { a, b in
                let ya = eserler[a.element].yil ?? 9999, yb = eserler[b.element].yil ?? 9999
                return ya != yb ? ya < yb : a.offset < b.offset
            }.map(\.element)
        }
        return l
    }

    /// "60 eser" ya da "Eser bulunamadı"
    public static func sayiMetni(_ n: Int) -> String { n > 0 ? "\(n) eser" : "Eser bulunamadı" }

    /// `.vgana`: her beşinci eser (0, 5, 10 …) tam genişlikte büyük sıra
    public static func buyuk(_ j: Int) -> Bool { j % 5 == 0 }

    /// Katalog sıraları: büyük eser tek başına, aradakiler ikişer (`grid-column: 1/-1` ve iki sütun). Değerler listedeki
    /// konumlardır (0..<n).
    public static func siralar(_ n: Int) -> [[Int]] {
        var s: [[Int]] = []
        for j in 0..<max(0, n) {
            if buyuk(j) { s.append([j]) }
            else if let son = s.last, son.count == 1, !buyuk(son[0]) { s[s.count - 1].append(j) }
            else { s.append([j]) }
        }
        return s
    }
}
