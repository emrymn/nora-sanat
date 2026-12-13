import XCTest
@testable import NoraCekirdek

final class GaleriBolumuTests: XCTestCase {
    func testSiraVeAdlar() {
        XCTAssertEqual(GaleriBolumu.allCases.map(\.ad), ["Akımlar", "Başyapıtlar", "Konular", "Zaman"])
        XCTAssertEqual(GaleriBolumu.allCases.map(\.rawValue), [0, 1, 2, 3])
    }

    func testMenuNotlariGercekSayidan() {
        XCTAssertEqual(GaleriBolumu.basyapitlar.not(eserSayisi: 263), "263 eser")
        XCTAssertEqual(GaleriBolumu.basyapitlar.not(eserSayisi: 7), "7 eser")
        XCTAssertEqual(GaleriBolumu.akimlar.not(eserSayisi: 263), "Sanat dönemleri")
        XCTAssertEqual(GaleriBolumu.konular.not(eserSayisi: 0), "Aynı konu, farklı sanatçılar")
        XCTAssertEqual(GaleriBolumu.zaman.not(eserSayisi: 0), "Yıllara göre sanatçılar")
    }

    func testMenuKarari() {
        XCTAssertEqual(GaleriMenuSecimi.karar(secili: .akimlar, dokunulan: nil, derinlik: 2), .kapat)
        XCTAssertEqual(GaleriMenuSecimi.karar(secili: .akimlar, dokunulan: .akimlar, derinlik: 0), .kapat)
        XCTAssertEqual(GaleriMenuSecimi.karar(secili: .akimlar, dokunulan: .akimlar, derinlik: 1), .basaDon)
        XCTAssertEqual(GaleriMenuSecimi.karar(secili: .akimlar, dokunulan: .zaman, derinlik: 3), .gec(.zaman))
    }

    func testHerBolumSonKonumunuKorur() {
        var h = GaleriBolumHafizasi<String>()
        // Akımlar'da iki sayfa derindeyken Başyapıtlar'a: Başyapıtlar başından
        XCTAssertEqual(h.gec(.akimlar, yol: ["akim/Gotik", "sanatci/giotto"], hedef: .basyapitlar), [])
        // Başyapıtlar'da bir okuma açıkken Akımlar'a: Akımlar'ın yolu geri gelir
        XCTAssertEqual(h.gec(.basyapitlar, yol: ["basyapit/Q1"], hedef: .akimlar), ["akim/Gotik", "sanatci/giotto"])
        XCTAssertEqual(h.gec(.akimlar, yol: [], hedef: .basyapitlar), ["basyapit/Q1"])
        h.unut(.basyapitlar)
        XCTAssertEqual(h.gec(.zaman, yol: [], hedef: .basyapitlar), [])
    }
}
