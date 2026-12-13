import XCTest
@testable import NoraCekirdek

final class ZamanCagiTests: XCTestCase {
    private func s(_ id: String, _ d: Int?, _ o: Int?) -> Sanatci {
        var x = Sanatci(json: .nesne([]))
        x.id = id
        x.dogum = d
        x.olum = o
        return x
    }

    func testEksenOnlukVeBilinenTarihler() {
        // zm.png: 1403, Limbourg ? – 1416, Gentile 1370 – 1427, Angelico 1395 – 1455, Uccello 1397 – 1475 → 1370…1480
        let l = ZamanKadrani.yasayanlar([s("l", nil, 1416), s("g", 1370, 1427), s("a", 1395, 1455), s("u", 1397, 1475)], yil: 1403)
        XCTAssertEqual(l.map(\.id), ["l", "g", "a", "u"])
        XCTAssertEqual(ZamanKadrani.cagEkseni(l, yil: 1403), 1370...1480)
        // Kimse yoksa yılın ±25'i
        XCTAssertEqual(ZamanKadrani.cagEkseni([], yil: 1503), 1470...1530)
    }

    func testBilinmeyenTarihTuretilmez() {
        let eksen = 1370...1480
        let lim = ZamanKadrani.cizgi(s("l", nil, 1416), yil: 1403, eksen: eksen)
        XCTAssertTrue(lim.dogumBilinmiyor)
        XCTAssertFalse(lim.olumBilinmiyor)
        XCTAssertEqual(lim.bas, 0.3, accuracy: 1e-9) // seçili yıldan başlar (1403), 1356 değil
        XCTAssertEqual(lim.son, 46.0 / 110, accuracy: 1e-9)
        XCTAssertEqual(lim.yilKonumu, 0.3, accuracy: 1e-9)
        let g = ZamanKadrani.cizgi(s("g", 1370, 1427), yil: 1403, eksen: eksen)
        XCTAssertFalse(g.tahmini)
        XCTAssertEqual(g.bas, 0, accuracy: 1e-9)
        XCTAssertEqual(g.son, 57.0 / 110, accuracy: 1e-9)
        let o = ZamanKadrani.cizgi(s("o", 1390, nil), yil: 1403, eksen: eksen)
        XCTAssertTrue(o.olumBilinmiyor)
        XCTAssertEqual(o.son, 0.3, accuracy: 1e-9)
    }

    func testYillarYazisi() {
        XCTAssertEqual(ZamanKadrani.yillar(s("l", nil, 1416)), "? – 1416")
        XCTAssertEqual(ZamanKadrani.yillar(s("g", 1370, 1427)), "1370 – 1427")
        XCTAssertEqual(ZamanKadrani.yillar(s("x", 1400, nil)), "1400 – ?")
    }
}
