import Foundation
import XCTest
@testable import NoraCekirdek

/// Z22a: Doré kitaplığı (Atlas-Claude-Dore 01). Veri `kitapliklar.json` (`Testler/kitaplik/donustur.mjs`); eksikler
/// `Testler/kitaplik/EKSIKLER.md`. Konu kimlikleri `Ornekler/kitaplik/konu_kimlikleri.json` (sitenin ikonografi.json'u).
final class KitaplikTests: XCTestCase {
    /// Kutsal Kitap tam setinde İlyas'ın dört gravürü (Krallar sırasıyla)
    static let ilyas = ["İlyas dul kadının oğlunu diriltiyor", "Melek İlyas’ı besliyor", "İlyas Ahazya’nın ulaklarını yok ediyor",
                        "İlyas’ın ateşten arabası"]

    func veri() throws -> KitaplikVerisi.Sanatci {
        let v = try XCTUnwrap(KitaplikVerisi.paket, "kitapliklar.json okunamadı")
        XCTAssertEqual(v.surum, 1)
        return try XCTUnwrap(v.kitapliklar["gustave-dore"])
    }

    func kitaplik(katalog: [Eser] = [], vanGogh: [Eser] = []) throws -> SanatciKitapligi {
        SanatciKitapligi.cozumle(try veri(), sid: "gustave-dore", katalogEserleri: katalog, adresler: GorselAdresleri()) {
            $0 == "vincent-van-gogh" ? vanGogh : []
        }
    }

    static func eser(_ anahtar: String, sid: String, gorsel: Gorsel) -> Eser {
        var e = Eser(anahtar: anahtar, kaynak: "wikidata", kaynaklar: ["wikidata"], baslik: "x", tarih: "", yil: nil,
                     muze: "", kursKonu: nil, qid: nil, gorseller: [gorsel], pekistirme: true, sl: 1)
        e.sid = sid
        return e
    }

    /// Yayın yılına göre, aynı yıl katalog sırasıyla (Kutsal Kitap ile Kaybolmuş Cennet 1866)
    func testKitaplarYilSirasinda() throws {
        let v = try veri()
        XCTAssertEqual(v.kitaplar.map(\.id), ["cehennem", "perrault-masallari", "don-kisot", "kutsal-kitap", "kaybolmus-cennet",
                                              "araf-ve-cennet", "londra-bir-hac", "yasli-denizcinin-ezgisi", "hacli-seferleri-tarihi",
                                              "kuzgun"])
        XCTAssertEqual(v.kitaplar.map(\.yil), v.kitaplar.map(\.yil).sorted())
        XCTAssertEqual(v.kitaplar.map(\.eserler.count), [76, 41, 354, 241, 50, 60, 5, 38, 3, 3])
        XCTAssertEqual(v.tablolar.count, 15)
        // Dante'nin tam seti (sanat-atlasi tam_setler.json) metnin sırasıyla: önce portre, sonra kantolar
        let cehennem = v.kitaplar[0].eserler
        XCTAssertEqual(cehennem.prefix(3).map { $0.y ?? "" }, ["Ön resim", "Kanto 1", "Kanto 1"])
        XCTAssertEqual(cehennem.first?.b, "Dante Alighieri")
        XCTAssertEqual(cehennem.last?.y, "Kanto 34")
        let kanto = cehennem.dropFirst().compactMap { $0.y.flatMap { Int($0.replacingOccurrences(of: "Kanto ", with: "")) } }
        XCTAssertEqual(kanto.count, 75)
        XCTAssertEqual(kanto, kanto.sorted())
        // Tasarımın 8 gravürü kendi başlığı ve yeriyle, aynı sırada
        let tasarim = ["Karanlık ormanda", "Beatrice ve Vergilius", "Cehennemin kapısı", "Kayıkçı Kharon", "Minos’un hükmü",
                       "Fırtınadaki âşıklar", "Ugolino’nun kulesi", "Yıldızlara dönüş"]
        XCTAssertEqual(cehennem.map(\.b).filter(tasarim.contains), tasarim)
        XCTAssertEqual(cehennem.first { $0.b == "Ugolino’nun kulesi" }?.y, "Kanto 33")
        let araf = v.kitaplar[5].eserler
        XCTAssertEqual(araf.filter { $0.y?.hasPrefix("Araf") == true }.count, 42)
        XCTAssertEqual(araf.filter { $0.y?.hasPrefix("Cennet") == true }.count, 18)
        XCTAssertEqual(araf.last?.b, "Meryem Ana")
        // Kaybolmuş Cennet: levha alt yazılarındaki kitap sırasıyla; Yaşlı Denizci: Commons'taki 38 levha
        let milton = v.kitaplar[4].eserler
        let romen = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII"]
        let kitapNo = milton.compactMap { $0.y.flatMap { y in romen.firstIndex(of: String(y.split(separator: ".")[0])) } }
        XCTAssertEqual(kitapNo.count, 50)
        XCTAssertEqual(kitapNo, kitapNo.sorted())
        XCTAssertEqual(milton.first?.b, "Düşen melek")
        XCTAssertEqual(milton.last?.b, "Cennetten kovuluş")
        let denizci = v.kitaplar[7].eserler
        XCTAssertEqual(denizci[7].b, "Geminin peşindeki albatros")
        XCTAssertEqual(denizci.filter { $0.g.k == "commons" }.count, 38)
        // Perrault, Don Kişot, Kutsal Kitap: tam setler (sanat-atlasi #325); tasarımın gravürleri kendi başlığıyla yerinde
        XCTAssertEqual(v.kitaplar[1].eserler[23].b, "Cam ayakkabı")
        XCTAssertEqual(v.kitaplar[3].eserler.first?.b, "Işığın yaratılışı")
        XCTAssertEqual(v.kitaplar[3].eserler.last?.b, "Yeni Yeruşalim")
        for i in 1...3 { XCTAssertEqual(Set(v.kitaplar[i].eserler.map(\.b)).count, v.kitaplar[i].eserler.count) }
    }

