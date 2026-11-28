// Z4m · Hikâyeler'de dönem rafları (Emre Gemini'nin "Öneri A"sını seçti: tasarim/hikayeler-oneri.html, dal
// claude/tasarim-hikayeler). Gemini'nin altı rafı sitenin akım sırasına (data/akimlar.json `sira`) göre kuruldu;
// yalnız Prerafaelitler (18) modern rafa, Ukiyo-e (22) devrim/romantik rafına düşer (Gemini'deki gibi).
import Foundation

public enum HikayeRafi: String, CaseIterable, Sendable, Hashable {
    case gotikErken = "gotik-erken"
    case yuksekKuzey = "yuksek-kuzey"
    case venedikManiyerizm = "venedik-maniyerizm"
    case barok
    case romantik
    case modern

    public var ad: String {
        switch self {
        case .gotikErken: return "Gotik ve Erken Rönesans"
        case .yuksekKuzey: return "Yüksek ve Kuzey Rönesansı"
        case .venedikManiyerizm: return "Venedik ve Maniyerizm"
        case .barok: return "Barok ve Altın Çağ"
        case .romantik: return "Rokoko, Devrim ve Romantizm"
        case .modern: return "İzlenimcilik ve Modernin Eşiğinde"
        }
    }

    public var alt: String {
        switch self {
        case .gotikErken: return "İtalyan fresklerinden perspektifin doğuşuna"
        case .yuksekKuzey: return "Floransa, Roma ve Kuzey'in büyük ustaları"
        case .venedikManiyerizm: return "Renk, ışık ve gerilimli biçimler"
        case .barok: return "Karanlık-aydınlık tiyatrosu ve Kuzey dinginliği"
        case .romantik: return "Saray zarafetinden devrimin ve fırtınanın resmine"
        case .modern: return "Salonun dışında: ışık, renk ve yeni bakışlar"
        }
    }

    /// Akımın sitedeki sırası → raf
    public static func akim(sirasi s: Double) -> HikayeRafi {
        switch s {
        case 22: return .romantik
        case 18: return .modern
        case ..<5: return .gotikErken
        case ..<7: return .yuksekKuzey
        case ..<9: return .venedikManiyerizm
        case ..<15: return .barok
        case ..<20: return .romantik
        default: return .modern
        }
    }

    /// Akımı bilinmeyen sanatçı için doğum yılına göre
    public static func dogum(_ yil: Int) -> HikayeRafi {
        switch yil {
        case ..<1440: return .gotikErken
        case ..<1490: return .yuksekKuzey
        case ..<1560: return .venedikManiyerizm
        case ..<1680: return .barok
        case ..<1800: return .romantik
        default: return .modern
        }
    }
}

public enum HikayeRaflari {
    public struct Grup<H, B> {
        public var raf: HikayeRafi
        /// Doğum yılına göre sıralı
        public var hikayeler: [H]
        /// "Bu dönemin teması": bu döneme düşen bir tema bölümü (raflar arasında tema tekrarlanmaz)
        public var tema: B?
    }

    public static func raf(sanatci: String, akimSirasi: (String) -> Double?, dogum: (String) -> Int?) -> HikayeRafi? {
        if let s = akimSirasi(sanatci) { return HikayeRafi.akim(sirasi: s) }
        return dogum(sanatci).map(HikayeRafi.dogum)
    }

    /// Boş raflar çıkmaz. Rafı bulunamayan hikâye (akımı ve doğumu bilinmeyen) son rafa düşer.
    public static func gruplar<H, B>(
        hikayeler: [H], hikayeSanatcisi: (H) -> String,
        bolumler: [B], bolumSanatcisi: (B) -> String?, bolumDizisi: (B) -> String,
        akimSirasi: (String) -> Double?, dogum: (String) -> Int?
    ) -> [Grup<H, B>] {
        func rafi(_ s: String) -> HikayeRafi? { raf(sanatci: s, akimSirasi: akimSirasi, dogum: dogum) }
        var kutular: [HikayeRafi: [(Int, H)]] = [:]
        for (i, h) in hikayeler.enumerated() {
            kutular[rafi(hikayeSanatcisi(h)) ?? .modern, default: []].append((i, h))
        }
        var kullanilan = Set<String>()
        var sonuc: [Grup<H, B>] = []
        for r in HikayeRafi.allCases {
            guard let l = kutular[r], !l.isEmpty else { continue }
            let sirali = l.sorted { a, b in
                let da = dogum(hikayeSanatcisi(a.1)) ?? Int.max, db = dogum(hikayeSanatcisi(b.1)) ?? Int.max
                return da != db ? da < db : a.0 < b.0
            }.map(\.1)
            let adaylar = bolumler.filter { b in bolumSanatcisi(b).flatMap(rafi) == r }
            let tema = adaylar.first { !kullanilan.contains(bolumDizisi($0)) } ?? adaylar.first
            if let t = tema { kullanilan.insert(bolumDizisi(t)) }
            sonuc.append(Grup(raf: r, hikayeler: sirali, tema: tema))
        }
        return sonuc
    }
}
