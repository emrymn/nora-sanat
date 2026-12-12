// Yeni (sitede yok): Nora-Inceleme öneri 12 "Puanın yanına görsel bir hatıra ekle". Grup sonunda tüm sergi
// tekrarlanmaz; gruptan tek eser ve bir bakış sorusu gösterilir. Puanı, sergiyi ve kilitleri değiştirmez.
import Foundation

public enum GrupHatirasi {
    /// Turda sorulan eserler (sanatçı kimliği, ilk cevap doğru mu), soruluş sırasıyla. Hatalı turda en çok
    /// karıştırılan sanatçının ilk yanlış eseri (eşitlikte önce yanlış yapılan); hatasız turda son sorulan eser.
    public static func sec(_ sergi: [(id: String, dogru: Bool)]) -> Int? {
        guard !sergi.isEmpty else { return nil }
        var yanlis = [String: Int]()
        for s in sergi where !s.dogru { yanlis[s.id, default: 0] += 1 }
        guard let enCok = yanlis.values.max() else { return sergi.count - 1 }
        return sergi.indices.first { !sergi[$0].dogru && yanlis[sergi[$0].id] == enCok }
    }

    /// Bakış sorusu: sanatçının "Nasıl tanırım?" ipucunun ilk cümlesi (yoksa boş)
    public static func bakis(_ ipucu: String) -> String {
        CevapYazilari.ilkIpucu(ipucu).ilk
    }
}
