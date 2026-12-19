import Foundation
import XCTest
@testable import NoraCekirdek

/// Z21: dönem sayfalarının (AtlasDonemler) eserleri ve sanatçıları katalogda mı.
/// Örnek katalog `Ornekler/donemler/`: sanat-atlasi data/ (6666ccf) dosyalarından yalnız dönem sayfalarının sanatçıları
/// ve eserleri (`Testler/donemler/ornek_katalog.mjs`); dosya biçimleri sitenin kendisi.
final class DonemSayfalariTests: XCTestCase {
    static func adres(_ ad: String) -> URL? {
        Bundle.module.url(forResource: "Ornekler/donemler/\(ad)", withExtension: nil)
    }

    /// Örnekte olmayan dosya (gorsel_kaynagi.json) sitede de isteğe bağlı; XCTUnwrap burada kullanılmaz,
    /// çünkü `try?` ile yutulsa da başarısızlığı o an çalışan teste yazar.
    static let katalog: SiteKatalogu? = {
        var d: [String: Data] = [:]
        for f in SiteVerisi.katalogDosyalari { if let u = adres(f) { d[f] = try? Data(contentsOf: u) } }
        return try? SiteKatalogu(dosyalar: d)
    }()

    func hazirla() throws -> (DonemSayfalari, SiteKatalogu) {
        let d = try XCTUnwrap(DonemSayfalari.paket, "donem_sayfalari.json okunamadı")
        let k = try XCTUnwrap(Self.katalog, "örnek katalog okunamadı")
        return (d, k)
    }

    /// Bir dönemin bütün eserleri (beş eser, eserin hikâyesi, yakından bak) ve nerede oldukları
    func eserler(_ s: DonemSayfasi) -> [(yer: String, eser: DonemEseri)] {
        var l: [(yer: String, eser: DonemEseri)] = []
        for (i, e) in s.eserler.enumerated() { l.append((yer: "\(s.akim) · eser \(i)", eser: e)) }
        l.append((yer: "\(s.akim) · hikâye", eser: s.hikaye.eser))
        l.append((yer: "\(s.akim) · yakından", eser: s.yakindan.eser))
        return l
    }

    func testYirmiDortDonem() throws {
        let (d, k) = try hazirla()
        XCTAssertEqual(d.surum, 1)
        XCTAssertEqual(d.donemler.map(\.sira), [2] + Array(4...26))
        XCTAssertEqual(Set(d.donemler.map(\.akim)).count, 24)
        XCTAssertEqual(d.donemler.first?.akim, "Gotik")
        XCTAssertEqual(d.donemler.last?.akim, "Ekspresyonizm")
        for s in d.donemler {
            XCTAssertNotNil(k.akimRenk[s.akim], "\(s.akim) katalogda akım değil")
            XCTAssertEqual(s.eserler.count, 5, s.akim)
            XCTAssertTrue(s.eserler.indices.contains(s.secili), s.akim)
            XCTAssertEqual(s.cift.count, 2, s.akim)
            XCTAssertEqual(s.ciftEserleri.count, 2, s.akim)
            XCTAssertEqual(s.isaretler.count, 2, s.akim)
            XCTAssertFalse(s.anlatim.isEmpty, s.akim)
            XCTAssertFalse(s.hikaye.anlatim.isEmpty, s.akim)
            XCTAssertEqual(s.renk.palet.count, 6, s.akim)
            XCTAssertEqual(s.renk.yikama.count, 2, s.akim)
            XCTAssertFalse(s.sanatcilar.isEmpty, s.akim)
            // Yakından bak: beşinci eser, ikişer nokta
            XCTAssertEqual(s.yakindan.eser, s.eserler[4], s.akim)
            XCTAssertEqual(s.yakindan.noktalar.count, 2, s.akim)
            for n in s.yakindan.noktalar + s.inceleme.noktalar {
                XCTAssertTrue((0...100).contains(n.x) && (0...100).contains(n.y), "\(s.akim) \(n.ad)")
            }
            for (i, _) in s.inceleme.ekler { XCTAssertNotNil(Int(i).flatMap { s.eserler.indices.contains($0) ? $0 : nil }) }
            for (i, _) in s.inceleme.icgoruler { XCTAssertNotNil(Int(i).flatMap { s.eserler.indices.contains($0) ? $0 : nil }) }
            // Kaynaklar: görsellerin kaynağı (yakından bak + ek noktalı eserler), sonra dönemin kaynakları
            XCTAssertEqual(s.kaynakSatirlari.count, 1 + s.inceleme.ekler.count + s.kaynaklar.count, s.akim)
            XCTAssertTrue(s.kaynakSatirlari.first?.ad.hasPrefix(s.yakindan.eserBasligi + " · ") ?? false, s.akim)
            for k in s.kaynakSatirlari { XCTAssertTrue(k.adres.hasPrefix("https://"), "\(s.akim) \(k.ad)") }
            // Akımları karşılaştır: komşular da dönem sayfası
            XCTAssertFalse(s.komsular.isEmpty, s.akim)
            for a in s.komsular { XCTAssertNotNil(d.sayfa(a), "\(s.akim) → \(a)") }
        }
        // Yakından bak notu: 48 nokta
        XCTAssertEqual(d.donemler.reduce(0) { $0 + $1.yakindan.noktalar.count }, 48)
    }

