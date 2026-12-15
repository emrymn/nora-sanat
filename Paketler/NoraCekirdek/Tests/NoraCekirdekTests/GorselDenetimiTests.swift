import Foundation
@testable import NoraCekirdek
import XCTest

/// Z19: görsel denetimi (Çok iyi · İyi · Orta · Değiştir · Çıkar). Kâhin: sanat-atlasi `scripts/gorsel_bul/bul.py liste`
/// (PR #318) aynı örnek dosyalarla çalıştırıldı (`Ornekler/gorsel_denetimi/bul_liste.json`, her 20. satır).
final class GorselDenetimiTests: XCTestCase {
    struct KahinSatiri: Decodable {
        let kimlik, sanatci, katalog_basligi, yil, wikidata, mevcut_url, kaynak: String
    }
    struct Kahin: Decodable { let toplam: Int; let satirlar: [KahinSatiri] }

    static let hazir: (SiteKatalogu, [DenetimGorseli])? = {
        guard let k = SiteVerisiTests.hazir?.1 else { return nil }
        let eserler = Dictionary(uniqueKeysWithValues: k.harita.keys.map { ($0, k.eserler($0)) })
        return (k, GorselDenetimSirasi.liste(katalog: k, eserler: eserler))
    }()

    func liste() throws -> [DenetimGorseli] { try XCTUnwrap(Self.hazir, "örnekler okunamadı").1 }

    func kahin() throws -> Kahin {
        let url = try XCTUnwrap(Bundle.module.url(forResource: "bul_liste", withExtension: "json",
                                                  subdirectory: "Ornekler/gorsel_denetimi"))
        return try JSONDecoder().decode(Kahin.self, from: Data(contentsOf: url))
    }

    func testSiraBulPyListesiyleAyniAdlarVeAdresler() throws {
        let l = try liste()
        let k = try kahin()
        XCTAssertGreaterThan(l.count, 1000)
        XCTAssertLessThanOrEqual(l.filter(\.yerel).count, k.toplam)
        // Aynı görsel iki kez gelmez
        XCTAssertEqual(Set(l.map(\.kimlik)).count, l.count)
        let kahinler = Dictionary(uniqueKeysWithValues: k.satirlar.map { ($0.kimlik, $0) })
        var eslesen = 0
        for g in l {
            guard let x = kahinler[g.kimlik] else { continue }
            eslesen += 1
            XCTAssertEqual(g.mevcutUrl, x.mevcut_url, g.kimlik)
            if g.eser.kaynak != "kurs" {
                XCTAssertEqual(g.kaynak, x.kaynak, g.kimlik)
                XCTAssertEqual(g.eser.qid ?? "", x.wikidata, g.kimlik)
            }
        }
        XCTAssertGreaterThan(eslesen, 100)
    }

    func testSiraAkimlarSirasiyla() throws {
        let (k, l) = try XCTUnwrap(Self.hazir)
        let sira = Dictionary(uniqueKeysWithValues: k.akimlar.enumerated().map { ($1.ad, $0) })
        let akimlar = l.map { sira[$0.akim] ?? .max }
        XCTAssertEqual(akimlar, akimlar.sorted())
        // Her eserin gösterilen görseli
        for g in l.prefix(200) { XCTAssertEqual(GorselAdresleri.secilen(g.eser), g.gorsel) }
        let ilk = try XCTUnwrap(l.dropFirst(5).first)
        XCTAssertEqual(GorselDenetimSirasi.sanatciBasi(l, ilk.sanatciId), l.firstIndex { $0.sanatciId == ilk.sanatciId })
    }

    /// Z19b: eser detayındaki düğmeler aynı kimliği ve adresleri kullanır (işaret iki yerde aynı)
    func testDetaydakiGorselSiradakiyleAyni() throws {
        let (k, l) = try XCTUnwrap(Self.hazir)
        for g in l.prefix(300) {
            let d = DenetimGorseli(eser: g.eser, gorsel: g.gorsel, adresler: k.gorsel, sanatci: g.sanatci, akim: g.akim)
            XCTAssertEqual(d.kimlik, g.kimlik)
            XCTAssertEqual(d.mevcutUrl, g.mevcutUrl)
            XCTAssertEqual(d.kaynak, g.kaynak)
        }
    }

    func testIsaretlemeVeKaldirma() throws {
        let l = try liste()
        var i = GorselIsaretleri()
        XCTAssertTrue(i.bos)
        XCTAssertEqual(i.degistir(l[0], .iyi), .iyi)
        XCTAssertEqual(i.degistir(l[0], .cikar), .cikar)
        XCTAssertEqual(i.puan(l[0].kimlik), .cikar)
        // Aynı düğmeye yeniden dokununca işaret kalkar
        XCTAssertNil(i.degistir(l[0], .cikar))
        XCTAssertNil(i.puan(l[0].kimlik))
        i.degistir(l[1], .degistir)
        i.degistir(l[2], .cokIyi)
        i.degistir(l[3], .cokIyi)
        XCTAssertEqual(i.sayilar, [.degistir: 1, .cokIyi: 2])
    }

