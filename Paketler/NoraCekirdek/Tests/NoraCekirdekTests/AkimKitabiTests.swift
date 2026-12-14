import XCTest
@testable import NoraCekirdek

final class AkimKitabiTests: XCTestCase {
    /// Tasarım tablosundaki her ad verideki bir akımın adı (örnek: canlı sitenin `akimlar.json`'u)
    func testTablodakiAdlarVerideVar() throws {
        let url = try XCTUnwrap(Bundle.module.url(forResource: "Ornekler/site_verisi/akimlar", withExtension: "json"))
        let liste = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [[String: Any]])
        let adlar = Set(liste.compactMap { $0["ad"] as? String })
        XCTAssertEqual(AkimKitabi.tablo.count, 28)
        for t in AkimKitabi.tablo { XCTAssertTrue(adlar.contains(t.ad), t.ad) }
        XCTAssertEqual(Set(AkimKitabi.tablo.map(\.ad)).count, 28)
        // 24 özel görünüş, her biri bir kez (ilk dört sayfanın önceki düzeni korunur)
        XCTAssertEqual(AkimKitabi.tablo.prefix(4).compactMap(\.yon).count, 0)
        XCTAssertEqual(Set(AkimKitabi.tablo.compactMap(\.yon)), Set(AkimKitabi.Yon.allCases))
    }

    func testSayfaAdaBagli() {
        // Sıra değişse de Romantizm kendi tasarımını korur
        let r = AkimKitabi.sayfa("Romantizm", sira: 3)
        XCTAssertEqual(r.tur, .kapak)
        XCTAssertEqual(r.yon, .storm)
        XCTAssertEqual(r.kagit, "eee3d9")
        XCTAssertEqual(r.genislik, 1, accuracy: 1e-9)
        XCTAssertEqual(r.odak, 0.52, accuracy: 1e-9)
        XCTAssertNotNil(r.not)
        // Tabloda olmayan akım sırasındaki temel düzeni alır, özel görünüşü ve notu olmaz
        let y = AkimKitabi.sayfa("Yeni Akım", sira: 29)
        XCTAssertEqual(y.tur, .yuvarlak)
        XCTAssertNil(y.yon)
        XCTAssertNil(y.not)
    }

    func testParcaSirasi() {
        func p(_ ad: String) -> [AkimKitabi.Parca] { AkimKitabi.parcalar(AkimKitabi.sayfa(ad, sira: 0)) }
        XCTAssertEqual(p("Gotik"), [.gorsel, .baslik, .not])
        XCTAssertEqual(p("Erken Rönesans"), [.gorsel, .tarih, .baslik, .not])
        XCTAssertEqual(p("Kuzey Rönesansı"), [.tarih, .baslik, .gorsel, .not])
        XCTAssertEqual(p("Venedik Rönesansı"), [.baslik, .tarih, .gorsel, .not])
        XCTAssertEqual(p("Geç İtalyan Barok"), [.tarih, .gorsel, .not, .baslik])
        XCTAssertEqual(p("Rokoko"), [.gorsel, .tarih, .baslik, .not])
        XCTAssertEqual(p("İspanyol Barok"), [.tarih, .gorsel, .baslik, .not])
        XCTAssertTrue(AkimKitabi.tarihYanda(AkimKitabi.sayfa("Ekspresyonizm", sira: 0)))
    }

    func testBaslikYuzuVeBoyu() {
        XCTAssertEqual(AkimKitabi.baslikYuzu(0), .serif)
        XCTAssertEqual(AkimKitabi.baslikYuzu(1), .serifItalik)
        XCTAssertEqual(AkimKitabi.baslikYuzu(2), .okuma)
        XCTAssertEqual(AkimKitabi.baslikYuzu(4), .serifItalik)
        XCTAssertEqual(AkimKitabi.baslikBoyu("Gotik", ekran: 390), 58.5, accuracy: 1e-9)
        XCTAssertEqual(AkimKitabi.baslikBoyu("Erken Rönesans", ekran: 390), 39, accuracy: 1e-9)
        XCTAssertEqual(AkimKitabi.baslikBoyu("Savaş sonrası figürasyon", ekran: 390), 31.2, accuracy: 1e-9)
        XCTAssertEqual(AkimKitabi.baslikBoyu("Dada", ekran: 1000), 68, accuracy: 1e-9)
    }

    func testGecisMaskesi() {
        // Gelen sayfa: başta maske tamamen altta (merkez 1,14), sonda tamamen üstte (merkez −0,14)
        let bas = AkimKitabi.gecis(0.999)!
        XCTAssertGreaterThan(bas.maske!.lowerBound, 0.99)
        let yari = AkimKitabi.gecis(0.5)!
        XCTAssertEqual(yari.maske!.lowerBound, 0.36, accuracy: 1e-9)
        XCTAssertEqual(yari.maske!.upperBound, 0.64, accuracy: 1e-9)
        XCTAssertEqual(yari.kayma, 0.03, accuracy: 1e-9)
        // Giden sayfa maskesiz, parmağın %6'sı kadar yukarı
        let giden = AkimKitabi.gecis(-0.5)!
        XCTAssertNil(giden.maske)
        XCTAssertEqual(giden.kayma, -0.03, accuracy: 1e-9)
        XCTAssertNil(AkimKitabi.gecis(1))
        XCTAssertNil(AkimKitabi.gecis(-1.2))
        XCTAssertEqual(AkimKitabi.sadeGecis(0.25)?.kayma, 0.25)
    }

    func testKagitVeHedef() {
        let k = AkimKitabi.kagitKarisimi(3.25, adet: 28)
        XCTAssertEqual(k.alt, 3)
        XCTAssertEqual(k.ust, 4)
        XCTAssertEqual(k.oran, 0.25, accuracy: 1e-9)
        XCTAssertEqual(AkimKitabi.kagitKarisimi(30, adet: 28).alt, 27)
        XCTAssertEqual(AkimKitabi.kagitKarisimi(30, adet: 28).ust, 27)
        XCTAssertEqual(AkimKitabi.hedef(baslangic: 3, tahmin: 3.3, adet: 28), 3)
        XCTAssertEqual(AkimKitabi.hedef(baslangic: 3, tahmin: 5.9, adet: 28), 4)
        XCTAssertEqual(AkimKitabi.hedef(baslangic: 3, tahmin: 2.4, adet: 28), 2)
        XCTAssertEqual(AkimKitabi.hedef(baslangic: 0, tahmin: -1, adet: 28), 0)
        XCTAssertEqual(AkimKitabi.hedef(baslangic: 27, tahmin: 28, adet: 28), 27)
    }

    func testKaydiriciVeYazilar() {
        XCTAssertEqual(AkimKitabi.kaydirici(0, adet: 28), 0)
        XCTAssertEqual(AkimKitabi.kaydirici(1, adet: 28), 27)
        XCTAssertEqual(AkimKitabi.kaydirici(0.5, adet: 28), 14)
        XCTAssertEqual(AkimKitabi.kaydirici(1.4, adet: 28), 27)
        XCTAssertEqual(AkimKitabi.ipucu(tarih: "1210–1427", 0, adet: 28), "1210–1427    ·    1 / 28")
        XCTAssertEqual(AkimKitabi.dip(0, adet: 28).sayi, "01 / 28")
        XCTAssertEqual(AkimKitabi.dip(0, adet: 28).eylem, "Sonraki akım")
        XCTAssertEqual(AkimKitabi.dip(27, adet: 28).sayi, "28 / 28")
        XCTAssertEqual(AkimKitabi.dip(27, adet: 28).eylem, "Başa dön")
    }

    func testOlculerSayfaYuksekligindenGelir() {
        // Prototip: 676 pt sayfa → vh 8,45, küçültme yok
        let p = AkimKitabi.olcu(sayfaYuksekligi: 676)
        XCTAssertEqual(p.sikis, 1, accuracy: 1e-9)
        XCTAssertEqual(p.vh, 8.45, accuracy: 1e-9)
        XCTAssertEqual(p.dip, 41.912, accuracy: 1e-9)
        // iPhone 13 (390 × 844): ~600 pt sayfa → küçülür, dip satırı ve payı da kısalır
        let k = AkimKitabi.olcu(sayfaYuksekligi: 600)
        XCTAssertLessThan(k.sikis, 1)
        XCTAssertLessThan(k.vh, 600.0 / 80)
        XCTAssertLessThan(k.dip, p.dip)
        XCTAssertLessThan(k.altPay, p.altPay)
        XCTAssertGreaterThan(k.altPay, k.dip)
        // Çok kısa ekran: küçültme 0,8'de, dip 34'te durur
        let c = AkimKitabi.olcu(sayfaYuksekligi: 380)
        XCTAssertEqual(c.sikis, 0.8, accuracy: 1e-9)
        XCTAssertEqual(c.dip, 34, accuracy: 1e-9)
        // Büyük ekran: büyümez
        XCTAssertEqual(AkimKitabi.olcu(sayfaYuksekligi: 760).sikis, 1, accuracy: 1e-9)
        XCTAssertEqual(AkimKitabi.olcu(sayfaYuksekligi: 900).dip, 42, accuracy: 1e-9)
    }

    func testSekmeCubuguTasmasi() {
        // 844 pt ekran, 34 alt güvenli alan: çubuğun üstü 844 − 34 − 62 − 6 = 742
        XCTAssertEqual(AkimKitabi.cubukTasmasi(sayfaAlti: 736, ekranYuksekligi: 844, altGuvenli: 34), 0)
        XCTAssertEqual(AkimKitabi.cubukTasmasi(sayfaAlti: 810, ekranYuksekligi: 844, altGuvenli: 34), 68, accuracy: 1e-9)
        // Ana tuşlu iPhone (alt güvenli alan 0): en az 12
        XCTAssertEqual(AkimKitabi.cubukTasmasi(sayfaAlti: 667, ekranYuksekligi: 667, altGuvenli: 0), 80, accuracy: 1e-9)
    }

    func testDizinAramasi() {
        let adlar = ["Gotik", "Erken Rönesans", "Ukiyo-e (Japon baskısı)", "Sürrealizm"]
        let tarihler = ["1210–1427", "1395–1523", "1760–1858", "1891–1989"]
        XCTAssertEqual(AkimKitabi.ara(adlar: adlar, tarihler: tarihler, ""), [0, 1, 2, 3])
        XCTAssertEqual(AkimKitabi.ara(adlar: adlar, tarihler: tarihler, "ronesans"), [1])
        XCTAssertEqual(AkimKitabi.ara(adlar: adlar, tarihler: tarihler, "BASKISI"), [2])
        XCTAssertEqual(AkimKitabi.ara(adlar: adlar, tarihler: tarihler, "surr"), [3])
        // Yıl: adında/yıllarında geçen ya da yılları arasında kalan
        XCTAssertEqual(AkimKitabi.ara(adlar: adlar, tarihler: tarihler, "1400"), [0, 1])
        XCTAssertEqual(AkimKitabi.ara(adlar: adlar, tarihler: tarihler, "1858"), [2])
        XCTAssertEqual(AkimKitabi.ara(adlar: adlar, tarihler: tarihler, "picasso"), [])
        XCTAssertEqual(AkimKitabi.yillar("? – 1416"), [1416])
    }
}
