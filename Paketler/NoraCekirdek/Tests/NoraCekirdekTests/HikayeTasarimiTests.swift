import XCTest
@testable import NoraCekirdek

/// Z8 · Hikâyeler yeni tasarımı: motifler paketin SVG'leriyle (Motifler/*.svg, Hikayeler.js `motif(i)`), küçük kurallar
/// paketin Hikayeler.js / Hikayeler.css'iyle karşılaştırılır.
final class HikayeTasarimiTests: XCTestCase {
    private func yakin(_ a: Nokta, _ x: Double, _ y: Double, _ fark: Double = 0.001, file: StaticString = #filePath,
                       line: UInt = #line) {
        XCTAssertEqual(a.x, x, accuracy: fark, file: file, line: line)
        XCTAssertEqual(a.y, y, accuracy: fark, file: file, line: line)
    }

    func testVermeerPaketinSVGsiyle() {
        let m = HikayeMotifi.ciz(.inci)
        // 15 kaburga + kabuğun ağzı + iki kıvrım
        XCTAssertEqual(m.cizgiler.count, 17)
        XCTAssertEqual(m.dolgular.count, 3)
        // Kabuğun incisi (translate(155 125) rotate(19) içinde 0,-16) ve 25 incilik dizi
        XCTAssertEqual(m.inciler.count, 26)
        yakin(m.inciler[0].merkez, 155 + 16 * sin(19 * .pi / 180), 125 - 16 * cos(19 * .pi / 180))
        XCTAssertEqual(m.inciler[0].yaricap, 12)
        // Vermeer.svg: <circle cx="242" cy="83" r="2.1"/>, <circle cx="238.00643807870372" cy="98.16782407407409"
        // r="2.3609207981806026"/>, son: cx="28" cy="210"
        yakin(m.inciler[1].merkez, 242, 83)
        yakin(m.inciler[2].merkez, 238.00643807870372, 98.16782407407409)
        XCTAssertEqual(m.inciler[2].yaricap, 2.3609207981806026, accuracy: 1e-9)
        yakin(m.inciler[25].merkez, 28, 210)
        // İlk kaburga kabuğun dibinden başlar
        guard case .git(let p) = m.cizgiler[0].komutlar.first else { return XCTFail("git yok") }
        yakin(p, 155, 125)
    }

    func testVanGoghPaketinSVGsiyle() {
        let m = HikayeMotifi.ciz(.yildiz)
        XCTAssertEqual(m.cizgiler.count, 13 + 6)
        XCTAssertEqual(m.dolgular.count, 6)
        // VanGogh.svg: stroke-dasharray="4 4 15 3", "5 4 15 3" … (4 + j % 5); halkalar "6 3"
        XCTAssertEqual(m.cizgiler[0].kesik, [4, 4, 15, 3])
        XCTAssertEqual(m.cizgiler[6].kesik, [5, 4, 15, 3])
        XCTAssertEqual(m.cizgiler[13].kesik, [6, 3])
        guard case .git(let p) = m.cizgiler[1].komutlar.first else { return XCTFail("git yok") }
        yakin(p, -8, 159)
    }

    func testRembrandtPaketinSVGsiyle() {
        let m = HikayeMotifi.ciz(.gravur)
        XCTAssertEqual(m.cizgiler.count, 1 + 16 + 9)
        XCTAssertEqual(m.dolgular.count, 2)
        XCTAssertTrue(m.inciler.isEmpty)
        // Rembrandt.svg: <g transform="translate(49 163) rotate(-48)"><path d="M0 0 …
        guard case .git(let p) = m.cizgiler[1].komutlar.first else { return XCTFail("git yok") }
        yakin(p, 49, 163)
    }

    func testYildizOlcegi() {
        // star(83,69,8): translate(83 69) scale(0.8); "M0 -12" → (83, 59.4)
        guard case .git(let p) = HikayeMotifi.yildiz(83, 69, 8).first else { return XCTFail("git yok") }
        yakin(p, 83, 59.4)
    }

    func testDonusumSirasi() {
        // translate(10 0) rotate(90): (1, 0) → önce döner (0, 1), sonra kayar (10, 1)
        let d = MotifDonusumu.oteleme(10, 0).ile(.dondurme(90))
        yakin(d.uygula(Nokta(1, 0)), 10, 1)
    }

