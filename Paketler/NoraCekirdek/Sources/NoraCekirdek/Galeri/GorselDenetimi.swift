// Sitede yok; uygulamaya özel (Z19, Emre 2026-12-15: "bütün resimlere tek tek bakacağım, bazılarını tamamen kaldırıp
// bazılarını daha sonra araştırmak için değiştir… iyi, çok iyi ve orta seçenekleri de ekle").
// Dışa aktarılan dosyalar sanat-atlasi'nin görsel hattına girer:
//  - degistir.csv: `scripts/gorsel_bul/bul.py calistir degistir.csv` girdisi (bul.py SUTUNLAR, `liste` komutuyla aynı alanlar)
//  - cikarilacaklar.json: `data/cikarilan_gorseller.json` biçimi (`anahtarlar`, eserler.js `cikarAnahtari`); elle birleştirilir
//  - gorsel_isaretleri.csv: bütün işaretler (puanlar sonra kullanılmak üzere)
// Uygulama hiçbir görseli kendisi silmez, R2'ye yazmaz.
import Foundation

/// Bir görsele verilen işaret. Sıra düğmelerin sırasıdır.
public enum GorselPuani: String, Codable, CaseIterable, Sendable {
    case cokIyi = "cok_iyi", iyi, orta, degistir, cikar

    public var ad: String {
        switch self {
        case .cokIyi: return "Çok iyi"
        case .iyi: return "İyi"
        case .orta: return "Orta"
        case .degistir: return "Değiştir"
        case .cikar: return "Çıkar"
        }
    }
}

/// Denetim sırasındaki bir görsel: uygulamada eserin gösterilen görseli (`GorselAdresleri.secilen`) ve künyesi.
public struct DenetimGorseli: Equatable, Hashable, Sendable, Identifiable {
    /// Görselin uygulamadaki adı (16 hex, `data/yerel_gorseller.json`); yerel adı olmayan görselde "g:" + `Gorsel.anahtar`
    public let kimlik: String
    public let gorsel: Gorsel
    public let eser: Eser
    public internal(set) var sanatciId: String
    public let sanatci: String
    public let akim: String
    /// R2'deki 1280 px kopya (`bul.py liste`: `mevcut_url`)
    public let mevcutUrl: String
    /// Görselin geldiği sayfa (Commons dosya sayfası ya da kaynağın sayfası)
    public let kaynak: String
    public var id: String { kimlik }

    /// Yerel adı olan (bul.py'nin işleyebildiği) görsel mi
    public var yerel: Bool { Self.yerelAdMi(kimlik) }

    static func yerelAdMi(_ s: String) -> Bool { s.range(of: "^[0-9a-f]{16}$", options: .regularExpression) != nil }
}

public extension DenetimGorseli {
    /// Eser detayında gösterilen görsel için (Z19b: derece düğmeleri detayda da). Kimlik ve adresler sıradakiyle aynı kural.
    init(eser e: Eser, gorsel g: Gorsel, adresler: GorselAdresleri, sanatci: String, akim: String) {
        // bul.py liste: Commons dosya sayfası (dosya adı olduğu gibi), yoksa `s` ya da `u`
        let kaynak = g.k == "commons" ? "https://commons.wikimedia.org/wiki/File:" + (g.d ?? "") : (dolu(g.s) ?? dolu(g.u) ?? "")
        self.init(kimlik: adresler.yerelAd(g) ?? "g:" + g.anahtar, gorsel: g, eser: e, sanatciId: e.sid, sanatci: sanatci,
                  akim: akim, mevcutUrl: adresler.url(g, genislik: 1280), kaynak: kaynak)
    }
}

