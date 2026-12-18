import Foundation
import XCTest
@testable import NoraCekirdek

/// Z22c: Çalış paketi (Atlas-Claude-Dore 02-Calis → `calis_paketi.json`, Testler/calis/README.md).
/// Örnek katalog `Ornekler/calis/katalog/`: sanat-atlasi data/ (6666ccf) dosyalarından yalnız paketin eserleri
/// (`Testler/calis/ornek_katalog.mjs`). Atölye boyasının kâhin örnekleri `Ornekler/calis/atolye_ornekleri.json`:
/// prototipin kendi `paint()` kodu (`Testler/calis/atolye_kahin.mjs`).
final class CalisPaketiTests: XCTestCase {
    static func adres(_ ad: String) -> URL? {
        Bundle.module.url(forResource: "Ornekler/calis/\(ad)", withExtension: nil)
    }

    static let katalog: SiteKatalogu? = {
        var d: [String: Data] = [:]
        for f in SiteVerisi.katalogDosyalari { if let u = adres("katalog/\(f)") { d[f] = try? Data(contentsOf: u) } }
        return try? SiteKatalogu(dosyalar: d)
    }()

    func paket() throws -> CalisPaketi { try XCTUnwrap(CalisPaketi.paket, "calis_paketi.json okunamadı") }

    /// Bir dönemin bütün eserleri (Gör, Öğren, Atölye) ve nerede oldukları
    func eserler(_ d: CalisDonemi) -> [(yer: String, eser: DonemEseri)] {
        var l: [(yer: String, eser: DonemEseri)] = []
        for (i, g) in d.gor.enumerated() { l.append((yer: "\(d.akim) · gör \(i)", eser: g.eser)) }
        for (i, o) in d.ogren.enumerated() {
            for (j, e) in o.eserler.enumerated() { l.append((yer: "\(d.akim) · öğren \(i).\(j)", eser: e.eser)) }
        }
        l.append((yer: "\(d.akim) · atölye", eser: d.atolye.eser))
        return l
    }

    // MARK: - Veri

    func testYirmiDortDonem() throws {
        let p = try paket()
        // db.json sırası: uygulamadaki ilk 24 dönemle aynı adlar, aynı sıra
        XCTAssertEqual(p.donemler.map(\.akim), DonemTasarimlari.hepsi.prefix(24).map(\.akim))
        XCTAssertEqual(p.donemler.map(\.sira), Array(0..<24))
        XCTAssertEqual(p.donemler.reduce(0) { $0 + $1.gor.count }, 67)
        XCTAssertEqual(p.donemler.reduce(0) { $0 + $1.gorAyrintiSayisi }, 355)
        XCTAssertEqual(p.donemler.reduce(0) { $0 + $1.ogren.count }, 74)
        XCTAssertEqual(p.donemler.reduce(0) { $0 + $1.atolye.denemeler.count }, 48)
        for d in p.donemler {
            XCTAssertFalse(d.tarih.isEmpty, d.akim)
            XCTAssertEqual(d.aciklamalar.count, 3, d.akim)
            XCTAssertTrue(["hall", "folio", "wave"].contains(d.gorunus.duzen), d.akim)
            XCTAssertEqual(d.gorunus.mercek.count, 3, d.akim)
            XCTAssertTrue((1...3).contains(d.gor.count), d.akim)
            XCTAssertEqual(d.ogren.count, d.akim == "İtalyan Barok ve Caravaggizm" ? 5 : 3, d.akim)
            XCTAssertEqual(d.atolye.denemeler.count, 2, d.akim)
            XCTAssertEqual(d.atolye.ad, d.atolye.denemeler.first?.baslik, d.akim)
            XCTAssertNotNil(d.ogrenSanatcisi?.sid, d.akim)
        }
        XCTAssertEqual(p.donem("Gotik")?.gorOzeti, "3 eser · 17 ayrıntı")
        XCTAssertEqual(p.donem("Gotik")?.ogrenOzeti, "3 ders")
        XCTAssertEqual(p.donem("Art Nouveau ve Viyana Secession")?.gorOzeti, "1 eser · 6 ayrıntı")
        // Pakette olmayan dönemler sitenin dersiyle sürer
        for a in ["Kübizm", "Dada", "Sürrealizm", "Savaş sonrası figürasyon"] { XCTAssertNil(p.donem(a), a) }
    }

