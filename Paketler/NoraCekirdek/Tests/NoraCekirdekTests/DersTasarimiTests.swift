import XCTest
@testable import NoraCekirdek

final class DersTasarimiTests: XCTestCase {
    func testUstYazilar() {
        let u = DersTasarimi.ustYazilar(akim: "Kuzey Rönesansı", no: 2, bolumSayisi: 3, seviye: .orta)
        XCTAssertEqual(u.ust, "KUZEY RÖNESANSI")
        XCTAssertEqual(u.alt, "2. Bölüm · Orta")
        // Tek bölümlü dönem: yalnız seviye; tanıtım turunda tanıtılan seviye
        XCTAssertEqual(DersTasarimi.ustYazilar(akim: "İzlenimcilik", no: 1, bolumSayisi: 1, seviye: .kolay).alt, "Kolay")
        XCTAssertEqual(DersTasarimi.ustYazilar(akim: "Gotik", no: 1, bolumSayisi: 2, seviye: .tanitim(orta: true, grup: nil)).alt,
                       "1. Bölüm · Orta")
        XCTAssertEqual(DersTasarimi.ustYazilar(akim: "istanbul", no: 1, bolumSayisi: 1, seviye: .zor).ust, "İSTANBUL")
    }

    func testTanitimSecimiVeKaydirma() {
        XCTAssertEqual(DersTasarimi.secim(5, adet: 5), 0)
        XCTAssertEqual(DersTasarimi.secim(-1, adet: 5), 4)
        XCTAssertEqual(DersTasarimi.secim(2, adet: 3), 2)
        XCTAssertEqual(DersTasarimi.secim(3, adet: 0), 0)
        XCTAssertEqual(DersTasarimi.kaydirma(dx: 60), -1)
        XCTAssertEqual(DersTasarimi.kaydirma(dx: -60), 1)
        XCTAssertNil(DersTasarimi.kaydirma(dx: 40))
        XCTAssertNil(DersTasarimi.kaydirma(dx: 60, dy: 90))
        XCTAssertEqual(DersTasarimi.yon(eski: 0, yeni: 3), 1)
        XCTAssertEqual(DersTasarimi.yon(eski: 3, yeni: 0), -1)
    }

    func testTanitimYazilari() {
        XCTAssertEqual(DersTasarimi.sanatciSayaci(0, 5), "Sanatçı 1 / 5")
        XCTAssertEqual(DersTasarimi.sanatciSayaci(4, 5), "Sanatçı 5 / 5")
        XCTAssertEqual(DersTasarimi.tanitimDugmesi(son: false, soruSayisi: 10), "Sıradaki sanatçı")
        XCTAssertEqual(DersTasarimi.tanitimDugmesi(son: true, soruSayisi: 10), "Teste başla")
        XCTAssertEqual(DersTasarimi.tanitimDugmesi(son: true, soruSayisi: 0), "Haritaya dön")
        XCTAssertTrue(DersTasarimi.testeGecGorunur(son: false, soruSayisi: 8))
        XCTAssertFalse(DersTasarimi.testeGecGorunur(son: true, soruSayisi: 8))
        XCTAssertFalse(DersTasarimi.testeGecGorunur(son: false, soruSayisi: 0))
        XCTAssertEqual(DersTasarimi.cizgi(1, 5), [true, true, false, false, false])
    }

    func testAdParcalari() {
        let a = DersTasarimi.ad("Hans Holbein (Genç)")
        XCTAssertEqual(a.ilk, "Hans"); XCTAssertEqual(a.kalan, "Holbein"); XCTAssertEqual(a.ek, "(Genç)")
        let b = DersTasarimi.ad("Piero della Francesca")
        XCTAssertEqual(b.ilk, "Piero"); XCTAssertEqual(b.kalan, "della Francesca"); XCTAssertNil(b.ek)
        let c = DersTasarimi.ad("Giotto")
        XCTAssertEqual(c.ilk, ""); XCTAssertEqual(c.kalan, "Giotto")
        let d = DersTasarimi.ad("(Adsız)")
        XCTAssertEqual(d.kalan, "(Adsız)"); XCTAssertNil(d.ek)
    }

