// Z13 · Bugün yeni tasarımı. Beklenen değerler prototipin kendi hesabından: Testler/kahin/bugun_ton.mjs
// (Bugun-Ton.html `layout()`, `update()`, `load()`).
import XCTest

@testable import NoraCekirdek

final class BugunTonuTests: XCTestCase {
    struct Cevap: Decodable {
        struct Durum: Decodable {
            let y, k, exit, x, ry, w, glow, canvas, veil, title, name, body, wipe, rise, hero, clip, maskA, maskB,
                inside: Double
            let notes, shift: [Double]
        }
        struct Sahne: Decodable {
            let id: String
            let W, H, oran, yakin, adim, bindirme: Double
            let kirp, odak, tops: [Double]
            let noktalar, kareler: [[Double]]
            let durumlar: [Durum]
        }
        struct Bio: Decodable { let metin, ozet, devam: String }
        struct Ad: Decodable { let ad: String; let parca: [String] }
        let sahneler: [Sahne]
        let biyografiler: [Bio]
        let adlar: [Ad]
    }

    private func cevap() throws -> Cevap {
        let url = try XCTUnwrap(Bundle.module.url(forResource: "ton", withExtension: "json", subdirectory: "Ornekler/bugun"))
        return try JSONDecoder().decode(Cevap.self, from: Data(contentsOf: url))
    }

    private func sahne(_ s: Cevap.Sahne, azHareket: Bool = false) -> BugunSahnesi {
        BugunSahnesi(genislik: s.W, yukseklik: s.H, oran: s.oran, kirp: s.kirp, odak: (s.odak[0] / 100, s.odak[1] / 100),
                     yakin: s.yakin,
                     noktalar: s.noktalar.map { CGRect(x: $0[0], y: $0[1], width: $0[2], height: $0[3]) },
                     notUstleri: s.tops, azHareket: azHareket)
    }

    func testKamerayiPrototipGibiKurar() throws {
        let c = try cevap()
        XCTAssertEqual(c.sahneler.count, 18)
        for s in c.sahneler {
            let b = sahne(s)
            XCTAssertEqual(b.adim, s.adim, s.id)
            XCTAssertEqual(b.bindirme, s.bindirme, s.id)
            XCTAssertEqual(b.kareler.count, s.kareler.count, s.id)
            for (k, e) in zip(b.kareler, s.kareler) {
                XCTAssertEqual(k.x, e[0], accuracy: 1e-6, s.id)
                XCTAssertEqual(k.y, e[1], accuracy: 1e-6, s.id)
                XCTAssertEqual(k.w, e[2], accuracy: 1e-6, s.id)
                XCTAssertEqual(k.alan, e[3], accuracy: 1e-6, s.id)
            }
            XCTAssertTrue(b.kareler[1].butun)
            XCTAssertEqual(b.turYuksekligi, s.adim * Double(s.tops.count) + s.H + s.bindirme)
        }
    }

    func testKaydirmaIleriVeGeriAyniYoldan() throws {
        let c = try cevap()
        for s in c.sahneler {
            let b = sahne(s)
            for e in s.durumlar {
                let d = b.durum(e.y)
                let ad = "\(s.id) \(s.W)×\(s.H) y=\(e.y)"
                XCTAssertEqual(d.k, e.k, accuracy: 1e-9, ad)
                XCTAssertEqual(d.cikis, e.exit, accuracy: 1e-9, ad)
                XCTAssertEqual(d.resim.x, e.x, accuracy: 1e-6, ad)
                XCTAssertEqual(d.resim.y, e.ry, accuracy: 1e-6, ad)
                XCTAssertEqual(d.resim.w, e.w, accuracy: 1e-6, ad)
                XCTAssertEqual(d.parilti, e.glow, accuracy: 1e-9, ad)
                XCTAssertEqual(d.resimOpak, e.canvas, accuracy: 1e-9, ad)
                XCTAssertEqual(d.perde, e.veil, accuracy: 1e-9, ad)
                XCTAssertEqual(d.baslikOpak, e.title, accuracy: 1e-9, ad)
                XCTAssertEqual(d.adOpak, e.name, accuracy: 1e-9, ad)
                XCTAssertEqual(d.govdeOpak, e.body, accuracy: 1e-9, ad)
                XCTAssertEqual(d.silme, e.wipe, accuracy: 1e-9, ad)
                XCTAssertEqual(d.yukselme, e.rise, accuracy: 1e-9, ad)
                XCTAssertEqual(d.kapak, e.hero, accuracy: 1e-9, ad)
                XCTAssertEqual(d.kirpAlt, e.clip, accuracy: 1e-6, ad)
                XCTAssertEqual(d.maskeDolu, e.maskA, accuracy: 1e-6, ad)
                XCTAssertEqual(d.maskeSon, e.maskB, accuracy: 1e-6, ad)
                XCTAssertEqual(d.icBaslik, e.inside, accuracy: 1e-9, ad)
                for j in e.notes.indices {
                    XCTAssertEqual(d.notOpak(j), e.notes[j], accuracy: 1e-9, ad)
                    XCTAssertEqual(d.notKayma(j), e.shift[j], accuracy: 1e-9, ad)
                }
            }
            // Durum yalnız konumdan: aşağı inip geri çıkınca aynı değerler (yukarı kaydırma tersine çalışır)
            let ys = s.durumlar.map(\.y)
            XCTAssertEqual(ys.map { b.durum($0) }, ys.reversed().map { b.durum($0) }.reversed())
        }
    }