/// Denetlenecek görsellerin sırası: akımlar sırasıyla, akımın sanatçıları, sanatçının eserleri (en bilinenler önce).
/// Aynı görsel iki kez gelmez (ortak eserler).
public enum GorselDenetimSirasi {
    public static func liste(katalog k: SiteKatalogu, eserler: [String: [Eser]],
                             kotuler: [String: [String]] = [:]) -> [DenetimGorseli] {
        var sonuc: [DenetimGorseli] = []
        var goruldu = Set<String>()
        let akimSirasi = Dictionary(k.akimlar.enumerated().map { ($1.ad, $0) }, uniquingKeysWith: { a, _ in a })
        let sanatcilar = k.sanatcilar.enumerated()
            .sorted { (akimSirasi[$0.element.akim] ?? .max, $0.offset) < (akimSirasi[$1.element.akim] ?? .max, $1.offset) }
            .map(\.element)
        for s in sanatcilar {
            for e in eserler[s.id] ?? [] {
                guard let g = GorselAdresleri.secilen(e, kotuler: kotuler) else { continue }
                var x = DenetimGorseli(eser: e, gorsel: g, adresler: k.gorsel, sanatci: s.ad, akim: s.akim)
                guard goruldu.insert(x.kimlik).inserted else { continue }
                x.sanatciId = s.id
                sonuc.append(x)
            }
        }
        return sonuc
    }

    /// `bas`tan sonraki (dahil değil) ilk işaretsiz görselin sırası; sona gelince baştan aranır. Hepsi işaretliyse nil.
    public static func sonrakiIsaretsiz(_ l: [DenetimGorseli], _ isaretler: GorselIsaretleri, bas: Int) -> Int? {
        guard !l.isEmpty else { return nil }
        for adim in 1...l.count {
            let i = ((bas + adim) % l.count + l.count) % l.count
            if isaretler.puan(l[i].kimlik) == nil { return i }
        }
        return nil
    }

    /// Bir sanatçının ilk görselinin sırası (sanatçıya atlama)
    public static func sanatciBasi(_ l: [DenetimGorseli], _ sanatciId: String) -> Int? {
        l.firstIndex { $0.sanatciId == sanatciId }
    }
}

/// Bir görselin işareti ve dışa aktarma için künyesinin o anki hâli (katalog değişse de dosya kendi başına anlamlı kalır)
public struct GorselIsareti: Codable, Equatable, Sendable {
    public var puan: GorselPuani
    public var tarih: Date
    public var sanatciId: String
    public var sanatci: String
    public var eserAnahtar: String
    public var eser: String
    public var baslik: String
    public var yil: String
    public var muze: String
    public var wikidata: String
    public var mevcutUrl: String
    public var kaynak: String
    /// `data/cikarilan_gorseller.json` anahtarı (eserler.js `cikarAnahtari`)
    public var cikarAnahtari: String

    public init(_ g: DenetimGorseli, puan: GorselPuani, tarih: Date) {
        self.puan = puan
        self.tarih = tarih
        sanatciId = g.sanatciId
        sanatci = g.sanatci
        eserAnahtar = g.eser.anahtar
        eser = g.eser.gorunenAd
        baslik = g.eser.baslik
        yil = g.eser.yil.map { String($0) } ?? g.eser.tarih
        muze = g.eser.muze
        wikidata = g.eser.qid ?? ""
        mevcutUrl = g.mevcutUrl
        kaynak = g.kaynak
        cikarAnahtari = g.gorsel.cikarAnahtari
    }
}

/// Bütün işaretler (görsel kimliği → işaret). Telefonda bir JSON dosyasında durur.
public struct GorselIsaretleri: Codable, Equatable, Sendable {
    public static let surum = 1
    public private(set) var kayitlar: [String: GorselIsareti]

    public init(kayitlar: [String: GorselIsareti] = [:]) { self.kayitlar = kayitlar }

    public func puan(_ kimlik: String) -> GorselPuani? { kayitlar[kimlik]?.puan }

    /// İşaretler ya da (aynı puan yeniden seçilirse, ya da nil) işareti kaldırır. Yeni puanı döner.
    @discardableResult
    public mutating func degistir(_ g: DenetimGorseli, _ p: GorselPuani?, tarih: Date = Date()) -> GorselPuani? {
        guard let p, kayitlar[g.kimlik]?.puan != p else {
            kayitlar[g.kimlik] = nil
            return nil
        }
        kayitlar[g.kimlik] = GorselIsareti(g, puan: p, tarih: tarih)
        return p
    }

    public var sayilar: [GorselPuani: Int] {
        var s: [GorselPuani: Int] = [:]
        for k in kayitlar.values { s[k.puan, default: 0] += 1 }
        return s
    }

    public var bos: Bool { kayitlar.isEmpty }