    func testSoruKurallari() {
        XCTAssertEqual(DersTasarimi.portreGecikmesi(0), 0.12, accuracy: 1e-9)
        XCTAssertEqual(DersTasarimi.portreGecikmesi(3), 0.375, accuracy: 1e-9)
        XCTAssertEqual(DersTasarimi.sonucEtiketi(dogru: true, bilmiyorum: false), "Doğru yanıt")
        XCTAssertEqual(DersTasarimi.sonucEtiketi(dogru: false, bilmiyorum: true), "Eserin sanatçısı")
        XCTAssertEqual(DersTasarimi.sonucEtiketi(dogru: false, bilmiyorum: false), "Yanlış · Doğru yanıt")
        XCTAssertEqual(DersTasarimi.sonrakiDugmesi(akimBekliyor: true, son: true), "Hangi akım?")
        XCTAssertEqual(DersTasarimi.sonrakiDugmesi(akimBekliyor: false, son: true), "Sonuçları gör")
        XCTAssertEqual(DersTasarimi.sonrakiDugmesi(akimBekliyor: false, son: false), "Sonraki soru")
        XCTAssertEqual(DersTasarimi.sikDurumu("a", dogru: "a", secilen: "b", cevaplandi: true), .dogru)
        XCTAssertEqual(DersTasarimi.sikDurumu("b", dogru: "a", secilen: "b", cevaplandi: true), .yanlis)
        XCTAssertEqual(DersTasarimi.sikDurumu("c", dogru: "a", secilen: "b", cevaplandi: true), .sonuk)
        XCTAssertEqual(DersTasarimi.sikDurumu("c", dogru: "a", secilen: nil, cevaplandi: false), .bekliyor)
        // Bilmiyorum: seçilen yok, yanlış işareti çıkmaz
        XCTAssertEqual(DersTasarimi.sikDurumu("b", dogru: "a", secilen: nil, cevaplandi: true), .sonuk)
    }

    func testOlculer() {
        XCTAssertFalse(DersTasarimi.kisa(844))
        XCTAssertTrue(DersTasarimi.kisa(667))
        // iPhone 13: 844 − 500 − (47 + 34) = 263
        XCTAssertEqual(DersTasarimi.tanitimTabloYuksekligi(ekran: 844, guvenli: 81), 263)
        XCTAssertEqual(DersTasarimi.tanitimTabloYuksekligi(ekran: 667, guvenli: 20), 189)
        XCTAssertEqual(DersTasarimi.tanitimTabloYuksekligi(ekran: 568, guvenli: 20), 145)
        XCTAssertEqual(DersTasarimi.soruTabloYuksekligi(ekran: 844, guvenli: 81), 373)
        XCTAssertEqual(DersTasarimi.soruTabloYuksekligi(ekran: 667, guvenli: 20), 305)
    }

    func testSuslerOkunur() throws {
        let t = try XCTUnwrap(SVGCizim(DersTasarimi.sus(soru: false)))
        // iki dal × (1 gövde + 10 yaprak) + 3 halka
        XCTAssertEqual(t.parcalar.count, 2 * 11 + 3)
        XCTAssertEqual(t.kutu.en, 480)
        let s = try XCTUnwrap(SVGCizim(DersTasarimi.sus(soru: true)))
        XCTAssertEqual(s.parcalar.count, 36 + 3)
        let k = try XCTUnwrap(SVGCizim(DersTasarimi.kemer))
        XCTAssertEqual(k.parcalar.count, 13 + 3)
        XCTAssertEqual(k.parcalar.filter { $0.dolgu != nil }.count, 1)
        // Kemer 84 genişliğin içinde kalır
        for p in k.parcalar {
            for c in p.komutlar {
                if case let .cizgi(n) = c { XCTAssertTrue(n.x >= -0.01 && n.x <= 84.01) }
            }
        }
    }
}