    /// Kimlik görselin anahtarı; sıra numarası değil, tekil
    func testKimlikGorselinAnahtari() throws {
        let v = try veri()
        let kayitlar = v.kitaplar.flatMap(\.eserler) + v.tablolar
        XCTAssertEqual(Set(kayitlar.map(\.a)).count, kayitlar.count)
        for r in kayitlar {
            XCTAssertEqual(r.a, r.g.anahtar, r.b)
            XCTAssertTrue(["yerel", "commons", "nga", "gutenberg"].contains(r.g.k), r.b)
            if r.g.k == Gorsel.yerelTur {
                XCTAssertNotNil(r.g.i?.range(of: "^[0-9a-f]{16}$", options: .regularExpression), r.b)
            }
        }
        // `kontrol` ve `yok` girmez (Kanyon: yalnız WikiArt'ta; Glynn Vivian kopyası: doğrulanmadı)
        XCTAssertFalse(kayitlar.contains { $0.b == "Kanyon" || $0.b == "İsa vali konağından ayrılırken, başka bir yorum" })
        XCTAssertTrue(kayitlar.contains { $0.b == "Gözyaşı Vadisi" })
        // Sitenin seçtiği başka gravür kendi başlığıyla (Doré'nin tek Külkedisi levhası: cam ayakkabı)
        let degisen = v.kitaplar[1].eserler[23]   // tam sette 24. levha
        XCTAssertEqual(degisen.b, "Cam ayakkabı")
        XCTAssertEqual(degisen.y, "Külkedisi")
        // Kitap içi yer sitenin eşleşmesinden: tasarımda I.7, sahne 5. bölümde
        let sovalye = v.kitaplar[2].eserler[17]   // tam sette 18. levha
        XCTAssertEqual(sovalye.b, "Şövalyenin dönüşü")
        XCTAssertEqual(sovalye.y, "I. kısım · 5. bölüm")
        // Newgate: sitenin doğruladığı BnF taraması
        XCTAssertEqual(v.karsilastirma?.dore.g.d, "Bpt6k10470488_f313.jpg")
    }

