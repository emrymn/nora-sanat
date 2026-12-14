import XCTest
@testable import NoraCekirdek

/// Z14a: Başyapıtlar sergisi (Basyapitlar-Claude.zip, Kaynak.html)
final class BasyapitSergisiTests: XCTestCase {
    private func b(_ a: String, _ s: String = "x", _ baslik: String = "Ad", tarih: String = "") -> Basyapit {
        Basyapit(anahtar: a, sanatci: s, baslik: baslik, tarih: tarih, bolumler: [])
    }

    func testVeriEksiksizVeTekrarsiz() {
        let a = BasyapitSergisi.anahtarlar
        XCTAssertEqual(a.count, 264)
        XCTAssertEqual(Set(a).count, 264)
        XCTAssertEqual(BasyapitSergisi.bolumler.count, 42)
        XCTAssertEqual(BasyapitSergisi.kurulu.count, 11)
        // `lead`: kurulu 17 eser + bölümlerin eserleri = bütün liste, her eser bir kez
        XCTAssertEqual(BasyapitSergisi.duzenSirasi.count, 264)
        XCTAssertEqual(Set(BasyapitSergisi.duzenSirasi), Set(a))
        XCTAssertEqual(BasyapitSergisi.oneCikanAnahtarlari, ["Q1212937", "Q252485", "Q45585", "Q1065493", "Q186953"])
        XCTAssertEqual(BasyapitSergisi.kurulu[0].eserler, ["Q12418", "Q185372"])   // Mona Lisa, İnci Küpeli Kız
        XCTAssertEqual(BasyapitSergisi.bolumler[0].baslik, "Dalgadan doğan")
        XCTAssertEqual(BasyapitSergisi.bolumler[41].baslik, "Son sahne")
        XCTAssertEqual(BasyapitSergisi.bolumler[1].motif, .yildiz)
    }

    func testSiraYeniEserleriSondaTutar() {
        let l = [b("yeni-1"), b("q:Q185372"), b("Q12418"), b("yeni-2")]
        XCTAssertEqual(BasyapitSergisi.sira(l).map(\.anahtar), ["Q12418", "q:Q185372", "yeni-1", "yeni-2"])
    }

    func testTamDuzen() {
        let l = BasyapitSergisi.anahtarlar.map { b($0) }
        let d = BasyapitSergisi.duzen(BasyapitSergisi.sira(l), suzulmus: false, oran: { _ in 0.8 })
        XCTAssertEqual(d.count, 11 + 42)
        XCTAssertEqual(d.prefix(11).map(\.id), ["intro", "wide", "night", "print", "wood", "sun", "mirror", "bridge", "dance", "gold", "arch"])
        XCTAssertEqual(d[11].id, "ch0")
        XCTAssertEqual(d.last?.id, "ch41")
        let hepsi = d.flatMap(\.anahtarlar)
        XCTAssertEqual(hepsi.count, 264)
        XCTAssertEqual(Set(hepsi).count, 264)
    }

    func testKatalogDegisinceEserKaybolmaz() {
        // Sergide olmayan yeni eser sonda; sergideki bir eser eksikse bölüm kalanlarla kurulur
        var l = BasyapitSergisi.anahtarlar.filter { $0 != "Q185372" }.map { b($0) }
        l.insert(b("Q999"), at: 5)
        let d = BasyapitSergisi.duzen(BasyapitSergisi.sira(l), suzulmus: false, oran: { _ in 0.8 })
        let hepsi = d.flatMap(\.anahtarlar)
        XCTAssertEqual(hepsi.count, 264)
        XCTAssertEqual(hepsi.last, "Q999")
        XCTAssertEqual(d[0].anahtarlar, ["Q12418"])
        XCTAssertEqual(d.last?.id.hasPrefix("k-"), true)
    }

