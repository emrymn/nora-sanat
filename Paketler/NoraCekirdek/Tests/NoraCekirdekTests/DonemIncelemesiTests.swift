import Foundation
import XCTest
@testable import NoraCekirdek

/// Z21b: "Yakından bak" (Ayrıntıyı büyüt kaydı) ve İncele stüdyosu (mercek, not, kılavuz).
/// Mercek ölçüleri prototipin 390 × 844'teki hesaplanmış stillerinden (Gotik ve Erken Rönesans, `inspectArt(0)`).
final class DonemIncelemesiTests: XCTestCase {
    func hazirla() throws -> (DonemSayfalari, SiteKatalogu) {
        let d = try XCTUnwrap(DonemSayfalari.paket, "donem_sayfalari.json okunamadı")
        let k = try XCTUnwrap(DonemSayfalariTests.katalog, "örnek katalog okunamadı")
        return (d, k)
    }

    /// "Ayrıntıyı büyüt": Görüntüleyici kaydı bulur, her nokta geçerli ve işareti noktanın tam üstünde
    func testAyrintiyiBuyut() throws {
        let (d, k) = try hazirla()
        for s in d.donemler {
            let y = s.yakindan
            let e = try XCTUnwrap(y.eser.katalogEseri(k.eserler(y.eser.sanatci ?? ""), adresler: k.gorsel), s.akim)
            let kayit = y.inceleme(e, gorsel: y.eser.gorsel ?? "")
            XCTAssertEqual(AyrintiKurallari.eserinAyrintisi([kayit], eser: e), kayit, s.akim)
            XCTAssertEqual(kayit.sanatci, y.eser.sanatci, s.akim)
            XCTAssertEqual(kayit.gorsel, y.eser.gorsel, s.akim)
            XCTAssertEqual(kayit.noktalar.count, y.noktalar.count, s.akim)
            for (n, p) in zip(kayit.noktalar, y.noktalar) {
                XCTAssertTrue(AyrintiKurallari.noktaGecerliMi(n), "\(s.akim) \(p.ad)")
                XCTAssertEqual(n.ad, p.ad)
                XCTAssertEqual(n.metin, p.not)
                XCTAssertEqual(n.yerYuzdesi.x, p.x, accuracy: 0.01, "\(s.akim) \(p.ad)")
                XCTAssertEqual(n.yerYuzdesi.y, p.y, accuracy: 0.01, "\(s.akim) \(p.ad)")
                // Kutu en çok görselin 0,3'ü; verideki noktalar kenardan en az %10 içeride
                XCTAssertLessThanOrEqual(max(n.w, n.h), DonemSayfasi.Yakindan.buyutmeKutusu + 1e-9)
                XCTAssertGreaterThanOrEqual(min(n.w, n.h), 0.2 - 1e-9, "\(s.akim) \(p.ad)")
            }
        }
    }

    /// Kenardaki noktada kutu daralır ama görselin içinde ve geçerli kalır
    func testKenardakiNokta() throws {
        let json = """
        {"baslik": "Kenar", "eserBasligi": "Deneme", "lisans": "", "kaynak": "", "atif": "", "dayanak": [],
         "eser": {"ad": "Deneme", "sanatci": "deneme", "sanatciAdi": "Deneme", "oran": 1},
         "noktalar": [{"ad": "Sol üst", "x": 0, "y": 0, "not": "a"}, {"ad": "Sağ alt", "x": 100, "y": 100, "not": "b"},
                      {"ad": "Orta", "x": 50, "y": 50, "not": "c"}, {"ad": "Yakın", "x": 5, "y": 92, "not": "d"}]}
        """
        let y = try JSONDecoder().decode(DonemSayfasi.Yakindan.self, from: Data(json.utf8))
        var e = Eser(anahtar: "c:deneme.jpg", kaynak: "kurs", kaynaklar: ["kurs"], baslik: "Deneme", tarih: "", yil: nil,
                     muze: "", kursKonu: nil, qid: nil, gorseller: [], pekistirme: true, sl: 0)
        e.sid = "deneme"
        let l = y.inceleme(e).noktalar
        XCTAssertEqual(y.inceleme(e).anahtar, "deneme|Deneme")
        for n in l { XCTAssertTrue(AyrintiKurallari.noktaGecerliMi(n), n.ad) }
        XCTAssertEqual(l[0].x, 0, accuracy: 1e-9)
        XCTAssertEqual(l[0].w, 0.02, accuracy: 1e-9)
        XCTAssertEqual(l[1].x + l[1].w, 1, accuracy: 1e-9)
        XCTAssertEqual(l[2].x, 0.35, accuracy: 1e-9)
        XCTAssertEqual(l[2].w, 0.3, accuracy: 1e-9)
        XCTAssertEqual(l[3].w, 0.1, accuracy: 1e-9)
        XCTAssertEqual(l[3].h, 0.16, accuracy: 1e-9)
        XCTAssertEqual(l[3].yerYuzdesi.x, 5, accuracy: 0.01)
        XCTAssertEqual(l[3].yerYuzdesi.y, 92, accuracy: 0.01)
    }