    /// Konu kimliklerinin hepsi sitede; tasarımın 13 bağının hepsi girdi
    func testKonuKimlikleriSitede() throws {
        let url = try XCTUnwrap(Bundle.module.url(forResource: "Ornekler/kitaplik/konu_kimlikleri", withExtension: "json"))
        let j = try JSONDeger.coz(try Data(contentsOf: url))
        let site = Set((j["kimlikler"]?.dizi ?? []).compactMap(\.metin))
        XCTAssertGreaterThan(site.count, 300)
        let v = try veri()
        XCTAssertEqual(v.konular.count, 13)
        XCTAssertEqual(Set(v.konular.map(\.k)).count, 11)
        for b in v.konular { XCTAssertTrue(site.contains(b.k), b.k) }
        let k = try kitaplik()
        XCTAssertEqual(k.konular.count, 13)
        // Bir konu birden çok esere gider: Paolo ve Francesca gravürü ve tablosu
        let pf = k.konular.filter { $0.konu == "paolo-and-francesca" }
        XCTAssertEqual(pf.map(\.kitap), ["cehennem", nil])
    }

    func testKatalogDisiEserler() throws {
        let k = try kitaplik()
        XCTAssertEqual(k.gravurSayisi, 871)
        XCTAssertEqual(k.hepsi.count, 886)
        for e in k.hepsi {
            XCTAssertEqual(e.sid, "gustave-dore")
            XCTAssertEqual(e.kaynak, "kitaplik")
            XCTAssertFalse(e.gorseller.isEmpty)
        }
        // Gravürün tarihi kitabın yılı, tablonun yılı tasarımdaki
        XCTAssertEqual(k.kitaplar[0].eserler[0].yil, 1861)
        XCTAssertEqual(k.tablolar.first { $0.baslik == "Paolo ile Francesca" }?.yil, 1863)
        XCTAssertNil(k.tablolar.first { $0.baslik == "Kleopatra" }?.yil)
    }

    /// Katalog aynı görselle bir eser getirirse katalogdaki kimlik kullanılır
    func testKatalogdakiEserOnde() throws {
        let tablo = Gorsel(k: "commons", d: "Gustave Doré - Paolo and Francesca da Rimini.jpg")
        let yerel = Gorsel(k: "yerel", i: "d8106a7c27508c0c")
        let katalog = [Self.eser("q:Q1", sid: "gustave-dore", gorsel: Gorsel(k: "commons", d: "Gustave_Doré_-_Paolo_and_Francesca_da_Rimini.jpg")),
                       Self.eser("q:Q2", sid: "gustave-dore", gorsel: yerel)]
        XCTAssertEqual(katalog[0].gorseller[0].anahtar, tablo.anahtar)
        let k = try kitaplik(katalog: katalog)
        XCTAssertEqual(k.tablolar.first { $0.anahtar == "q:Q1" }?.kaynak, "wikidata")
        XCTAssertEqual(k.kitaplar[0].eserler[1].anahtar, "q:Q2") // 0: Dante portresi
        // Bağlar da katalogdaki eseri gösterir
        let firtina = k.kitaplar[0].eserler[15]
        XCTAssertEqual(k.ilgili(firtina)?.eser.anahtar, "q:Q1")
        XCTAssertTrue(k.konular.contains { $0.konu == "dante-and-the-divine-comedy" && $0.eser.anahtar == "q:Q2" })
    }

    func testBaglarVeGecis() throws {
        let k = try kitaplik()
        let cehennem = try XCTUnwrap(k.kitap("cehennem"))
        XCTAssertEqual(cehennem.eserler[15].baslik, "Fırtınadaki âşıklar")
        let ilgili = try XCTUnwrap(k.ilgili(cehennem.eserler[15]))
        XCTAssertEqual(ilgili.eser.baslik, "Paolo ile Francesca")
        XCTAssertNil(k.ilgili(cehennem.eserler[14]))
        XCTAssertEqual(k.gecis(kitap: "cehennem")?.kitap.id, "araf-ve-cennet")
        XCTAssertNil(k.gecis(kitap: "araf-ve-cennet"))
        XCTAssertEqual(k.kunyeSatiri(cehennem.eserler[15]), "Cehennem · Kanto 5 · 16 / 76")
        XCTAssertEqual(k.yer(cehennem.eserler[7].anahtar)?.sira, 7)
        let denizci = try XCTUnwrap(k.kitap("yasli-denizcinin-ezgisi"))
        // Yeri olmayan gravür: satırda yalnız kitap ve sıra
        XCTAssertEqual(k.kunyeSatiri(denizci.eserler[2]), "Yaşlı Denizcinin Ezgisi · 3 / 38")
        XCTAssertNil(k.kunyeSatiri(k.tablolar[0]))
    }

