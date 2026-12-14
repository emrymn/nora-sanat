import Foundation

/// Z11c (Emre, iPhone 13 · 390 × 844): Galeri sayfaları ekrana sığsın, dipteki öğe sekme çubuğunun ve hızlı ayar
/// dilinin (dişli) altında kalmasın.
public enum SayfaSigdirma {
    /// Kabuk her sekmeye sekme çubuğu kadar alt pay ekler; çubuğun üstüne binen dil (28 pt, 8'i çubukta) bunun dışında
    /// kalıyordu. Galeri sayfaları bu kadar daha yukarıda biter.
    public static let dilPayi: Double = SekmeCubugu.Olcu.dilYukseklik - SekmeCubugu.Olcu.dilBindirme

    /// Tek ekranlık sayfada görselin en büyük yüksekliği: sayfadan metin ve sabit paylar düşülür; en az sayfanın `enAz`,
    /// en çok `enCok` oranı (metin çok uzunsa sayfa kayar).
    public static func gorselBoyu(sayfa: Double, metin: Double, sabit: Double, enAz: Double, enCok: Double) -> Double {
        guard sayfa > 0 else { return 0 }
        return min(sayfa * enCok, max(sayfa * enAz, sayfa - metin - sabit))
    }
}

extension KonuAlbumu {
    /// Z11c: Konular kapak sayfasında kemerli kapağın boyu sayfanın yüksekliğinden: kapağın dışındaki yazılar (açıklama,
    /// başlık, soru, "n eseri incele", ayraç, iki satır başlık, kaydırma ipucu) yaklaşık 350 pt (kısa ekranda 300).
    /// Önceden ekranın boyundan (`ekran − 554`) hesaplanıyordu; iPhone 13'te ipucu sekme çubuğunun altında kalıyordu.
    public static func kapakBoyu(sayfa: Double, kisa: Bool) -> Double {
        let boy = sayfa - (kisa ? 300 : 350)
        return kisa ? min(300, max(144, boy)) : min(375, max(176, boy))
    }
}