    /// Paketteki 24 dönemin sitede de üç adımı var: Atölye üçüncü adımın (`ayirt`) yerini alınca kilit, harita ve
    /// "ders bitti" kuralları değişmez
    func testAdimlarSitedekiyleAyni() throws {
        let p = try paket()
        let kaynak = try JSONDeger.coz(CalisTests.dosya("calis/ders_kaynaklari.json"))
        let yuruyus = try JSONDeger.coz(CalisTests.dosya("site_verisi/yuruyus.json"))
        for d in p.donemler {
            let ders = try XCTUnwrap(CalisDersKurallari.dersBul(kaynak: kaynak, akim: d.akim), d.akim)
            XCTAssertEqual(CalisDersKurallari.dersAdimlari(ders: ders, yuruyus: yuruyus), DersAdimi.allCases, d.akim)
            XCTAssertEqual(CalisPaketi.adimAdi(.gor, akim: d.akim), "Gör")
            XCTAssertEqual(CalisPaketi.adimAdi(.ogren, akim: d.akim), "Öğren")
            XCTAssertEqual(CalisPaketi.adimAdi(.ayirt, akim: d.akim), "Atölye")
        }
        XCTAssertEqual(CalisPaketi.adimAdi(.ayirt, akim: "Kübizm"), "Ayırt et")
        let gotik = try XCTUnwrap(p.donem("Gotik"))
        XCTAssertEqual(CalisPaketi.sonYazisi(.gor, donem: gotik), "3 eserde 17 ayrıntıya baktın.")
        XCTAssertEqual(CalisPaketi.sonYazisi(.ogren, donem: gotik), "3 dersin hepsini okudun.")
        XCTAssertEqual(CalisPaketi.sonYazisi(.ayirt, donem: gotik), "İki denemeyi bitirdin: Altın varak ve Halenin biçimi.")
        XCTAssertEqual(CalisPaketi.dugmeYazisi(.ayirt), "Atölyeye gir")
    }

    /// Bütün eserler katalogda: sanatçı kimliği + anahtar; görsel paketteki görselle aynı yerel görsel ve aynı oran
    /// (koordinatlar o görsele göre)
    func testEserlerKatalogda() throws {
        let p = try paket()
        let k = try XCTUnwrap(Self.katalog, "örnek katalog okunamadı")
        let idler = Set(k.tumSanatcilar.map(\.id))
        var bulunan = 0
        var disari: [String] = []
        for d in p.donemler {
            if let s = d.ogrenSanatcisi?.sid { XCTAssertTrue(idler.contains(s), "\(d.akim): \(s) katalogda yok") }
            for (yer, e) in eserler(d) {
                XCTAssertFalse(e.sanatciAdi.isEmpty, yer)
                guard e.katalogDisi == nil else { disari.append(yer); continue }
                let sid = try XCTUnwrap(e.sanatci, yer)
                XCTAssertTrue(idler.contains(sid), "\(yer): \(sid) katalogda yok")
                let liste = k.eserler(sid)
                guard let ke = e.bul(liste, adresler: k.gorsel) else {
                    XCTFail("\(yer): \(e.ad) katalogda bulunamadı"); continue
                }
                bulunan += 1
                XCTAssertEqual(ke.anahtar, try XCTUnwrap(e.anahtar, yer), yer)
                let g = try XCTUnwrap(e.ayniGorsel(ke, adresler: k.gorsel), "\(yer): paketteki görsel katalog eserinde yok")
                XCTAssertNil(e.farkliKirpim, yer)
                XCTAssertTrue(e.kilavuzUyar(k.gorsel.oran(g)), "\(yer): oran \(String(describing: k.gorsel.oran(g))) / \(e.oran)")
                let once = try XCTUnwrap(e.katalogEseri(liste, adresler: k.gorsel), yer)
                XCTAssertEqual(once.gorseller.first.flatMap(k.gorsel.yerelAd), e.gorsel, yer)
            }
        }
        XCTAssertEqual(bulunan, 238)
        // Rosso Fiorentino'nun Volterra'daki Çarmıhtan İndiriliş'i katalogda yok (EKSIKLER.md): yalnız adıyla
        XCTAssertEqual(disari, ["Maniyerizm · öğren 0.1"])
        let rosso = try XCTUnwrap(p.donem("Maniyerizm")?.ogren.first?.eserler.last?.eser)
        XCTAssertEqual(rosso.sanatci, "rosso-fiorentino")
        XCTAssertNil(rosso.gorsel)
        XCTAssertNil(rosso.paketEseri)
    }

