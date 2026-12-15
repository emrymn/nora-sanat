import Foundation
import XCTest
@testable import NoraCekirdek

/// Z17 · Başyapıtlar detayında ışık: gerçek `eser_ayrintilari.json` (264 eser) üzerinde
final class EserIsigiTests: XCTestCase {
    private func ayrintilar() throws -> [AyrintiKaydi] {
        AyrintiKurallari.ayrintilariAl(veri: try Data(contentsOf: XCTUnwrap(
            Bundle.module.url(forResource: "Ornekler/goruntuleyici/eser_ayrintilari", withExtension: "json"))))
    }

    func testHerBasyapittaIsikVar() throws {
        let l = try ayrintilar()
        XCTAssertEqual(l.count, 264)
        for k in l {
            XCTAssertTrue(EserIsigiKurali.gosterilir(anahtar: k.anahtar, noktalar: k.noktalar, kayitGorseli: k.gorsel,
                                                    gosterilenGorsel: k.gorsel), k.anahtar)
            // Açılışta ilk üç bölge sırayla: hepsi geçerli dikdörtgen, resmin içinde
            let b = EserIsigiKurali.bolgeler(k.noktalar)
            XCTAssertEqual(b.count, k.noktalar.count)
            for r in b.prefix(EserIsigiKurali.acilisBolgeSayisi) {
                XCTAssertGreaterThan(r.width, 0, k.anahtar)
                XCTAssertLessThanOrEqual(r.maxX, 1.0001, k.anahtar)
                XCTAssertLessThanOrEqual(r.maxY, 1.0001, k.anahtar)
            }
        }
        // Dört özel hareketin eserleri kayıtta
        XCTAssertEqual(EserIsigiKurali.ozelEserler.subtracting(l.map(\.anahtar)), [])
    }

    func testKayitYoksaVeGorselDegistiyseYok() throws {
        let l = try ayrintilar()
        let k = try XCTUnwrap(l.first { $0.anahtar == "Q45585" })
        XCTAssertFalse(EserIsigiKurali.gosterilir(anahtar: "Q1", noktalar: [], kayitGorseli: "", gosterilenGorsel: nil))
        XCTAssertFalse(EserIsigiKurali.gosterilir(anahtar: k.anahtar, noktalar: k.noktalar, kayitGorseli: k.gorsel,
                                                 gosterilenGorsel: "baska"))
        // Ekrandaki görselin adı bilinmiyorsa kayıt geçerli sayılır
        XCTAssertTrue(EserIsigiKurali.gosterilir(anahtar: k.anahtar, noktalar: k.noktalar, kayitGorseli: k.gorsel,
                                                gosterilenGorsel: nil))
    }

    func testBolgelerVeSureler() {
        let n = [AyrintiNoktasi(ad: "a", x: 0.33, y: 0.18, w: 0.45, h: 0.32, metin: ""),
                 AyrintiNoktasi(ad: "b", x: 0.9, y: 0.1, w: 0.3, h: 0.1, metin: "")]
        let b = EserIsigiKurali.bolgeler(n)
        XCTAssertEqual(b[0].minX, 0.33, accuracy: 1e-9)
        XCTAssertEqual(b[0].midY, 0.34, accuracy: 1e-9)
        XCTAssertEqual(b[1], .zero)  // resmin dışına taşan nokta çizilmez, sıra korunur
        XCTAssertEqual(EserIsigiKurali.sure(secim: nil), 4.9)
        XCTAssertEqual(EserIsigiKurali.sure(secim: 0), 1.55)
    }
}
