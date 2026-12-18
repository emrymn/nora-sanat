// Z22a · Sanatçının kitaplığı (Atlas-Claude-Dore 01: Dore.html, Dore-Kaynak.txt, katalog.json)
// Kitap resimleyen sanatçılarda (şimdilik Gustave Doré) sanatçı sayfasının eser bölümü "Kitaplar" ve
// "Tablolar ve çizimler" olur. Veri `kitapliklar.json` (paket kaynağı; `Testler/kitaplik/donustur.mjs` üretir:
// tasarımın sırası ve metinleri + sanat-atlasi #322'nin doğrulanmış görselleri). Kimlik görselin kendisidir
// (`Gorsel.anahtar`), örnek sıra numarası değil; katalog bu eserleri getirirse katalogdaki eser kullanılır.
// Kitaplık yalnız sanatçı katalogda varsa açılır (`GaleriKatalogu.kitapliklar`); öbür sanatçıların akışı değişmez.
import Foundation

/// `kitapliklar.json`'un kendisi
public struct KitaplikVerisi: Codable, Sendable {
    public struct Kayit: Codable, Sendable, Equatable {
        /// Eserin anahtarı (`Gorsel.anahtar`)
        public let a: String
        public let b: String
        /// Kitapta yeri (kanto, bölüm) ya da tablonun yılı; yoksa nil
        public let y: String?
        /// Müze (yalnız tasarımda yazılıysa)
        public let m: String?
        public let g: Gorsel
    }

    public struct Kitap: Codable, Sendable {
        public let id, ad, yazar: String
        public let yil: Int
        /// Bez kapağın rengi (RRGGBB)
        public let renk: String
        public let tanitim: String
        public let eserler: [Kayit]
    }

    public struct KonuBagi: Codable, Sendable {
        /// Sitenin konu kimliği (data/ikonografi.json)
        public let k: String
        /// Tasarımdaki adı (site adı yoksa)
        public let ad: String
        public let a: String
    }

    /// Bir eserden ötekine bağ ("Doré’nin Paolo ile Francesca tablosu →")
    public struct Ilgili: Codable, Sendable {
        public let a, h, yazi: String
    }

    /// Kitabın son eserinden sonraki kitaba geçiş ("Araf ve Cennet’e geç →")
    public struct Gecis: Codable, Sendable {
        public let kitap, hedef, yazi: String
    }

    public struct Baglanti: Codable, Sendable {
        public let sid, a: String
    }

    public struct HikayeBagi: Codable, Sendable {
        public let sid, q: String
    }

    /// İki eser yan yana (Newgate avlusu: Doré'nin gravürü ve Van Gogh'un tablosu)
    public struct Karsilastirma: Codable, Sendable {
        public let kitap, yazi, baslik, metin: String
        public let dore: Kayit
        public let karsi: Baglanti
        public let hikaye: HikayeBagi
    }

    public struct Sanatci: Codable, Sendable {
        public let kitaplar: [Kitap]
        public let tablolar: [Kayit]
        public let konular: [KonuBagi]
        public let ilgili: [Ilgili]
        public let gecisler: [Gecis]
        public let karsilastirma: Karsilastirma?
    }

    public let surum: Int
    public let kaynak: String
    public let kitapliklar: [String: Sanatci]

    /// Hikâyedeki eserden kitaplığın karşılaştırmasına bağ (Van Gogh'un hikâyesi, Q1132723 → Doré'nin bağlantıları).
    /// Paragraf sırasına değil eserin kimliğine bağlı. Kitaplığın sanatçısı ve yazı; yoksa nil.
    public func hikayeBagi(sanatci: String, qid: String) -> (sid: String, yazi: String)? {
        for (sid, k) in kitapliklar.sorted(by: { $0.key < $1.key }) {
            if let c = k.karsilastirma, c.hikaye.sid == sanatci, c.hikaye.q == qid {
                return (sid, "Doré’nin gravürüyle karşılaştır")
            }
        }
        return nil
    }

    public static let paket: KitaplikVerisi? = {
        guard let url = Bundle.module.url(forResource: "kitapliklar", withExtension: "json"),
              let d = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(KitaplikVerisi.self, from: d)
    }()
}

/// Katalogla eşleşmiş kitaplık: ekranlar bunu kullanır
public struct SanatciKitapligi: Sendable {
    public struct Kitap: Identifiable, Sendable {
        public let id, ad, yazar: String
        public let yil: Int
        public let renk: String
        public let tanitim: String
        public let eserler: [Eser]
        /// Eserlerin kitaptaki yeri (`eserler` ile aynı sırada; yoksa "")
        public let yerler: [String]
    }

    public struct KonuBagi: Identifiable, Sendable {
        public let konu: String
        public let ad: String
        public let eser: Eser
        /// Eser bir kitaptaysa kitabın kimliği; tabloysa nil
        public let kitap: String?
        public var id: String { konu + "|" + eser.anahtar }
    }

