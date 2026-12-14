import XCTest
@testable import NoraCekirdek

final class KonuAlbumuTests: XCTestCase {
    func testBasliklarTurlerleAyniSirada() {
        XCTAssertEqual(KonuAlbumu.basliklar.map(\.tur), GaleriKatalogu.turler)
        XCTAssertEqual(KonuAlbumu.sira("mitoloji"), 3)
        XCTAssertNil(KonuAlbumu.sira("yok"))
        XCTAssertEqual(KonuAlbumu.soru(KonuAlbumu.basliklar[3]), "Venüs’ün doğuşunu nasıl resmettiler?")
        XCTAssertEqual(KonuAlbumu.incele(15), "15 eseri incele")
        XCTAssertEqual(KonuAlbumu.kaydir(73), "73 konuyu görmek için sola kaydır")
    }

    func testKapakYerlesimi() {
        // Mitoloji (3) seçili: 2 ve 4 komşu (%94), 3 ortada tam boy, 0/1/5 gizli
        let k = (0..<6).map { KonuAlbumu.kapak($0, secili: 3) }
        XCTAssertEqual(k.map(\.fark), [-3, -2, -1, 0, 1, 2])
        XCTAssertEqual(k[3].olcek, 1)
        XCTAssertEqual(k[2].olcek, 0.77)
        XCTAssertEqual(k[4].kayma, 0.94, accuracy: 1e-9)
        XCTAssertEqual(k[2].kayma, -0.94, accuracy: 1e-9)
        XCTAssertEqual(k[5].kayma, 1.68, accuracy: 1e-9)
        XCTAssertEqual(k.map(\.gorunur), [false, false, true, true, true, false])
        // Uçta sarar: Eski Ahit (0) seçiliyken Diğer (5) solda komşu
        XCTAssertEqual(KonuAlbumu.kapak(5, secili: 0).fark, -1)
        XCTAssertEqual(KonuAlbumu.kapak(1, secili: 0).fark, 1)
    }

    func testKapakSeridindeYanaKaydirma() {
        // 390 pt: eşik 70,2
        XCTAssertEqual(KonuAlbumu.kapakAdimi(fark: -90, tahmini: -90, genislik: 390), 1)
        XCTAssertEqual(KonuAlbumu.kapakAdimi(fark: 90, tahmini: 90, genislik: 390), -1)
        XCTAssertEqual(KonuAlbumu.kapakAdimi(fark: -30, tahmini: -40, genislik: 390), 0)
        // Kısa, hızlı itiş: tahmini bitiş eşiği geçer
        XCTAssertEqual(KonuAlbumu.kapakAdimi(fark: -30, tahmini: -160, genislik: 390), 1)
        XCTAssertEqual(KonuAlbumu.kapakAdimi(fark: 10, tahmini: 0, genislik: 0), 0)
        XCTAssertEqual(KonuAlbumu.sonraki(5, adim: 1), 0)
        XCTAssertEqual(KonuAlbumu.sonraki(0, adim: -1), 5)
        XCTAssertEqual(KonuAlbumu.sonraki(3, adim: 1), 4)
        XCTAssertEqual(KonuAlbumu.kapakKaymasi(fark: -100, genislik: 390), -60, accuracy: 1e-9)
        XCTAssertEqual(KonuAlbumu.kapakKaymasi(fark: 1000, genislik: 390), 195, accuracy: 1e-9)
    }

    func testAdParcalari() {
        XCTAssertEqual(KonuAlbumu.adParcalari("Herkül (Herakles)").ad, "Herkül")
        XCTAssertEqual(KonuAlbumu.adParcalari("Herkül (Herakles)").diger, "Herakles")
        XCTAssertEqual(KonuAlbumu.adParcalari("Fête galante (Zarif Şenlik)").diger, "Zarif Şenlik")
        XCTAssertNil(KonuAlbumu.adParcalari("Müjde").diger)
        XCTAssertNil(KonuAlbumu.adParcalari("(Yalnız parantez)").diger)
        XCTAssertEqual(KonuAlbumu.adParcalari("A (b (c))").ad, "A (b (c))")
    }

