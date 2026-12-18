// Z22c · Çalış'ın Gör · Öğren · Atölye verisi (Atlas-Claude-Dore 02-Calis: Calis.html, Ogren.html, db.json,
// designs.json, routes.json, Dersler.json, toolsByEra.json). Veri `calis_paketi.json`: Testler/calis/donustur.mjs ve
// hizala.py üretir; eserler sitenin katalog anahtarlarıyla, koordinatlar sitenin görsellerine göre (README orada).
// - Dönemlerin ortak anahtarı akımın adı: db.json'un 24 dönemi uygulamadaki ilk 24 dönemle aynı adlı ve aynı sırada.
//   Pakette olmayan dönemler (Kübizm, Dada, Sürrealizm, Savaş sonrası figürasyon) sitenin dersiyle sürer.
// - İlerleme aynı kayıtta (`ilerleme.dersler[akim]`, `CalisDersKurallari.adimIsle`): Gör → `gor`, Öğren → `ogren`,
//   Atölye üçüncü adımın (`ayirt`) yerini alır. Ders bitti, harita ve kilit kuralları değişmez.
import Foundation

public struct CalisPaketi: Decodable, Sendable {
    public let kaynak: String
    public let donemler: [CalisDonemi]

    public static let paket: CalisPaketi? = {
        guard let url = Bundle.module.url(forResource: "calis_paketi", withExtension: "json"),
              let d = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(CalisPaketi.self, from: d)
    }()

    public func donem(_ akim: String) -> CalisDonemi? { donemler.first { $0.akim == akim } }

    /// Dönemin paketi (paket yüklenemediyse ya da dönem pakette yoksa nil)
    public static func donem(_ akim: String) -> CalisDonemi? { paket?.donem(akim) }

    /// Adımın ekrandaki adı: paketteki dönemlerde üçüncü adım Atölye (`steps=['Gör','Öğren','Atölye']`)
    public static func adimAdi(_ a: DersAdimi, akim: String) -> String {
        a == .ayirt && donem(akim) != nil ? "Atölye" : a.ad
    }

    /// Açılıştaki dolu düğme (adım hiç açılmadıysa)
    public static func dugmeYazisi(_ a: DersAdimi) -> String {
        switch a {
        case .gor: return "Derse başla"
        case .ogren: return "Derslere geç"
        case .ayirt: return "Atölyeye gir"
        }
    }

    /// Adım sonundaki cümle (paketteki dönemlerde)
    public static func sonYazisi(_ a: DersAdimi, donem d: CalisDonemi) -> String {
        switch a {
        case .gor: return "\(d.gor.count) eserde \(d.gorAyrintiSayisi) ayrıntıya baktın."
        case .ogren: return "\(d.ogren.count) dersin hepsini okudun."
        case .ayirt: return "İki denemeyi bitirdin: \(d.atolye.denemeler.map(\.baslik).joined(separator: " ve "))."
        }
    }
}

public struct CalisDonemi: Decodable, Sendable, Identifiable {
    /// `designs[k]`: "düzen yazı zemin metin çizgi|…" ve `period()`'un kavis ve mercek tabloları
    public struct Gorunus: Decodable, Sendable, Hashable {
        /// hall (üç sütun), folio (ilki iki satır), wave (ilki iki sütun)
        public let duzen: String
        /// Prototipin başlık yazısı (gothic, almendra, cinzel, gloock, …): uygulamada kendi yazılarına karşılık
        public let yazi: String
        public let zemin: String
        public let metin: String
        public let cizgi: String
        /// Görsellerin kavisi (`curve`): kemer, kare, oval, egri, basik, dalgali
        public let kavis: String
        /// Gör simgesindeki mercek: [x %, y %, yakınlık]
        public let mercek: [Double]
    }

    public struct OgrenSanatcisi: Decodable, Sendable, Hashable {
        public let ad: String
        public let sid: String?
    }

    public var id: String { akim }
    public let sira: Int
    public let akim: String
    /// `era`: "12.–15. yüzyıl"
    public let tarih: String
    public let renk: String
    public let altin: String
    public let gorunus: Gorunus
    /// designs.json'daki üç alt yazı (prototipte üstüne yazılır; yedek)
    public let basliklar: [String]
    /// db.json `caption`: Gör, Öğren, Atölye
    public let aciklamalar: [String]
    /// db.json `learn` (Öğren simgesindeki yüz)
    public let ogrenSanatcisi: OgrenSanatcisi?
    public let gor: [GorDuragi]
    public let ogren: [OgrenDersi]
    public let atolye: Atolye