    /// Bütün sanatçılar katalogda (sanatçı rotası `eylem.git(.sanatci(id))`)
    func testSanatcilarKatalogda() throws {
        let (d, k) = try hazirla()
        let idler = Set(k.tumSanatcilar.map(\.id))
        var sayi = 0
        for s in d.donemler {
            XCTAssertEqual(Set(s.sanatcilar.map(\.id)).count, s.sanatcilar.count, s.akim)
            for a in s.sanatcilar {
                sayi += 1
                XCTAssertTrue(idler.contains(a.id), "\(s.akim): \(a.id) katalogda yok")
                XCTAssertFalse(a.ad.isEmpty)
                XCTAssertFalse(a.kisa.isEmpty)
            }
            for (yer, e) in eserler(s) where e.katalogDisi == nil {
                let sid = try XCTUnwrap(e.sanatci, yer)
                XCTAssertTrue(idler.contains(sid), "\(yer): \(sid) katalogda yok")
            }
        }
        XCTAssertEqual(sayi, 169)
    }

    /// Bütün eserler katalogda: sanatçı kimliği + anahtar; görsel paketteki görselle aynı yerel görsel
    func testEserlerKatalogda() throws {
        let (d, k) = try hazirla()
        var bulunan = 0
        for s in d.donemler {
            for (yer, e) in eserler(s) where e.katalogDisi == nil {
                let sid = try XCTUnwrap(e.sanatci, yer)
                let liste = k.eserler(sid)
                guard let ke = e.bul(liste, adresler: k.gorsel) else {
                    XCTFail("\(yer): \(e.ad) katalogda bulunamadı"); continue
                }
                bulunan += 1
                if let a = e.anahtar { XCTAssertEqual(ke.anahtar, a, yer) }
                let g = e.ayniGorsel(ke, adresler: k.gorsel)
                XCTAssertNotNil(g, "\(yer): paketteki görsel katalog eserinde yok")
                // Ekranda ve tam ekranda paketteki görsel başta
                let once = try XCTUnwrap(e.katalogEseri(liste, adresler: k.gorsel), yer)
                XCTAssertEqual(once.anahtar, ke.anahtar, yer)
                XCTAssertEqual(once.gorseller.first.flatMap(k.gorsel.yerelAd), e.gorsel, yer)
                XCTAssertEqual(once.gorseller.count, ke.gorseller.count, yer)
                // Kırpım: katalogdaki oran paketteki görselinkiyle aynı (farklı olanlar işaretli)
                if let g, let o = k.gorsel.oran(g) {
                    XCTAssertEqual(e.kilavuzUyar(o), e.farkliKirpim != true, "\(yer): oran \(o) / \(e.oran)")
                }
            }
        }
        XCTAssertEqual(bulunan, 24 * 7 - 3)
    }

    /// Kılavuzlu eserler (İncele, öne çıkan eser, ek noktalar, yakından bak) katalog görseliyle aynı kırpımda
    func testKilavuzluEserlerAyniKirpimda() throws {
        let (d, k) = try hazirla()
        for s in d.donemler {
            let idx = Set([0, s.secili] + s.inceleme.ekler.keys.compactMap { Int($0) })
            for i in idx.sorted() + [4] {
                let e = s.eserler[i]
                let ke = try XCTUnwrap(e.bul(k.eserler(e.sanatci ?? ""), adresler: k.gorsel), "\(s.akim) \(i)")
                let g = try XCTUnwrap(e.ayniGorsel(ke, adresler: k.gorsel), "\(s.akim) \(i)")
                XCTAssertTrue(e.kilavuzUyar(k.gorsel.oran(g)), "\(s.akim) \(i): \(e.ad)")
            }
        }
    }