    func testSiraVeGenisKartlar() {
        XCTAssertEqual(KonuAlbumu.siralama(["a", "b", "venus", "c"], ornek: "venus", aramada: false), ["venus", "a", "b", "c"])
        XCTAssertEqual(KonuAlbumu.siralama(["a", "venus"], ornek: "venus", aramada: true), ["a", "venus"])
        XCTAssertEqual(KonuAlbumu.siralama(["a", "b"], ornek: "venus", aramada: false), ["a", "b"])
        // Albüm: ilk geniş, sonra çiftler; kart sayısı çiftse son kart tek kalır, geniş
        XCTAssertEqual((0..<5).map { KonuAlbumu.genisMi($0, adet: 5, aramada: false) }, [true, false, false, false, false])
        XCTAssertEqual((0..<4).map { KonuAlbumu.genisMi($0, adet: 4, aramada: false) }, [true, false, false, true])
        // Aramada ilk kart geniş değil; tek sayıda kartta son kart geniş
        XCTAssertEqual((0..<3).map { KonuAlbumu.genisMi($0, adet: 3, aramada: true) }, [false, false, true])
        XCTAssertEqual(KonuAlbumu.genisMi(0, adet: 1, aramada: true), true)
        XCTAssertEqual(KonuAlbumu.odak("hercules", genis: false), [17, 35])
        XCTAssertEqual(KonuAlbumu.odak("saint-jerome", genis: true), [50, 17])
        XCTAssertEqual(KonuAlbumu.odak("bilinmeyen", genis: true), [50, 30])
        XCTAssertEqual(KonuAlbumu.panoramaOrani("madonna-and-child"), 2.02)
    }

    func testAramaVeSurukleme() {
        XCTAssertTrue(KonuAlbumu.eslesir(baslik: "Mitoloji", konu: "Venüs'ün Doğuşu", "venus"))
        XCTAssertTrue(KonuAlbumu.eslesir(baslik: "Mitoloji", konu: "Herkül", "MİTOLOJİ"))
        XCTAssertFalse(KonuAlbumu.eslesir(baslik: "Mitoloji", konu: "Herkül", "meryem"))
        XCTAssertTrue(KonuAlbumu.eslesir(baslik: "Diğer", konu: "x", "  "))
        XCTAssertEqual(KonuAlbumu.ilerleme(acik: false, fark: 100, genislik: 400), 0.25, accuracy: 1e-9)
        XCTAssertEqual(KonuAlbumu.ilerleme(acik: true, fark: -500, genislik: 400), 0)
        XCTAssertTrue(KonuAlbumu.acilsinMi(acik: false, ilerleme: 0.25))
        XCTAssertFalse(KonuAlbumu.acilsinMi(acik: false, ilerleme: 0.2))
        XCTAssertTrue(KonuAlbumu.acilsinMi(acik: true, ilerleme: 0.8))
        XCTAssertFalse(KonuAlbumu.acilsinMi(acik: true, ilerleme: 0.7))
        XCTAssertEqual(KonuAlbumu.yonu(dx: 3, dy: 20), false)
        XCTAssertNil(KonuAlbumu.yonu(dx: 5, dy: 2))
        XCTAssertEqual(KonuAlbumu.yonu(dx: 30, dy: 10), true)
    }

    // MARK: SVG

    func testSVGYolu() {
        let l = SVGCizim.yol("M0-9C-19-19-18 6-7 12Q-4 14 0 12Z")
        XCTAssertEqual(l.first, .tasi(SVGNokta(0, -9)))
        XCTAssertEqual(l[1], .kubik(SVGNokta(-19, -19), SVGNokta(-18, 6), SVGNokta(-7, 12)))
        if case .kubik(_, _, let son) = l[2] { XCTAssertEqual(son, SVGNokta(0, 12)) } else { XCTFail() }
        XCTAssertEqual(l.last, .kapat)
        // Göreli komutlar, H/V, örtük çizgi
        let g = SVGCizim.yol("m10 10 5 0h5v-5l-1-1")
        XCTAssertEqual(g, [.tasi(SVGNokta(10, 10)), .cizgi(SVGNokta(15, 10)), .cizgi(SVGNokta(20, 10)),
                           .cizgi(SVGNokta(20, 5)), .cizgi(SVGNokta(19, 4))])
        // Sayılar: ".18", "1.5.5"
        XCTAssertEqual(SVGCizim.sayilar("1.5.5 -.18 2e1"), [1.5, 0.5, -0.18, 20])
        // Yarım daire yayı: sağ uçta biter, üstten geçer
        let y = SVGCizim.yol("M28 178A167 167 0 0 1 362 178")
        if case .kubik(_, _, let son) = y.last! {
            XCTAssertEqual(son.x, 362, accuracy: 1e-6)
            XCTAssertEqual(son.y, 178, accuracy: 1e-6)
        } else { XCTFail() }
        XCTAssertGreaterThanOrEqual(y.count, 3)
        if case .kubik(_, _, let orta) = y[1] { XCTAssertLessThan(orta.y, 178) } else { XCTFail() }
    }