    /// Koordinatlar sitenin görsellerine göre 0…1 (hizalamanın küçük taşmaları dışında)
    func testKoordinatlarSinirda() throws {
        let p = try paket()
        let alt = -0.02, ust = 1.02
        for d in p.donemler {
            for g in d.gor {
                let y = "\(d.akim) · \(g.eser.ad)"
                XCTAssertFalse(g.noktalar.isEmpty, y)
                XCTAssertEqual(g.kirpim.count, 4, y)
                if g.kirpim.count == 4 {
                    XCTAssertTrue(g.kirpim[0] >= 0 && g.kirpim[1] >= 0, y)
                    XCTAssertTrue(g.kirpim[2] > 0.5 && g.kirpim[3] > 0.5, y)
                    XCTAssertLessThanOrEqual(g.kirpim[0] + g.kirpim[2], 1.0001, y)
                    XCTAssertLessThanOrEqual(g.kirpim[1] + g.kirpim[3], 1.0001, y)
                }
                for n in g.noktalar {
                    XCTAssertFalse(n.ad.isEmpty, y)
                    XCTAssertFalse(n.metin.isEmpty, "\(y) · \(n.ad)")
                    XCTAssertTrue(n.w > 0 && n.h > 0, "\(y) · \(n.ad)")
                    XCTAssertTrue(n.x >= alt && n.y >= alt && n.x + n.w <= ust && n.y + n.h <= ust, "\(y) · \(n.ad)")
                }
            }
            for o in d.ogren {
                XCTAssertEqual(o.eserler.count, 2, o.baslik)
                for e in o.eserler {
                    XCTAssertEqual(e.odak.count, 2, o.baslik)
                    XCTAssertTrue(e.odak.allSatisfy { (0...1).contains($0) }, o.baslik)
                    XCTAssertTrue(e.genislik > 0.05 && e.genislik <= 1.05, "\(o.baslik): \(e.genislik)")
                }
            }
            for t in d.atolye.denemeler {
                let y = "\(d.akim) · \(t.baslik)"
                let tur = try XCTUnwrap(t.turu, "\(y): \(t.tur)")
                XCTAssertFalse(t.sol.isEmpty || t.sag.isEmpty || t.yonerge.isEmpty, y)
                if tur == .close {
                    let c = try XCTUnwrap(t.yakin, y)
                    XCTAssertEqual(c.count, 3, y)
                    XCTAssertTrue((0...100).contains(c[0]) && (0...100).contains(c[1]) && c[2] > 1, y)
                } else {
                    XCTAssertNil(t.yakin, y)
                }
                if tur == .trace {
                    let iz = try XCTUnwrap(t.iz, y)
                    XCTAssertGreaterThan(iz.count, 2, y)
                    for n in iz { XCTAssertTrue(n.count == 2 && n.allSatisfy { (0...1).contains($0) }, y) }
                } else {
                    XCTAssertNil(t.iz, y)
                }
            }
        }
    }

    /// Öğren: ana anlatım, sürekli görünen ek metin ve kaynaklar
    func testOgrenMetinleri() throws {
        let p = try paket()
        var kaynak = 0
        for d in p.donemler {
            for o in d.ogren {
                XCTAssertFalse(o.baslik.isEmpty || o.metin.isEmpty || o.ekBaslik.isEmpty, d.akim)
                XCTAssertFalse(o.ekParagraflari.isEmpty, o.baslik)
                XCTAssertFalse(o.kaynaklar.isEmpty, o.baslik)
                for k in o.kaynaklar {
                    kaynak += 1
                    XCTAssertTrue(["Müze", "Metin", "İkincil"].contains(k.tur), "\(o.baslik): \(k.tur)")
                    XCTAssertFalse(k.ad.isEmpty, o.baslik)
                    XCTAssertEqual(k.url?.scheme, "https", "\(o.baslik): \(k.adres)")
                }
            }
        }
        XCTAssertEqual(kaynak, 162)
    }

