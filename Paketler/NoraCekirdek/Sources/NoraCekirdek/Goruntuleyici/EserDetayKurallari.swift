// Kaynak: Atlas-Sanatci-Guncel paketi, 03-Eser (Claude.txt; Eser.js `toggleZoom`, `magnify`, `inspect`, `gestures`,
// `view`; Eser.css `#art`, `.reading`; Inceleme.jpg, Inceleme.mp4). Sitede yok; Z5d.
// Sanatçı galerisinden tek dokunuşla açılan eser detayının saf kuralları: dokunulan noktaya yakınlaşma, sürüklerken
// sınırlar, numarasız incelemede odak kadrajı, yatay kaydırma kararı. Prototipteki esere özel kadraj ayarları
// (`n===0?2.55`, `n===4?0`) bilerek alınmadı: kadraj her eserde ayrıntının gerçek bölgesinden hesaplanır.
import Foundation

/// Görselin kutudaki dönüşümü: sol üst köşeden `olcek` kadar büyütülüp (x, y) kadar kaydırılır (`transform-origin: 0 0`)
public struct GorselDonusumu: Equatable, Sendable {
    public var olcek: Double
    public var x: Double
    public var y: Double

    public init(olcek: Double = 1, x: Double = 0, y: Double = 0) {
        self.olcek = olcek
        self.x = x
        self.y = y
    }

    public static let bos = GorselDonusumu()
    public var yakin: Bool { olcek > 1.001 }
}

public enum EserDetayKurallari {
    /// Dokununca yakınlaşma (`magnify`: 2.4)
    public static let dokunmaOlcegi = 2.4
    /// İncelemede en çok yakınlaşma (`Math.min(4, …)`)
    public static let incelemeEnCok = 4.0
    /// Ayrıntının kutuda kapladığı pay (`.92`)
    public static let incelemePayi = 0.92
    /// Yatay kaydırmanın eşiği (`Math.abs(dx) > 45 && Math.abs(dx) > 1.3 * Math.abs(dy)`)
    public static let kaydirmaEsigi = 45.0
    public static let kaydirmaOrani = 1.3

    /// `toggleZoom(s, X, Y)`: kayma görselin kutudan taşan kısmıyla sınırlanır. `kutu` görselin çizildiği alan, `resim`
    /// görselin ölçek 1'deki boyutu (genişliği kutunun genişliği).
    public static func sinirla(_ d: GorselDonusumu, kutu: (w: Double, h: Double), resim: (w: Double, h: Double)) -> GorselDonusumu {
        let s = max(1, d.olcek)
        guard s > 1.001 || resim.h * s > kutu.h else { return GorselDonusumu() }
        let enAzX = min(0, kutu.w - resim.w * s)
        let enAzY = min(0, kutu.h - resim.h * s)
        return GorselDonusumu(olcek: s, x: min(0, max(enAzX, d.x)), y: min(0, max(enAzY, d.y)))
    }

    /// `magnify(X, Y)`: dokunulan nokta kutunun ortasına gelir (2.4 kat); yakınsa sıfırlanır
    public static func dokun(_ simdiki: GorselDonusumu, nokta: (x: Double, y: Double), kutu: (w: Double, h: Double),
                             resim: (w: Double, h: Double)) -> GorselDonusumu {
        guard !simdiki.yakin else { return GorselDonusumu() }
        // Ölçek 1'de görselin içindeki nokta (görsel kutudan uzunsa sınırlı kayma da hesaba katılır)
        let gx = nokta.x - simdiki.x, gy = nokta.y - simdiki.y
        let s = dokunmaOlcegi
        return sinirla(GorselDonusumu(olcek: s, x: kutu.w / 2 - gx * s, y: kutu.h / 2 - gy * s), kutu: kutu, resim: resim)
    }

    /// Sürükleme: başlangıçtaki dönüşüme parmağın yolu eklenir ve sınırlanır
    public static func surukle(_ bas: GorselDonusumu, dx: Double, dy: Double, kutu: (w: Double, h: Double),
                               resim: (w: Double, h: Double)) -> GorselDonusumu {
        sinirla(GorselDonusumu(olcek: bas.olcek, x: bas.x + dx, y: bas.y + dy), kutu: kutu, resim: resim)
    }

