// Z6: 28 dönemin ders girişi tasarımı (Claude-Calis-28 paketi, Kaynak/index.html `items`, `pathsByEra`)
import XCTest
@testable import NoraCekirdek

final class DonemTasarimlariTests: XCTestCase {
    func testYirmiSekizDonemSirali() {
        let l = DonemTasarimlari.hepsi
        XCTAssertEqual(l.count, 28)
        XCTAssertEqual(l.map(\.sira), Array(0..<28))
        XCTAssertEqual(Set(l.map(\.akim)).count, 28)
        XCTAssertEqual(l.first?.akim, "Gotik")
        XCTAssertEqual(l.last?.akim, "Savaş sonrası figürasyon")
        XCTAssertEqual(l.filter(\.tamGoster).map(\.sira), [3, 24, 27])
        XCTAssertEqual(DonemTasarimlari.tasarim(akim: "Rokoko")?.mavi, 0x843f59)
        XCTAssertEqual(DonemTasarimlari.tasarim(akim: "Ekspresyonizm")?.altin, 0x364d61)
        XCTAssertNil(DonemTasarimlari.tasarim(akim: "Romanesk"))
        for t in l {
            XCTAssertTrue((0...4).contains(t.bicim), t.akim)
            XCTAssertGreaterThan(t.yaprak, 0, t.akim)
            XCTAssertTrue((0...100).contains(t.odakX) && (0...100).contains(t.odakY), t.akim)
            XCTAssertFalse(t.ipucu.isEmpty, t.akim)
        }
    }

    func testMotiflerKutudaKalir() throws {
        for t in DonemTasarimlari.hepsi {
            let s = DonemTasarimlari.sus(t)
            XCTAssertFalse(s.cizgi.isEmpty, t.akim)
            let k = try XCTUnwrap(SVGYolu.sinirKutusu(s.cizgi), t.akim)
            // Sol yarı 0…110 civarı, aynası 280…390: süs iki kenarda, kutunun içinde
            XCTAssertGreaterThan(k.x, -12, t.akim)
            XCTAssertLessThan(k.x + k.genislik, 402, t.akim)
            XCTAssertGreaterThan(k.y, -5, t.akim)
            XCTAssertLessThan(k.y + k.yukseklik, 165, t.akim)
            XCTAssertEqual(k.x + k.genislik / 2, 195, accuracy: 0.5, "aynalı: \(t.akim)")
        }
        // repeat() açıldı: İtalyan Barok'ta 12 ışık çizgisi + pencere
        let isik = DonemTasarimlari.hepsi[6]
        XCTAssertEqual(isik.motif.components(separatedBy: "L99 34").count - 1, 12)
    }

    func testMuhur() {
        let gotik = DonemTasarimlari.hepsi[0]
        let m0 = DonemTasarimlari.muhur(gotik)
        let git = { (k: [YolKomutu]) in k.filter { if case .git = $0 { return true }; return false }.count }
        XCTAssertEqual(git(m0.cizgi), 2 + 8)   // iki çember, sekiz yaprak
        XCTAssertEqual(git(m0.dolgu), 8)
        let erken = DonemTasarimlari.hepsi[1]   // 6 yaprak, baklava
        let m1 = DonemTasarimlari.muhur(erken)
        XCTAssertEqual(git(m1.cizgi), 1 + 6)
        XCTAssertTrue(m1.dolgu.isEmpty)
        // Mühür 40×40'lık kutuda (dış çember 1…39)
        for t in DonemTasarimlari.hepsi {
            let k = SVGYolu.sinirKutusu(DonemTasarimlari.muhur(t).cizgi)!
            XCTAssertGreaterThanOrEqual(k.x, 0.5, t.akim)
            XCTAssertLessThanOrEqual(k.x + k.genislik, 39.5, t.akim)
            XCTAssertGreaterThanOrEqual(k.y, 0.5, t.akim)
            XCTAssertLessThanOrEqual(k.y + k.yukseklik, 39.5, t.akim)
        }
    }

    func testKanatYapraklari() {
        let k = DonemTasarimlari.kanat()
        let git = k.dolgu.filter { if case .git = $0 { return true }; return false }.count
        XCTAssertEqual(git, 12)   // altı yaprak, her biri yaprak + sap
        // İlk yaprak translate(32 72) rotate(-33): (0,0) → (32,72)
        guard case let .git(p) = k.dolgu[0] else { return XCTFail() }
        XCTAssertEqual(p.x, 32, accuracy: 1e-9)
        XCTAssertEqual(p.y, 72, accuracy: 1e-9)
    }

    func testEserEslesir() {
        let l = DonemTasarimlari.hepsi
        XCTAssertTrue(DonemTasarimlari.eserEslesir(l[2], eserAdi: "Arnolfini Portresi"))
        XCTAssertTrue(DonemTasarimlari.eserEslesir(l[2], eserAdi: "arnolfini  portresi (The Arnolfini Portrait)"))
        XCTAssertTrue(DonemTasarimlari.eserEslesir(l[7], eserAdi: "Nedimeler"))
        XCTAssertTrue(DonemTasarimlari.eserEslesir(l[19], eserAdi: "Kanagawa Açıklarında Büyük Dalga"))
        XCTAssertFalse(DonemTasarimlari.eserEslesir(l[2], eserAdi: "Kırmızı Türbanlı Adam"))
        XCTAssertFalse(DonemTasarimlari.eserEslesir(l[2], eserAdi: ""))
        let ozel = DonemTasarimlari.eserOzel(l[3], eserAdi: "Son Akşam Yemeği")
        XCTAssertEqual(ozel?.odak, [50, 52])
        XCTAssertEqual(ozel?.ipucu, "Duvar çizgilerinin buluştuğu noktayı bul.")
        XCTAssertEqual(ozel?.tam, true)
        XCTAssertNil(DonemTasarimlari.eserOzel(l[3], eserAdi: "Mona Lisa"))
        XCTAssertNil(DonemTasarimlari.eserOzel(l[3], eserAdi: nil))
    }

    func testAramaVeYazilar() {
        XCTAssertTrue(DonemTasarimlari.eslesir(sorgu: "", akim: "Gotik", sanatcilar: []))
        XCTAssertTrue(DonemTasarimlari.eslesir(sorgu: " cimabue ", akim: "Gotik", sanatcilar: ["Cimabue", "Giotto"]))
        XCTAssertTrue(DonemTasarimlari.eslesir(sorgu: "ispanyol", akim: "İspanyol Barok", sanatcilar: []))
        XCTAssertTrue(DonemTasarimlari.eslesir(sorgu: "İTALYAN", akim: "İtalyan Barok ve Caravaggizm", sanatcilar: []))
        XCTAssertFalse(DonemTasarimlari.eslesir(sorgu: "monet", akim: "Gotik", sanatcilar: ["Cimabue"]))
        XCTAssertEqual(DonemTasarimlari.dugmeYazisi("ogren", sanatciSayisi: 1), "Sanatçıyı öğren")
        XCTAssertEqual(DonemTasarimlari.dugmeYazisi("ogren", sanatciSayisi: 4), "Sanatçıları öğren")
        XCTAssertEqual(DonemTasarimlari.dugmeYazisi("gor", sanatciSayisi: 4), "Derse başla")
        XCTAssertEqual(DonemTasarimlari.adimIpucu("harita"), "Dersi bitirince harita sınavı açılır.")
    }
}