    /// Karşılaştırma yalnız Van Gogh'un eseri katalogdaysa
    func testKarsilastirmaKatalogaBagli() throws {
        XCTAssertNil(try kitaplik().karsilastirma)
        let vg = Self.eser("q:Q1132723", sid: "vincent-van-gogh", gorsel: Gorsel(k: "commons", d: "Vincent_Willem_van_Gogh_037.jpg"))
        let c = try XCTUnwrap(try kitaplik(vanGogh: [vg]).karsilastirma)
        XCTAssertEqual(c.kitap, "londra-bir-hac")
        XCTAssertEqual(c.karsi.anahtar, "q:Q1132723")
        XCTAssertEqual(c.dore.sid, "gustave-dore")
        XCTAssertEqual(c.hikayeQid, "Q1132723")
    }

    func testHikayeBagi() throws {
        let v = try XCTUnwrap(KitaplikVerisi.paket)
        XCTAssertEqual(v.hikayeBagi(sanatci: "vincent-van-gogh", qid: "Q1132723")?.sid, "gustave-dore")
        XCTAssertNil(v.hikayeBagi(sanatci: "vincent-van-gogh", qid: "Q45585"))
        XCTAssertNil(v.hikayeBagi(sanatci: "paul-gauguin", qid: "Q1132723"))
    }

    func testArama() throws {
        let k = try kitaplik()
        XCTAssertEqual(k.ara("").count, 886)
        XCTAssertEqual(k.ara("Cehennem").count, 79) // Cehennem 76 + Kaybolmuş Cennet’te başlığında “Cehennem” geçen 3
        XCTAssertEqual(k.ara("dante").count, 136) // yazar: Cehennem 76 + Araf ve Cennet 60
        XCTAssertEqual(k.ara("İLYAS").map(\.baslik), Self.ilyas)
        XCTAssertEqual(k.ara("ilyas").map(\.baslik), Self.ilyas)
        XCTAssertEqual(k.ara("sovalye ates").count, 0)
        XCTAssertEqual(k.ara("kabil").map(\.baslik), ["Kabil ile Habil’in sunuları", "Habil’in ölümü"]) // ikincisi konu adıyla
        XCTAssertEqual(k.ara("national gallery").count, 7) // müze
        XCTAssertEqual(k.ara("kanto 5").count, 16) // her kelime: Kanto 5, 15, 25
        XCTAssertEqual(k.ara("1884").count, 3) // kitabın yılı
        XCTAssertEqual(k.ara("gozyasi").map(\.baslik), ["Gözyaşı Vadisi"])
    }

    func testDuzen() {
        XCTAssertEqual((0..<11).filter(KitaplikDuzeni.genisMi), [0, 5, 10])
        XCTAssertEqual(KitaplikDuzeni.kapakBaslikBoyu("Cehennem"), 19)
        XCTAssertEqual(KitaplikDuzeni.kapakBaslikBoyu("Yaşlı Denizcinin Ezgisi"), 16)
        XCTAssertEqual(KitaplikDuzeni.ustYazi(kitap: 9, gravur: 35), "9 kitap · 35 gravür")
        XCTAssertEqual(KitaplikDuzeni.altSatir(yer: "Kanto 5", muze: "", sira: 5, toplam: 8), "Kanto 5 · 6 / 8")
        XCTAssertEqual(KitaplikDuzeni.kaydirma(dx: -60, dy: 10), 1)
        XCTAssertEqual(KitaplikDuzeni.kaydirma(dx: 60, dy: 10), -1)
        XCTAssertEqual(KitaplikDuzeni.kaydirma(dx: 30, dy: 0), 0)
        XCTAssertEqual(KitaplikDuzeni.kaydirma(dx: 50, dy: 80), 0)
    }
}
