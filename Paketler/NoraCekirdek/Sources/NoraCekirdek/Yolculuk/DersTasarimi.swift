// Kaynak: Atlas-Ders-Eser-Claude paketi, 01-Ders (BASLA.txt; Ders.js `intro`, `pick`, `turnTo`, `question`, `arch`,
// `answer`, `advance`, `decor`; Ders.css `.intro`, `.quiz`, `.arch`, `.result`, `@media (max-height:765px)`; Tanitim.jpg,
// Kemerler.jpg, Tanitim.mp4, Soru-Cevap.mp4). Sitede yok; uygulamaya özel (Z9). Prototipteki örnek sanatçılar, eserler,
// soru sayısı ve "Nasıl tanırım?" metinleri alınmadı: hepsi turun kendi verisinden gelir.
import Foundation

/// Yolculuk dersinin (bölüm turu) tanıtım ve soru ekranlarının arayüzden bağımsız kuralları
public enum DersTasarimi {
    // MARK: Üst yazılar

    /// Seviyenin kısa adı ("Kolay", "Orta", "Zor"); tanıtım turunda tanıtılan seviye
    public static func seviyeAdi(_ s: BolumSeviyesi) -> String {
        switch s.anahtar {
        case "orta": return "Orta"
        case "zor": return "Zor"
        default: return "Kolay"
        }
    }

    /// Başlığın iki satırı: büyük harfli dönem ("KUZEY RÖNESANSI") ve "2. Bölüm · Orta" (tek bölümlü dönemde
    /// yalnız seviye)
    public static func ustYazilar(akim: String, no: Int, bolumSayisi: Int, seviye: BolumSeviyesi) -> (ust: String, alt: String) {
        let ust = akim.uppercased(with: Locale(identifier: "tr_TR"))
        let sv = seviyeAdi(seviye)
        return (ust, bolumSayisi > 1 ? "\(no). Bölüm · \(sv)" : sv)
    }

    // MARK: Tanıtım

    /// Küçük görsellerde seçim: uçlarda sarar (`(j+5)%5`)
    public static func secim(_ j: Int, adet: Int) -> Int {
        guard adet > 0 else { return 0 }
        return ((j % adet) + adet) % adet
    }

    /// Tablonun üstünde yana kaydırma (`touchend`, 45 px): sağa önceki (-1), sola sonraki (+1); kısa ya da dikeyse nil
    public static func kaydirma(dx: Double, dy: Double = 0) -> Int? {
        guard abs(dx) > 45, abs(dx) > abs(dy) else { return nil }
        return dx > 0 ? -1 : 1
    }

    /// Eser değişince yeni görselin geldiği yön (`--dir`: `sign(j - work)`)
    public static func yon(eski: Int, yeni: Int) -> Int { yeni == eski ? 0 : (yeni > eski ? 1 : -1) }

    /// "Sanatçı 1 / 5"
    public static func sanatciSayaci(_ konum: Int, _ toplam: Int) -> String {
        "Sanatçı \(min(konum + 1, max(toplam, 1))) / \(max(toplam, 1))"
    }

    /// Alttaki düğme: sıradaki sanatçı, son sanatçıda "Teste başla"; soru yoksa haritaya dönülür
    public static func tanitimDugmesi(son: Bool, soruSayisi: Int) -> String {
        if !son { return "Sıradaki sanatçı" }
        return soruSayisi > 0 ? "Teste başla" : "Haritaya dön"
    }

    /// "Teste geç": tanıtımın geri kalanı atlanıp sorular açılır (son sanatçıda ve soru yokken gerekmez)
    public static func testeGecGorunur(son: Bool, soruSayisi: Int) -> Bool { !son && soruSayisi > 0 }

    /// İlerleme çizgisi (`track`): ilk `konum + 1` parça dolu
    public static func cizgi(_ konum: Int, _ toplam: Int) -> [Bool] {
        (0..<max(toplam, 0)).map { $0 <= konum }
    }

    // MARK: Adlar

    /// Ad parçaları (`<em>ilk</em> kalan`, parantezli ek ayrı satırda küçük): "Hans Holbein (Genç)" → Hans · Holbein ·
    /// (Genç). Tek sözcüklü adda italik kısım boş kalır.
    public static func ad(_ ad: String) -> (ilk: String, kalan: String, ek: String?) {
        var ana = ad.trimmingCharacters(in: .whitespacesAndNewlines)
        var ek: String?
        if ana.hasSuffix(")"), let ac = ana.lastIndex(of: "("), ac > ana.startIndex {
            let e = String(ana[ac...])
            let once = ana[..<ac].trimmingCharacters(in: .whitespaces)
            if !once.isEmpty { ek = e; ana = once }
        }
        let k = ana.split(separator: " ", maxSplits: 1).map(String.init)
        guard k.count == 2 else { return ("", ana, ek) }
        return (k[0], k[1], ek)
    }

    // MARK: Soru

    /// Portrelerin açılış sırası (`--delay: .12s + i × 85ms`), saniye
    public static func portreGecikmesi(_ i: Int) -> Double { 0.12 + Double(i) * 0.085 }

    /// Cevaptan sonraki etiket: "Doğru yanıt" / "Yanlış · Doğru yanıt" / ("Bilmiyorum"da) "Eserin sanatçısı"
    public static func sonucEtiketi(dogru: Bool, bilmiyorum: Bool) -> String {
        dogru ? "Doğru yanıt" : bilmiyorum ? "Eserin sanatçısı" : "Yanlış · Doğru yanıt"
    }

