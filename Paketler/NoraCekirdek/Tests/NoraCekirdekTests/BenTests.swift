// Kaynak: sanat-atlasi js/ekranlar/{ilerleme,ayarlar,pano}.js, js/depo.js @ a866b86
import XCTest
@testable import NoraCekirdek

final class BenTests: XCTestCase {
    func ornek(_ ad: String) throws -> JSONDeger {
        let url = try XCTUnwrap(Bundle.module.url(forResource: ad, withExtension: "json", subdirectory: "Ornekler/ben"))
        return try JSONDeger.coz(Data(contentsOf: url))
    }
    func testPanoCanliSiteyleAyni() throws {
        let g = try ornek("girdi"), c = try ornek("cevaplar")
        let il = try Ilerleme(json: XCTUnwrap(g["il"]))
        let p = BenPanosu(il, sanatcilar: (g["sanatcilar"]?.dizi ?? []).map(Sanatci.init(json:)),
                          akimlar: (g["akimlar"]?.dizi ?? []).map(Akim.init(json:)), bugun: "2026-11-21")
        XCTAssertEqual(p.acik, c["acik"]?.tamSayi)
        XCTAssertEqual(p.kalici, c["kalici"]?.tamSayi)
        XCTAssertEqual(p.vade, c["vade"]?.tamSayi)
        let a = try XCTUnwrap(p.akimlar.first)
        XCTAssertEqual([a.dogru,a.toplam,a.kalici,a.vade,a.sanatci], c["akim"]?.dizi?.compactMap(\.tamSayi))
        XCTAssertEqual(p.zayiflar.map(\.id), c["zayif"]?.dizi?.compactMap(\.metin))
    }
    func testKonuVeAyarDegisiklikleri() throws {
        let g = try ornek("girdi"), c = try ornek("cevaplar")
        var il = try Ilerleme(json: XCTUnwrap(g["il"]))
        il[alan: "gelecekAlan"] = .metin("koru")
        BenPanosu.isaretle([992,993,993], islendi: true, il: &il)
        BenPanosu.isaretle([992], islendi: false, il: &il)
        XCTAssertEqual(il.islenen, c["islenen"]?.dizi?.compactMap(\.tamSayi))
        il.ayarla("gunlukKart", .sayi(7))
        BenPanosu.kart(-5, il: &il)
        let alt = il.ayar("gunlukKart")?.tamSayi
        il.ayarla("gunlukKart", .sayi(98))
        BenPanosu.kart(5, il: &il)
        XCTAssertEqual([alt, il.ayar("gunlukKart")?.tamSayi].compactMap { $0 }, c["kart"]?.dizi?.compactMap(\.tamSayi))
        BenPanosu.sec("gunduzRenk", "lapis", il: &il)
        XCTAssertEqual([il.ayar("tema")?.metin, il.ayar("gunduzRenk")?.metin].compactMap { $0 }, c["renk"]?.dizi?.compactMap(\.metin))
        XCTAssertEqual(il[alan: "gelecekAlan"]?.metin, "koru")
    }
    /// A2: pano yazıları Çalış'ın tur özetiyle aynı sayıları anlatır
    func testPanoTurYazilari() {
        XCTAssertEqual(BenPanosu.turBasligi(TurOzeti(toplam: 8, tekrar: 0, yeni: 8)), "Yeni kartlar")
        XCTAssertEqual(BenPanosu.turBasligi(TurOzeti(toplam: 8, tekrar: 2, yeni: 6)), "Tekrar bekliyor")
        XCTAssertEqual(BenPanosu.turBasligi(TurOzeti(toplam: 5, tekrar: 0, zayif: 2, yeni: 3)), "Bugünün turu")
        XCTAssertTrue(BenPanosu.kaliciAciklamasi.contains("14 günlük"))
    }

    /// A2: "Deneme" işareti geliştirici modunu kayıttan okur
    func testGelistiriciModuOkunur() throws {
        let g = try ornek("girdi")
        let il = try Ilerleme(json: XCTUnwrap(g["il"]))
        XCTAssertFalse(il.gelistiriciModu)
        XCTAssertNil(il.gelistiriciTarihi)
        let n = try XCTUnwrap(il.json.nesne)
        let acik = IlerlemeKurallari.gelistiriciAc(n, konular: [991, 992, 993], bolumIdleri: [], simdi: "2026-12-12T10:00:00.000Z")
        let dev = try Ilerleme(json: .nesne(acik))
        XCTAssertTrue(dev.gelistiriciModu)
        XCTAssertEqual(dev.gelistiriciTarihi, "2026-12-12T10:00:00.000Z")
        let kapali = try IlerlemeKurallari.gelistiriciKapat(acik, bugun: "2026-12-12", simdi: "2026-12-12T11:00:00.000Z").ilerleme
        XCTAssertFalse(try Ilerleme(json: .nesne(kapali)).gelistiriciModu)
    }

    func testYedekOnayindaSiteninSayilari() throws {
        let g = try ornek("girdi"), c = try ornek("cevaplar")
        var guncel = try Ilerleme(json: XCTUnwrap(g["il"]))
        guncel.islenen = c["islenen"]?.dizi?.compactMap(\.tamSayi) ?? []
        let eski: JSONDeger = .nesne([("islenen", try XCTUnwrap(c["eski"]))])
        let sonuc = try [guncel.jsonMetni, eski.jsonMetni].map { json in
            let o = try BenYedekOzeti(dogrulanmisJSON: json)
            return [o.konu, o.skor]
        }
        XCTAssertEqual(sonuc, c["yedekOzetleri"]?.dizi?.map { $0.dizi?.compactMap(\.tamSayi) ?? [] })
        XCTAssertThrowsError(try BenYedekOzeti(dogrulanmisJSON: "[]"))
    }
}
