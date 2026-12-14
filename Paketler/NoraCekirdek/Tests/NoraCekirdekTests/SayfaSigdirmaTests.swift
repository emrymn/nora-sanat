import XCTest
@testable import NoraCekirdek

final class SayfaSigdirmaTests: XCTestCase {
    func testDilPayi() {
        XCTAssertEqual(SayfaSigdirma.dilPayi, 20)
    }

    func testGorselBoyu() {
        // iPhone 13'te Başyapıt ayrıntısı: sayfa 669, metin 380, sabit 84 → 205
        XCTAssertEqual(SayfaSigdirma.gorselBoyu(sayfa: 669, metin: 380, sabit: 84, enAz: 0.28, enCok: 0.51), 205, accuracy: 1e-9)
        // kısa metin: en çok %51
        XCTAssertEqual(SayfaSigdirma.gorselBoyu(sayfa: 669, metin: 100, sabit: 84, enAz: 0.28, enCok: 0.51), 669 * 0.51, accuracy: 1e-9)
        // uzun metin: en az %28 (sayfa kayar)
        XCTAssertEqual(SayfaSigdirma.gorselBoyu(sayfa: 669, metin: 600, sabit: 84, enAz: 0.28, enCok: 0.51), 669 * 0.28, accuracy: 1e-9)
        XCTAssertEqual(SayfaSigdirma.gorselBoyu(sayfa: 0, metin: 10, sabit: 0, enAz: 0.2, enCok: 0.5), 0)
    }

    func testKonuKapakBoyu() {
        XCTAssertEqual(KonuAlbumu.kapakBoyu(sayfa: 587, kisa: false), 237)
        XCTAssertEqual(KonuAlbumu.kapakBoyu(sayfa: 900, kisa: false), 375)
        XCTAssertEqual(KonuAlbumu.kapakBoyu(sayfa: 450, kisa: false), 176)
        XCTAssertEqual(KonuAlbumu.kapakBoyu(sayfa: 470, kisa: true), 170)
        XCTAssertEqual(KonuAlbumu.kapakBoyu(sayfa: 400, kisa: true), 144)
    }
}
