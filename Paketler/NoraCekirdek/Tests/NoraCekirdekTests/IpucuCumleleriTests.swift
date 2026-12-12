// B2: yanlış cevapta ilk ipucu ve karışık kartta akımı ele vermeyen ipucu (uygulamaya özgü kurallar)
import XCTest
@testable import NoraCekirdek

final class IpucuCumleleriTests: XCTestCase {
    func testCumleler() {
        XCTAssertEqual(CevapYazilari.cumleler("Işık sert. Figürler karanlıktan çıkar! Kim bu? Yok."),
                       ["Işık sert.", "Figürler karanlıktan çıkar!", "Kim bu?", "Yok."])
        // kısaltma ve küçük harfle süren yerler bölünmez
        XCTAssertEqual(CevapYazilari.cumleler("M.Ö. 500'de yapıldı. Sonra unutuldu."), ["M.Ö. 500'de yapıldı.", "Sonra unutuldu."])
        XCTAssertEqual(CevapYazilari.cumleler("1503. yılda başladı. Bitmedi."), ["1503. yılda başladı.", "Bitmedi."])
        XCTAssertEqual(CevapYazilari.cumleler("Tavan 1512. Duvar sonra."), ["Tavan 1512.", "Duvar sonra."])
        XCTAssertEqual(CevapYazilari.cumleler("  "), [])
        XCTAssertEqual(CevapYazilari.cumleler("Tek cümle"), ["Tek cümle"])
    }

    func testIlkIpucu() {
        let (ilk, kalan) = CevapYazilari.ilkIpucu("Sert ışık. Karanlık zemin. Gerçekçi yüzler.")
        XCTAssertEqual(ilk, "Sert ışık.")
        XCTAssertEqual(kalan, "Karanlık zemin. Gerçekçi yüzler.")
        XCTAssertEqual(CevapYazilari.ilkIpucu("Tek.").kalan, "")
        XCTAssertEqual(CevapYazilari.ilkIpucu("").ilk, "")
    }

    func testAkimiGizle() {
        // akımı söyleyen cümle çıkar, kalanı görünür
        XCTAssertEqual(CevapYazilari.akimiGizle("Sert ışık ve karanlık. Barok'un ustası.", akim: "Barok"), "Sert ışık ve karanlık.")
        // kısa sözcüklü akım adı (akimiAciklarMi yakalamaz) tam adıyla yakalanır
        XCTAssertEqual(CevapYazilari.akimiGizle("Çizgi roman kareleri. Pop Art'ın yüzü.", akim: "Pop Art"), "Çizgi roman kareleri.")
        // hepsi ele veriyorsa hiçbir şey
        XCTAssertEqual(CevapYazilari.akimiGizle("Gotik katedral gibi.", akim: "Gotik"), "")
        XCTAssertEqual(CevapYazilari.akimiGizle("Altın zemin.", akim: ""), "Altın zemin.")
    }
}
