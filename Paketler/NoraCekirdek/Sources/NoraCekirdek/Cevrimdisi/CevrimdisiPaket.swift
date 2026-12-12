// Nora-Inceleme 06 (yeni, sitede yok): çevrimdışı görseller paket paket. Sitede tek seçenek bütün arşivdi (~21 GB).
import Foundation

/// İndirilecek kapsam. Paketler birleşimle indirilir: iki pakette ortak görsel bir kez iner, bir paket silinince
/// öbürünün ortak görseli kalır (telefonda kalan = kalan paketlerin birleşimi).
public enum CevrimdisiPaket: Codable, Sendable, Hashable, Identifiable {
    /// Bütün gösterilen görseller (eski "En büyük kopyalar")
    case hepsi
    /// Bir akımın sanatçılarının görselleri
    case donem(String)
    /// Koleksiyonum'daki eserlerin görselleri (o anki koleksiyon)
    case koleksiyon

    public var id: String {
        switch self {
        case .hepsi: return "hepsi"
        case .donem(let a): return "donem:" + a
        case .koleksiyon: return "koleksiyon"
        }
    }

    public var ad: String {
        switch self {
        case .hepsi: return "Tüm arşiv"
        case .donem(let a): return a
        case .koleksiyon: return "Koleksiyonum"
        }
    }

    /// Paketlerin birleşimi için sıralama: tüm arşiv önce (öbürlerini kapsar), sonra koleksiyon, sonra dönemler
    var sira: Int {
        switch self { case .hepsi: return 0; case .koleksiyon: return 1; case .donem: return 2 }
    }
}

extension SiteKatalogu {
    /// Paketlerin gösterilen görselleri (yerel anahtarlar, birleşim, eser önbelleği sırasıyla). Önbellek yoksa nil.
    /// - Parameter koleksiyon: Koleksiyonum'daki eser anahtarları (`KoleksiyonKaydi.a`)
    public func gosterilenGorseller(paketler: [CevrimdisiPaket], koleksiyon: Set<String>) -> [String]? {
        guard let onbellek else { return nil }
        if paketler.contains(.hepsi) { return gosterilenGorseller() }
        var akimlar = Set<String>()
        for p in paketler { if case .donem(let a) = p { akimlar.insert(a) } }
        var s: [String] = [], gorulen = Set<String>()
        for sid in onbellekSirasi where akimlar.contains(harita[sid]?.akim ?? "") {
            let l = kurallar.kopyalariAyikla(sid, kurallar.duzeltmeleriUygula(sid, kurallar.cikarilanlariAyikla(onbellek[sid] ?? [])))
            for e in l { for g in e.gorseller where gorulen.insert(g.yerelAnahtar).inserted { s.append(g.yerelAnahtar) } }
        }
        // Koleksiyon: eser sayfalarındaki birleşik liste (kurs eserleri dahil); yalnız işaretli eserler
        if paketler.contains(.koleksiyon), !koleksiyon.isEmpty {
            for sanatci in sanatcilar {
                for e in eserler(sanatci.id) where koleksiyon.contains(e.anahtar) {
                    for g in e.gorseller where gorulen.insert(g.yerelAnahtar).inserted { s.append(g.yerelAnahtar) }
                }
            }
        }
        return s
    }
}

extension CevrimdisiListe {
    /// Paketlerin listesi. Önbellek yoksa (görseller hesaplanamadı) yalnız tüm arşiv eski yoldan kurulur; öbür
    /// paketler boş ve `suzuldu` yanlış (telefondakiler silinmez).
    public init(katalog k: SiteKatalogu, paketler: [CevrimdisiPaket], koleksiyon: Set<String>) {
        if paketler.isEmpty {
            self.init(gorsel: k.gorsel, gosterilen: [])
        } else if let g = k.gosterilenGorseller(paketler: paketler, koleksiyon: koleksiyon) {
            self.init(gorsel: k.gorsel, gosterilen: g)
        } else if paketler.contains(.hepsi) {
            self.init(gorsel: k.gorsel, gosterilen: nil)
        } else {
            self.init(gorsel: k.gorsel, gosterilen: nil, bos: true)
        }
    }

    /// Bu listeden `mevcut`ta olmayanların tahmini boyu: paket eklenince gereken ek alan
    public func ekBayt(mevcut: CevrimdisiListe?) -> Double {
        let var_ = Set(mevcut?.telefonAdresleri ?? [])
        return telefonAdresleri.reduce(0) { var_.contains($1) ? $0 : $0 + tahminiBayt($1) }.rounded()
    }
}

public enum CevrimdisiPaketleri {
    /// Paket ekler (tüm arşiv eklenince öbürleri gereksizleşir; tüm arşiv varken başka paket eklenmez)
    public static func ekle(_ p: CevrimdisiPaket, _ l: [CevrimdisiPaket]) -> [CevrimdisiPaket] {
        if p == .hepsi { return [.hepsi] }
        if l.contains(.hepsi) || l.contains(p) { return l }
        return (l + [p]).sorted { $0.sira == $1.sira ? $0.id < $1.id : $0.sira < $1.sira }
    }

    public static func cikar(_ p: CevrimdisiPaket, _ l: [CevrimdisiPaket]) -> [CevrimdisiPaket] {
        l.filter { $0 != p }
    }
}