    func testGorEserleri() throws {
        let p = try paket()
        let yuruyus = try JSONDeger.coz(CalisTests.dosya("site_verisi/yuruyus.json"))
        for d in p.donemler {
            let g = d.gorEserleri(yuruyus: yuruyus)
            XCTAssertEqual(g.count, d.gor.count, d.akim)
            XCTAssertEqual(g.reduce(0) { $0 + $1.noktalar.count }, d.gorAyrintiSayisi, d.akim)
            // ekranın kimliği (ForEach) dönem içinde tek
            XCTAssertEqual(Set(g.map(\.id)).count, g.count, d.akim)
            for (e, s) in zip(g, d.gor) {
                XCTAssertEqual(e.gorsel, s.eser.gorsel, d.akim)
                XCTAssertEqual(e.gorunenAd, s.eser.kisaAd, d.akim)
                XCTAssertEqual(e.gorunenSanatci, s.eser.sanatciAdi, d.akim)
                XCTAssertEqual(e.noktalar, s.noktalar, d.akim)
                XCTAssertEqual(e.kirpim == nil, s.kirpim == [0, 0, 1, 1], d.akim)
                if let b = e.buyuk { XCTAssertFalse(b.isEmpty, d.akim) }
            }
        }
        let atina = try XCTUnwrap(p.donem("Yüksek Rönesans")?.gorEserleri(yuruyus: yuruyus).first { $0.gorunenAd == "Atina Okulu" })
        XCTAssertNotNil(atina.kirpim)
    }

    // MARK: - Gör kamerası

    func testKameraKirpimi() {
        let n = (x: 0.0, y: 0.0, w: 0.2, h: 0.2)
        // Varsayılan bütün resim: sitenin kuralı
        let a = DersKamerasi.hedef(W: 390, ust: 100, alt: 700, resim: (1000, 800), nokta: n)
        let b = DersKamerasi.hedef(W: 390, ust: 100, alt: 700, resim: (1000, 800), nokta: n, kirpim: (0, 0, 1, 1))
        XCTAssertEqual(a.p, b.p)
        XCTAssertEqual(a.p.tx, 0, accuracy: 1e-9)
        XCTAssertEqual(a.p.ty, 100, accuracy: 1e-9)
        // Köşedeki ayrıntı kırpım bölgesinin köşesinde durur
        let c = DersKamerasi.hedef(W: 390, ust: 100, alt: 700, resim: (1000, 800), nokta: n, kirpim: (0.1, 0.1, 0.8, 0.8))
        XCTAssertEqual(c.p.s, a.p.s, accuracy: 1e-9)
        XCTAssertEqual(c.p.tx, -0.1 * 1000 * c.p.s, accuracy: 1e-9)
        XCTAssertEqual(c.p.ty, 100 - 0.1 * 800 * c.p.s, accuracy: 1e-9)
        // Eserin tamamı kırpımdan bağımsız ortada (`view(full,.5,.5,true)`)
        let t1 = DersKamerasi.hedef(W: 390, ust: 100, alt: 700, resim: (1000, 800), nokta: nil)
        let t2 = DersKamerasi.hedef(W: 390, ust: 100, alt: 700, resim: (1000, 800), nokta: nil, kirpim: (0.2, 0, 0.8, 1))
        XCTAssertEqual(t1.p, t2.p)
        XCTAssertEqual(t1.p.tx, 0, accuracy: 1e-9)
    }

    // MARK: - Öğren düzeni

