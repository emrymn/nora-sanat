import XCTest
@testable import NoraCekirdek

/// Z5d: eser detayı (03-Eser) ve küçük portre kapağı (02-Portre) kuralları
final class EserDetayiTests: XCTestCase {
    private func eser(_ a: String, qid: String? = nil, muze: String = "") -> Eser {
        Eser(anahtar: a, kaynak: "", kaynaklar: [], baslik: a, tarih: "", yil: nil, muze: muze, kursKonu: nil,
             qid: qid, gorseller: [], pekistirme: true, sl: 0)
    }

    // MARK: Yakınlaşma

    func testDokununcaNoktaOrtayaGelirVeSinirlanir() {
        let kutu = (w: 400.0, h: 300.0)
        // Ortaya dokunmak: 2.4 kat, orta yerinde kalır
        let d = EserDetayKurallari.dokun(.bos, nokta: (200, 150), kutu: kutu, resim: kutu)
        XCTAssertEqual(d.olcek, 2.4)
        XCTAssertEqual(d.x, 200 - 200 * 2.4, accuracy: 0.001)
        XCTAssertEqual(d.y, 150 - 150 * 2.4, accuracy: 0.001)
        // Sol üst köşe: görsel kutudan dışarı kaymaz
        let k = EserDetayKurallari.dokun(.bos, nokta: (0, 0), kutu: kutu, resim: kutu)
        XCTAssertEqual(k.x, 0)
        XCTAssertEqual(k.y, 0)
        // Sağ alt köşe: en çok taşan kadar
        let s = EserDetayKurallari.dokun(.bos, nokta: (400, 300), kutu: kutu, resim: kutu)
        XCTAssertEqual(s.x, 400 - 400 * 2.4, accuracy: 0.001)
        XCTAssertEqual(s.y, 300 - 300 * 2.4, accuracy: 0.001)
        // Yakınken dokunmak sıfırlar
        XCTAssertEqual(EserDetayKurallari.dokun(d, nokta: (10, 10), kutu: kutu, resim: kutu), .bos)
    }

    func testSurukleVeCimdik() {
        let kutu = (w: 400.0, h: 300.0)
        let d = GorselDonusumu(olcek: 2, x: -100, y: -100)
        let s = EserDetayKurallari.surukle(d, dx: 500, dy: -900, kutu: kutu, resim: kutu)
        XCTAssertEqual(s, GorselDonusumu(olcek: 2, x: 0, y: -300))
        // Ölçek 1'de sürükleme görseli yerinden oynatmaz
        XCTAssertEqual(EserDetayKurallari.surukle(.bos, dx: 40, dy: 40, kutu: kutu, resim: kutu), .bos)
        // Çimdik: merkez yerinde kalır, 1…6
        let c = EserDetayKurallari.cimdik(.bos, oran: 2, merkez: (200, 150), kutu: kutu, resim: kutu)
        XCTAssertEqual(c, GorselDonusumu(olcek: 2, x: -200, y: -150))
        XCTAssertEqual(EserDetayKurallari.cimdik(.bos, oran: 0.5, merkez: (200, 150), kutu: kutu, resim: kutu), .bos)
        XCTAssertEqual(EserDetayKurallari.cimdik(.bos, oran: 20, merkez: (0, 0), kutu: kutu, resim: kutu).olcek, 6)
    }

    // MARK: İnceleme

    func testIncelemeKadrajiAyrintiyiKutuyaSigdirir() {
        // Yatay eser (oran 1.6) dikey kutuda: ölçek kutuyu dikeyde doldurur
        let kutu = (w: 390.0, h: 520.0)
        let r = 390.0 / 1.6
        let n = AyrintiNoktasi(ad: "A", x: 0.25, y: 0.2, w: 0.5, h: 0.3, metin: "m")
        let d = EserDetayKurallari.incelemeKadraji(n, kutu: kutu, oran: 1.6)
        XCTAssertEqual(d.olcek, 520 / r, accuracy: 0.001)
        XCTAssertGreaterThanOrEqual(r * d.olcek, kutu.h - 0.001)
        // Ayrıntının ortası yatayda ortada
        XCTAssertEqual(d.x + 390 * d.olcek * 0.5, 195, accuracy: 0.5)
        // Görsel kutunun dışına kaymaz
        XCTAssertLessThanOrEqual(d.x, 0)
        XCTAssertGreaterThanOrEqual(d.x, 390 - 390 * d.olcek - 0.001)
        XCTAssertLessThanOrEqual(d.y, 0)
        XCTAssertGreaterThanOrEqual(d.y, 520 - r * d.olcek - 0.001)
    }

    func testIncelemeKucukAyrintidaEnCokDort() {
        let kutu = (w: 390.0, h: 300.0)
        let n = AyrintiNoktasi(ad: "İmza", x: 0.9, y: 0.9, w: 0.05, h: 0.05, metin: "m")
        let d = EserDetayKurallari.incelemeKadraji(n, kutu: kutu, oran: 0.75)
        XCTAssertEqual(d.olcek, 4)
        // Sağ alt köşedeki ayrıntı: kenara yaslanır
        XCTAssertEqual(d.x, 390 - 390 * 4, accuracy: 0.001)
        // Dikeyde ayrıntının ortası kutunun ortasında (sınıra değmez)
        XCTAssertEqual(d.y + 520 * 4 * 0.925, 150, accuracy: 0.001)
        XCTAssertGreaterThanOrEqual(d.y, 300 - 520 * 4)
    }

