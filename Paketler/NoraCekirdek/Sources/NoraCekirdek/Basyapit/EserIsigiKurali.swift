// Z17 · Başyapıtlar detayında ışık animasyonu. Kaynak: Emre'nin yüklediği Atlas-Metinler-ve-Animasyon-Claude.zip
// (05-Animasyon: Claude.txt, Isik.js, EserIsigi.swift, Atlas-Isik.html, Atlas-Isik-Tam.mp4). Çizim arayüzde
// (NoraSanat/Ekranlar/Galeri/EserIsigi.swift); hangi eserde, hangi bölgelerle ve ne kadar süre oynadığı burada.
import Foundation

public enum EserIsigiKurali {
    /// Kendi hareketi olan dört eser: Yıldızlı Gece, Arnolfini Portresi, Çığlık, Mona Lisa
    public static let ozelEserler: Set<String> = ["Q45585", "Q220859", "Q471379", "Q12418"]
    /// Açılış animasyonu (`time < 4.9`) ve seçili ayrıntı vurgusu (`1.55`) süreleri (sn)
    public static let acilisSuresi = 4.9
    public static let secimSuresi = 1.55
    /// Açılışta sırayla aydınlanan bölge sayısı (özel hareketi olmayan eserlerde)
    public static let acilisBolgeSayisi = 3

    public static func sure(secim: Int?) -> Double { secim == nil ? acilisSuresi : secimSuresi }

    /// Ayrıntı kaydının noktaları, 0–1 aralığında sol üst başlangıçlı dikdörtgenler (`x/y/w/h`). Geçersiz (boyu
    /// sıfır ya da aralık dışı) nokta sırayı bozmasın diye sıfır dikdörtgen olarak kalır; çizim onu atlar.
    public static func bolgeler(_ noktalar: [AyrintiNoktasi]) -> [CGRect] {
        noktalar.map { n in
            let gecerli = n.w > 0 && n.h > 0 && n.x >= 0 && n.y >= 0 && n.x + n.w <= 1.0001 && n.y + n.h <= 1.0001
            return gecerli ? CGRect(x: n.x, y: n.y, width: n.w, height: n.h) : .zero
        }
    }

    /// Animasyon gösterilir mi? Kaydı olmayan eserde yok. Kayıt başka bir görsel için işaretlendiyse (kullanıcı
    /// görseli değiştirdi) noktalar bu resme denk düşmez: yok.
    /// - Parameters:
    ///   - kayitGorseli: ayrıntı kaydının `gorsel` alanı (yerel ad; boşsa eserin kendi görseli sayılır)
    ///   - gosterilenGorsel: ekrandaki görselin yerel adı (bilinmiyorsa nil)
    public static func gosterilir(anahtar: String, noktalar: [AyrintiNoktasi], kayitGorseli: String,
                                  gosterilenGorsel: String?) -> Bool {
        guard !noktalar.isEmpty else { return false }
        if !kayitGorseli.isEmpty, let g = gosterilenGorsel, g != kayitGorseli { return false }
        if ozelEserler.contains(anahtar) { return true }
        return bolgeler(noktalar).contains { $0.width > 0 }
    }
}