    func testOgrenDuzeni() {
        // Renk döngüsü `[(i+era+4)%5]`
        XCTAssertEqual(OgrenDuzeni.renk(ders: 0, donem: 0).ton, OgrenDuzeni.renkler[4].ton)
        XCTAssertEqual(OgrenDuzeni.renk(ders: 1, donem: 0).ton, OgrenDuzeni.renkler[0].ton)
        XCTAssertEqual(OgrenDuzeni.renk(ders: 2, donem: 23).vurgu, OgrenDuzeni.renkler[4].vurgu)
        // Tamamı: sığar ve ortalanır
        let t = OgrenDuzeni.yerlesim(resim: (200, 100), cerceve: (217, 100), odak: [0.5, 0.5], genislik: 0.5, yakin: false)
        XCTAssertEqual(t.s, 1, accuracy: 1e-9)
        XCTAssertEqual(t.x, 8.5, accuracy: 1e-9)
        XCTAssertEqual(t.y, 0, accuracy: 1e-9)
        // Ayrıntı: genişliğin yarısı çerçeveyi doldurur, odak ortada
        let y = OgrenDuzeni.yerlesim(resim: (1000, 500), cerceve: (217, 100), odak: [0.5, 0.5], genislik: 0.5, yakin: true)
        XCTAssertEqual(y.s, 0.434, accuracy: 1e-9)
        XCTAssertEqual(y.x, -108.5, accuracy: 1e-9)
        XCTAssertEqual(y.y, -58.5, accuracy: 1e-9)
        // Kenardaki odak resmin dışına taşmaz; resim kendi boyundan büyütülmez
        let k = OgrenDuzeni.yerlesim(resim: (1000, 500), cerceve: (217, 100), odak: [0, 1], genislik: 0.5, yakin: true)
        XCTAssertEqual(k.x, 0, accuracy: 1e-9)
        XCTAssertEqual(k.y, 100 - 500 * 0.434, accuracy: 1e-9)
        XCTAssertEqual(OgrenDuzeni.yerlesim(resim: (100, 50), cerceve: (217, 100), odak: [0.5, 0.5], genislik: 0.1, yakin: true).s, 1)
        XCTAssertEqual(OgrenDuzeni.ileriYazisi(0, adet: 3), "Sonraki konu →")
        XCTAssertEqual(OgrenDuzeni.ileriYazisi(2, adet: 3), "Öğren’i bitir →")
        XCTAssertEqual(OgrenDuzeni.sayac(1, adet: 3), "2 / 3")
        XCTAssertEqual(OgrenDuzeni.gorunumYazisi(yakin: true), "Eserlerin tamamı ↗")
        XCTAssertEqual(OgrenDuzeni.gorunumYazisi(yakin: false), "Ayrıntılara dön ↙")
    }

    // MARK: - Atölye

    func testAtolyeDuzeni() {
        XCTAssertEqual(AtolyeDuzeni.sayac(0), "1 / 2")
        XCTAssertEqual(AtolyeDuzeni.sayac(1), "2 / 2")
        let a = AtolyeDuzeni.bitis(sayfa: 0, egimVar: true, tur: .gold)
        XCTAssertEqual(a.sol, .egim)
        XCTAssertEqual(a.sag, "İkinci deneme")
        XCTAssertEqual(AtolyeDuzeni.bitis(sayfa: 0, egimVar: false, tur: .gold).sol, .yazi("Teknik simülasyonu"))
        XCTAssertEqual(AtolyeDuzeni.bitis(sayfa: 0, egimVar: true, tur: .close).sol, .yazi("Teknik simülasyonu"))
        let b = AtolyeDuzeni.bitis(sayfa: 1, egimVar: true, tur: .gold)
        XCTAssertEqual(b.sol, .geri)
        XCTAssertEqual(b.sag, "Derse dön")
        XCTAssertEqual(AtolyeDuzeni.egimYazisi(acik: false, izinYok: false), "Telefonu eğ")
        XCTAssertEqual(AtolyeDuzeni.egimYazisi(acik: true, izinYok: false), "Eğimi kapat")
        XCTAssertEqual(AtolyeDuzeni.egimYazisi(acik: false, izinYok: true), "Parmağınla kaydır")
        XCTAssertEqual(AtolyeDuzeni.ozgunYazisi(false), "Özgün eser")
        XCTAssertEqual(AtolyeDuzeni.ozgunYazisi(true), "Denemeye dön")
        XCTAssertEqual(AtolyeDuzeni.gorulen(sayfa: 0, bitti: false), 0)
        XCTAssertEqual(AtolyeDuzeni.gorulen(sayfa: 1, bitti: false), 1)
        XCTAssertEqual(AtolyeDuzeni.gorulen(sayfa: 1, bitti: true), 2)
    }

