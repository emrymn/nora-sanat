// Z15b (Emre, 2026-12-15: "dinleme özelliği olan her şeyi çıkar, kulaklık sembolü falan; seslendirmeyi yapınca geri
// koyarız"): Atlas toplu metinlerle eski ses kayıtları metinlerle uyuşmuyor. Bütün dinleme girişleri bu bayrağa bağlı:
// hikâyelerde Dinle/kulaklık (okuma, kapak, satır, sanatçı kartı, dizi), "Dinleyerek bak" (Görüntüleyici, eser detayı,
// Bugün kapağı ve menüsü) ve adın okunuşu (hoparlör). Yeni kayıtlar gelince `acik = true` yapmak hepsini geri getirir;
// ses kodu (çalarlar, `DinleEkrani`, `AdOkuyucu`) silinmedi.
enum SesOzelligi {
    static let acik = false
}
