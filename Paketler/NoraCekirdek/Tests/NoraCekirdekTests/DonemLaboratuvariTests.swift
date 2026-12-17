import Foundation
import XCTest
@testable import NoraCekirdek

/// Z21c: "Öne çıkan eser" kipleri (AtlasDonemler `init9`/`draw`). Beklenen değerler prototipin formülleriyle
/// (aynı ifadeler Node'da çalıştırılarak) hesaplandı.
final class DonemLaboratuvariTests: XCTestCase {
    typealias Lab = DonemSayfasi.Lab

    func lab(_ sira: Int) throws -> Lab {
        let d = try XCTUnwrap(DonemSayfalari.paket, "donem_sayfalari.json okunamadı")
        return try XCTUnwrap(d.donemler.first { $0.sira == sira }).oneCikan.lab
    }

    /// Her dönemin kipi bilinen bir katmana düşer ve katmanın verisi eksiksiz
    func testHerKipinVerisiTam() throws {
        let d = try XCTUnwrap(DonemSayfalari.paket)
        XCTAssertEqual(d.donemler.count, 24)
        var turler = Set<String>()
        for s in d.donemler {
            let l = s.oneCikan.lab
            turler.insert(l.tur)
            XCTAssertNotEqual(l.katman, .yok, "\(s.akim): \(l.tur)")
            XCTAssertEqual(l.basliklar.count, 3, s.akim)
            XCTAssertEqual(l.notlar.count, 3, s.akim)
            switch l.katman {
            case .kanatlar: XCTAssertNotNil(l.kenar, s.akim)
            case .isinlar:
                XCTAssertEqual(l.isinlar?.count, 9, s.akim)
                XCTAssertNotNil(l.kacis, s.akim)
            case .alanlar:
                XCTAssertEqual(l.alanlar?.count, 3, s.akim)
                if ["axis", "fall", "trail"].contains(l.tur) { XCTAssertNotNil(l.alanCizgisi, s.akim) }
            case .izler: XCTAssertEqual(l.izler?.count, 3, s.akim)
            case .siluet: XCTAssertEqual(l.siluet?.count, 13, s.akim)
            case .serit: if l.tur == "depth" { XCTAssertEqual(l.derinlik?.count, 2, s.akim) }
            default: break
            }
        }
        // 24 dönem 17 kipin hepsini kullanır
        XCTAssertEqual(turler, Lab.kipler)
    }

    func testDuraklar() {
        XCTAssertEqual(Lab.durak(0), 0)
        XCTAssertEqual(Lab.durak(0.2549), 0)
        XCTAssertEqual(Lab.durak(0.255), 1)
        XCTAssertEqual(Lab.durak(0.5), 1)
        XCTAssertEqual(Lab.durak(0.745), 2)
        XCTAssertEqual(Lab.durak(1), 2)
        XCTAssertEqual((0..<3).map(Lab.baslikIlerlemesi), [0, 0.5, 1])
    }

    /// Kuzey Rönesansı (trail): elips üç durak arasında, çizgi durakları birleştirir
    func testAlanlar() throws {
        let l = try lab(8)
        XCTAssertEqual(l.katman, .alanlar)
        XCTAssertEqual(l.alanCizgisi, "M49 77 L46 35 L76 35")
        let a = try XCTUnwrap(l.alan(0.25))
        XCTAssertEqual(a.x, 47.5, accuracy: 1e-9)
        XCTAssertEqual(a.y, 56, accuracy: 1e-9)
        XCTAssertEqual(a.en, 17, accuracy: 1e-9)
        XCTAssertEqual(a.boy, 16, accuracy: 1e-9)
        let b = try XCTUnwrap(l.alan(0.75))
        XCTAssertEqual(b.x, 61, accuracy: 1e-9)
        XCTAssertEqual(b.boy, 19.5, accuracy: 1e-9)
        XCTAssertEqual(l.alan(1)?.x, 76)
        // axis ve fall kendi çizgisi
        XCTAssertEqual(try lab(4).alanCizgisi, "M51 89 L51 9")
        XCTAssertEqual(try lab(14).alanCizgisi, "M88 6 Q72 28 62 40 T40 81")
        XCTAssertNil(try lab(7).alanCizgisi)
    }

    func testIzlerVeIsinlar() {
        XCTAssertEqual(Lab.izIlerlemesi(0), [1, 0, 0])
        let iz = Lab.izIlerlemesi(0.5)
        XCTAssertEqual(iz[1], 1)
        XCTAssertEqual(iz[2], 0)
        XCTAssertEqual(Lab.izIlerlemesi(0.75)[2], 0.48, accuracy: 1e-9)
        let beklenen = [0.67, 0.67, 0.33135, 0.3948, 0.45825, 0.5217, 0.45825, 0.3948, 0.33135]
        for (a, b) in zip(Lab.isinIlerlemesi(0.5, sayi: 9), beklenen) { XCTAssertEqual(a, b, accuracy: 1e-9) }
        XCTAssertEqual(Lab.isinIlerlemesi(0, sayi: 2), [0.34, 0.34])
        XCTAssertEqual(Lab.gozOpakligi(0.79), 0)
        XCTAssertEqual(Lab.gozOpakligi(1), 1)
    }

