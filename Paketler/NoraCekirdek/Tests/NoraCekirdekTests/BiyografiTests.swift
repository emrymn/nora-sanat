// Z5a: biyografi özeti (Atlas-Sanatci-Paket madde 3)
import Foundation
import XCTest
@testable import NoraCekirdek

final class BiyografiTests: XCTestCase {
    private let vanGogh = "Vincent Willem van Gogh (30 Mart 1853 – 29 Temmuz 1890), Hollandalı ressam. Üst orta sınıf bir aileye doğan Van Gogh çocukken ciddi, sessiz ve saygılıydı ayrıca resim de yapmaktaydı. Gençliğinde sanat simsarı olarak çalıştı ancak Londra'ya gönderildikten sonra bunalıma girdi. Döndükten sonra Belçika'nın güneyinde Protestan misyoneri olarak çalıştı."

    func testCumlelereBoler() {
        let c = Biyografi.cumleler(vanGogh)
        XCTAssertEqual(c.count, 4)
        XCTAssertEqual(c[0], "Vincent Willem van Gogh (30 Mart 1853 – 29 Temmuz 1890), Hollandalı ressam.")
        XCTAssertEqual(Biyografi.cumleler("St. Rémy'de kaldı. Sonra döndü.").count, 2)
        XCTAssertEqual(Biyografi.cumleler("J. Paul Getty müzesinde. Bitti.").count, 2)
    }

    func testOzetCumleSinirinda() {
        let b = Biyografi(metin: vanGogh + "\nİkinci paragraf.", kaynakAd: "Türkçe Vikipedi", kaynakUrl: nil)
        let o = b.ozet()
        XCTAssertTrue(o.hasPrefix("Vincent Willem van Gogh"))
        XCTAssertTrue(o.hasSuffix("."))
        XCTAssertTrue(o.count >= 220 && o.count <= 380, "\(o.count)")
        XCTAssertFalse(o.contains("İkinci paragraf"))
        XCTAssertFalse(b.ozetTamami)
    }

    func testUzunTekCumleKesilir() {
        let uzun = String(repeating: "kelime ", count: 90) + "son."
        let o = Biyografi(metin: uzun, kaynakAd: "", kaynakUrl: nil).ozet()
        XCTAssertTrue(o.hasSuffix("…"))
        XCTAssertLessThanOrEqual(o.count, 381)
    }

    func testDosyadanOkur() throws {
        let json = """
        {"sanatcilar": {"a": {"metin": "Kısa.", "dil": "tr", "kaynak": {"ad": "Türkçe Vikipedi", "url": "https://tr.wikipedia.org/wiki/A"}},
                        "b": {"metin": "  ", "dil": "tr"}}}
        """
        let d = Biyografi.oku(try JSONDeger.coz(Data(json.utf8)))
        XCTAssertEqual(d.count, 1)
        XCTAssertEqual(d["a"]?.kaynakAd, "Türkçe Vikipedi")
        XCTAssertEqual(d["a"]?.kaynakUrl?.host, "tr.wikipedia.org")
        XCTAssertEqual(d["a"]?.ozetTamami, true)
    }
}
