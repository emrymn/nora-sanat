import XCTest
@testable import NoraCekirdek

final class HareketTests: XCTestCase {
    func testKubikEgriUclarVeOrta() {
        let e = KubikEgri(0.42, 0, 0.58, 1)
        XCTAssertEqual(e.deger(0), 0)
        XCTAssertEqual(e.deger(1), 1)
        XCTAssertEqual(e.deger(0.5), 0.5, accuracy: 1e-4)
        // doğrusal eğri kendisi
        XCTAssertEqual(KubikEgri(1.0 / 3, 1.0 / 3, 2.0 / 3, 2.0 / 3).deger(0.3), 0.3, accuracy: 1e-4)
        // tekdüze
        var onceki = -1.0
        for i in 0...50 { let v = KubikEgri.belir.deger(Double(i) / 50); XCTAssertGreaterThanOrEqual(v, onceki); onceki = v }
    }

    func testCerceveAcilisiKareleri() {
        let panel = (en: 366.0, boy: 760.0), kapak = (x: 20.0, y: 35.0, en: 326.0, boy: 208.0)
        let bas = CerceveAcilisi.kare(0, panel: panel, kapak: kapak)
        XCTAssertEqual(bas.opaklik, 0)
        XCTAssertEqual(bas.egim, -4)
        // yol = min(195, 380 - 35 - 104) = 195
        XCTAssertEqual(bas.kayma, 195 + 32)
        XCTAssertEqual(bas.kirpim.0, 30); XCTAssertEqual(bas.kirpim.1, 15); XCTAssertEqual(bas.kirpim.2, 512); XCTAssertEqual(bas.kirpim.3, 15)
        XCTAssertEqual(bas.kose, 18)
        let orta = CerceveAcilisi.kare(0.29, panel: panel, kapak: kapak)
        XCTAssertEqual(orta.opaklik, 1)
        XCTAssertEqual(orta.kayma, 195, accuracy: 1e-6)
        XCTAssertEqual(orta.egim, -1.7, accuracy: 1e-6)
        let son = CerceveAcilisi.kare(1, panel: panel, kapak: kapak)
        XCTAssertEqual(son.kayma, 0, accuracy: 1e-9)
        XCTAssertEqual(son.egim, 0, accuracy: 1e-9)
        XCTAssertEqual(son.kirpim.2, 0, accuracy: 1e-9)
        XCTAssertEqual(son.kose, 28)
        XCTAssertEqual(son.halka, 0)
        XCTAssertEqual(CerceveAcilisi.kare(0.4, panel: panel, kapak: kapak).halka, 1)
        XCTAssertEqual(CerceveAcilisi.Oge.liste(1).gecikme, 0.64, accuracy: 1e-9)
    }

    func testYolcuSalinimiSinirlar() {
        var enCok = 0.0, egim = 0.0
        for i in 0...400 {
            let d = YolcuSalinimi.deger(Double(i) / 400)
            enCok = max(enCok, -d.dy); egim = max(egim, abs(d.egim))
            XCTAssertLessThanOrEqual(d.dy, 0)
        }
        XCTAssertLessThanOrEqual(enCok, 2.6); XCTAssertGreaterThan(enCok, 2.0)
        XCTAssertLessThanOrEqual(egim, 0.019)
        XCTAssertEqual(YolcuSalinimi.deger(0).dy, 0); XCTAssertEqual(YolcuSalinimi.deger(1).dy, 0, accuracy: 1e-9)
    }

    func testDonemGecisi() {
        XCTAssertEqual(DonemGecisi.ilerleme(0), 0)
        XCTAssertEqual(DonemGecisi.ilerleme(1), 1, accuracy: 1e-9)
        XCTAssertEqual(DonemGecisi.adOpakligi(0), 0)
        XCTAssertEqual(DonemGecisi.adOpakligi(0.5), 1, accuracy: 1e-9)
        XCTAssertEqual(DonemGecisi.adOpakligi(1), 0)
    }

    func testHaritaIsigiGorunurBolgeyleSinirli() {
        let hepsi = HaritaIsigi.lekeler("ortacag", t: 1.3, ust: 0, boy: 1170)
        XCTAssertFalse(hepsi.isEmpty)
        XCTAssertTrue(hepsi.allSatisfy { $0.miktar > 0 && $0.miktar <= 0.6 })
        // gökyüzü yıldızları yalnız üst kısım görünürken
        let alt = HaritaIsigi.lekeler("ortacag", t: 1.3, ust: 400)
        XCTAssertFalse(alt.contains { $0.renk == .yildiz })
        XCTAssertEqual(HaritaIsigi.havuzlar["ronesans"]?.count, 124)
        XCTAssertTrue(HaritaIsigi.lekeler("modern", t: 2, ust: 0, boy: 1170).allSatisfy { $0.renk == .gunes })
        XCTAssertTrue(HaritaIsigi.isikli("barok2"))
        // aynı an aynı lekeler (kare kare titreme yok)
        XCTAssertEqual(HaritaIsigi.lekeler("ronesans", t: 4, ust: 300), HaritaIsigi.lekeler("ronesans", t: 4, ust: 300))
    }
}
