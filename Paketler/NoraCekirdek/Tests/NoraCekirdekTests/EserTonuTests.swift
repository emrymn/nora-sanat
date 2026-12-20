import XCTest
@testable import NoraCekirdek

final class EserTonuTests: XCTestCase {
    func testRengiYokVarsayilan() {
        XCTAssertEqual(EserTonu.vurgu(nil), EserTonu.varsayilan)
        XCTAssertEqual(EserTonu.vurgu(RGBA(0.5, 0.5, 0.5)), EserTonu.varsayilan)
    }

    func testTonKorunurAcikOlur() {
        // Koyu lacivert (Yıldızlı Gece) → açık mavi; koyu kahve → açık altın
        let mavi = EserTonu.vurgu(RGBA(0.1, 0.18, 0.4))
        XCTAssertGreaterThan(mavi.b, mavi.r)
        let kahve = EserTonu.vurgu(RGBA(0.35, 0.22, 0.1))
        XCTAssertGreaterThan(kahve.r, kahve.b)
        for c in [mavi, kahve] {
            let l = (max(c.r, c.g, c.b) + min(c.r, c.g, c.b)) / 2
            XCTAssertEqual(l, 0.68, accuracy: 0.01)
        }
    }

    func testCokDoygunYumusar() {
        let c = EserTonu.vurgu(RGBA(1, 0, 0))
        let mx = max(c.r, c.g, c.b), mn = min(c.r, c.g, c.b), l = (mx + mn) / 2
        XCTAssertEqual((mx - mn) / (1 - abs(2 * l - 1)), 0.62, accuracy: 0.01)
    }
}
