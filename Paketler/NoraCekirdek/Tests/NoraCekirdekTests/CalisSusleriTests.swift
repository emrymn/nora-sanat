// Çalış ana sayfasının süsü (`calis_susler.json`, Testler/calis/susler.mjs) ve kapak kuralları (Calis.html `period()`)
import XCTest
@testable import NoraCekirdek

final class CalisSusleriTests: XCTestCase {
    func testYirmiDortDonemSusu() throws {
        let s = try XCTUnwrap(CalisSusleri.hepsi)
        XCTAssertEqual(s.viewBox, [0, 0, 390, 530])
        XCTAssertEqual(s.ust, -26)
        XCTAssertEqual(s.donemler.map(\.k), Array(0..<24))
        let paket = try XCTUnwrap(CalisPaketi.paket)
        for d in paket.donemler {
            let sus = try XCTUnwrap(CalisSusleri.donem(d.sira), d.akim)
            XCTAssertFalse(sus.oyma.isEmpty, d.akim)
            XCTAssertGreaterThanOrEqual(sus.kenar.count, 2, d.akim)
            // Kenarın dolgusu kapalı bir yol ve 34'e kadar iner (gövdenin üstüyle kapak arasında boşluk kalmaz)
            XCTAssertTrue(sus.dolgu.hasSuffix("Z"), d.akim)
            XCTAssertTrue(sus.dolgu.contains("L0 34"), d.akim)
            for y in [sus.dolgu] + sus.oyma + sus.kenar + sus.isik + sus.oymaDolgu.map(\.d) {
                XCTAssertFalse(SVGYolu.komutlar(d: y).isEmpty, "\(d.akim): \(y.prefix(40))")
            }
        }
        // Işık: Gotik'te dört çiçek, Romantizm'de iki dalga, Art Nouveau'da yok (`.beam`)
        XCTAssertTrue(s.donemler[22].isik.isEmpty)
        XCTAssertFalse(s.donemler[0].isik.isEmpty)
        // Barok'ta dolu ışık huzmesi, öbürlerinde yok
        XCTAssertEqual(s.donemler[6].oymaDolgu.count, 1)
        XCTAssertEqual(s.donemler[6].oymaDolgu.first?.saydam, 0.35)
        XCTAssertTrue(s.donemler.filter { $0.k != 6 }.allSatisfy { $0.oymaDolgu.isEmpty })
        // Çerçeve şeridi: Neoklasisizm'de menderes, Art Nouveau'da kare ve daire (kenarın iki çizgisinden fazlası)
        XCTAssertGreaterThan(s.donemler[13].kenar.count, 2)
        XCTAssertGreaterThan(s.donemler[22].kenar.count, 2)
    }

    func testKapakBasligi() {
        XCTAssertEqual(CalisAnaDuzeni.baslikBoyu(sira: 0, ad: "Gotik"), 62)
        XCTAssertEqual(CalisAnaDuzeni.baslikBoyu(sira: 23, ad: "Ekspresyonizm"), 49)
        XCTAssertEqual(CalisAnaDuzeni.baslikBoyu(sira: 5, ad: "Maniyerizm"), 43)
        XCTAssertEqual(CalisAnaDuzeni.baslikBoyu(sira: 1, ad: "Erken Rönesans (İtalya)"), 34)
        XCTAssertEqual(CalisAnaDuzeni.baslikBoyu(sira: 1, ad: "Kuzey Rönesansı ve Flaman resmi"), 32)
        XCTAssertEqual(CalisAnaDuzeni.kapakAdi(sira: 19, akim: "Japon baskısı (Ukiyo-e)"), "Ukiyo-e")
        XCTAssertEqual(CalisAnaDuzeni.kapakAdi(sira: 6, akim: "Barok"), "Barok")
        XCTAssertEqual(CalisAnaDuzeni.ustYazi("y. 1600–1680"), "Y. 1600–1680")
        XCTAssertEqual(CalisAnaDuzeni.kunye(ressam: "Caravaggio", sanatci: 13), "Caravaggio  ·  13 sanatçı")
        XCTAssertEqual(CalisAnaDuzeni.kunye(ressam: "", sanatci: 4), "4 sanatçı")
    }

    func testBirimYazilari() throws {
        let paket = try XCTUnwrap(CalisPaketi.paket)
        XCTAssertEqual(CalisAnaDuzeni.birimYazisi(sira: 0), "almendra")
        XCTAssertEqual(CalisAnaDuzeni.birimYazisi(sira: 23), "bigshouldersdisplay")
        XCTAssertEqual(CalisAnaDuzeni.birimYazisi(sira: 14), "Newsreader-Italic")
        XCTAssertEqual(CalisAnaDuzeni.birimYazisi(sira: 6), "Newsreader")
        // Paketteki bütün kavisler tanınıyor; düzen hall / folio / wave
        for d in paket.donemler {
            XCTAssertNotNil(CalisAnaDuzeni.Kavis(rawValue: d.gorunus.kavis), d.akim)
            XCTAssertTrue(["hall", "folio", "wave"].contains(d.gorunus.duzen), d.akim)
            XCTAssertEqual(d.gorunus.mercek.count, 3, d.akim)
        }
    }
}