    public struct Karsilastirma: Sendable {
        public let kitap, yazi, baslik, metin: String
        public let dore: Eser
        public let karsi: Eser
        public let hikayeSanatcisi: String
        public let hikayeQid: String
    }

    public let sid: String
    /// Yayın yılına göre; aynı yıl katalog sırasıyla
    public let kitaplar: [Kitap]
    public let tablolar: [Eser]
    public let konular: [KonuBagi]
    public let karsilastirma: Karsilastirma?
    let ilgiliHarita: [String: (eser: Eser, yazi: String)]
    let gecisHarita: [String: (hedef: String, yazi: String)]
    let yerHarita: [String: (kitap: Int, sira: Int)]

    public var gravurSayisi: Int { kitaplar.reduce(0) { $0 + $1.eserler.count } }
    /// Kitapların gravürleri sırayla, sonra tablolar
    public var hepsi: [Eser] { kitaplar.flatMap(\.eserler) + tablolar }

    public func kitap(_ id: String) -> Kitap? { kitaplar.first { $0.id == id } }

    /// Eserin kitabı ve kitaptaki sırası
    public func yer(_ anahtar: String) -> (kitap: Kitap, sira: Int)? {
        yerHarita[anahtar].map { (kitaplar[$0.kitap], $0.sira) }
    }

    public func ilgili(_ e: Eser) -> (eser: Eser, yazi: String)? { ilgiliHarita[e.anahtar] }

    /// Kitabın son eserinden sonra açılacak kitap
    public func gecis(kitap id: String) -> (kitap: Kitap, yazi: String)? {
        guard let g = gecisHarita[id], let k = kitap(g.hedef) else { return nil }
        return (k, g.yazi)
    }

