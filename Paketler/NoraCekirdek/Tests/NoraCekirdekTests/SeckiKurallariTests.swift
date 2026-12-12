import XCTest
@testable import NoraCekirdek

final class SeckiKurallariTests: XCTestCase {
    private func eser(_ a: String, _ baslik: String, yil: Int? = nil, tarih: String = "", muze: String = "", sl: Int = 0,
                      gorsel: Bool = true) -> Eser {
        Eser(anahtar: a, kaynak: "", kaynaklar: [], baslik: baslik, tarih: tarih, yil: yil, muze: muze, kursKonu: nil,
             qid: nil, gorseller: gorsel ? [Gorsel(k: "commons", d: a + ".jpg")] : [], pekistirme: true, sl: sl)
    }

    func testSeckiEnBilinenleriKatalogSirasiylaVerir() {
        let l = [eser("a", "A", sl: 3), eser("b", "B", sl: 9), eser("c", "C", sl: 50, gorsel: false),
                 eser("d", "D", sl: 9), eser("e", "E", sl: 1), eser("f", "F", sl: 7), eser("g", "G", sl: 0)]
        // görselsiz c atlanır; eşit bilinirlikte (b, d) katalog sırası korunur
        XCTAssertEqual(SeckiKurallari.secki(l), [1, 3, 5, 0, 4])
        XCTAssertEqual(SeckiKurallari.secki(l, enCok: 2), [1, 3])
        XCTAssertEqual(SeckiKurallari.secki([]), [])
    }

    func testSayacVeAltSatir() {
        XCTAssertEqual(SeckiKurallari.sayac(0, 5), "01 / 05")
        XCTAssertEqual(SeckiKurallari.sayac(11, 12), "12 / 12")
        XCTAssertEqual(SeckiKurallari.altSatir(eser("a", "A", tarih: "1889", muze: "MoMA, New York")), "1889 · MoMA, New York")
        XCTAssertEqual(SeckiKurallari.altSatir(eser("a", "A", tarih: "1889")), "1889")
        XCTAssertEqual(SeckiKurallari.altSatir(eser("a", "A", muze: " Louvre ")), "Louvre")
        XCTAssertEqual(SeckiKurallari.altSatir(eser("a", "A")), "")
    }

    func testKatalogAramasiVeYilSirasi() {
        let l = [eser("a", "Yıldızlı Gece", yil: 1889, tarih: "1889"), eser("b", "Patates Yiyenler", yil: 1885, tarih: "1885"),
                 eser("c", "İrisler", yil: nil), eser("d", "Ayçiçekleri", yil: 1888, tarih: "1888"),
                 eser("e", "Gece Kahvesi", yil: 1888, tarih: "1888")]
        XCTAssertEqual(SeckiKurallari.katalog(l, arama: "", yilaGore: false), [0, 1, 2, 3, 4])
        XCTAssertEqual(SeckiKurallari.katalog(l, arama: "  GECE ", yilaGore: false), [0, 4])
        // Türkçe küçük harf: "İ" → "i", "I" → "ı"
        XCTAssertEqual(SeckiKurallari.katalog(l, arama: "iris", yilaGore: false), [2])
        XCTAssertEqual(SeckiKurallari.katalog(l, arama: "YILDIZ", yilaGore: false), [0])
        XCTAssertEqual(SeckiKurallari.katalog(l, arama: "1888", yilaGore: false), [3, 4])
        // yıla göre: eşit yılda önerilen sıra, yılsız sona
        XCTAssertEqual(SeckiKurallari.katalog(l, arama: "", yilaGore: true), [1, 3, 4, 0, 2])
        XCTAssertEqual(SeckiKurallari.katalog(l, arama: "zzz", yilaGore: true), [])
    }

    func testSayiMetni() {
        XCTAssertEqual(SeckiKurallari.sayiMetni(60), "60 eser")
        XCTAssertEqual(SeckiKurallari.sayiMetni(0), "Eser bulunamadı")
    }

    func testSiralarBuyukVeIkili() {
        XCTAssertEqual(SeckiKurallari.siralar(0), [])
        XCTAssertEqual(SeckiKurallari.siralar(1), [[0]])
        XCTAssertEqual(SeckiKurallari.siralar(4), [[0], [1, 2], [3]])
        XCTAssertEqual(SeckiKurallari.siralar(8), [[0], [1, 2], [3, 4], [5], [6, 7]])
        XCTAssertEqual(SeckiKurallari.siralar(11), [[0], [1, 2], [3, 4], [5], [6, 7], [8, 9], [10]])
    }
}