    func testKaydirici() {
        // `resetLab()` ve `intro()`
        for t in AtolyeTuru.allCases {
            XCTAssertTrue((0...1).contains(t.baslangic), t.rawValue)
            XCTAssertEqual(AtolyeBoyasi.girisDegeri(t, f: 0), t.giris.bas, accuracy: 1e-12, t.rawValue)
            XCTAssertEqual(AtolyeBoyasi.girisDegeri(t, f: 1), t.giris.son, accuracy: 1e-12, t.rawValue)
        }
        XCTAssertEqual(AtolyeBoyasi.girisDegeri(.grid, f: 0.5), (0.17 + 0.5) / 2, accuracy: 1e-12)
        XCTAssertEqual(AtolyeBoyasi.girisDegeri(.distance, f: 0), 1)
        XCTAssertEqual(AtolyeTuru.gold.giris.son, 0.52)
        XCTAssertEqual(AtolyeTuru.soft.baslangic, 0.25)
        XCTAssertEqual(AtolyeTuru.trace.baslangic, 0.04)
        XCTAssertTrue(AtolyeTuru.gold.egimli)
        XCTAssertFalse(AtolyeTuru.close.egimli)
        // Eğim: 0,5 + gamma/60
        XCTAssertEqual(AtolyeBoyasi.egimDegeri(gamma: 0), 0.5)
        XCTAssertEqual(AtolyeBoyasi.egimDegeri(gamma: 15), 0.75, accuracy: 1e-12)
        XCTAssertEqual(AtolyeBoyasi.egimDegeri(gamma: 45), 1)
        XCTAssertEqual(AtolyeBoyasi.egimDegeri(gamma: -45), 0)
        // İz: uçlar yolun uçları; dokunuş yolun en yakın noktası
        let yol: [[Double]] = [[0, 0], [1, 0], [1, 1]]
        XCTAssertEqual(AtolyeBoyasi.izNoktasi(yol, 0), [0, 0])
        XCTAssertEqual(AtolyeBoyasi.izNoktasi(yol, 0.5), [1, 0])
        XCTAssertEqual(AtolyeBoyasi.izNoktasi(yol, 1)[0], 1, accuracy: 1e-12)
        XCTAssertEqual(AtolyeBoyasi.izNoktasi(yol, 1)[1], 1, accuracy: 1e-12)
        XCTAssertEqual(AtolyeBoyasi.dokunusDegeri(.trace, x: 1, y: 1, iz: yol), 1)
        XCTAssertEqual(AtolyeBoyasi.dokunusDegeri(.trace, x: 0, y: 0, iz: yol), 0)
        XCTAssertEqual(AtolyeBoyasi.dokunusDegeri(.gold, x: 1.3, y: 0, iz: nil), 1)
        XCTAssertEqual(AtolyeBoyasi.dokunusDegeri(.gold, x: 0.3, y: 0.9, iz: nil), 0.3)
    }

