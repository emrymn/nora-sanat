// Kaynak: sanat-atlasi data/biyografiler.json ({sanatcilar: {id: {metin, dil, kaynak: {ad, url}}}})
// Z5a (Atlas-Sanatci-Paket, madde 3): sanatçı sayfasında biyografi özeti ve "Biyografiyi oku" ile tam metin, kaynağıyla.
// Z15 (Atlas toplu metin paketi, 03-Biyografiler): `eserler` biyografinin altında gösterilen eserlerin anahtarları
// (Q numarası ya da "sanatçı|özgün başlık", `eser_notlari.json`'daki gibi), sırası korunur. Eser notu ayrı kalır
// (eser detayında); biyografiye eklenmez.
import Foundation

/// Bir sanatçının kısa biyografisi (Vikipedi giriş bölümü ya da çevirisi)
public struct Biyografi: Equatable, Sendable {
    public let metin: String
    public let kaynakAd: String
    public let kaynakUrl: URL?
    /// Z15: biyografinin altındaki eserlerin anahtarları, sırayla
    public let eserler: [String]

    public init(metin: String, kaynakAd: String, kaynakUrl: URL?, eserler: [String] = []) {
        self.metin = metin; self.kaynakAd = kaynakAd; self.kaynakUrl = kaynakUrl; self.eserler = eserler
    }

    /// Z15: anahtarların katalogdaki eserleri, anahtar sırasıyla (bulunamayan atlanır, aynı eser bir kez). Q numarası
    /// `qid` ile, "sanatçı|başlık" sanatçının eserinin özgün başlığıyla (`eserNotu`'nun kuralı) eşleşir.
    public static func eserleriBul(_ anahtarlar: [String], sanatci sid: String, eserler: [Eser]) -> [Eser] {
        var gorulen = Set<String>()
        return anahtarlar.compactMap { a -> Eser? in
            let e: Eser?
            if let bolu = a.firstIndex(of: "|") {
                let s = String(a[..<bolu]), b = String(a[a.index(after: bolu)...])
                e = s == sid ? eserler.first { $0.baslik == b } : nil
            } else {
                e = eserler.first { $0.qid == a }
            }
            guard let e, gorulen.insert(e.anahtar).inserted else { return nil }
            return e
        }
    }

    /// `biyografiler.json` → sanatçı kimliğine göre; metni boş olanlar alınmaz
    public static func oku(_ j: JSONDeger?) -> [String: Biyografi] {
        var sonuc: [String: Biyografi] = [:]
        for (id, b) in j?["sanatcilar"]?.nesne?.sozluk ?? [:] {
            guard let m = b["metin"]?.metin?.trimmingCharacters(in: .whitespacesAndNewlines), !m.isEmpty else { continue }
            sonuc[id] = Biyografi(metin: m, kaynakAd: b["kaynak"]?["ad"]?.metin ?? "",
                                  kaynakUrl: b["kaynak"]?["url"]?.doluMetin.flatMap(URL.init(string:)),
                                  eserler: (b["eserler"]?.dizi ?? []).compactMap(\.doluMetin))
        }
        return sonuc
    }

    /// Paragraflar (boş satırlar atılır)
    public var paragraflar: [String] {
        metin.split(whereSeparator: \.isNewline).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    /// Cümleler: nokta / ünlem / soru işaretinden sonra boşluk ve büyük harf (ya da tırnak) gelen yerden bölünür.
    /// "29 Temmuz 1890), Hollandalı" gibi parantezler ve "St. Rémy" gibi kısaltmalar (ardından küçük harf ya da tek
    /// büyük harf + nokta) bölünmez.
    public static func cumleler(_ m: String) -> [String] {
        var sonuc: [String] = []
        var simdiki = ""
        let k = Array(m)
        var i = 0
        while i < k.count {
            simdiki.append(k[i])
            if ".!?".contains(k[i]), i + 2 < k.count, k[i + 1] == " " {
                let sonraki = k[i + 2]
                let oncekiKelime = simdiki.split(separator: " ").last.map(String.init) ?? ""
                // "St.", "Dr.", "J." gibi kısaltmalar: tek harf ya da 2–3 harfli büyük harfle başlayan
                let kisaltma = oncekiKelime.count <= 3 && oncekiKelime.first?.isUppercase == true
                if (sonraki.isUppercase || sonraki == "\"" || sonraki == "“") && !kisaltma {
                    sonuc.append(simdiki.trimmingCharacters(in: .whitespaces))
                    simdiki = ""
                    i += 2
                    continue
                }
            }
            i += 1
        }
        let son = simdiki.trimmingCharacters(in: .whitespaces)
        if !son.isEmpty { sonuc.append(son) }
        return sonuc
    }

    /// Profildeki özet: ilk paragrafın baştan cümleleri, en az `enAz` karaktere ulaşana kadar (en çok `enCok`).
    /// Tek cümle `enCok`'tan uzunsa kelime sınırında kesilip "…" eklenir. Metin uydurulmaz; yalnız kısaltılır.
    public func ozet(enAz: Int = 220, enCok: Int = 380) -> String {
        guard let ilk = paragraflar.first else { return "" }
        var sonuc = ""
        for c in Self.cumleler(ilk) {
            let aday = sonuc.isEmpty ? c : sonuc + " " + c
            if aday.count > enCok, !sonuc.isEmpty { break }
            sonuc = aday
            if sonuc.count >= enAz { break }
        }
        if sonuc.count > enCok {
            let kes = sonuc.prefix(enCok)
            let sinir = kes.lastIndex(of: " ") ?? kes.endIndex
            sonuc = String(kes[..<sinir]).trimmingCharacters(in: CharacterSet(charactersIn: " ,;:–-")) + "…"
        }
        return sonuc
    }

    /// Özet metnin tamamı mı (öyleyse "Biyografiyi oku" gösterilmez)
    public var ozetTamami: Bool { ozet() == metin }
}
