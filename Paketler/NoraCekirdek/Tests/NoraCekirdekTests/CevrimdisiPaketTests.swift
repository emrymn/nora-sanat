import XCTest
@testable import NoraCekirdek

/// Nora-Inceleme 06: çevrimdışı paketler
final class CevrimdisiPaketTests: XCTestCase {
    static let katalog: SiteKatalogu? = {
        var d: [String: Data] = [:]
        for f in SiteVerisi.katalogDosyalari { d[f] = try? SiteVerisiTests.dosya(f) }
        return try? SiteKatalogu(dosyalar: d)
    }()

    func k() throws -> SiteKatalogu { try XCTUnwrap(Self.katalog, "katalog okunamadı") }

    /// Görseli olan iki farklı akım
    func ikiAkim(_ k: SiteKatalogu) throws -> (String, String) {
        let dolu = k.akimlar.map(\.ad).filter {
            !(k.gosterilenGorseller(paketler: [.donem($0)], koleksiyon: []) ?? []).isEmpty
        }
        XCTAssertGreaterThanOrEqual(dolu.count, 2)
        return (dolu[0], dolu[1])
    }

    func testTumArsivEskiListeyleAyni() throws {
        let k = try k()
        XCTAssertEqual(CevrimdisiListe(katalog: k, paketler: [.hepsi], koleksiyon: []), CevrimdisiListe(katalog: k))
    }

    func testDonemPaketiArsivinAltKumesi() throws {
        let k = try k()
        let (a, _) = try ikiAkim(k)
        let hepsi = Set(CevrimdisiListe(katalog: k).telefonAdresleri)
        let d = CevrimdisiListe(katalog: k, paketler: [.donem(a)], koleksiyon: [])
        XCTAssertTrue(d.suzuldu)
        XCTAssertFalse(d.telefonAdresleri.isEmpty)
        XCTAssertLessThan(d.telefonAdresleri.count, hepsi.count)
        XCTAssertTrue(Set(d.telefonAdresleri).isSubset(of: hepsi))
    }

    func testBirlesimdeOrtakBirKez() throws {
        let k = try k()
        let (a, b) = try ikiAkim(k)
        let la = CevrimdisiListe(katalog: k, paketler: [.donem(a)], koleksiyon: [])
        let lb = CevrimdisiListe(katalog: k, paketler: [.donem(b)], koleksiyon: [])
        let ikisi = CevrimdisiListe(katalog: k, paketler: [.donem(a), .donem(b)], koleksiyon: [])
        XCTAssertEqual(ikisi.telefonAdresleri.count, Set(ikisi.telefonAdresleri).count, "tekrar yok")
        XCTAssertEqual(Set(ikisi.telefonAdresleri), Set(la.telefonAdresleri).union(lb.telefonAdresleri))
        // b eklenince gereken ek alan, a'da zaten olanları saymaz
        XCTAssertEqual(lb.ekBayt(mevcut: lb), 0)
        XCTAssertLessThanOrEqual(lb.ekBayt(mevcut: la), lb.toplamBayt)
    }

    func testKoleksiyonPaketi() throws {
        let k = try k()
        let gosterilen = Set(try XCTUnwrap(k.gosterilenGorseller()))
        let eser = try XCTUnwrap(k.sanatcilar.lazy.flatMap { k.eserler($0.id) }
            .first { $0.gorseller.contains { gosterilen.contains($0.yerelAnahtar) } })
        let l = CevrimdisiListe(katalog: k, paketler: [.koleksiyon], koleksiyon: [eser.anahtar])
        XCTAssertFalse(l.telefonAdresleri.isEmpty)
        XCTAssertTrue(CevrimdisiListe(katalog: k, paketler: [.koleksiyon], koleksiyon: []).telefonAdresleri.isEmpty)
    }

    func testBosPaketListesi() throws {
        let l = CevrimdisiListe(katalog: try k(), paketler: [], koleksiyon: [])
        XCTAssertTrue(l.telefonAdresleri.isEmpty)
        XCTAssertTrue(l.suzuldu)
    }

    func testEkleCikar() {
        var l = CevrimdisiPaketleri.ekle(.donem("Barok"), [])
        l = CevrimdisiPaketleri.ekle(.koleksiyon, l)
        l = CevrimdisiPaketleri.ekle(.donem("Barok"), l)
        XCTAssertEqual(l, [.koleksiyon, .donem("Barok")])
        XCTAssertEqual(CevrimdisiPaketleri.ekle(.hepsi, l), [.hepsi])
        XCTAssertEqual(CevrimdisiPaketleri.ekle(.koleksiyon, [.hepsi]), [.hepsi])
        XCTAssertEqual(CevrimdisiPaketleri.cikar(.koleksiyon, l), [.donem("Barok")])
    }

    /// Bir paket silinince öbür paketin ortak görseli kalır
    func testPaketSilinceOrtakKalir() throws {
        let kl = FileManager.default.temporaryDirectory.appendingPathComponent("paket-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: kl) }
        let depo = CevrimdisiDepo(klasor: kl)
        let adres = { (i: Int) in "https://x/d/\(String(format: "%016x", i)).jpg" }
        let a = (0..<30).map(adres), b = (20..<40).map(adres)   // 20–29 ortak
        for u in Set(a + b) { try depo.yaz(Data([1]), adres: u) }
        XCTAssertEqual(depo.adlar().count, 40)
        // a silindi: kalan paket b
        XCTAssertEqual(depo.yalnizBunlariTut(b), 20)
        XCTAssertTrue(b.allSatisfy(depo.varMi))
        XCTAssertFalse(depo.varMi(adres(0)))
    }
}