    func testSVGDonusum() throws {
        let s = #"<svg viewBox="0 0 390 190"><g stroke="red"><g transform="translate(390 0) scale(-1 1)"><path d="M10 0L20 0"/></g><path d="M0 0H5" fill="red" fill-opacity="0.18"/></g></svg>"#
        let c = try XCTUnwrap(SVGCizim(s))
        XCTAssertEqual(c.kutu.en, 390)
        XCTAssertEqual(c.parcalar.count, 2)
        XCTAssertEqual(c.parcalar[0].komutlar, [.tasi(SVGNokta(380, 0)), .cizgi(SVGNokta(370, 0))])
        XCTAssertEqual(c.parcalar[0].grup, 0)
        XCTAssertEqual(c.parcalar[1].grup, 1)
        XCTAssertEqual(c.parcalar[1].dolgu, 0.18)
        XCTAssertNil(c.parcalar[0].dolgu)
    }

    func testPaketinButunCizimleriOkunur() throws {
        for (ad, l) in [("alt", KonuMotifleri.alt), ("kemer", KonuMotifleri.kemer), ("ayrac", KonuMotifleri.ayrac)] {
            XCTAssertEqual(l.count, 6, ad)
            for (i, metin) in l.enumerated() {
                let c = try XCTUnwrap(SVGCizim(metin), "\(ad) \(i)")
                XCTAssertFalse(c.parcalar.isEmpty, "\(ad) \(i)")
                // Paketteki her <path> okunur
                XCTAssertEqual(c.parcalar.count, metin.components(separatedBy: "<path").count - 1, "\(ad) \(i)")
                for p in c.parcalar {
                    XCTAssertFalse(p.komutlar.isEmpty, "\(ad) \(i)")
                    guard case .tasi = p.komutlar[0] else { return XCTFail("\(ad) \(i): yol taşımayla başlamıyor") }
                }
            }
        }
        // Ayraçlar küçük kutuda (-27 -21 54 42)
        XCTAssertEqual(try XCTUnwrap(SVGCizim(KonuMotifleri.ayrac[0])).kutu.en, 54)
    }

    func testZamanlama() {
        XCTAssertEqual(KonuAlbumu.bezier(0.5, 0, 0, 1, 1), 0.5, accuracy: 1e-6)
        XCTAssertEqual(KonuAlbumu.bezier(0.5, 0.42, 0, 0.58, 1), 0.5, accuracy: 1e-6)
        XCTAssertEqual(KonuAlbumu.egri(0), 0)
        XCTAssertEqual(KonuAlbumu.egri(1), 1)
        XCTAssertGreaterThan(KonuAlbumu.egri(0.3), 0.5)
        XCTAssertEqual(KonuAlbumu.asama(100, gecikme: 190, sure: 680), 0)
        XCTAssertEqual(KonuAlbumu.asama(900, gecikme: 190, sure: 680), 1)
        XCTAssertEqual(KonuAlbumu.asama(5, sure: 0), 1)
        XCTAssertEqual(KonuAlbumu.cevirmeSuresi(1), 0.56, accuracy: 1e-9)
    }

    func testSatirlar() {
        XCTAssertEqual(KonuAlbumu.satirlar(adet: 4, aramada: false), [[0], [1, 2], [3]])
        XCTAssertEqual(KonuAlbumu.satirlar(adet: 5, aramada: false), [[0], [1, 2], [3, 4]])
        XCTAssertEqual(KonuAlbumu.satirlar(adet: 3, aramada: true), [[0, 1], [2]])
        XCTAssertEqual(KonuAlbumu.satirlar(adet: 1, aramada: true), [[0]])
        XCTAssertEqual(KonuAlbumu.satirlar(adet: 0, aramada: false), [])
    }
}