    // MARK: Kayıt

    private struct Dosya: Codable {
        var surum: Int
        var isaretler: [String: GorselIsareti]
    }

    public static func coz(_ veri: Data) throws -> GorselIsaretleri {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return GorselIsaretleri(kayitlar: try d.decode(Dosya.self, from: veri).isaretler)
    }

    public func veri() throws -> Data {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        e.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        return try e.encode(Dosya(surum: Self.surum, isaretler: kayitlar))
    }

    // MARK: Dışa aktarma

    /// Kimliğe göre sıralı kayıtlar (dosyalar her seferinde aynı sırada çıksın)
    private func sirali(_ p: GorselPuani? = nil) -> [(String, GorselIsareti)] {
        kayitlar.filter { p == nil || $0.value.puan == p }.sorted { $0.key < $1.key }.map { ($0.key, $0.value) }
    }

    /// bul.py girdi sütunları (`SUTUNLAR`)
    public static let bulSutunlari = ["grup", "kimlik", "eski_liste", "sanatci", "eser", "katalog_basligi", "yil", "muze",
                                      "wikidata", "mevcut_url", "kaynak", "not"]

    /// "Değiştir" işaretlileri bul.py'nin girdi CSV'si olarak. Yerel adı olmayanlar bul.py'ye giremez, yazılmaz.
    public func degistirCSV() -> String {
        var satirlar = [Self.bulSutunlari]
        for (kimlik, k) in sirali(.degistir) where DenetimGorseli.yerelAdMi(kimlik) {
            satirlar.append(["degistir", kimlik, "", k.sanatci, k.eser, k.baslik, k.yil, k.muze, k.wikidata, k.mevcutUrl,
                             k.kaynak, ""])
        }
        return CSV.yaz(satirlar)
    }

    /// "Çıkar" işaretlilerin `data/cikarilan_gorseller.json` anahtarları (sıralı, tekil). Siteye eklemek elle yapılır.
    public var cikarAnahtarlari: [String] {
        Array(Set(sirali(.cikar).map { $0.1.cikarAnahtari }.filter { !$0.isEmpty })).sorted()
    }

    /// `{"surum":1,"anahtarlar":[...]}`: `data/cikarilan_gorseller.json`'a eklenecek anahtarlar, aynı biçimde
    public func cikarJSON() throws -> Data {
        struct C: Encodable { let surum: Int; let anahtarlar: [String] }
        let e = JSONEncoder()
        e.outputFormatting = [.prettyPrinted, .withoutEscapingSlashes]
        return try e.encode(C(surum: 1, anahtarlar: cikarAnahtarlari))
    }

    public static let tumSutunlar = ["kimlik", "isaret", "tarih", "sanatci_id", "sanatci", "eser_anahtar", "eser",
                                     "katalog_basligi", "yil", "muze", "wikidata", "mevcut_url", "kaynak", "cikar_anahtari"]

    /// Bütün işaretler (puanlar dahil)
    public func tumuCSV() -> String {
        let f = ISO8601DateFormatter()
        var satirlar = [Self.tumSutunlar]
        for (kimlik, k) in sirali() {
            satirlar.append([kimlik, k.puan.rawValue, f.string(from: k.tarih), k.sanatciId, k.sanatci, k.eserAnahtar, k.eser,
                             k.baslik, k.yil, k.muze, k.wikidata, k.mevcutUrl, k.kaynak, k.cikarAnahtari])
        }
        return CSV.yaz(satirlar)
    }
}

/// RFC 4180 CSV (Python `csv` modülünün okuyabildiği): virgül, çift tırnak ya da satır sonu olan alan tırnaklanır
enum CSV {
    static func alan(_ s: String) -> String {
        guard s.unicodeScalars.contains(where: { $0 == "," || $0 == "\"" || $0 == "\n" || $0 == "\r" }) else { return s }
        return "\"" + s.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    /// Başta UTF-8 BOM (Excel Türkçe harfleri doğru açsın; bul.py `utf-8-sig` ile okur)
    static func yaz(_ satirlar: [[String]]) -> String {
        "\u{FEFF}" + satirlar.map { $0.map(alan).joined(separator: ",") + "\r\n" }.joined()
    }
}
