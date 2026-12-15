import Foundation
import XCTest
@testable import NoraCekirdek

/// Bugün sahnesinde kaydırma bir el hareketinde en çok bir durak ilerler (Emre: "yanlışlıkla iki sayfa iniyor")
final class BugunAdimTests: XCTestCase {
    private func sahne(azHareket: Bool = false) -> BugunSahnesi {
        // 390 × 844 ekran, tablonun tamamı + üç ayrıntı
        BugunSahnesi(genislik: 390, yukseklik: 844, oran: 1.4, kirp: nil, odak: (0.5, 0.4), yakin: 1,
                     noktalar: [CGRect(x: 0.1, y: 0.1, width: 0.2, height: 0.2),
                                CGRect(x: 0.5, y: 0.5, width: 0.2, height: 0.2),
                                CGRect(x: 0.7, y: 0.3, width: 0.2, height: 0.2)],
                     notUstleri: [600, 600, 600, 600], azHareket: azHareket)
    }

    func testDuraklar() {
        let s = sahne()
        XCTAssertEqual(s.adim, 625)
        XCTAssertEqual(s.notSayisi, 4)
        XCTAssertEqual(s.duraklar, [0, 625, 1250, 1875, 2500, 2500 + 844])
        XCTAssertEqual(s.duraklar.last, s.kagitUstu)
    }

    func testSavurmakBirDurakIlerler() {
        let s = sahne()
        // Kapaktan güçlü savurma: yalnız ilk not
        XCTAssertEqual(s.yaslanma(baslangic: 0, hedef: 2900), 625)
        // Bir nottan yavaş çekiş (yarım adım): bir sonraki not
        XCTAssertEqual(s.yaslanma(baslangic: 625, hedef: 900), 1250)
        // Yukarı savurma da bir durak
        XCTAssertEqual(s.yaslanma(baslangic: 1875, hedef: 100), 1250)
        XCTAssertEqual(s.yaslanma(baslangic: 625, hedef: -50), 0)
        // Son nottan aşağı: biyografinin başı
        XCTAssertEqual(s.yaslanma(baslangic: 2500, hedef: 5000), s.kagitUstu)
    }

    func testKisaCekisYerineDoner() {
        let s = sahne()
        XCTAssertEqual(s.yaslanma(baslangic: 1250, hedef: 1300), 1250)
        XCTAssertEqual(s.yaslanma(baslangic: 1250, hedef: 1200), 1250)
    }

    func testBiyografideSerbest() {
        let s = sahne()
        let k = s.kagitUstu
        XCTAssertEqual(s.yaslanma(baslangic: k, hedef: k + 1500), k + 1500)
        XCTAssertEqual(s.yaslanma(baslangic: k + 2000, hedef: k + 1200), k + 1200)
        XCTAssertEqual(s.yaslanma(baslangic: k, hedef: k + 30), k + 30)
        // Aşağıdan yukarı savrulunca biyografinin başında durur, sonraki hareket son nota
        XCTAssertEqual(s.yaslanma(baslangic: k + 2000, hedef: 0), k)
        XCTAssertEqual(s.yaslanma(baslangic: k, hedef: 0), 2500)
    }

    func testAradanBaslayinca() {
        let s = sahne()
        // İki durak arasından (programla kaydırılmış): yöne göre en yakın durak
        XCTAssertEqual(s.yaslanma(baslangic: 900, hedef: 3000), 1250)
        XCTAssertEqual(s.yaslanma(baslangic: 900, hedef: 0), 625)
        XCTAssertEqual(s.yaslanma(baslangic: 900, hedef: 910), 625)
    }

    func testHareketiAzalt() {
        let s = sahne(azHareket: true)
        XCTAssertEqual(s.yaslanma(baslangic: 0, hedef: 3000), 625)
        XCTAssertEqual(s.duraklar.last, s.kagitUstu)
    }
}
