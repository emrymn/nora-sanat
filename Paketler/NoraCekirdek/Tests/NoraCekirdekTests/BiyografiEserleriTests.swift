import Foundation
import XCTest
@testable import NoraCekirdek

/// Z15 · Biyografi eserleri (Atlas toplu metin paketi, 03-Biyografiler). Anahtarlar gerçek `biyografiler.json`'un
/// `eserler` alanından (Duccio: Q136752841; Angelica Kauffman: "sanatçı|özgün başlık").
final class BiyografiEserleriTests: XCTestCase {
    private func eser(_ baslik: String, qid: String?) -> Eser {
        Eser(anahtar: qid.map { "q:\($0)" } ?? "a:\(baslik)", kaynak: "wd", kaynaklar: ["wd"], baslik: baslik, tarih: "",
             yil: nil, muze: "", kursKonu: nil, qid: qid, gorseller: [Gorsel(k: "commons", d: "x.jpg")], pekistirme: true, sl: 0)
    }

    func testOkuma() throws {
        let j = try JSONDeger.coz(Data("""
        {"sanatcilar": {"duccio-di-buoninsegna": {"metin": "Bir.\\n\\nİki.", "dil": "tr",
          "kaynak": {"ad": "Sanat Atlası metni (2026-12, kaynak denetimi bekliyor)"}, "eserler": ["Q136752841"]}}}
        """.utf8))
        let b = try XCTUnwrap(Biyografi.oku(j)["duccio-di-buoninsegna"])
        XCTAssertEqual(b.paragraflar, ["Bir.", "İki."])
        XCTAssertEqual(b.eserler, ["Q136752841"])
        XCTAssertNil(b.kaynakUrl)
        XCTAssertFalse(b.kaynakAd.isEmpty)
    }

    func testAnahtarSirasiVeEslesme() {
        let a = eser("Maestà (Arka Yüz)", qid: "Q136752841")
        let b = eser("Cornelia, Mother of the Gracchi (slaytta: Cornelia Pointing to Her Children as Her Treasures)", qid: nil)
        let c = eser("Başka", qid: "Q1")
        let l = Biyografi.eserleriBul(
            ["angelica-kauffman|Cornelia, Mother of the Gracchi (slaytta: Cornelia Pointing to Her Children as Her Treasures)",
             "Q136752841", "Q136752841", "Q999", "baska-sanatci|Başka"],
            sanatci: "angelica-kauffman", eserler: [c, a, b])
        XCTAssertEqual(l.map(\.anahtar), [b.anahtar, a.anahtar])
    }
}
