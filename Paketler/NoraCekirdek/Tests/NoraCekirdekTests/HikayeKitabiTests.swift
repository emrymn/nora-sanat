import Foundation
import XCTest
@testable import NoraCekirdek

/// Z15 · Hikâye kitabı (Atlas toplu metin paketi). Örnek gerçek `data/hikaye_kitabi.json`'dan üç kayıt (Caravaggio,
/// Gauguin, "Kesilen Portre" dizi bölümü) ve eserleri. Beklenen sayılar paketin kuralının Python karşılığıyla
/// (başlıklı satır yeni bölüm, başlıksız satır devam, eser satırının metninden hemen sonra) aynı dosyadan alındı.
final class HikayeKitabiTests: XCTestCase {
    private func kitap() throws -> HikayeKitabiVerisi {
        let url = try XCTUnwrap(Bundle.module.url(forResource: "hikaye_kitabi", withExtension: "json",
                                                  subdirectory: "Ornekler/hikaye_kitabi"))
        return HikayeKitabiVerisi.coz(try Data(contentsOf: url))
    }

    private func eski(_ id: String, dizi: String? = nil) -> SanatciHikayesi {
        SanatciHikayesi(id: id, baslik: "Eski başlık", altBaslik: "Eski alt başlık", giris: ["Eski giriş."],
                        bolumler: [HikayeBolumu(baslik: "Eski", yillar: "", paragraflar: ["Eski uzun metin."], eserler: [])],
                        kapanis: ["Eski kapanış."],
                        baglantilar: [HikayeBaglantisi(sanatci: "Annibale Carracci", iliski: "rakip", id: "annibale-carracci")],
                        kelime: 3000, olusturma: "2026-11-26", dizi: dizi)
    }

    func testDosyaVeAnahtarlar() throws {
        let k = try kitap()
        XCTAssertEqual(Set(k.kayitlar.keys), ["caravaggio", "paul-gauguin", "dostluklar-manet-degas"])
        XCTAssertTrue(k.kayitlar["caravaggio"]!.sanatciMi)
        XCTAssertFalse(k.kayitlar["dostluklar-manet-degas"]!.sanatciMi)
        // Wikidata olmayan yardımcı anahtar aynen korunur
        let l = try XCTUnwrap(k.eserler["london"])
        XCTAssertFalse(l.qidMi)
        XCTAssertEqual(l.yil, "1601")
        XCTAssertTrue(k.eserler["Q2097931"]!.qidMi)
        XCTAssertEqual(k.eserler["Q2293936"]?.yil, "1595")  // sayı olarak yazılmış yıl
        XCTAssertNil(HikayeKitabiVerisi.coz(nil).kayitlar["caravaggio"])
        XCTAssertTrue(HikayeKitabiVerisi.coz(Data("<html>".utf8)).bosMu)
    }

    func testSurumlerAyriVeSiraKorunur() throws {
        let k = try kitap()
        func say(_ id: String, _ s: HikayeKitabiKaydi.Surum) throws -> (Int, Int, Int, Int?, Int) {
            let h = try XCTUnwrap(k.hikaye(eski(id), s))
            return (h.bolumler.count, h.paragraflar.count, h.bolumler.flatMap(\.eserler).count,
                    HikayeKitabiVerisi.donumBolumu(h), h.kelime)
        }
        XCTAssertTrue(try say("caravaggio", .uzun) == (7, 78, 23, 4, 2699))
        XCTAssertTrue(try say("caravaggio", .kisa) == (11, 30, 11, 6, 831))
        XCTAssertTrue(try say("paul-gauguin", .uzun) == (6, 57, 20, 5, 1888))
        XCTAssertTrue(try say("paul-gauguin", .kisa) == (2, 7, 5, 1, 202))
        XCTAssertTrue(try say("dostluklar-manet-degas", .uzun) == (4, 24, 9, nil, 825))
        XCTAssertTrue(try say("dostluklar-manet-degas", .kisa) == (1, 4, 3, nil, 98))
        // İki uzun sürüm yan yana yok: eski giriş, bölüm ve kapanış gitti
        let h = try XCTUnwrap(k.hikaye(eski("caravaggio"), .uzun))
        XCTAssertFalse(h.paragraflar.contains("Eski uzun metin."))
        XCTAssertFalse(h.paragraflar.contains("Eski giriş."))
        XCTAssertFalse(h.paragraflar.contains("Eski kapanış."))
        XCTAssertNil(k.hikaye(eski("rembrandt-van-rijn"), .uzun))
    }

    func testBaslikBaglantiVeKaynak() throws {
        let k = try kitap()
        let c = try XCTUnwrap(k.hikaye(eski("caravaggio"), .uzun))
        XCTAssertEqual(c.baslik, "Eski başlık")  // sanatçının paketteki adı başlık olmaz
        XCTAssertEqual(c.altBaslik, "1571–1610 · Roma, Napoli, Malta ve Sicilya")
        XCTAssertEqual(c.baglantilar.first?.id, "annibale-carracci")
        XCTAssertFalse(c.kaynaklar.isEmpty)
        XCTAssertTrue(c.kaynaklar.allSatisfy { $0.adres.hasPrefix("http") })
        XCTAssertEqual(c.bolumler[0].baslik, "Milano’da çocukluk, çıraklık ve Roma")
        XCTAssertEqual(c.bolumler[0].yillar, "1571–1595")
        XCTAssertEqual(c.bolumler[4].baslik, "28 Mayıs 1606, Campo Marzio")
        XCTAssertEqual(c.bolumler[4].yillar, "Dönüm noktası")
        let d = try XCTUnwrap(k.hikaye(eski("dostluklar-manet-degas", dizi: "dostluklar"), .uzun))
        XCTAssertEqual(d.baslik, "Kesilen Portre")
        XCTAssertEqual(d.dizi, "dostluklar")
    }