    public var gorAyrintiSayisi: Int { gor.reduce(0) { $0 + $1.noktalar.count } }
    /// `routeSummary(k)`: "5 eser · 25 ayrıntı"
    public var gorOzeti: String { "\(gor.count) eser · \(gorAyrintiSayisi) ayrıntı" }
    /// `syncStudy`: "3 ders"
    public var ogrenOzeti: String { "\(ogren.count) ders" }

    /// Gör'ün eserleri, sitenin yürüyüş kaydıyla aynı yapıda (kamera ve ekran ortak). Sitenin yürüyüşünde aynı görsel
    /// varsa en büyük kopyası (`buyuk`) da gelir.
    public func gorEserleri(yuruyus: JSONDeger?) -> [GorEseri] {
        let kayitlar = yuruyus?["eserler"] ?? yuruyus
        return gor.compactMap { d in
            guard let g = d.eser.gorsel, let sid = d.eser.sanatci else { return nil }
            let k = kayitlar?[sid]
            let buyuk = k?["gorsel"]?.metin == g ? k?["buyuk"]?.doluMetin : nil
            return GorEseri(sanatci: sid, eser: d.eser.ad, qid: nil, yil: d.yil, gorsel: g, buyuk: buyuk,
                            noktalar: d.noktalar, gorunenSanatci: d.eser.sanatciAdi, gorunenAd: d.eser.kisaAd,
                            kirpim: d.kirpim == [0, 0, 1, 1] ? nil : d.kirpim)
        }
    }
}

/// Gör'ün bir eseri (routes.json: [sanatçı, eser, yıl, noktalar] + Calis.html'deki kırpım)
public struct GorDuragi: Decodable, Sendable, Equatable {
    public let eser: DonemEseri
    public let yil: String
    /// Kameranın kaldığı bölge [x, y, en, boy] (0…1)
    public let kirpim: [Double]
    public let noktalar: [GorNoktasi]
}

/// Öğren'in bir dersi (Dersler.json; Ogren.html `units`)
public struct OgrenDersi: Decodable, Sendable, Equatable {
    public struct Eser: Decodable, Sendable, Equatable {
        public let eser: DonemEseri
        public let yil: String
        /// Ayrıntı görünümünün odağı [x, y] (0…1) ve gösterilen genişlik (resmin eninin kesri)
        public let odak: [Double]
        public let genislik: Double
    }

    public struct Kaynak: Decodable, Sendable, Equatable, Identifiable {
        public var id: String { adres }
        /// Müze, Metin, İkincil, …
        public let tur: String
        public let ad: String
        public let adres: String
        public var url: URL? {
            let k = adres.lowercased()
            return k.hasPrefix("https://") || k.hasPrefix("http://") ? URL(string: adres) : nil
        }
    }

    public let baslik: String
    public let metin: String
    public let ekBaslik: String
    public let ekMetin: String
    public let eserler: [Eser]
    public let kaynaklar: [Kaynak]

    /// Ek metnin paragrafları (`note.split('\n')`)
    public var ekParagraflari: [String] {
        ekMetin.components(separatedBy: "\n").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }
}

/// Atölye (toolsByEra.json + Calis.html `subject`, `stageLab`)
public struct Atolye: Decodable, Sendable, Equatable {
    public struct Deneme: Decodable, Sendable, Equatable {
        /// Boyanın türü (`paint()` içindeki `type`)
        public let tur: String
        public let baslik: String
        /// Kaydırıcının iki ucu
        public let sol: String
        public let sag: String
        public let yonerge: String
        /// Yakınlaşma: [x %, y %, en çok yakınlık] (yalnız `close`)
        public let yakin: [Double]?
        /// İz sürme yolu (yalnız `trace`)
        public let iz: [[Double]]?

        public var turu: AtolyeTuru? { AtolyeTuru(rawValue: tur) }
    }

    /// İlk denemenin adı ("Altın varak")
    public let ad: String
    public let eser: DonemEseri
    public let denemeler: [Deneme]
}

// MARK: - Öğren (Ogren.html `go()`, `fit()`, `step()`)

public enum OgrenDuzeni {
    /// Eser çerçevesinin en/boy oranı (`figure button{aspect-ratio:2.17}`)
    public static let cerceveOrani = 2.17

