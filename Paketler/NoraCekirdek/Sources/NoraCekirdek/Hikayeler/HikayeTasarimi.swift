// Z8 · Hikâyeler yeni tasarımı (Atlas-Hikayeler-Claude paketi; Emre onayladı): arayüzden bağımsız küçük kurallar.
// Kaynak: paketin Kaynak/Hikayeler.js ve Kaynak/Hikayeler.css (gömülü veriler yer tutucuyla).
import Foundation

public enum HikayeTasarimi {
    /// `title(i)`: başlığın son sözcüğü eğik (`baslik.replace(/(\S+)$/, '<em>$1</em>')`)
    public static func basligiBol(_ baslik: String) -> (on: String, son: String) {
        let s = baslik.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let bosluk = s.lastIndex(where: { $0.isWhitespace }) else { return ("", s) }
        return (String(s[...bosluk]), String(s[s.index(after: bosluk)...]))
    }

    /// `#hero { height: clamp(430px, 62dvh, 690px) }`
    public static func kapakYuksekligi(ekran: Double) -> Double { min(690, max(430, ekran * 0.62)) }

    /// `.book { width: min(39vw, 184px); aspect-ratio: .72 }`
    public static func kitapGenisligi(ekran: Double) -> Double { min(184, ekran * 0.39) }

    /// `--p: clamp(18px, 6vw, 32px)`
    public static func kenarPayi(ekran: Double) -> Double { min(32, max(18, ekran * 0.06)) }

    /// `clamp(a, v·vw, b)`
    public static func olcekli(_ ekran: Double, enAz: Double, vw: Double, enCok: Double) -> Double {
        min(enCok, max(enAz, ekran * vw / 100))
    }

    /// Okumadaki yazı boyları (`resizeText`: 20 → 22 → 24 → 18 → 20 …)
    public static let yaziBoylari: [Double] = [18, 20, 22, 24]
    public static let varsayilanYaziBoyu = 20.0

    public static func sonrakiYaziBoyu(_ b: Double) -> Double { b >= 24 ? 18 : min(24, b + 2) }

    /// Okuma ilerlemesi (`100 * scrollTop / (scrollHeight - clientHeight)`), 0…1
    public static func ilerleme(kayma: Double, icerik: Double, gorunen: Double) -> Double {
        let alan = icerik - gorunen
        guard alan > 1 else { return 0 }
        return min(1, max(0, kayma / alan))
    }

    /// Kitap kapağındaki ad: üstte eğik ad, altında büyük soyad (`<em>Vincent</em>van Gogh`). "van", "da", "de" gibi
    /// ekler soyadla kalır.
    public static func kitapAdi(_ ad: String) -> (ust: String, alt: String) {
        let sozler = ad.split(separator: " ").map(String.init)
        guard sozler.count > 1 else { return ("", ad) }
        let ekler: Set<String> = ["van", "von", "de", "da", "di", "del", "della", "der", "den", "du", "des", "ter", "le", "la", "y"]
        var bas = sozler.count - 1
        if let i = sozler.indices.dropFirst().first(where: { ekler.contains(sozler[$0]) }) { bas = i }
        return (sozler[..<bas].joined(separator: " "), sozler[bas...].joined(separator: " "))
    }

    /// İlk paragrafın başı: rakamla başlıyorsa rakamlar eğik ve büyük (`<em style="color:#ad7144;font-size:1.32em">`),
    /// değilse büyük ilk harf (`.first:first-letter`, baştaki tırnak ve ayraçlarla)
    public enum ParagrafBasi: Equatable, Sendable {
        case rakam(String, kalan: String)
        case harf(String, kalan: String)
        case yok
    }

    public static func paragrafBasi(_ p: String) -> ParagrafBasi {
        let s = p.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let ilk = s.first else { return .yok }
        if ilk.isNumber {
            let rakamlar = s.prefix { $0.isNumber }
            return .rakam(String(rakamlar), kalan: String(s.dropFirst(rakamlar.count)))
        }
        // CSS ::first-letter: baştaki noktalama da harfle birlikte büyür
        let noktalama = s.prefix { $0.isPunctuation }
        let kalan = s.dropFirst(noktalama.count)
        guard let harf = kalan.first, harf.isLetter else { return .yok }
        return .harf(String(noktalama) + String(harf), kalan: String(kalan.dropFirst()))
    }

    /// Kâğıt renkleri: paketin `--paper` (#f6efe2) ve `article.night` (#231e1a) paletleri; uygulamanın temasının
    /// (Gece/Gündüz) yerine Hikâyeler sekmesinde kullanılır. Bilinmeyen alanlar temanın kendisinden kalır.
    public static func kagit(gece: Bool) -> TemaRenkleri {
        var r = gece ? TemaRenkleri.gece : TemaRenkleri.gunduz
        func c(_ s: String) -> RGBA { RGBA(css: s) ?? RGBA(0.5, 0.5, 0.5) }
        if gece {
            r.zemin = c("#231e1a"); r.yuzey = c("#2c2621"); r.kenar = c("#3b322a")
            r.murekkep = c("#f6efdf"); r.murekkep2 = c("#d9ccb8"); r.murekkep3 = c("#b19f8a"); r.soluk = c("#8a7a69")
            r.notrKenar = c("rgba(226, 180, 131, 0.22)"); r.notrYuzey = c("rgba(255, 255, 255, 0.04)")
            r.pirinc = c("#e2b483"); r.pirincYazi = c("#231e1a")
            r.sekmeZemin = c("rgba(35, 30, 26, 0.92)"); r.ustDugme = c("rgba(255, 255, 255, 0.07)")
        } else {
            r.zemin = c("#f6efe2"); r.yuzey = c("#fbf7ef"); r.kenar = c("#e3d6c2")
            r.murekkep = c("#372b21"); r.murekkep2 = c("#5b4636"); r.murekkep3 = c("#806a58"); r.soluk = c("#a89584")
            r.notrKenar = c("#99734747"); r.notrYuzey = c("#331e0b0a")
            r.pirinc = c("#8a512d"); r.pirincYazi = c("#fbf6ef")
            r.sekmeZemin = c("rgba(246, 239, 226, 0.92)"); r.ustDugme = c("#331e0b0a")
        }
        return r
    }
}