    /// Stüdyonun notu (`set(k)`): içgörü, kılavuzun açıklaması, noktanın notu, yönergeler
    func testStudyoNotu() throws {
        let (d, _) = try hazirla()
        let gotik = try XCTUnwrap(d.sayfa("Gotik")?.inceleme)
        let ic = try XCTUnwrap(gotik.icgoruler["0"])
        XCTAssertEqual(gotik.not(.cizgiler, nokta: 0), ic)
        XCTAssertEqual(gotik.not(.yok, nokta: 0), ic)
        XCTAssertEqual(gotik.not(.mercek, nokta: 1), gotik.noktalar[1].not)
        XCTAssertEqual(gotik.not(.mercek, nokta: nil), DonemSayfasi.Inceleme.gezdirYonergesi)
        XCTAssertEqual(gotik.not(.mercek, nokta: 7), DonemSayfasi.Inceleme.gezdirYonergesi)
        // Kılavuz uymazsa yalnız yönergeler
        XCTAssertEqual(gotik.not(.mercek, nokta: 0, kilavuz: false), DonemSayfasi.Inceleme.gezdirYonergesi)
        XCTAssertEqual(gotik.not(.yok, nokta: 0, kilavuz: false), DonemSayfasi.Inceleme.dokunYonergesi)
        // Yüksek Rönesans'ın içgörüsü öne çıkan esere ait ("1"): kapakta kılavuzun açıklaması
        let yr = try XCTUnwrap(d.sayfa("Yüksek Rönesans")?.inceleme)
        XCTAssertNil(yr.icgoruler["0"])
        XCTAssertEqual(yr.not(.cizgiler, nokta: 0), yr.aciklama)
        XCTAssertEqual(yr.not(.yok, nokta: 0), DonemSayfasi.Inceleme.dokunYonergesi)
        for s in d.donemler {
            XCTAssertEqual(s.inceleme.noktalar.count, 2, s.akim)
            for a in DonemSayfasi.Inceleme.Arac.allCases { XCTAssertFalse(s.inceleme.not(a, nokta: 0).isEmpty, s.akim) }
        }
    }

    /// Kılavuzlar 100 × 100 kutusunda tek yol olarak okunur
    func testKilavuzCizgileri() throws {
        let (d, _) = try hazirla()
        for s in d.donemler {
            let c = try XCTUnwrap(SVGCizim(s.inceleme.kilavuzSVG), s.akim)
            XCTAssertEqual(c.kutu.en, 100)
            XCTAssertEqual(c.kutu.boy, 100)
            XCTAssertEqual(c.parcalar.count, 1, s.akim)
            XCTAssertGreaterThan(c.parcalar.first?.komutlar.count ?? 0, 1, s.akim)
        }
    }

    /// `move(a, b)`: prototipte ölçülen mercekler
    func testMercek() {
        // Gotik: alan 318 × 414 (clientWidth/Height), Zodyak (79, 25)
        let g = DonemMercegi(nokta: (79, 25), alan: (318, 414))
        XCTAssertEqual(g.boy, 152, accuracy: 1e-9)
        XCTAssertEqual(g.merkez.x, 242, accuracy: 1e-9)
        XCTAssertEqual(g.merkez.y, 103.5, accuracy: 1e-9)
        XCTAssertEqual(g.kayma.x, -589.733, accuracy: 0.001)
        XCTAssertEqual(g.kayma.y, -198.275, accuracy: 0.001)
        // Erken Rönesans: alan 256 × 414, Tonoz (50, 30): çap genişliğin %49'u
        let r = DonemMercegi(nokta: (50, 30), alan: (256, 414))
        XCTAssertEqual(r.boy, 125.44, accuracy: 1e-9)
        XCTAssertEqual(r.merkez.x, 128, accuracy: 1e-9)
        XCTAssertEqual(r.merkez.y, 124.2, accuracy: 1e-9)
        XCTAssertEqual(r.kayma.x, -276.48, accuracy: 0.001)
        XCTAssertEqual(r.kayma.y, -266.41, accuracy: 0.001)
        // Köşelerde mercek alanın içinde kalır, büyütülmüş görsel kenara dayanır
        let sol = DonemMercegi(nokta: (-20, 0), alan: (300, 200))
        XCTAssertEqual(sol.boy, 147, accuracy: 1e-9)
        XCTAssertEqual(sol.merkez.x, 73.5, accuracy: 1e-9)
        XCTAssertEqual(sol.merkez.y, 73.5, accuracy: 1e-9)
        XCTAssertEqual(sol.kayma.x, 0)
        XCTAssertEqual(sol.kayma.y, 0)
        let sag = DonemMercegi(nokta: (100, 140), alan: (300, 200))
        XCTAssertEqual(sag.merkez.x, 300 - 73.5, accuracy: 1e-9)
        XCTAssertEqual(sag.merkez.y, 200 - 73.5, accuracy: 1e-9)
        XCTAssertEqual(sag.kayma.x, 147 - 300 * 2.65, accuracy: 1e-9)
        XCTAssertEqual(sag.kayma.y, 147 - 200 * 2.65, accuracy: 1e-9)
        // Boş alan
        let bos = DonemMercegi(nokta: (50, 50), alan: (0, 0))
        XCTAssertEqual(bos.boy, 0)
    }
}