    func testButunMotiflerCizilir() {
        for t in MotifTuru.allCases {
            let m = HikayeMotifi.ciz(t)
            XCTAssertFalse(m.cizgiler.isEmpty, "\(t)")
            XCTAssertFalse(m.dolgular.isEmpty, "\(t)")
            // Her çizginin bir başlangıcı var ve koordinatlar sayı
            for c in m.cizgiler {
                guard case .git = c.komutlar.first else { return XCTFail("\(t): git yok") }
                for k in c.komutlar {
                    if case .egri(let a, let b, let e) = k {
                        XCTAssertTrue([a.x, a.y, b.x, b.y, e.x, e.y].allSatisfy(\.isFinite), "\(t)")
                    }
                }
            }
        }
    }

    func testMotifSecimi() {
        XCTAssertEqual(HikayeMotifi.tur(sanatci: "johannes-vermeer", donem: "barok"), .inci)
        XCTAssertEqual(HikayeMotifi.tur(sanatci: "vincent-van-gogh", donem: nil), .yildiz)
        XCTAssertEqual(HikayeMotifi.tur(sanatci: "rembrandt-van-rijn", donem: "barok2"), .gravur)
        XCTAssertEqual(HikayeMotifi.tur(sanatci: "giotto", donem: "ortacag"), .kemer)
        XCTAssertEqual(HikayeMotifi.tur(sanatci: "leonardo-da-vinci", donem: "ronesans"), .defne)
        XCTAssertEqual(HikayeMotifi.tur(sanatci: "caravaggio", donem: "barok"), .gravur)
        XCTAssertEqual(HikayeMotifi.tur(sanatci: "fragonard", donem: "aydinlanma"), .kurdele)
        XCTAssertEqual(HikayeMotifi.tur(sanatci: "turner", donem: "romantik"), .dalga)
        XCTAssertEqual(HikayeMotifi.tur(sanatci: "claude-monet", donem: "empresyonizm"), .isik)
        XCTAssertEqual(HikayeMotifi.tur(sanatci: "paul-gauguin", donem: "postempresyonizm"), .yildiz)
        XCTAssertEqual(HikayeMotifi.tur(sanatci: "bilinmez", donem: nil), .gravur)
        XCTAssertTrue(HikayeMotifi.paketRengiVar("vincent-van-gogh"))
        XCTAssertFalse(HikayeMotifi.paketRengiVar("claude-monet"))
    }

    func testPaketRenkleri() {
        // Hikayeler.js show(i): --wash ['#81a6b774','#d5ac4778','#bc6c4270'], --tone ['#345669','#875b13','#7c401d']
        XCTAssertEqual(HikayeMotifi.renkler(.inci), MotifRenkleri(hale: RGBA(css: "#81a6b774")!, ton: RGBA(css: "#345669")!))
        XCTAssertEqual(HikayeMotifi.renkler(.yildiz).ton, RGBA(css: "#875b13")!)
        XCTAssertEqual(HikayeMotifi.renkler(.gravur).hale, RGBA(css: "#bc6c4270")!)
        let t = HikayeMotifi.renkler(tablo: RGBA(0.8, 0.4, 0.2))
        XCTAssertEqual(t.hale.a, 0.44, accuracy: 1e-9)
        XCTAssertEqual(t.ton.r, 0.4, accuracy: 1e-9)
    }

    func testBaslik() {
        let b = HikayeTasarimi.basligiBol("Gürültülü Bir Evde Kurulan Sessizlik")
        XCTAssertEqual(b.on, "Gürültülü Bir Evde Kurulan ")
        XCTAssertEqual(b.son, "Sessizlik")
        XCTAssertEqual(HikayeTasarimi.basligiBol("Düellolar").on, "")
        XCTAssertEqual(HikayeTasarimi.basligiBol("Düellolar").son, "Düellolar")
        XCTAssertEqual(HikayeTasarimi.basligiBol(" Gölgeyi Yontan Adam ").son, "Adam")
    }