    func testKaydirmaKarari() {
        XCTAssertEqual(EserDetayKurallari.kaydirma(dx: -60, dy: 10), 1)
        XCTAssertEqual(EserDetayKurallari.kaydirma(dx: 60, dy: 10), -1)
        XCTAssertNil(EserDetayKurallari.kaydirma(dx: 40, dy: 0))
        XCTAssertNil(EserDetayKurallari.kaydirma(dx: 60, dy: 50))
    }

    func testSayacIlerlemeVeKimlik() {
        XCTAssertEqual(EserDetayKurallari.sayac(0, 36).sira, "01")
        XCTAssertEqual(EserDetayKurallari.sayac(0, 36).toplam, "/ 36")
        XCTAssertEqual(EserDetayKurallari.sayac(11, 9).toplam, "/ 09")
        XCTAssertEqual(EserDetayKurallari.ilerleme(0, 6), 1.0 / 6, accuracy: 0.0001)
        XCTAssertEqual(EserDetayKurallari.ilerleme(5, 6), 1)
        XCTAssertEqual(EserDetayKurallari.ilerleme(0, 0), 0)
        let tumu = [eser("x"), eser("y", qid: "Q2"), eser("z")]
        XCTAssertEqual(EserDetayKurallari.sira(eser("z"), tumu: tumu), 2)
        XCTAssertEqual(EserDetayKurallari.sira(eser("baska", qid: "Q2"), tumu: tumu), 1)
        XCTAssertNil(EserDetayKurallari.sira(eser("yok"), tumu: tumu))
        XCTAssertEqual(EserDetayKurallari.kaynakSatiri(eser("a", muze: " Uffizi ")), "Uffizi · Kaynak")
        XCTAssertEqual(EserDetayKurallari.kaynakSatiri(eser("a")), "Eser · Kaynak")
    }

    // MARK: Küçük portre kapağı

    func testPortreKarariCozunurlukVeTercih() {
        let ekran = (w: 393.0, h: 852.0)
        // İyi portre (600 × 792), listede yok: tam ekran kalır (3x ekranda da)
        XCTAssertEqual(PortreKapagi.duzen(sanatci: "vincent-van-gogh", portreVar: true, portreEn: 600, hedef: ekran, olcek: 3),
                       .tamEkran)
        // Düşük çözünürlük (278 px): kural küçük kapak der
        XCTAssertEqual(PortreKapagi.duzen(sanatci: "x", portreVar: true, portreEn: 278, hedef: ekran, olcek: 3), .kucuk(.oval))
        XCTAssertEqual(PortreKapagi.buyutme(kaynak: (278, 367), hedef: ekran, olcek: 3), 852 * 2 / 367.0, accuracy: 0.001)
        // Sanatçı kimliğiyle tercih: gravür çerçevesiz, öbürleri oval
        XCTAssertEqual(PortreKapagi.duzen(sanatci: "ambrogio-lorenzetti", portreVar: true, portreEn: 600, hedef: ekran, olcek: 3),
                       .kucuk(.gravur))
        XCTAssertEqual(PortreKapagi.duzen(sanatci: "paul-cezanne", portreVar: true, portreEn: 600, hedef: ekran, olcek: 3),
                       .kucuk(.oval))
        XCTAssertEqual(PortreKapagi.duzen(sanatci: "masaccio", portreVar: true, portreEn: 600, hedef: ekran, olcek: 2),
                       .kucuk(.oval))
        // Portre yoksa mevcut kapak (eserle) kalır
        XCTAssertEqual(PortreKapagi.duzen(sanatci: "masaccio", portreVar: false, portreEn: nil, hedef: ekran, olcek: 3),
                       .tamEkran)
        // Bütün sanatçılara aynı tercih verilmez
        XCTAssertLessThan(PortreKapagi.tercihler.count, 60)
        XCTAssertEqual(PortreKapagi.kaynakBoyutu(portreEn: 600)?.h, 792)
        XCTAssertNil(PortreKapagi.kaynakBoyutu(portreEn: nil))
    }

    func testMotifAkimaGore() {
        XCTAssertEqual(PortreMotifi.motif(akim: "Gotik"), .kemerler)
        XCTAssertEqual(PortreMotifi.motif(akim: "Uluslararası Gotik"), .kemerler)
        XCTAssertEqual(PortreMotifi.motif(akim: "Antik Yunan ve Roma"), .kemerler)
        XCTAssertEqual(PortreMotifi.motif(akim: "Kübizm"), .kirikDuzlem)
        XCTAssertEqual(PortreMotifi.motif(akim: "Dada"), .kirikDuzlem)
        XCTAssertEqual(PortreMotifi.motif(akim: "Post-Empresyonizm"), .masa)
        XCTAssertEqual(PortreMotifi.motif(akim: "Ukiyo-e (Japon baskısı)"), .masa)
        XCTAssertEqual(PortreMotifi.motif(akim: "Erken Rönesans"), .manzara)
        XCTAssertEqual(PortreMotifi.motif(akim: "İtalyan Barok ve Caravaggizm"), .manzara)
        // Her motifin yolu SVG okuyucudan geçer
        for m in PortreMotifi.allCases {
            XCTAssertFalse(SVGYolu.komutlar(d: m.sol).isEmpty)
            if let sag = m.sag { XCTAssertFalse(SVGYolu.komutlar(d: sag).isEmpty) }
        }
    }
}