    func testSonrakiIsaretsiz() throws {
        let l = Array(try liste().prefix(5))
        var i = GorselIsaretleri()
        XCTAssertEqual(GorselDenetimSirasi.sonrakiIsaretsiz(l, i, bas: 0), 1)
        i.degistir(l[1], .orta)
        i.degistir(l[2], .orta)
        XCTAssertEqual(GorselDenetimSirasi.sonrakiIsaretsiz(l, i, bas: 0), 3)
        i.degistir(l[3], .orta)
        i.degistir(l[4], .orta)
        // Sona gelince baştan
        XCTAssertEqual(GorselDenetimSirasi.sonrakiIsaretsiz(l, i, bas: 2), 0)
        i.degistir(l[0], .orta)
        XCTAssertNil(GorselDenetimSirasi.sonrakiIsaretsiz(l, i, bas: 0))
    }

    func testKayitGidipGelir() throws {
        let l = try liste()
        var i = GorselIsaretleri()
        let t = Date(timeIntervalSince1970: 1_765_000_000)
        i.degistir(l[0], .degistir, tarih: t)
        i.degistir(l[1], .cikar, tarih: t)
        let geri = try GorselIsaretleri.coz(i.veri())
        XCTAssertEqual(geri, i)
        let metin = String(decoding: try i.veri(), as: UTF8.self)
        XCTAssertTrue(metin.contains("\"surum\" : 1"))
        XCTAssertTrue(metin.contains("\"puan\" : \"degistir\""))
    }

    func testDegistirCSVBulPyGirdisi() throws {
        let l = try liste()
        let g = try XCTUnwrap(l.first(where: { $0.yerel && $0.eser.gorunenAd.contains(",") }) ?? l.first(where: \.yerel))
        var i = GorselIsaretleri()
        i.degistir(g, .degistir)
        i.degistir(try XCTUnwrap(l.last(where: \.yerel)), .cikar)
        let csv = i.degistirCSV()
        XCTAssertTrue(csv.hasPrefix("\u{FEFF}grup,kimlik,eski_liste,sanatci,eser,katalog_basligi,yil,muze,wikidata,mevcut_url,kaynak,not\r\n"))
        let satirlar = csv.components(separatedBy: "\r\n").filter { !$0.isEmpty }
        // Başlık + yalnız "Değiştir"
        XCTAssertEqual(satirlar.count, 2)
        XCTAssertTrue(satirlar[1].hasPrefix("degistir,\(g.kimlik),,"))
        XCTAssertTrue(satirlar[1].contains(g.mevcutUrl))
    }

    func testCikarJSONSiteBicimi() throws {
        let l = try liste()
        let c = try XCTUnwrap(l.first { $0.gorsel.k == "commons" })
        var i = GorselIsaretleri()
        i.degistir(c, .cikar)
        i.degistir(l[l.count - 1], .degistir)
        // eserler.js cikarAnahtari: Commons'ta küçük harfli dosya adı (önek yok)
        XCTAssertEqual(i.cikarAnahtarlari, [SiteYazisi.dosyaNormal(c.gorsel.d).lowercased().precomposedStringWithCanonicalMapping])
        let j = try XCTUnwrap(try JSONSerialization.jsonObject(with: i.cikarJSON()) as? [String: Any])
        XCTAssertEqual(j["surum"] as? Int, 1)
        XCTAssertEqual(j["anahtarlar"] as? [String], i.cikarAnahtarlari)
        // Çıkarılan anahtar sitenin süzgecine girince eser o görselsiz kalır (EserKurallari ile aynı anahtar)
        XCTAssertEqual(c.gorsel.cikarAnahtari, i.cikarAnahtarlari.first)
    }

    func testCSVTirnaklama() {
        XCTAssertEqual(CSV.alan("düz"), "düz")
        XCTAssertEqual(CSV.alan("a, b"), "\"a, b\"")
        XCTAssertEqual(CSV.alan("\"Gece\" bekçisi"), "\"\"\"Gece\"\" bekçisi\"")
        XCTAssertEqual(CSV.alan("iki\r\nsatır"), "\"iki\r\nsatır\"")
        XCTAssertEqual(CSV.yaz([["a", "b"], ["1", "x,y"]]), "\u{FEFF}a,b\r\n1,\"x,y\"\r\n")
    }

    func testTumuCSVPuanlarla() throws {
        let l = try liste()
        var i = GorselIsaretleri()
        for (n, p) in GorselPuani.allCases.enumerated() { i.degistir(l[n], p) }
        let csv = i.tumuCSV()
        XCTAssertTrue(csv.hasPrefix("\u{FEFF}" + GorselIsaretleri.tumSutunlar.joined(separator: ",") + "\r\n"))
        for p in GorselPuani.allCases { XCTAssertTrue(csv.contains(",\(p.rawValue),"), p.rawValue) }
        XCTAssertEqual(GorselPuani.allCases.map(\.ad), ["Çok iyi", "İyi", "Orta", "Değiştir", "Çıkar"])
    }
}