    func testBicimGeometrisi() {
        XCTAssertEqual(AtolyeBoyasi.yakinBolge(x: 0.5, y: 0.5, z: 2), [0.25, 0.25, 0.5, 0.5])
        // kenarda resmin içinde kalır
        XCTAssertEqual(AtolyeBoyasi.yakinBolge(x: 0.95, y: 0.05, z: 4), [0.75, 0, 0.25, 0.25])
        XCTAssertEqual(AtolyeBoyasi.bolge(.close, t: 0, sira: 0, yakin: [51, 28, 2.8]), [0, 0, 1, 1])
        let c = AtolyeBoyasi.bolge(.close, t: 1, sira: 0, yakin: [51, 28, 2.8])
        XCTAssertEqual(c?[2] ?? 0, 1 / 2.8, accuracy: 1e-12)
        XCTAssertEqual(AtolyeBoyasi.bolge(.distance, t: 1, sira: 0, yakin: nil), [0, 0, 1, 1])
        XCTAssertEqual(AtolyeBoyasi.bolge(.pan, t: 0, sira: 8, yakin: nil)?[2] ?? 0, 1 / 2.42, accuracy: 1e-12)
        XCTAssertNil(AtolyeBoyasi.bolge(.gold, t: 0.5, sira: 0, yakin: nil))
        // Çizgiler: ufuk ızgarası 11 + 6, iz iki çizgi ve iğne, eksen bir çizgi
        let g = AtolyeBoyasi.katman(.grid, t: 0, iz: nil)
        XCTAssertEqual(g.cizgiler.count, 17)
        XCTAssertEqual(g.igne, [0.14, 0.435])
        let yol: [[Double]] = [[0.1, 0.1], [0.5, 0.5], [0.9, 0.2]]
        let iz = AtolyeBoyasi.katman(.trace, t: 1, iz: yol)
        XCTAssertEqual(iz.cizgiler.count, 2)
        XCTAssertEqual(iz.cizgiler.first?.noktalar.count, 120)
        XCTAssertEqual(iz.igne?[0] ?? 0, 0.9, accuracy: 1e-12)
        XCTAssertEqual(AtolyeBoyasi.katman(.axis, t: 0.3, iz: nil).cizgiler.first?.noktalar, [[0.3, 0], [0.3, 1]])
        XCTAssertEqual(AtolyeBoyasi.katman(.glass, t: 0.3, iz: nil).halka, [0.5, 0.37, 0.34])
        XCTAssertTrue(AtolyeBoyasi.katman(.gold, t: 0.3, iz: nil).cizgiler.isEmpty)
    }

    /// Uint8ClampedArray ataması: sınırla, yarımda çifte yuvarla
    func testBayt() {
        XCTAssertEqual(AtolyeBoyasi.bayt(-3), 0)
        XCTAssertEqual(AtolyeBoyasi.bayt(.nan), 0)
        XCTAssertEqual(AtolyeBoyasi.bayt(300), 255)
        XCTAssertEqual(AtolyeBoyasi.bayt(0.5), 0)
        XCTAssertEqual(AtolyeBoyasi.bayt(1.5), 2)
        XCTAssertEqual(AtolyeBoyasi.bayt(2.5), 2)
        XCTAssertEqual(AtolyeBoyasi.bayt(2.51), 3)
        XCTAssertEqual(AtolyeBoyasi.bayt(254.6), 255)
    }

    struct BoyaOrnekleri: Decodable {
        struct Ornek: Decodable {
            let tur: String
            let t: Double
            let piksel: [Int]
        }
        let en: Int
        let boy: Int
        let taban: [Int]
        let ornekler: [Ornek]
    }

    func boyaOrnekleri() throws -> (BoyaOrnekleri, AtolyeTuvali) {
        let u = try XCTUnwrap(Self.adres("atolye_ornekleri.json"))
        let o = try JSONDecoder().decode(BoyaOrnekleri.self, from: Data(contentsOf: u))
        return (o, AtolyeTuvali(en: o.en, boy: o.boy, piksel: o.taban.map { UInt8($0) }))
    }

    /// Renk ve ışık türleri prototipin `paint()`'iyle aynı baytlar (kayan nokta farkı için ±1)
    func testRenkTurleriPrototipleAyni() throws {
        let (o, taban) = try boyaOrnekleri()
        XCTAssertEqual(o.ornekler.count, 60)
        var fark = 0
        for x in o.ornekler {
            let tur = try XCTUnwrap(AtolyeTuru(rawValue: x.tur), x.tur)
            let c = AtolyeBoyasi.boya(taban, tur: tur, t: x.t)
            XCTAssertEqual(c.piksel.count, x.piksel.count, x.tur)
            var enCok = 0
            for (a, b) in zip(c.piksel, x.piksel) where Int(a) != b {
                fark += 1
                enCok = max(enCok, abs(Int(a) - b))
            }
            XCTAssertLessThanOrEqual(enCok, 1, "\(x.tur) t=\(x.t)")
            // Tür ortadaki değerde resmi gerçekten değiştiriyor (boş deneme yok)
            if x.t == 0.52 { XCTAssertNotEqual(c.piksel, taban.piksel, x.tur) }
        }
        XCTAssertLessThan(fark, 20)
    }