    /// Cevaptan sonraki düğme: karışık kartta akım sorusu, son kartta "Sonuçları gör", yoksa "Sonraki soru"
    public static func sonrakiDugmesi(akimBekliyor: Bool, son: Bool) -> String {
        akimBekliyor ? "Hangi akım?" : son ? "Sonuçları gör" : "Sonraki soru"
    }

    /// Cevaptan sonra şıkların durumu: seçilen yanlışsa işaretlenir, doğru olan kazanır, ötekiler söner
    public enum SikDurumu: Equatable, Sendable { case bekliyor, dogru, yanlis, sonuk }

    public static func sikDurumu(_ deger: String, dogru: String, secilen: String?, cevaplandi: Bool) -> SikDurumu {
        guard cevaplandi else { return .bekliyor }
        if deger == dogru { return .dogru }
        if deger == secilen { return .yanlis }
        return .sonuk
    }

    // MARK: Ölçüler

    /// Kısa ekran (`@media (max-height: 765px)`)
    public static func kisa(_ ekranYuksekligi: Double) -> Bool { ekranYuksekligi <= 765 }

    /// Tanıtımdaki tablonun yüksekliği: `max(186, 100dvh − 500 − güvenli alanlar)` (kısa ekranda 145 / 458)
    public static func tanitimTabloYuksekligi(ekran: Double, guvenli: Double) -> Double {
        kisa(ekran) ? max(145, ekran - 458 - guvenli) : max(186, ekran - 500 - guvenli)
    }

    /// Sorudaki tablonun yüksekliği: `max(157, 100dvh − 390 − güvenli alanlar)` (≤ 745: 144 / 342)
    public static func soruTabloYuksekligi(ekran: Double, guvenli: Double) -> Double {
        ekran <= 745 ? max(144, ekran - 342 - guvenli) : max(157, ekran - 390 - guvenli)
    }

    // MARK: Süsler (SVG; `SVGCizim` ile okunur)

    /// `decor(quiz)`: tanıtımda iki yanda yapraklı dal, soruda 36 taç yaprağı; ikisinde de üç halka
    public static func sus(soru: Bool) -> String {
        func r(_ n: Int, _ f: (Int) -> String) -> String { (0..<n).map(f).joined() }
        func s(_ x: Double) -> String { String(format: "%.3f", x) }
        let ici: String
        if soru {
            ici = r(36) { j in
                "<g transform=\"rotate(\(j * 10))\"><path d=\"M0 -75 Q-2 -132 -13 -164 Q-14 -194 0 -210 Q14 -194 13 -164 Q2 -132 0 -75M0 -124 L0 -202 M-8 -171 Q-11 -187 0 -202 Q11 -187 8 -171\"/></g>"
            }
        } else {
            ici = r(2) { j in
                "<g transform=\"scale(\(j == 1 ? -1 : 1) 1)\"><path d=\"M-220 160C-86 84 -231 30 -132 -120Q-111 -158 -147 -164Q-163 -165 -160 -147Q-154 -137 -148 -150\"/>"
                    + r(10) { i in
                        "<g transform=\"translate(\(s(-162 + 15 * sin(Double(i - 2) * 0.54))) \(112 - i * 23)) rotate(\(i * 6 - 25))\"><path d=\"M0 0 Q-40 -3 -48 -35Q-14 -32 0 0Q-20 -20 -48 -35M0 0Q30 -3 32 -39Q2 -27 0 0L32 -39M-9 -8L-17 -21M-18 -15L-27 -27M-13 -11L-28 -14M13 -16L15 -25M18 -21L26 -24\"/></g>"
                    } + "</g>"
            }
        }
        let halkalar = r(3) { j in
            let y = soru ? 179 + j * 16 : 180 + j * 4
            return "<path d=\"M\(y) 0A\(y) \(y) 0 1 1 -\(y) 0A\(y) \(y) 0 1 1 \(y) 0\"/>"
        }
        return "<svg viewBox=\"-240 -218 480 436\"><g>" + ici + halkalar + "</g></svg>"
    }

    /// `arch(n)`: portrenin altın kemeri (84 × 123): 13 yaprak, üç kemer çizgisi, taban, üstte yıldız, altta elmas
    public static let kemer: String = {
        let yapraklar = (0..<13).map { j in
            "<g transform=\"rotate(\((j - 6) * 13) 42 52)\"><path d=\"M42 15 Q35 8 42 3 Q49 8 42 15Z\"/></g>"
        }.joined()
        return "<svg viewBox=\"0 0 84 123\"><g>" + yapraklar
            + "<path d=\"M1 117V54a41 41 0 0 1 82 0v63M4 117V54a38 38 0 0 1 76 0v63M6 117V55a36 36 0 0 1 72 0v62M0 117h84M3 120h78\"/>"
            + "<path fill-opacity=\"1\" d=\"M42 7l2 7 6 2-6 2-2 7-2-7-6-2 6-2zM38 120l4-3 4 3-4 3z\"/>"
            + "<path d=\"M1 72h5M1 74h5M78 72h5M78 74h5M1 111h5M78 111h5\"/>"
            + "</g></svg>"
    }()
}
