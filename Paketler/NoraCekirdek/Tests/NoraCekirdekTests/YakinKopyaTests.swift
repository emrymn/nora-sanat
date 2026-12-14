import XCTest
@testable import NoraCekirdek

final class YakinKopyaTests: XCTestCase {
    func testCommonsBuyukBasamaklar() {
        let a = GorselAdresleri()
        let l = a.yakinKopyalar(Gorsel(k: "commons", d: "Ophelia (Millais).jpg"))
        XCTAssertEqual(l.count, 2)
        XCTAssertTrue(l[0].hasPrefix("https://upload.wikimedia.org/wikipedia/commons/thumb/"))
        XCTAssertTrue(l[0].contains("/3840px-"), l[0])
        XCTAssertTrue(l[1].contains("/1920px-"), l[1])
        // 1920 olan sitenin kendi kuralıyla aynı
        XCTAssertEqual(l[1], GorselAdresleri.commonsKucuk("Ophelia (Millais).jpg", genislik: 1920))
    }

    func testEnBuyukKopyaOnce() throws {
        let a = GorselAdresleri(yerel: try JSONDeger.coz(Data(#"{"gorseller":{"commons:A.jpg":"a1"}}"#.utf8)),
                                kaynak: try JSONDeger.coz(Data(#"{"adres":"https://g.example","devasa":["a1"]}"#.utf8)))
        XCTAssertEqual(a.yakinKopyalar(Gorsel(k: "commons", d: "A.jpg")), ["https://g.example/d/a1.jpg"])
    }

    func testDigerKaynaklar() {
        let a = GorselAdresleri()
        XCTAssertEqual(a.yakinKopyalar(Gorsel(k: "nga", i: "https://api.nga.gov/iiif/abc")),
                       ["https://api.nga.gov/iiif/abc/full/!3000,3000/0/default.jpg"])
        XCTAssertEqual(a.yakinKopyalar(Gorsel(k: "aic", i: "x")), [])
        XCTAssertEqual(a.yakinKopyalar(Gorsel(k: "commons", d: " ")), [])
    }
}