    /// Biçim türlerinin uç değerleri: özgün resim ya da bilinen dönüşüm
    func testBicimTurleriUclarda() throws {
        let (_, taban) = try boyaOrnekleri()
        let w = taban.en, h = taban.boy
        XCTAssertEqual(AtolyeBoyasi.boya(taban, tur: .close, t: 0, yakin: [51, 28, 2.8]), taban)
        XCTAssertEqual(AtolyeBoyasi.boya(taban, tur: .distance, t: 1), taban)
        XCTAssertEqual(AtolyeBoyasi.boya(taban, tur: .stretch, t: 0), taban)
        XCTAssertEqual(AtolyeBoyasi.boya(taban, tur: .wave, t: 0), taban)
        XCTAssertEqual(AtolyeBoyasi.boya(taban, tur: .axis, t: 1), taban)
        XCTAssertEqual(AtolyeBoyasi.boya(taban, tur: .grid, t: 0.3), taban)
        XCTAssertEqual(AtolyeBoyasi.boya(taban, tur: .trace, t: 0.3), taban)
        // Eksen 0'da: bütün resim aynalanır
        let ayna = AtolyeBoyasi.boya(taban, tur: .axis, t: 0)
        for y in 0..<h {
            for x in 0..<w {
                for c in 0..<3 {
                    XCTAssertEqual(ayna.piksel[(y * w + x) * 4 + c], taban.piksel[(y * w + (w - 1 - x)) * 4 + c])
                }
            }
        }
        // Büyüteç: camın dışı koyu örtülü (#100902, a0)
        let cam = AtolyeBoyasi.boya(taban, tur: .glass, t: 0.5)
        let a = Double(0xa0) / 255
        XCTAssertEqual(cam.piksel[0], AtolyeBoyasi.bayt(Double(taban.piksel[0]) * (1 - a) + 16 * a))
        XCTAssertEqual(cam.piksel[2], AtolyeBoyasi.bayt(Double(taban.piksel[2]) * (1 - a) + 2 * a))
        // Yakınlaşma: tuval boyutu aynı, saydamlık yok
        let z = AtolyeBoyasi.boya(taban, tur: .close, t: 1, yakin: [51, 28, 2.8])
        XCTAssertEqual(z.piksel.count, taban.piksel.count)
        XCTAssertTrue(stride(from: 3, to: z.piksel.count, by: 4).allSatisfy { z.piksel[$0] == 255 })
        XCTAssertNotEqual(z, taban)
        // Yumuşatma: (2,3t−1,32) sıfırken yakınlaşmış resim kalır
        let s0 = AtolyeBoyasi.boya(taban, tur: .soft, t: 1.32 / 2.3)
        XCTAssertEqual(s0, AtolyeBoyasi.yakinlas(taban, AtolyeBoyasi.bolge(.soft, t: 0, sira: 0, yakin: nil) ?? [0, 0, 1, 1]))
    }

    /// Paketteki her deneme boş olmayan bir sonuç verir (gerçek boyutlu bir tuvalde)
    func testPaketinDenemeleriBoyanir() throws {
        let p = try paket()
        let w = 48, h = 32
        var px = [UInt8](repeating: 255, count: w * h * 4)
        for i in 0..<(w * h) {
            px[i * 4] = UInt8((i * 7) % 256)
            px[i * 4 + 1] = UInt8((i * 13) % 256)
            px[i * 4 + 2] = UInt8((i * 29) % 256)
        }
        let taban = AtolyeTuvali(en: w, boy: h, piksel: px)
        for d in p.donemler {
            for t in d.atolye.denemeler {
                let tur = try XCTUnwrap(t.turu)
                for v in [0, tur.baslangic, tur.giris.son, 1] {
                    let c = AtolyeBoyasi.boya(taban, tur: tur, t: v, sira: d.sira, yakin: t.yakin)
                    XCTAssertEqual(c.en, w)
                    XCTAssertEqual(c.boy, h)
                    XCTAssertEqual(c.piksel.count, px.count, "\(d.akim) · \(t.tur)")
                }
            }
        }
    }
}