    func testHareketiAzaltYakinlasmaz() throws {
        let s = try XCTUnwrap(try cevap().sahneler.first)
        let b = sahne(s, azHareket: true)
        XCTAssertEqual(b.bindirme, 0)
        for k in b.kareler.dropFirst() {
            XCTAssertTrue(k.butun)
            XCTAssertLessThanOrEqual(k.w, s.W * 0.94 + 1e-9)
        }
        for y in stride(from: 0.0, through: b.turYuksekligi, by: 37) {
            let d = b.durum(y)
            XCTAssertEqual(d.cikis, 0)
            XCTAssertEqual(d.resimOpak, 1)
            XCTAssertEqual(d.perde, 1)
            XCTAssertEqual(d.silme, 0)
            XCTAssertEqual(d.notKayma(0), 0)
            // Ara değer yok: resim bir karenin aynısı
            XCTAssertTrue(b.kareler.contains { abs($0.w - d.resim.w) < 1e-6 })
        }
    }

    func testBiyografiOzetiVeDevami() throws {
        for b in try cevap().biyografiler {
            let r = BugunTonu.biyografi(b.metin)
            XCTAssertEqual(r.ozet, b.ozet)
            XCTAssertEqual(r.devam, b.devam)
        }
    }

    func testKagittakiAd() throws {
        for a in try cevap().adlar {
            let p = BugunTonu.kagitAdi(a.ad)
            XCTAssertEqual([p.ilk, p.son], a.parca, a.ad)
        }
    }

    func testOlculer() {
        // iPhone 13 (390 × 844, alt güvenli alan 34)
        XCTAssertEqual(BugunTonu.yan(390), 26.13, accuracy: 0.01)
        XCTAssertEqual(BugunTonu.kapakAdBoyu(genislik: 390, ad: "Vincent van Gogh", imzali: true), 43.68, accuracy: 0.01)
        XCTAssertEqual(BugunTonu.kapakAdBoyu(genislik: 390, ad: "Fra Angelico", imzali: false), 53.04, accuracy: 0.01)
        XCTAssertEqual(BugunTonu.kapakAdBoyu(genislik: 390, ad: "Giovanni Battista Gaulli", imzali: false), 41.73,
                       accuracy: 0.01)
        XCTAssertEqual(BugunTonu.kapakAdBoyu(genislik: 320, ad: "Jean-Auguste-Dominique Ingres", imzali: true), 33)
        XCTAssertEqual(BugunTonu.eserSatiriBoyu("Gece Kahvesi"), 20)
        XCTAssertEqual(BugunTonu.eserSatiriBoyu(String(repeating: "a", count: 43)), 16)
        // Kapak yazısı ve seçki sekme çubuğunun ve ayar dilinin üstünde
        let cubuk = BugunTonu.cubukUstu(altGuvenli: 34)
        XCTAssertEqual(cubuk, 34 + 62 + 20)
        XCTAssertGreaterThan(BugunTonu.kapakAlti(yukseklik: 844, altGuvenli: 34), cubuk)
        XCTAssertGreaterThan(BugunTonu.kapakAlti(yukseklik: 667, altGuvenli: 0), BugunTonu.cubukUstu(altGuvenli: 0))
        XCTAssertGreaterThanOrEqual(BugunTonu.galeriAlti(altGuvenli: 34), cubuk + 24)
        XCTAssertEqual(BugunTonu.notAlti(yukseklik: 844, altGuvenli: 34), 844 * 0.064 + 34, accuracy: 1e-9)
        XCTAssertEqual(BugunTonu.notAlti(yukseklik: 667, altGuvenli: 0), 34)
        XCTAssertEqual(BugunTonu.notYazisi(genislik: 390, yukseklik: 844, sikisik: false).baslik, 32.76, accuracy: 0.01)
        XCTAssertEqual(BugunTonu.notYazisi(genislik: 375, yukseklik: 667, sikisik: true).baslik, 23)
        XCTAssertTrue(BugunTonu.sikisikMi(baslik: String(repeating: "a", count: 46), notBoyu: 10, yukseklik: 844))
        XCTAssertTrue(BugunTonu.sikisikMi(baslik: "Saat", notBoyu: 320, yukseklik: 844))
        XCTAssertFalse(BugunTonu.sikisikMi(baslik: "Saat", notBoyu: 300, yukseklik: 844))
        XCTAssertEqual(BugunTonu.notEtiketi(0, eser: "Gece Kahvesi", kunye: "1888 · Post-Empresyonizm"),
                       "1888 · Post-Empresyonizm")
        XCTAssertEqual(BugunTonu.notEtiketi(2, eser: "Gece Kahvesi", kunye: ""), "Gece Kahvesi")
        XCTAssertEqual(BugunTonu.notEtiketi(2, eser: String(repeating: "a", count: 40), kunye: ""), "Resmin içinde")
    }