    func testBolumSatirlari() {
        let o: [String: Double] = ["a": 0.7, "b": 0.8, "c": 0.9, "d": 1.7, "e": 1.0, "f": 0.75]
        let r = { (k: String) in o[k] ?? 1 }
        // İlk satırda tek sayıda eser: tekil (dar ve adı kısa: aside); sonra çiftler (i + row tekse intro)
        let s = BasyapitSergisi.bolumSatirlari(0, ["a", "b", "c"], oran: r, ad: { _ in "Kısa" })
        XCTAssertEqual(s.map(\.stil), [.aside, .intro])
        XCTAssertEqual(s.map(\.eserler), [["a"], ["b", "c"]])
        // Çok geniş eser tek başına (wide); son kalan solo
        let t = BasyapitSergisi.bolumSatirlari(1, ["d", "a", "b", "e"], oran: r)
        XCTAssertEqual(t.map(\.stil), [.wide, .duo, .solo])
        XCTAssertEqual(t.map(\.eserler), [["d"], ["a", "b"], ["e"]])
        // Adı uzun dar eser aside değil solo
        XCTAssertEqual(BasyapitSergisi.bolumSatirlari(0, ["a"], oran: r, ad: { _ in String(repeating: "x", count: 30) }).map(\.stil), [.solo])
        // Yanındaki çok genişse (> 1.65) tekil
        let u = BasyapitSergisi.bolumSatirlari(0, ["a", "b", "f", "d"], oran: r)
        XCTAssertEqual(u.map(\.eserler), [["a", "b"], ["f"], ["d"]])
        XCTAssertEqual(u.map(\.stil), [.duo, .aside, .wide])
    }

    func testKuyruk() {
        let o: [String: Double] = ["g": 1.9]
        let r = { (k: String) in o[k] ?? 0.8 }
        let s = BasyapitSergisi.kuyruk(["1", "2", "3", "4", "5", "6", "g", "7", "8", "9"], oran: r)
        XCTAssertEqual(s.map(\.eserler), [["1", "2"], ["3", "4"], ["5", "6"], ["g"], ["7", "8"], ["9"]])
        XCTAssertEqual(s.map(\.stil), [.intro, .duo, .nightAlt2, .wide, .duo, .solo])
    }

    func testSecmeVeSiralama() {
        let l = [b("1", "gogh", "Yıldızlı Gece", tarih: "1889"), b("2", "munch", "Çığlık", tarih: "1893"),
                 b("3", "leo", "Son Akşam Yemeği", tarih: "1495–1498"), b("4", "x", "Adsız", tarih: "y. 1500")]
        let ad = ["gogh": "Vincent van Gogh", "munch": "Edvard Munch", "leo": "Leonardo da Vinci", "x": "Anonim"]
        let akim = ["gogh": "Post-Empresyonizm", "munch": "Ekspresyonizm", "leo": "Yüksek Rönesans", "x": "Gotik"]
        func sec(_ s: SergiSuzgeci, kayitli: Set<String> = []) -> [String] {
            BasyapitSergisi.sec(l, s, akim: { akim[$0.sanatci] ?? "" }, sanatci: { ad[$0.sanatci] ?? "" },
                                kayitli: { kayitli.contains($0.anahtar) }).map(\.anahtar)
        }
        XCTAssertEqual(sec(SergiSuzgeci()), ["1", "2", "3", "4"])
        XCTAssertEqual(sec(SergiSuzgeci(sorgu: " CIGLIK ")), ["2"])
        XCTAssertEqual(sec(SergiSuzgeci(sorgu: "1889")), ["1"])
        XCTAssertEqual(sec(SergiSuzgeci(sorgu: "vinci")), ["3"])
        XCTAssertEqual(sec(SergiSuzgeci(akim: "Ekspresyonizm")), ["2"])
        XCTAssertEqual(sec(SergiSuzgeci(siralama: .yil)), ["3", "1", "2", "4"])
        XCTAssertEqual(sec(SergiSuzgeci(siralama: .sanatci)), ["4", "2", "3", "1"])
        XCTAssertEqual(sec(SergiSuzgeci(yalnizKayitli: true), kayitli: ["3"]), ["3"])
        XCTAssertFalse(SergiSuzgeci().suzulmus)
        XCTAssertFalse(SergiSuzgeci(sorgu: "  ").suzulmus)
        XCTAssertTrue(SergiSuzgeci(siralama: .yil).suzulmus)
        XCTAssertEqual(SergiSuzgeci().baslik, "Tüm eserler")
        XCTAssertEqual(SergiSuzgeci(akim: "Gotik").baslik, "Sonuçlar")
        XCTAssertEqual(SergiSuzgeci(sorgu: "a", yalnizKayitli: true).baslik, "Kaydedilenler")
        XCTAssertEqual(BasyapitSergisi.akimlar(l) { akim[$0.sanatci] ?? "" },
                       ["Ekspresyonizm", "Gotik", "Post-Empresyonizm", "Yüksek Rönesans"])
    }