    /// Çimdik: parmakların ortası yerinde kalır (1…6)
    public static func cimdik(_ bas: GorselDonusumu, oran: Double, merkez: (x: Double, y: Double), kutu: (w: Double, h: Double),
                              resim: (w: Double, h: Double), enCok: Double = 6) -> GorselDonusumu {
        let s = min(enCok, max(1, bas.olcek * oran))
        let k = s / bas.olcek
        let x = merkez.x - (merkez.x - bas.x) * k
        let y = merkez.y - (merkez.y - bas.y) * k
        return sinirla(GorselDonusumu(olcek: s, x: x, y: y), kutu: kutu, resim: resim)
    }

    /// `inspect(n)`: numarasız incelemede ayrıntının kadrajı. Görsel kutunun genişliğinde çizilir; ölçek kutuyu dikeyde
    /// doldurur ve ayrıntıyı kutunun %92'sine sığdırır (en çok 4). Ayrıntının ortası kutunun ortasına gelir, kenarlarda
    /// sınırlanır.
    public static func incelemeKadraji(_ n: AyrintiNoktasi, kutu: (w: Double, h: Double), oran: Double) -> GorselDonusumu {
        guard kutu.w > 0, kutu.h > 0, oran > 0 else { return GorselDonusumu() }
        let r = kutu.w / oran
        let sigdir = min(incelemeEnCok, incelemePayi / max(n.w, 0.02), incelemePayi * kutu.h / (r * max(n.h, 0.02)))
        let s = max(1, kutu.h / r, sigdir)
        let x = kutu.w * (0.5 - s * (n.x + n.w / 2))
        let y = kutu.h / 2 - r * s * (n.y + n.h / 2)
        return sinirla(GorselDonusumu(olcek: s, x: x, y: y), kutu: kutu, resim: (kutu.w, r))
    }

    /// `onpointerup`: yatay kaydırma yeterince uzun ve yataysa +1 (sonraki) ya da −1 (önceki); değilse nil.
    /// `dx`, `dy` parmağın yolu (sağa kaydırma artı).
    public static func kaydirma(dx: Double, dy: Double) -> Int? {
        guard abs(dx) > kaydirmaEsigi, abs(dx) > kaydirmaOrani * abs(dy) else { return nil }
        return dx < 0 ? 1 : -1
    }

    /// Üstteki sayaç: "01" ve "/ 36"
    public static func sayac(_ i: Int, _ toplam: Int) -> (sira: String, toplam: String) {
        (iki(i + 1), "/ \(iki(toplam))")
    }

    /// İncelemenin ilerleme çizgisi (0…1)
    public static func ilerleme(_ n: Int, _ toplam: Int) -> Double {
        toplam > 0 ? min(1, max(0, Double(n + 1) / Double(toplam))) : 0
    }

    /// Seçkideki eseri tüm koleksiyonda kalıcı kimliğiyle bulur (`anahtar`, yoksa QID). Bulunamazsa nil.
    public static func sira(_ e: Eser, tumu: [Eser]) -> Int? {
        if let i = tumu.firstIndex(where: { $0.anahtar == e.anahtar }) { return i }
        if let q = e.qid, !q.isEmpty { return tumu.firstIndex { $0.qid == q } }
        return nil
    }

    /// Kaynak satırı: "Müze · Kaynak" (müze yoksa "Eser · Kaynak")
    public static func kaynakSatiri(_ e: Eser) -> String {
        let m = e.muze.trimmingCharacters(in: .whitespacesAndNewlines)
        return (m.isEmpty ? "Eser" : m) + " · Kaynak"
    }

    /// Uzun başlık küçülür (`a.name.length > 50`)
    public static func uzunBaslik(_ ad: String) -> Bool { ad.count > 50 }

    private static func iki(_ n: Int) -> String { n < 10 ? "0\(n)" : "\(n)" }
}
