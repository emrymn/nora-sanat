import XCTest
@testable import NoraCekirdek

/// Z14b: Başyapıtlar sergisinin on bir keşfi (Basyapitlar-Claude.zip, Kaynak.html `addStudy`, `mount`)
final class SergiKesifleriTests: XCTestCase {
    func testKesiflerinYeri() {
        let l = BasyapitSergisi.anahtarlar.map { Basyapit(anahtar: $0, sanatci: "x", baslik: "A", bolumler: []) }
        let d = BasyapitSergisi.duzen(l, suzulmus: false, oran: { _ in 0.8 })
        var bulunan: [SergiKesfi] = []
        for blok in d {
            switch blok {
            case let .satir(_, s): if let k = SergiKesfi.bul(s, folyoda: false) { bulunan.append(k) }
            case let .bolum(_, satirlar): bulunan += satirlar.compactMap { SergiKesfi.bul($0, folyoda: true) }
            }
        }
        XCTAssertEqual(Set(bulunan), Set(SergiKesfi.allCases))
        XCTAssertEqual(bulunan.count, 11)
        // Süzülmüş listede kurulu bölüm yok; tematik keşifler eserin bulunduğu satırla gelir
        let k = d.flatMap { b -> [SergiSatiri] in
            if case let .bolum(_, s) = b { return s } else { return [] }
        }.first { $0.eserler.contains(BasyapitSergisi.anahtarlar[165]) }
        XCTAssertEqual(k.flatMap { SergiKesfi.bul($0, folyoda: true) }, .sihirliKare)
        XCTAssertNil(SergiKesfi.bul(SergiSatiri(stil: .night, eserler: ["x", "y"]), folyoda: true))
        XCTAssertEqual(SergiKesfi.bul(SergiSatiri(stil: .duo, eserler: ["q:Q500242"]), folyoda: true), .yaratilis)
        XCTAssertEqual(SergiKesfi.atlamalar.compactMap { BasyapitSergisi.hedefBlok($0.eser ?? "", d) }.count, 5)
        XCTAssertEqual(SergiKesfi.altin.kapat(sakin: true), "Işığı kapat")
        XCTAssertEqual(SergiKesfi.yaratilis.kapat(sakin: false), "Tabloya dön")
    }

    func testSihirliKare() {
        XCTAssertEqual(SihirliKare.yanan(.satir, 0), [0, 1, 2, 3])
        XCTAssertEqual(SihirliKare.toplam(.satir, 0), "16 + 3 + 2 + 13 = 34")
        XCTAssertEqual(SihirliKare.yanan(.sutun, 6), [2, 6, 10, 14])
        XCTAssertEqual(SihirliKare.yanan(.capraz, 5), [0, 5, 10, 15])
        XCTAssertEqual(SihirliKare.yanan(.capraz, 3), [3, 6, 9, 12])
        for kip in SihirliKare.Kip.allCases {
            for i in 0..<16 { XCTAssertTrue(SihirliKare.toplam(kip, i).hasSuffix("= 34"), "\(kip) \(i)") }
        }
        XCTAssertEqual(SihirliKare.etiket(13), "4. satır, 2. sütun, 15")
    }

    func testBuyutecAlaniIcinde() {
        let a = KesifOlculeri.buyutec(x: 0, y: 0, oran: 1.49)
        XCTAssertEqual(a.camX, 0); XCTAssertEqual(a.camY, 0)
        XCTAssertEqual(a.icEn, 3.6 / 0.39, accuracy: 1e-9)
        // Camın ortası görselin hangi noktasındaysa iç görselde de aynı nokta camın ortasında
        for (x, y) in [(0.0, 0.0), (0.55, 0.52), (1.0, 1.0)] {
            let b = KesifOlculeri.buyutec(x: x, y: y, oran: 1.49)
            let dikey = 0.39 * 1.49
            let ortaU = b.camX + 0.39 / 2, ortaV = b.camY + dikey / 2
            XCTAssertEqual((0.5 - b.icX) / b.icEn, ortaU, accuracy: 1e-9)
            XCTAssertEqual((0.5 - b.icY) / (b.icEn * 0.39 / dikey), ortaV, accuracy: 1e-9)
            XCTAssertLessThanOrEqual(b.camX + 0.39, 1 + 1e-9)
            XCTAssertLessThanOrEqual(b.camY + dikey, 1 + 1e-9)
        }
    }

    func testAtasozuVeYakinliklar() {
        let a = KesifOlculeri.atasozu(0)
        XCTAssertEqual(a.olcek, 3.2)
        // Çatı noktası görselin ortasına gelir
        let (u, v) = a.uygula(0.19, 0.16)
        XCTAssertEqual(u, 0.5, accuracy: 1e-9); XCTAssertEqual(v, 0.5, accuracy: 1e-9)
        // Çukur alt kenarda: alt kenar boş kalmasın diye kayma sınırlı
        let c = KesifOlculeri.atasozu(2)
        XCTAssertEqual(c.dy, -1.1, accuracy: 1e-9)
        XCTAssertEqual(c.uygula(0.5, 1).1, 1, accuracy: 1e-9)
        XCTAssertEqual(KesifOlculeri.aynalar.map(\.olcek), [4.6, 5.9])
        XCTAssertEqual(KesifOlculeri.yaratilis.uygula(0.377, 0.45).0, 0.377, accuracy: 1e-9)
        XCTAssertEqual(KesifOlculeri.mevsimDegeri(48.4), "Kış yüzde 48")
        XCTAssertEqual(KesifOlculeri.isiltiGecikmesi(31, 22), 0.3 + (31 + 8.8) * 0.018, accuracy: 1e-9)
        for d in KesifOlculeri.dalgaIzleri + KesifOlculeri.perspektifIzleri { XCTAssertFalse(SVGYolu.komutlar(d: d).isEmpty) }
    }

    func testPalet() {
        let src: [UInt8] = [0x20, 0x2d, 0x2b, 255, 200, 200, 200, 255, 219, 88, 56, 255]
        XCTAssertEqual(PikselBoyama.palet(src, ton: 0), [63, 79, 77, 255, 92, 92, 92, 255, 101, 40, 26, 255])
        XCTAssertEqual(Array(PikselBoyama.palet(src, ton: 4)[8..<11]), [255, 133, 93])
        XCTAssertEqual(PikselBoyama.palet(src, ton: 9), src)
        XCTAssertEqual(PikselBoyama.tonlar.count, 5)
    }

    func testAltin() {
        // 10 × 10: (4, 5) altın, (4, 5) dışındakiler ve bölge dışı saydam
        var src = [UInt8](repeating: 0, count: 400)
        for i in 0..<100 { src[i * 4 + 3] = 255 }
        let altin = (5 * 10 + 4) * 4
        src[altin] = 230; src[altin + 1] = 190; src[altin + 2] = 60
        let disari = (5 * 10 + 0) * 4
        src[disari] = 230; src[disari + 1] = 190; src[disari + 2] = 60
        let out = PikselBoyama.altin(src, en: 10, boy: 10)
        XCTAssertEqual(out[altin + 3], 246)
        XCTAssertEqual(out[disari + 3], 0)
        XCTAssertEqual(out[3], 0)
        XCTAssertEqual(Array(out[altin..<altin + 3]), [230, 190, 60])
    }
}
