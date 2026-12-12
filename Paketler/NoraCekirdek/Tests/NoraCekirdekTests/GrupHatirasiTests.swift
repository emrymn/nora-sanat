import XCTest
@testable import NoraCekirdek

final class GrupHatirasiTests: XCTestCase {
    func testBosSergi() {
        XCTAssertNil(GrupHatirasi.sec([]))
    }

    func testHatasizTurdaSonEser() {
        XCTAssertEqual(GrupHatirasi.sec([("a", true), ("b", true), ("c", true)]), 2)
    }

    func testEnCokKaristirilaninIlkYanlisi() {
        let s: [(id: String, dogru: Bool)] = [("a", false), ("b", true), ("b", false), ("a", true), ("b", false)]
        XCTAssertEqual(GrupHatirasi.sec(s), 2)
    }

    func testEsitlikteOnceYanlisYapilan() {
        let s: [(id: String, dogru: Bool)] = [("a", true), ("c", false), ("b", false)]
        XCTAssertEqual(GrupHatirasi.sec(s), 1)
    }

    func testBakisIlkCumle() {
        XCTAssertEqual(GrupHatirasi.bakis(""), "")
        let b = GrupHatirasi.bakis("Derinliği veren çizgileri bul. Figürler heykel gibi ağırdır.")
        XCTAssertTrue(b.hasPrefix("Derinliği veren çizgileri bul"))
        XCTAssertFalse(b.contains("Figürler"))
    }
}
