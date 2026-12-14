import XCTest
@testable import NoraCekirdek

final class YatayKaydirmaTests: XCTestCase {
    func testYon() {
        XCTAssertNil(YatayKaydirma.yonu(dx: 4, dy: 3))
        XCTAssertEqual(YatayKaydirma.yonu(dx: 3, dy: 12), false)
        XCTAssertEqual(YatayKaydirma.yonu(dx: -20, dy: 6), true)
        XCTAssertEqual(YatayKaydirma.yonu(dx: 10, dy: 30), false)
    }

    func testAdim() {
        // 390 pt: eşik max(44, 46.8) = 46.8
        XCTAssertEqual(YatayKaydirma.adim(fark: -60, tahmini: -80, genislik: 390), 1, "sola: sonraki")
        XCTAssertEqual(YatayKaydirma.adim(fark: 60, tahmini: 80, genislik: 390), -1, "sağa: önceki")
        XCTAssertEqual(YatayKaydirma.adim(fark: -20, tahmini: -30, genislik: 390), 0, "kısa ve yavaş")
        XCTAssertEqual(YatayKaydirma.adim(fark: -25, tahmini: -140, genislik: 390), 1, "kısa ama hızlı itiş")
        XCTAssertEqual(YatayKaydirma.adim(fark: -25, tahmini: 140, genislik: 390), 0, "ters yöne tahmin sayılmaz")
        // dar ekranda en az 44
        XCTAssertEqual(YatayKaydirma.adim(fark: 40, tahmini: 40, genislik: 300), 0)
        XCTAssertEqual(YatayKaydirma.adim(fark: 45, tahmini: 45, genislik: 300), -1)
    }

    func testKayma() {
        XCTAssertEqual(YatayKaydirma.kayma(fark: 40, genislik: 390), 20)
        XCTAssertEqual(YatayKaydirma.kayma(fark: -400, genislik: 390), -117, accuracy: 1e-9)
    }

    func testDokunmaSuzgeci() {
        let t = Date(timeIntervalSince1970: 1000)
        var s = DokunmaSuzgeci()
        XCTAssertTrue(s.gecerli(t), "hiç kaydırılmadıysa dokunma geçerli")
        s.kaydiriyor(t)
        XCTAssertFalse(s.gecerli(t.addingTimeInterval(0.5)), "kaydırma sürerken dokunma yok")
        XCTAssertTrue(s.gecerli(t.addingTimeInterval(1.2)), "iptal edilmiş sürükleme kilidi bırakır")
        s.bitti(t.addingTimeInterval(0.6))
        XCTAssertFalse(s.gecerli(t.addingTimeInterval(0.8)), "bırakınca gelen dokunma yok sayılır")
        XCTAssertTrue(s.gecerli(t.addingTimeInterval(1.0)), "sonraki dokunma geçerli")
    }
}