    func testKanatlar() {
        XCTAssertEqual(Lab.kanatAcilari(0).sol, 0)
        XCTAssertEqual(Lab.kanatAcilari(0).sag, 74)
        XCTAssertEqual(Lab.kanatAcilari(0.5).sol, 0)
        XCTAssertEqual(Lab.kanatAcilari(0.5).sag, 0)
        XCTAssertEqual(Lab.kanatAcilari(1).sol, -74)
        XCTAssertEqual(Lab.kanatAcilari(0.25).sag, 37, accuracy: 1e-9)
    }

    func testSerit() throws {
        XCTAssertEqual(try lab(9).seritMerkezi(0), 0.17, accuracy: 1e-9)
        XCTAssertEqual(try lab(9).seritMerkezi(1), 0.83, accuracy: 1e-9)
        XCTAssertEqual(try lab(17).seritMerkezi(1), 0.34, accuracy: 1e-9)
        XCTAssertEqual(try lab(20).seritMerkezi(0), 0.8, accuracy: 1e-9)
        let s = Lab.seritDuraklari(0.17)
        XCTAssertEqual(s.count, 5, "\(s)")
        for (a, b) in zip(s.map(\.konum), [0, 0.05, 0.29, 0.43, 1]) { XCTAssertEqual(a, b, accuracy: 1e-9) }
        XCTAssertEqual(s[0].koyu, 1 - 0.09 / 0.14, accuracy: 1e-9)
        XCTAssertEqual(s.map(\.koyu).dropFirst(), [0, 0, 1, 1])
        // ortada iki uç da karanlık
        let o = Lab.seritDuraklari(0.5)
        XCTAssertEqual(o.first?.koyu, 1)
        XCTAssertEqual(o.last?.koyu, 1)
        XCTAssertEqual(o.count, 6)
    }

    func testPerdeSiluetUzaklikKarsitlik() throws {
        let v = try lab(24).perde(0)
        XCTAssertEqual(v.en, 1)
        XCTAssertEqual(v.boy, 0.69, accuracy: 1e-9)
        let f = try lab(21).perde(0.5)
        XCTAssertEqual(f.en, 0.155, accuracy: 1e-9)
        XCTAssertEqual(f.boy, 1)

        let s = try lab(25)
        XCTAssertEqual(s.siluetCokgeni(0).first, .init(x: 46, y: 3))
        let yari = s.siluetCokgeni(0.5)
        XCTAssertEqual(yari[0], .init(x: 0, y: 0))
        XCTAssertEqual(yari[2], .init(x: 100, y: 23))
        XCTAssertEqual(yari[5], .init(x: 100, y: 82))
        XCTAssertEqual(s.siluetCokgeni(1)[6], .init(x: 100, y: 100))

        XCTAssertEqual(try lab(23).baslangic, 0.22)
        XCTAssertEqual(try lab(26).baslangic, 0)
        let u = Lab.uzaklik(0.22)
        XCTAssertEqual(u.olcek, 2.736, accuracy: 1e-9)
        XCTAssertEqual(u.dx, 0.12152, accuracy: 1e-9)
        XCTAssertEqual(u.dy, -0.15624, accuracy: 1e-9)
        XCTAssertEqual(Lab.uzaklik(0.5).olcek, 1, accuracy: 1e-9)
        XCTAssertEqual(Lab.karsitlik(0), 0.52, accuracy: 1e-9)
        XCTAssertEqual(Lab.karsitlik(0.75), 1.6375, accuracy: 1e-9)
        XCTAssertFalse(try lab(26).kilavuzGerekir)
        XCTAssertTrue(try lab(23).kilavuzGerekir)
    }

    func testGecisler() {
        XCTAssertEqual(Lab.yumusak(0), 0)
        XCTAssertEqual(Lab.yumusak(0.5), 0.5)
        XCTAssertEqual(Lab.yumusak(2), 1)
        XCTAssertEqual(Lab.donus(0.5), 0.875)
        XCTAssertEqual(Lab.gecisSuresi, 0.77)
        XCTAssertEqual(Lab.donusSuresi, 0.64)
    }

    /// loss8: Son Akşam Yemeği (1,919) ve Giampietrino kopyası (2,625) aynı kutuda
    func testKopyaKutusu() {
        let b = DonemKopyaKutusu.bugun(1.919)
        XCTAssertEqual(b.x, -0.57, accuracy: 1e-9)
        XCTAssertEqual(b.en, 2.14, accuracy: 1e-9)
        XCTAssertEqual(b.boy, 1.1151641479937469, accuracy: 1e-9)
        XCTAssertEqual(b.y, -0.6384264854256985, accuracy: 1e-9)
        let k = DonemKopyaKutusu.kopya(2.625)
        XCTAssertEqual(k.x, -0.5098, accuracy: 1e-9)
        XCTAssertEqual(k.boy, 0.7542857142857142, accuracy: 1e-9)
        XCTAssertEqual(k.y, -0.32316109422492395, accuracy: 1e-9)
        XCTAssertEqual(DonemKopyaKutusu.baslangic, 0.27)
    }
}