    /// Katalogda olmayanlar yalnız bunlar. Görselleri sitede yalnız yerel adıyla (sanat-atlasi #321: paketteki görselin
    /// kendisi; 400'lük kopya depoda, 1280 ve en büyük kopya R2'de); Görüntüleyici'ye `paketEseri` ile açılır.
    func testKatalogDisindakiler() throws {
        let (d, k) = try hazirla()
        var disari: [String] = []
        for s in d.donemler {
            for (yer, e) in eserler(s) where e.katalogDisi != nil {
                disari.append(yer)
                let pe = try XCTUnwrap(e.paketEseri, yer)
                let g = try XCTUnwrap(pe.gorseller.first, yer)
                XCTAssertEqual(k.gorsel.yerelAd(g), e.gorsel, yer)
                XCTAssertEqual(k.gorsel.yerelUrl(g, genislik: 400), SiteVerisi.site.absoluteString + "gorseller/k/\(e.gorsel ?? "").jpg", yer)
                XCTAssertNotNil(k.gorsel.oran(g), yer)
                XCTAssertEqual(pe.sid, e.sanatci ?? "", yer)
                XCTAssertNil(e.bul(k.eserler(e.sanatci ?? ""), adresler: k.gorsel), yer)
            }
        }
        XCTAssertEqual(disari, ["Romantizm · eser 1", "Akademizm ve Oryantalizm · hikâye", "Empresyonizm · hikâye"])
        XCTAssertEqual(d.donemler.compactMap(\.kopya).count, 1)
        let yr = try XCTUnwrap(d.sayfa("Yüksek Rönesans")?.kopya)
        XCTAssertEqual(yr.sanatciAdi, "Giampietrino")
        XCTAssertNotNil(yr.katalogDisi)
        XCTAssertEqual(yr.gorsel, "672a8a7ac278e640")
        let kg = try XCTUnwrap(yr.eser?.gorseller.first)
        XCTAssertEqual(k.gorsel.oran(kg) ?? 0, yr.oran, accuracy: yr.oran * 0.03)
    }

    /// Öne çıkan eser: 17 kip, her kipin verisi
    func testOneCikanKipleri() throws {
        let (d, _) = try hazirla()
        XCTAssertEqual(Set(d.donemler.map(\.oneCikan.lab.tur)), DonemSayfasi.Lab.kipler)
        for s in d.donemler {
            let l = s.oneCikan.lab
            XCTAssertEqual(l.basliklar.count, 3, s.akim)
            XCTAssertEqual(l.notlar.count, 3, s.akim)
            if let a = l.alanlar { XCTAssertEqual(a.count, 3, s.akim) }
            if let i = l.izler { XCTAssertEqual(i.count, 3, s.akim) }
            switch l.tur {
            case "fold": XCTAssertNotNil(l.kenar, s.akim)
            case "rays": XCTAssertFalse(l.isinlar?.isEmpty ?? true, s.akim); XCTAssertNotNil(l.kacis, s.akim)
            case "silhouette": XCTAssertGreaterThanOrEqual(l.siluet?.count ?? 0, 3, s.akim)
            case "depth": XCTAssertEqual(l.derinlik?.count, 2, s.akim)
            default: break
            }
        }
        // Son Akşam Yemeği: perspektif çizgileri bu referans noktasında birleşir
        let yr = try XCTUnwrap(d.sayfa("Yüksek Rönesans")?.oneCikan.lab)
        XCTAssertEqual(yr.tur, "rays")
        XCTAssertEqual(yr.kacis?.x ?? 0, 49.21, accuracy: 0.001)
        XCTAssertEqual(yr.kacis?.y ?? 0, 46.97, accuracy: 0.001)
    }

    /// Uluslararası Gotik Gotik'le birleşik; D'de olmayan akımların sayfası yok (eski akım sayfası)
    func testSayfaBulma() throws {
        let (d, _) = try hazirla()
        XCTAssertEqual(d.sayfa("Uluslararası Gotik")?.akim, "Gotik")
        XCTAssertEqual(d.sayfa("Gotik")?.sira, 2)
        for a in ["Antik Yunan ve Roma", "Romanesk", "Kübizm", "Dada", "Sürrealizm"] { XCTAssertNil(d.sayfa(a), a) }
        let ilk = try XCTUnwrap(d.donemler.first), son = try XCTUnwrap(d.donemler.last)
        XCTAssertEqual(d.sonraki(ilk)?.sayfa.akim, "Erken Rönesans")
        XCTAssertEqual(d.sonraki(ilk)?.basaDon, false)
        XCTAssertEqual(d.sonraki(son)?.sayfa.akim, "Gotik")
        XCTAssertEqual(d.sonraki(son)?.basaDon, true)
    }