    func testOlculer() {
        // clamp(430px, 62dvh, 690px)
        XCTAssertEqual(HikayeTasarimi.kapakYuksekligi(ekran: 667), 430)
        XCTAssertEqual(HikayeTasarimi.kapakYuksekligi(ekran: 852), 852 * 0.62, accuracy: 1e-9)
        XCTAssertEqual(HikayeTasarimi.kapakYuksekligi(ekran: 1366), 690)
        // min(39vw, 184px), clamp(18px, 6vw, 32px)
        XCTAssertEqual(HikayeTasarimi.kitapGenisligi(ekran: 375), 375 * 0.39, accuracy: 1e-9)
        XCTAssertEqual(HikayeTasarimi.kitapGenisligi(ekran: 1024), 184)
        XCTAssertEqual(HikayeTasarimi.kenarPayi(ekran: 393), 393 * 0.06, accuracy: 1e-9)
        XCTAssertEqual(HikayeTasarimi.kenarPayi(ekran: 280), 18)
        XCTAssertEqual(HikayeTasarimi.olcekli(393, enAz: 34, vw: 10.5, enCok: 51), 41.265, accuracy: 1e-9)
    }

    func testYaziBoyu() {
        // resizeText: size === 24 ? 18 : size + 2
        XCTAssertEqual(HikayeTasarimi.sonrakiYaziBoyu(20), 22)
        XCTAssertEqual(HikayeTasarimi.sonrakiYaziBoyu(22), 24)
        XCTAssertEqual(HikayeTasarimi.sonrakiYaziBoyu(24), 18)
        XCTAssertEqual(HikayeTasarimi.sonrakiYaziBoyu(18), 20)
    }

    func testIlerleme() {
        XCTAssertEqual(HikayeTasarimi.ilerleme(kayma: 0, icerik: 2000, gorunen: 800), 0)
        XCTAssertEqual(HikayeTasarimi.ilerleme(kayma: 600, icerik: 2000, gorunen: 800), 0.5, accuracy: 1e-9)
        XCTAssertEqual(HikayeTasarimi.ilerleme(kayma: 5000, icerik: 2000, gorunen: 800), 1)
        XCTAssertEqual(HikayeTasarimi.ilerleme(kayma: -40, icerik: 2000, gorunen: 800), 0)
        XCTAssertEqual(HikayeTasarimi.ilerleme(kayma: 10, icerik: 500, gorunen: 800), 0)
    }

    private func ad(_ s: String, _ ust: String, _ alt: String, line: UInt = #line) {
        let a = HikayeTasarimi.kitapAdi(s)
        XCTAssertEqual(a.ust, ust, line: line)
        XCTAssertEqual(a.alt, alt, line: line)
    }

    func testKitapAdi() {
        ad("Vincent van Gogh", "Vincent", "van Gogh")
        ad("Rembrandt van Rijn", "Rembrandt", "van Rijn")
        ad("Johannes Vermeer", "Johannes", "Vermeer")
        ad("Leonardo da Vinci", "Leonardo", "da Vinci")
        ad("Caravaggio", "", "Caravaggio")
        ad("Pierre-Auguste Renoir", "Pierre-Auguste", "Renoir")
    }

    func testParagrafBasi() {
        XCTAssertEqual(HikayeTasarimi.paragrafBasi("1675 yılının Aralık ayında"), .rakam("1675", kalan: " yılının Aralık ayında"))
        XCTAssertEqual(HikayeTasarimi.paragrafBasi("Delft'te"), .harf("D", kalan: "elft'te"))
        XCTAssertEqual(HikayeTasarimi.paragrafBasi("“Işık” dedi"), .harf("“I", kalan: "şık” dedi"))
        XCTAssertEqual(HikayeTasarimi.paragrafBasi(""), .yok)
    }

    func testKagit() {
        XCTAssertFalse(HikayeTasarimi.kagit(gece: false).koyu)
        XCTAssertTrue(HikayeTasarimi.kagit(gece: true).koyu)
        XCTAssertEqual(HikayeTasarimi.kagit(gece: false).zemin, RGBA(css: "#f6efe2")!)
        XCTAssertEqual(HikayeTasarimi.kagit(gece: true).zemin, RGBA(css: "#231e1a")!)
    }
}