    /// Görüntüleyicinin künyesine eklenecek satır: "Cehennem · Kanto 5 · 6 / 8"
    public func kunyeSatiri(_ e: Eser) -> String? {
        guard let y = yer(e.anahtar) else { return nil }
        let k = y.kitap, j = y.sira
        return [k.ad, k.yerler[j], "\(j + 1) / \(k.eserler.count)"].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    public func kunyeEkleri(_ k: Kitap) -> [String: String] {
        var m: [String: String] = [:]
        for e in k.eserler { m[e.anahtar] = kunyeSatiri(e) }
        return m
    }

    /// Aramada eserin alanları: kitap, yazar, yıl, eser, yer, müze, konular
    public func aramaAlanlari(_ e: Eser, konuAdi: (String) -> String? = { _ in nil }) -> [String] {
        var a = [e.gorunenAd, e.baslik, e.tarih, e.muze]
        if let y = yer(e.anahtar) { a += [y.kitap.ad, y.kitap.yazar, String(y.kitap.yil), y.kitap.yerler[y.sira]] }
        for b in konular where b.eser.anahtar == e.anahtar { a += [konuAdi(b.konu) ?? b.ad, b.ad] }
        return a.filter { !$0.isEmpty }
    }

    /// "Eserleri bul": kitap, yazar, eser, yer, müze ya da konu adında geçen eserler (Türkçe harf ayrımsız, her kelime)
    public func ara(_ sorgu: String, konuAdi: (String) -> String? = { _ in nil }) -> [Eser] {
        let kelimeler = GaleriAramasi.normallestir(sorgu).split(separator: " ")
        guard !kelimeler.isEmpty else { return hepsi }
        return hepsi.filter { e in
            let metin = GaleriAramasi.normallestir(aramaAlanlari(e, konuAdi: konuAdi).joined(separator: " "))
            return kelimeler.allSatisfy { metin.contains($0) }
        }
    }

    /// Kayıtları katalogla eşleştirir: aynı anahtar, aynı görsel ya da aynı yerel ad katalogda varsa katalogdaki eser;
    /// yoksa katalog dışı eser (anahtarı görselin anahtarı, `sid` sanatçı). `karsiEserleri`: karşılaştırmadaki öbür
    /// sanatçının katalog eserleri (yoksa karşılaştırma gösterilmez).
    public static func cozumle(_ v: KitaplikVerisi.Sanatci, sid: String, katalogEserleri: [Eser],
                               adresler: GorselAdresleri, karsiEserleri: (String) -> [Eser]) -> SanatciKitapligi {
        /// kaydın anahtarı → eşleşen eser
        var kayitlar: [String: Eser] = [:]
        func eser(_ r: KitaplikVerisi.Kayit, tarih: String, yil: Int?) -> Eser {
            let ga = r.g.anahtar
            let yerelAd = r.g.k == Gorsel.yerelTur ? r.g.i : nil
            if let e = katalogEserleri.first(where: { e in
                e.anahtar == r.a || e.gorseller.contains { g in
                    g.anahtar == ga || (yerelAd != nil && adresler.yerelAd(g) == yerelAd)
                }
            }) {
                kayitlar[r.a] = e
                return e
            }
            var e = Eser(anahtar: r.a, kaynak: "kitaplik", kaynaklar: ["kitaplik"], baslik: r.b, tarih: tarih, yil: yil,
                         muze: r.m ?? "", kursKonu: nil, qid: nil, gorseller: [r.g], pekistirme: false, sl: 0)
            e.sid = sid
            kayitlar[r.a] = e
            return e
        }
        var kitaplar: [Kitap] = []
        var yerHarita: [String: (kitap: Int, sira: Int)] = [:]
        for k in v.kitaplar where !k.eserler.isEmpty {
            let eserler = k.eserler.map { eser($0, tarih: String(k.yil), yil: k.yil) }
            for (j, e) in eserler.enumerated() where yerHarita[e.anahtar] == nil { yerHarita[e.anahtar] = (kitaplar.count, j) }
            kitaplar.append(Kitap(id: k.id, ad: k.ad, yazar: k.yazar, yil: k.yil, renk: k.renk, tanitim: k.tanitim,
                                  eserler: eserler, yerler: k.eserler.map { $0.y ?? "" }))
        }
        let tablolar = v.tablolar.map { r in eser(r, tarih: r.y ?? "", yil: yilSayisi(r.y)) }
        func bul(_ a: String) -> Eser? { kayitlar[a] }
        let konular = v.konular.compactMap { b -> KonuBagi? in
            guard let e = bul(b.a) else { return nil }
            return KonuBagi(konu: b.k, ad: b.ad, eser: e, kitap: yerHarita[e.anahtar].map { kitaplar[$0.kitap].id })
        }
        var ilgili: [String: (eser: Eser, yazi: String)] = [:]
        for b in v.ilgili {
            if let a = bul(b.a), let h = bul(b.h) { ilgili[a.anahtar] = (h, b.yazi) }
        }
        var gecis: [String: (hedef: String, yazi: String)] = [:]
        for g in v.gecisler where kitaplar.contains(where: { $0.id == g.kitap }) && kitaplar.contains(where: { $0.id == g.hedef }) {
            gecis[g.kitap] = (g.hedef, g.yazi)
        }
        var karsilastirma: Karsilastirma?
        if let c = v.karsilastirma, kitaplar.contains(where: { $0.id == c.kitap }),
           let karsi = karsiEserleri(c.karsi.sid).first(where: { $0.anahtar == c.karsi.a }) {
            karsilastirma = Karsilastirma(kitap: c.kitap, yazi: c.yazi, baslik: c.baslik, metin: c.metin,
                                          dore: eser(c.dore, tarih: c.dore.y ?? "", yil: yilSayisi(c.dore.y)), karsi: karsi,
                                          hikayeSanatcisi: c.hikaye.sid, hikayeQid: c.hikaye.q)
        }
        return SanatciKitapligi(sid: sid, kitaplar: kitaplar, tablolar: tablolar, konular: konular,
                                karsilastirma: karsilastirma, ilgiliHarita: ilgili, gecisHarita: gecis, yerHarita: yerHarita)
    }

    static func yilSayisi(_ s: String?) -> Int? {
        guard let s, let r = s.range(of: "[0-9]{4}", options: .regularExpression) else { return nil }
        return Int(s[r])
    }
}

/// Kitaplığın ekran kuralları (Dore-Kaynak.txt)
public enum KitaplikDuzeni {
    /// `.paintings` ızgarasında her beşinci eserden ilki (1., 6., 11.…) iki sütun kaplar
    public static func genisMi(_ i: Int) -> Bool { i % 5 == 0 }

    /// Kapak başlığı 15 harften uzunsa 16 pt, değilse 19 pt
    public static func kapakBaslikBoyu(_ ad: String) -> Double { ad.count > 15 ? 16 : 19 }

    /// "10 kitap · 47 gravür" / "Yıla göre · 19 eser"
    public static func ustYazi(kitap: Int, gravur: Int) -> String { "\(kitap) kitap · \(gravur) gravür" }
    public static func tabloUstYazisi(_ n: Int) -> String { "Yıla göre · \(n) eser" }

    /// Kitap sayfasının altındaki satır: "Kanto 5 · 6 / 8" (müze varsa araya)
    public static func altSatir(yer: String, muze: String, sira: Int, toplam: Int) -> String {
        [yer, muze, "\(sira + 1) / \(toplam)"].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    /// Kaydırma eşiği (`.mat` üzerinde yatay 40 pt)
    public static let kaydirmaEsigi: Double = 40

    /// Yatay kaydırma kararı: −1 önceki, +1 sonraki, 0 yok (dikey ağırlıklıysa ya da eşiğin altındaysa)
    public static func kaydirma(dx: Double, dy: Double) -> Int {
        guard abs(dx) > kaydirmaEsigi, abs(dx) > abs(dy) else { return 0 }
        return dx < 0 ? 1 : -1
    }
}