    /// Caravaggio'da 1601 Londra ve 1606 Milano Emmaus'ları ayrı eserler; her biri kendi satırının metninden hemen sonra
    func testEmmausResimleriYerinde() throws {
        let k = try kitap()
        let c = try XCTUnwrap(k.hikaye(eski("caravaggio"), .uzun))
        let ilk = try XCTUnwrap(c.bolumler[2].eserler.first { $0.kitap?.anahtar == "london" })
        XCTAssertEqual(c.bolumler[2].baslik, "Contarelli Şapeli ve Baglione davası")
        XCTAssertEqual(ilk.sonra, 7)
        XCTAssertEqual(ilk.qid, "")
        XCTAssertEqual(ilk.kimlik, "k:london")
        let ikinci = try XCTUnwrap(c.bolumler[5].eserler.first { $0.qid == "Q2097931" })
        XCTAssertEqual(c.bolumler[5].baslik, "Aynı sofraya beş yıl sonra")
        XCTAssertEqual(ikinci.sonra, 4)
        XCTAssertNotEqual(ilk.kitap?.url, ikinci.kitap?.url)
        // Bloklarda eser, kendi paragrafının hemen ardından
        let b = c.bloklar
        let i = try XCTUnwrap(b.firstIndex { if case .eser(2, _, let e) = $0 { return e.kimlik == "k:london" }; return false })
        guard case .paragraf(_, let onceki) = b[i - 1] else { return XCTFail("eserden önce paragraf olmalı") }
        XCTAssertEqual(onceki, c.bolumler[2].paragraflar[7])
        // Görseller sona toplanmaz: eser sayısı kadar eser bloğu, aralarında paragraflar
        XCTAssertEqual(b.filter { if case .eser = $0 { return true }; return false }.count, 23)
        guard case .paragraf = b.last else { return XCTFail("son blok paragraf") }
    }

    /// Kısa sürümün başındaki başlıksız satırlar başlıksız bölümde; ara başlık bloğu çıkmaz
    func testBaslikliOlmayanBas() throws {
        let k = try kitap()
        let d = try XCTUnwrap(k.hikaye(eski("dostluklar-manet-degas", dizi: "dostluklar"), .kisa))
        XCTAssertEqual(d.bolumler[0].baslik, "")
        XCTAssertFalse(d.bloklar.contains { if case .araBaslik = $0 { return true }; return false })
        guard case .paragraf = d.bloklar.first else { return XCTFail("ilk blok paragraf") }
    }

    func testDiziKatalogu() throws {
        let k = try kitap()
        let b = DiziBolumu(id: "dostluklar-manet-degas", dizi: "dostluklar", sira: 2, hikaye: eski("dostluklar-manet-degas"))
        let kat = DiziKatalogu(diziler: [Dizi(id: "dostluklar", ad: "Dostluklar", aciklama: "", bolumIds: [b.id])],
                               bolumler: [b.id: b])
        let y = k.dizi(kat, .uzun)
        XCTAssertEqual(y.bolumler[b.id]?.baslik, "Kesilen Portre")
        XCTAssertEqual(y.bolumler[b.id]?.sira, 2)
        XCTAssertEqual(y.bolumler[b.id]?.hikaye.bolumSirasi, 2)
        XCTAssertEqual(y.bolumler[b.id]?.hikaye.dizi, "dostluklar")
    }

    /// Eski hikâye verisinde (kitap yokken) blok kuralı değişmedi: i. eser i. paragraftan sonra
    func testEskiKuralDegismedi() {
        let e1 = HikayeEseri(qid: "Q1", bag: ""), e2 = HikayeEseri(qid: "Q2", bag: "")
        let h = SanatciHikayesi(id: "x", baslik: "B", altBaslik: "", giris: [],
                                bolumler: [HikayeBolumu(baslik: "Bir", yillar: "", paragraflar: ["a", "b"], eserler: [e1, e2])],
                                kapanis: [])
        XCTAssertEqual(h.bloklar, [.araBaslik(bolum: 0, baslik: "Bir", yillar: ""), .paragraf(no: 0, metin: "a"),
                                   .eser(bolum: 0, sira: 0, e1), .paragraf(no: 1, metin: "b"), .eser(bolum: 0, sira: 1, e2)])
    }

    /// Uzun sürüm doğrudan ara başlıkla başlar: başlığın altında ikinci bir kural (ve aradaki boşluk) olmaz.
    /// Kısa sürüm başlıksız satırlarla başlar: kural kalır.
    func testBasKurali() throws {
        let k = try kitap()
        let uzun = try XCTUnwrap(k.hikaye(eski("caravaggio"), .uzun))
        guard case .araBaslik = uzun.bloklar.first else { return XCTFail("uzun sürüm ara başlıkla başlar") }
        XCTAssertFalse(uzun.basKuraliGerekir)
        let kisa = try XCTUnwrap(k.hikaye(eski("dostluklar-manet-degas", dizi: "dostluklar"), .kisa))
        XCTAssertTrue(kisa.basKuraliGerekir)
        // Eski veride giriş paragrafı var: kural kalır
        XCTAssertTrue(eski("caravaggio").basKuraliGerekir)
    }
}
