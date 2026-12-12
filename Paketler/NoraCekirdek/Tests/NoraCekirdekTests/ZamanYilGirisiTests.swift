import XCTest
@testable import NoraCekirdek

final class ZamanYilGirisiTests: XCTestCase {
    func testGecerliYil() {
        XCTAssertEqual(ZamanKadrani.yilCoz("1656"), 1656)
        XCTAssertEqual(ZamanKadrani.yilCoz(" 1403 "), 1403)
        XCTAssertEqual(ZamanKadrani.yilCoz("1250"), 1250)
        XCTAssertEqual(ZamanKadrani.yilCoz("2000"), 2000)
    }

    func testGecersizYil() {
        XCTAssertNil(ZamanKadrani.yilCoz(""))
        XCTAssertNil(ZamanKadrani.yilCoz("abc"))
        XCTAssertNil(ZamanKadrani.yilCoz("1249"))
        XCTAssertNil(ZamanKadrani.yilCoz("2001"))
        XCTAssertNil(ZamanKadrani.yilCoz("16560"))
    }
}