    func testYil() {
        XCTAssertEqual(BasyapitSergisi.yil("1495–1498"), 1495)
        XCTAssertEqual(BasyapitSergisi.yil(" 1533"), 1533)
        XCTAssertEqual(BasyapitSergisi.yil("y. 1500"), 3000)
        XCTAssertEqual(BasyapitSergisi.yil(""), 3000)
        XCTAssertEqual(BasyapitSergisi.yil("0"), 3000)
    }

    func testAtlamaVeBaslik() {
        let l = BasyapitSergisi.anahtarlar.map { b($0) }
        let d = BasyapitSergisi.duzen(l, suzulmus: false, oran: { _ in 1 })
        XCTAssertEqual(BasyapitSergisi.hedefBlok("mirror", d), "mirror")
        XCTAssertEqual(BasyapitSergisi.hedefBlok("ch5", d), "ch5")
        XCTAssertEqual(BasyapitSergisi.hedefBlok("Q1362177", d), "ch1")   // Melencolia I → Saklı işaretler
        XCTAssertNil(BasyapitSergisi.hedefBlok("yok", d))
        XCTAssertEqual(BasyapitSergisi.kuruluAtlamalar.count, 10)
        XCTAssertEqual(BasyapitSergisi.kaydirma(dx: -60, dy: 10), 1)
        XCTAssertEqual(BasyapitSergisi.kaydirma(dx: 60, dy: 10), -1)
        XCTAssertEqual(BasyapitSergisi.kaydirma(dx: 40, dy: 0), 0)
        XCTAssertEqual(BasyapitSergisi.kaydirma(dx: 60, dy: 80), 0)
        XCTAssertEqual(BasyapitSergisi.adim(4, 1, adet: 5), 0)
        XCTAssertEqual(BasyapitSergisi.sayfa(0, 5), "01 / 05")
        XCTAssertEqual(BasyapitSergisi.baslikOrani("Elçiler"), 0.123)
        XCTAssertEqual(BasyapitSergisi.baslikOrani("Sis Denizi Üzerinde Gezgin"), 0.079)
        XCTAssertEqual(BasyapitSergisi.baslikYuksekligi(390), 432.9, accuracy: 0.01)
        XCTAssertEqual(BasyapitSergisi.baslikYuksekligi(300), 350)
        XCTAssertEqual(BasyapitSergisi.baslikYuksekligi(600), 535)
        let f = BasyapitSergisi.oneCikanlar(l) { [] }
        XCTAssertEqual(f.count, 5)
        XCTAssertEqual(BasyapitSergisi.oneCikanlar([b("z")]) { [b("z")] }.map(\.anahtar), ["z"])
    }

    func testMotifYollari() {
        for m in SergiMotifi.allCases { XCTAssertFalse(SVGYolu.komutlar(d: m.yol).isEmpty, m.rawValue) }
        XCTAssertEqual(SVGYolu.komutlar(d: SergiMotifi.gunes.yol).count, 64)
        XCTAssertTrue(SergiMotifi.yildiz.koyu)
        XCTAssertFalse(SergiMotifi.deniz.koyu)
    }
}