    /// `go()`: dersin tonu ve vurgu rengi, beşli döngü `[(i+era+4)%5]`
    public static let renkler: [(ton: String, vurgu: String)] = [
        ("#74443c", "#e6b69f"), ("#683429", "#f2bb92"), ("#555138", "#ddcc9f"), ("#662938", "#efb6b5"), ("#425156", "#b5d2d6"),
    ]

    public static func renk(ders i: Int, donem: Int) -> (ton: String, vurgu: String) {
        renkler[((i + donem + 4) % 5 + 5) % 5]
    }

    /// `fit()`: resmin çerçevedeki ölçeği ve sol üst köşesi. Ayrıntıda (`near`) odak çerçevenin ortasına gelir, resim
    /// çerçeveyi doldurur ve kendi boyundan büyütülmez; tamamında resim çerçeveye sığar ve ortalanır.
    /// - Parameters: resim: doğal boyut (piksel), cerceve: ekrandaki boyut, odak: [x, y] (0…1), genislik: gösterilecek
    ///   genişlik (resmin eninin kesri)
    public static func yerlesim(
        resim: (w: Double, h: Double), cerceve: (w: Double, h: Double), odak: [Double], genislik: Double, yakin: Bool
    ) -> (s: Double, x: Double, y: Double) {
        let w = resim.w, h = resim.h, W = cerceve.w, H = cerceve.h
        guard w > 0, h > 0, W > 0, H > 0 else { return (1, 0, 0) }
        let f = max(genislik, 1e-3)
        let s = yakin ? min(max(W / (w * f), H / h), 1) : min(W / w, H / h)
        func yer(_ m: Double, _ v: Double, _ c: Double) -> Double {
            yakin ? min(0, max(m - v, m * 0.5 - v * c)) : (m - v) * 0.5
        }
        let ox = odak.count > 0 ? odak[0] : 0.5, oy = odak.count > 1 ? odak[1] : 0.5
        return (s, yer(W, w * s, ox), yer(H, h * s, oy))
    }

    /// Alt çubuktaki ileri düğmesi: son derste adım biter (prototipte sonraki döneme geçer)
    public static func ileriYazisi(_ i: Int, adet: Int) -> String {
        i >= adet - 1 ? "Öğren’i bitir →" : "Sonraki konu →"
    }

    /// Üstteki sayaç (`#num`): "2 / 3"
    public static func sayac(_ i: Int, adet: Int) -> String { "\(i + 1) / \(adet)" }

    /// Görünüm düğmesi (`#switch`)
    public static func gorunumYazisi(yakin: Bool) -> String { yakin ? "Eserlerin tamamı ↗" : "Ayrıntılara dön ↙" }

    /// Eserin alt yazısı (`figcaption`): sanatçı ve yıl
    public static func altYazi(_ e: OgrenDersi.Eser) -> (sanatci: String, yil: String) { (e.eser.sanatciAdi, e.yil) }
}

// MARK: - Atölye (Calis.html `workshop()`, `stageLab()`, `setButton()`)

public enum AtolyeDuzeni {
    public static let sayfaSayisi = 2

    /// `#labbar small`: "1 / 2"
    public static func sayac(_ sayfa: Int) -> String { "\(sayfa + 1) / \(sayfaSayisi)" }

    /// Alt düğmeler (`#finish`): ilk sayfada sol yazı ya da eğim düğmesi + "İkinci deneme", ikincide "Geri" + "Derse dön"
    public enum Sol: Equatable, Sendable {
        case yazi(String)
        case egim
        case geri
    }

    public static func bitis(sayfa: Int, egimVar: Bool, tur: AtolyeTuru?) -> (sol: Sol, sag: String) {
        if sayfa > 0 { return (.geri, "Derse dön") }
        return (tur?.egimli == true && egimVar ? .egim : .yazi("Teknik simülasyonu"), "İkinci deneme")
    }

    /// Eğim düğmesinin yazısı: kapalı, açık, izin yoksa
    public static func egimYazisi(acik: Bool, izinYok: Bool) -> String {
        izinYok ? "Parmağınla kaydır" : acik ? "Eğimi kapat" : "Telefonu eğ"
    }

    /// `setButton()`: "Özgün eser" / "Denemeye dön"
    public static func ozgunYazisi(_ ozgun: Bool) -> String { ozgun ? "Denemeye dön" : "Özgün eser" }

    /// İlerleme: görülen deneme sayısı (ikinciye geçince 1, bitirince 2)
    public static func gorulen(sayfa: Int, bitti: Bool) -> Int { bitti ? sayfaSayisi : min(sayfa, sayfaSayisi) }
}