    func testSeritSirasiVeCubuk() throws {
        XCTAssertEqual(BugunTonu.sira(kayma: 0, kart: 300, aralik: 13, adet: 5), 1)
        XCTAssertEqual(BugunTonu.sira(kayma: 160, kart: 300, aralik: 13, adet: 5), 2)
        XCTAssertEqual(BugunTonu.sira(kayma: 5000, kart: 300, aralik: 13, adet: 5), 5)
        let s = try XCTUnwrap(try cevap().sahneler.first)
        let b = sahne(s)
        let galeri = b.kagitUstu + 1500
        XCTAssertFalse(BugunTonu.cubukGizli(y: 0, sahne: b, galeriUstu: galeri, asagi: true))
        XCTAssertTrue(BugunTonu.cubukGizli(y: b.adim, sahne: b, galeriUstu: galeri, asagi: false))
        // Biyografide yukarı çıkarken görünür, aşağı inerken saklanır
        XCTAssertFalse(BugunTonu.cubukGizli(y: b.kagitUstu + 200, sahne: b, galeriUstu: galeri, asagi: false))
        XCTAssertTrue(BugunTonu.cubukGizli(y: b.kagitUstu + 200, sahne: b, galeriUstu: galeri, asagi: true))
        XCTAssertFalse(BugunTonu.cubukGizli(y: galeri, sahne: b, galeriUstu: galeri, asagi: true))
    }

    func testPigmentKoyuVeTonuKorur() {
        let p = BugunTonu.pigment(0.8, 0.5, 0.2)
        XCTAssertEqual(max(p.r, p.g, p.b), p.r)
        XCTAssertLessThanOrEqual(max(p.r, p.g, p.b), 0.3)
        XCTAssertGreaterThan(p.r, p.g)
        XCTAssertGreaterThan(p.g, p.b)
        let k = BugunTonu.pigment(0.02, 0.02, 0.02)
        XCTAssertLessThanOrEqual(max(k.r, k.g, k.b), 0.05)
    }

    func testHikayeYapraklari() {
        let h = SanatciHikayesi(id: "vincent-van-gogh", baslik: "Van Gogh", altBaslik: "", giris: [], bolumler: [],
                                kapanis: [])
        let b1 = DiziBolumu(id: "arles", dizi: "dostluklar", sira: 1, hikaye: SanatciHikayesi(
            id: "arles", baslik: "Arles'daki Dokuz Hafta", altBaslik: "", giris: [], bolumler: [], kapanis: [],
            sanatcilar: ["vincent-van-gogh", "paul-gauguin"]))
        let b2 = DiziBolumu(id: "baska", dizi: "olumler", sira: 2, hikaye: SanatciHikayesi(
            id: "baska", baslik: "Başka", altBaslik: "", giris: [], bolumler: [], kapanis: [], sanatcilar: ["claude-monet"]))
        let l = BugunYapragi.liste(sanatci: "vincent-van-gogh", hikaye: h, bolumler: [b1, b2]) {
            $0 == "dostluklar" ? "Dostluklar ve Kopuşlar" : nil
        }
        XCTAssertEqual(l.map(\.etiket), ["Sanatçının hikâyesi", "Dostluklar ve Kopuşlar"])
        XCTAssertEqual(l.map(\.id), ["vincent-van-gogh", "arles"])
        XCTAssertNil(l[0].bolum)
        XCTAssertEqual(l[1].bolum?.id, "arles")
        // Eşleşme yoksa şerit hiç çıkmaz
        XCTAssertTrue(BugunYapragi.liste(sanatci: "fra-angelico", hikaye: nil, bolumler: [b1, b2]) { _ in nil }.isEmpty)
    }
}
