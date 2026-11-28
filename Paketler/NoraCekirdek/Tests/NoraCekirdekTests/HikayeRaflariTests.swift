import XCTest
@testable import NoraCekirdek

final class HikayeRaflariTests: XCTestCase {
    func testAkimSirasi() {
        XCTAssertEqual(HikayeRafi.akim(sirasi: 2), .gotikErken)     // Gotik
        XCTAssertEqual(HikayeRafi.akim(sirasi: 4), .gotikErken)     // Erken Rönesans
        XCTAssertEqual(HikayeRafi.akim(sirasi: 6), .yuksekKuzey)    // Yüksek Rönesans
        XCTAssertEqual(HikayeRafi.akim(sirasi: 8), .venedikManiyerizm)
        XCTAssertEqual(HikayeRafi.akim(sirasi: 13), .barok)         // Fransız Klasisizmi
        XCTAssertEqual(HikayeRafi.akim(sirasi: 17), .romantik)
        XCTAssertEqual(HikayeRafi.akim(sirasi: 18), .modern)        // Prerafaelitler
        XCTAssertEqual(HikayeRafi.akim(sirasi: 19), .romantik)      // Akademizm
        XCTAssertEqual(HikayeRafi.akim(sirasi: 22), .romantik)      // Ukiyo-e
        XCTAssertEqual(HikayeRafi.akim(sirasi: 23), .modern)
    }

    func testGruplar() {
        let akim: [String: Double] = ["giotto": 2, "leonardo": 6, "michelangelo": 6, "caravaggio": 9, "monet": 21]
        let dogum: [String: Int] = ["giotto": 1267, "leonardo": 1452, "michelangelo": 1475, "caravaggio": 1571,
                                    "monet": 1840, "bilinmez": 1600]
        let hikayeler = ["monet", "michelangelo", "leonardo", "caravaggio", "bilinmez", "giotto"]
        // (bölüm, sanatçı, dizi)
        let bolumler = [("d1", "leonardo", "dueller"), ("d2", "michelangelo", "dueller"), ("k1", "michelangelo", "kiskanclik"),
                        ("c1", "caravaggio", "olumler")]
        let g = HikayeRaflari.gruplar(hikayeler: hikayeler, hikayeSanatcisi: { $0 },
                                      bolumler: bolumler, bolumSanatcisi: { $0.1 }, bolumDizisi: { $0.2 },
                                      akimSirasi: { akim[$0] }, dogum: { dogum[$0] })
        XCTAssertEqual(g.map(\.raf), [.gotikErken, .yuksekKuzey, .barok, .modern])
        XCTAssertEqual(g[1].hikayeler, ["leonardo", "michelangelo"])
        XCTAssertEqual(g[2].hikayeler, ["caravaggio", "bilinmez"])   // akımı yok → doğumla (1600) Barok, doğum sırasıyla
        XCTAssertNil(g[0].tema)
        XCTAssertEqual(g[1].tema?.0, "d1")
        XCTAssertEqual(g[2].tema?.0, "c1")
    }
}