    /// `wall()`: ilk üç kemerde kısa ad (ikiden fazla sanatçı varsa)
    func testDuvarDuzeni() throws {
        let (d, _) = try hazirla()
        for s in d.donemler {
            XCTAssertEqual(DonemDuzeni.kemerdekiler(s).count, min(3, s.sanatcilar.count))
            XCTAssertEqual(DonemDuzeni.kemerdekiler(s).count + DonemDuzeni.digerleri(s).count, s.sanatcilar.count)
            for i in s.sanatcilar.indices {
                let beklenen = i < 3 && s.sanatcilar.count > 2 ? s.sanatcilar[i].kisa : s.sanatcilar[i].ad
                XCTAssertEqual(DonemDuzeni.imza(s, i), beklenen)
            }
            XCTAssertGreaterThan(DonemDuzeni.kapakYuksekligi(s), 200)
            XCTAssertEqual(DonemDuzeni.baslikBoyu(s, genislik: 390), s.gorunus.baslik?.boy ?? 0, accuracy: 0.01, s.akim)
        }
        XCTAssertEqual(DonemDuzeni.basHarfler("Jan van Eyck"), "Jv")
        XCTAssertEqual(DonemDuzeni.basHarfler("Giotto"), "G")
    }

    /// Süslerin SVG metni `SVGCizim` ile okunur; şekil sayıları prototiptekiyle aynı
    func testCizimler() throws {
        let (d, _) = try hazirla()
        let k = d.sekiller
        XCTAssertEqual(k.motifler.count, 6)
        XCTAssertEqual(k.susler.count, 9)
        XCTAssertEqual(Set(k.filigranlar.keys), ["kemer", "dalga", "yaprak", "cerceve"])
        for s in d.donemler {
            let m = try XCTUnwrap(SVGCizim(DonemCizimleri.motif(s, k)), s.akim)
            XCTAssertEqual(m.parcalar.count, s.sekil.motif.adet, s.akim)
            XCTAssertEqual(m.kutu.en, 92)
            let g = try XCTUnwrap(SVGCizim(DonemCizimleri.gravur(s)), s.akim)
            XCTAssertEqual(g.parcalar.count, s.sekil.gravur.adet, s.akim)
            let u = try XCTUnwrap(SVGCizim(DonemCizimleri.sus(s, k)), s.akim)
            XCTAssertEqual(u.parcalar.count, 15, s.akim)
            XCTAssertEqual(u.kutu.en, 320)
            let f = try XCTUnwrap(SVGCizim(DonemCizimleri.filigran(s, k)), s.akim)
            let beklenen = s.sira == 25 ? 13 : s.sekil.filigran == "dalga" ? 3 : 2
            XCTAssertEqual(f.parcalar.count, s.sekil.filigran == "kemer" ? 1 : beklenen, s.akim)
            XCTAssertTrue(["elips", "perde", "kose"].contains(s.sekil.maske), s.akim)
            XCTAssertTrue(["hale", "su", "yaprak", "toz"].contains(s.sekil.toz), s.akim)
            XCTAssertTrue(["rozet", "motif"].contains(s.sekil.madalyon), s.akim)
        }
        XCTAssertEqual(SVGCizim(DonemCizimleri.rozet)?.parcalar.count, 16)
        // Gotik süsü: 7 + 7 aynalı birim ve orta baklava; aynalı yarı sağ kenardan başlar
        let gotik = try XCTUnwrap(d.sayfa("Gotik"))
        let u = try XCTUnwrap(SVGCizim(DonemCizimleri.sus(gotik, k)))
        guard case .tasi(let p) = u.parcalar[7].komutlar.first else { return XCTFail("aynalı süs") }
        XCTAssertEqual(p.x, 320, accuracy: 0.001)
    }

    static func sanatci(_ id: String, _ ad: String, _ akim: String) throws -> Sanatci {
        let d = try JSONSerialization.data(withJSONObject: ["id": id, "ad": ad, "akim": akim])
        return Sanatci(json: try JSONDeger.coz(d))
    }

    /// Paketten sonra kataloğa eklenen sanatçı (Doré, sanat-atlasi #322) dönem sayfasının sonunda; paketteki sıra aynı
    func testKatalogaSonradanEklenenSanatci() throws {
        let (d, _) = try hazirla()
        let romantizm = try XCTUnwrap(d.sayfa("Romantizm"))
        let paket = romantizm.sanatcilar
        let dore = try Self.sanatci("gustave-dore", "Gustave Doré", "Romantizm")
        let baska = try Self.sanatci("x", "X Y", "Barok")
        let katalog = try paket.map { try Self.sanatci($0.id, $0.ad, "Romantizm") } + [dore, baska]
        let s = romantizm.katalogla(katalog)
        XCTAssertEqual(s.sanatcilar.count, paket.count + 1)
        XCTAssertEqual(Array(s.sanatcilar.prefix(paket.count)), paket)
        XCTAssertEqual(s.sanatcilar.last?.id, "gustave-dore")
        XCTAssertEqual(s.sanatcilar.last?.kisa, "Doré")
        // Eklenecek sanatçı yoksa sayfa aynı
        XCTAssertEqual(romantizm.katalogla([baska]).sanatcilar, paket)
    }
}
