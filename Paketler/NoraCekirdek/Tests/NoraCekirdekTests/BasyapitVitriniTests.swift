import XCTest
@testable import NoraCekirdek

final class BasyapitVitriniTests: XCTestCase {
    private func b(_ a: String, _ s: String, _ baslik: String, ozgun: String = "", ozet: String = "", bak: [String] = []) -> Basyapit {
        Basyapit(anahtar: a, sanatci: s, baslik: baslik, ozgun: ozgun, ozet: ozet, bolumler: [], bak: bak)
    }

    func testAramaTurkceVeSanatciAdiyla() {
        let l = [b("1", "vermeer", "İnci Küpeli Kız", ozgun: "Meisje met de parel"),
                 b("2", "gogh", "Yıldızlı Gece"), b("3", "botticelli", "Venüs'ün Doğuşu")]
        let ad: (String) -> String = { ["vermeer": "Vermeer", "gogh": "van Gogh", "botticelli": "Sandro Botticelli"][$0] ?? "" }
        XCTAssertEqual(BasyapitVitrini.ara(l, "", sanatciAdi: ad).map(\.anahtar), ["1", "2", "3"])
        XCTAssertEqual(BasyapitVitrini.ara(l, "inci kupeli", sanatciAdi: ad).map(\.anahtar), ["1"])
        XCTAssertEqual(BasyapitVitrini.ara(l, "  YILDIZLI ", sanatciAdi: ad).map(\.anahtar), ["2"])
        XCTAssertEqual(BasyapitVitrini.ara(l, "venus", sanatciAdi: ad).map(\.anahtar), ["3"])
        XCTAssertEqual(BasyapitVitrini.ara(l, "gogh", sanatciAdi: ad).map(\.anahtar), ["2"])
        XCTAssertEqual(BasyapitVitrini.ara(l, "parel", sanatciAdi: ad).map(\.anahtar), ["1"])
        XCTAssertEqual(BasyapitVitrini.ara(l, "picasso", sanatciAdi: ad).map(\.anahtar), [])
    }

    func testSiraBilinirlikVeKararli() {
        let l = [b("a", "x", "A"), b("b", "x", "B"), b("c", "x", "C"), b("d", "x", "D")]
        let sl = ["a": 3, "b": 9, "c": 3, "d": 0]
        XCTAssertEqual(BasyapitVitrini.sirala(l) { sl[$0.anahtar] ?? 0 }.map(\.anahtar), ["b", "a", "c", "d"])
    }

    func testBaslikHizaVeAdim() {
        XCTAssertEqual(BasyapitVitrini.baslik(sorgu: "", donemAdi: nil), "Tüm Eserler")
        XCTAssertEqual(BasyapitVitrini.baslik(sorgu: "", donemAdi: "Barok"), "Barok")
        XCTAssertEqual(BasyapitVitrini.baslik(sorgu: "gece", donemAdi: "Barok"), "Sonuçlar")
        XCTAssertEqual((0..<8).map(BasyapitVitrini.ortalanir), [false, true, true, false, false, true, true, false])
        XCTAssertEqual(BasyapitVitrini.adim(0, -1, adet: 4), 3)
        XCTAssertEqual(BasyapitVitrini.adim(3, 1, adet: 4), 0)
        XCTAssertEqual(BasyapitVitrini.adim(0, 1, adet: 0), 0)
    }

    func testNot() {
        XCTAssertEqual(BasyapitVitrini.not(b("1", "x", "A", ozet: "Özet. İkinci.", bak: ["", "İncinin alt kenarına bak."])),
                       "İncinin alt kenarına bak.")
        XCTAssertEqual(BasyapitVitrini.not(b("1", "x", "A", ozet: "Kısa bir özet! Sonra devam.")), "Kısa bir özet!")
        XCTAssertEqual(BasyapitVitrini.not(b("1", "x", "A", ozet: "Noktasız özet")), "Noktasız özet")
        XCTAssertNil(BasyapitVitrini.not(b("1", "x", "A")))
    }
}
