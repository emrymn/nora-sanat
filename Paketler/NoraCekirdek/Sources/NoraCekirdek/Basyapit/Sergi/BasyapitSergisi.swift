// Kaynak: Emre'nin yüklediği Basyapitlar-Claude.zip (01-Claude.txt; Kaynak.html = Basyapitlar-11.html'in okunur sürümü:
// `matches`, `fold`, `render`, `block`, `folio`, `designs`, `hero`, `move`, `#jump`). Sitede yok (Z14a).
import Foundation

/// Bir satırın (CSS'teki `section`) görünüşü: prototipin sınıf adları
public enum SergiStili: String, Sendable, CaseIterable {
    /// Kurulu bölümler (`render()`): iki bakış, Son Akşam Yemeği, gece, Büyük Dalga, doğa, Monet, aynalar, yağmur, dans,
    /// Klimt, Atina Okulu
    case intro, wide, night, print, wood, sun, mirror, bridge, dance, gold, arch
    /// Bölüm ve kuyruk satırları
    case duo, solo, aside, nightAlt0, nightAlt2
}

/// Bir satır: bir ya da iki eser, varsa başlık çizgisi (`.line`) ve ipucu (`.cue` / `.wide p`)
public struct SergiSatiri: Sendable, Equatable, Identifiable {
    public let stil: SergiStili
    public let eserler: [String]
    public var baslik = ""
    public var numara = ""
    public var not = ""

    public init(stil: SergiStili, eserler: [String], baslik: String = "", numara: String = "", not: String = "") {
        self.stil = stil; self.eserler = eserler; self.baslik = baslik; self.numara = numara; self.not = not
    }

    public var id: String { stil.rawValue + "|" + eserler.joined(separator: "‖") }
}

/// `chapters` öğesi: Karşılaşmalar 07–48
public struct SergiBolumu: Sendable, Equatable {
    public let baslik: String
    public let motif: SergiMotifi
    public let eserler: [String]
    public let not: String
}

/// Sergideki bir blok: kurulu bölüm ya da kuyruk satırı, veya kâğıt rengindeki tematik bölüm (`folio`)
public enum SergiBlogu: Sendable, Equatable, Identifiable {
    case satir(String, SergiSatiri)
    /// Bölümün sırası (0…41; başlıkta "Karşılaşmalar 07…48"), satırları; ipucu ilk satırın ardından
    case bolum(Int, [SergiSatiri])

    public var id: String {
        switch self {
        case let .satir(id, _): return id
        case let .bolum(i, _): return "ch\(i)"
        }
    }

    /// Bloktaki eserler (sırasıyla)
    public var anahtarlar: [String] {
        switch self {
        case let .satir(_, s): return s.eserler
        case let .bolum(_, l): return l.flatMap(\.eserler)
        }
    }
}

/// `#sort`
public enum SergiSiralamasi: String, Sendable, CaseIterable {
    case sergi, yil, sanatci

    public var ad: String {
        switch self {
        case .sergi: return "Sergi düzeni"
        case .yil: return "En eskiden yeniye"
        case .sanatci: return "Sanatçı adına göre"
        }
    }
}

/// `#filters` penceresinin uygulanan değerleri (`committed`)
public struct SergiSuzgeci: Equatable, Sendable {
    public var sorgu = ""
    public var akim = ""
    public var siralama = SergiSiralamasi.sergi
    public var yalnizKayitli = false

    public init(sorgu: String = "", akim: String = "", siralama: SergiSiralamasi = .sergi, yalnizKayitli: Bool = false) {
        self.sorgu = sorgu; self.akim = akim; self.siralama = siralama; self.yalnizKayitli = yalnizKayitli
    }

    /// `filtered = only || q || period || sorter`: süzülmüşse kurulu bölümler ve tematik bölümler gösterilmez
    public var suzulmus: Bool {
        yalnizKayitli || !sorgu.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || !akim.isEmpty || siralama != .sergi
    }

    /// Araç çubuğunun başlığı (`#choose`)
    public var baslik: String { yalnizKayitli ? "Kaydedilenler" : suzulmus ? "Sonuçlar" : "Tüm eserler" }
}

/// Başyapıtlar sergisinin arayüzden bağımsız kuralları
public enum BasyapitSergisi {
    /// "q:" önekli anahtar da aynı eser
    static func yalin(_ a: String) -> String { a.hasPrefix("q:") ? String(a.dropFirst(2)) : a }

    /// Sergi sırası (`order = [...lead, ...kalan]`): önce kurulu bölümler ve tematik bölümler, sonra düzende olmayan
    /// eserler verideki sırasıyla (katalog büyürse yeni eserler sonda görünür, kaybolmaz)
    public static func sira(_ l: [Basyapit]) -> [Basyapit] {
        var kalan = l
        var sonuc: [Basyapit] = []
        sonuc.reserveCapacity(l.count)
        var konum: [String: Int] = [:]
        for (i, b) in l.enumerated() where konum[yalin(b.anahtar)] == nil { konum[yalin(b.anahtar)] = i }
        var alindi = Set<Int>()
        for a in duzenSirasi {
            guard let i = konum[a], !alindi.contains(i) else { continue }
            alindi.insert(i)
            sonuc.append(l[i])
        }
        kalan = l.enumerated().filter { !alindi.contains($0.offset) }.map(\.element)
        return sonuc + kalan
    }

    /// `lead`: kurulu bölümler, sonra 42 bölüm
    public static let duzenSirasi: [String] = kurulu.flatMap(\.eserler) + bolumler.flatMap(\.eserler)

    /// `fold(t)`: küçük harf, aksansız, ı → i
    public static func duz(_ s: String) -> String { BasyapitVitrini.duz(s) }

    /// `parseInt(y) || 3000`: baştaki tam sayı; yoksa (ya da 0 ise) 3000
    public static func yil(_ tarih: String) -> Int {
        var s = Substring(tarih.drop { $0.isWhitespace })
        var isaret = 1
        if let c = s.first, c == "-" || c == "+" {
            if c == "-" { isaret = -1 }
            s = s.dropFirst()
        }
        let rakam = s.prefix { $0.isASCII && $0.isNumber }
        guard let n = Int(rakam), n != 0 else { return 3000 }
        return isaret * n
    }

    /// `matches()`: kaydedilenler, akım, arama (sanatçı + ad + yıl); sıralama seçiliyse ona göre (eşitlerde sergi sırası)
    public static func sec(_ sirali: [Basyapit], _ s: SergiSuzgeci, akim: (Basyapit) -> String,
                           sanatci: (Basyapit) -> String, kayitli: (Basyapit) -> Bool) -> [Basyapit] {
        let q = duz(s.sorgu.trimmingCharacters(in: .whitespacesAndNewlines))
        let l = sirali.filter { b in
            (!s.yalnizKayitli || kayitli(b)) && (s.akim.isEmpty || akim(b) == s.akim)
                && (q.isEmpty || duz(sanatci(b) + " " + b.baslik + " " + b.tarih).contains(q))
        }
        switch s.siralama {
        case .sergi:
            return l
        case .yil:
            return l.enumerated().sorted { x, y in
                let a = yil(x.element.tarih), b = yil(y.element.tarih)
                return a == b ? x.offset < y.offset : a < b
            }.map(\.element)
        case .sanatci:
            let tr = Locale(identifier: "tr_TR")
            return l.enumerated().sorted { x, y in
                let c = sanatci(x.element).compare(sanatci(y.element), options: [.caseInsensitive], range: nil, locale: tr)
                return c == .orderedSame ? x.offset < y.offset : c == .orderedAscending
            }.map(\.element)
        }
    }

    /// `#period` seçenekleri: eserlerin akımları, Türkçe sırayla
    public static func akimlar(_ l: [Basyapit], akim: (Basyapit) -> String) -> [String] {
        let tr = Locale(identifier: "tr_TR")
        return Set(l.map(akim).filter { !$0.isEmpty }).sorted { $0.compare($1, locale: tr) == .orderedAscending }
    }

    /// `render()`: süzülmemişse kurulu on bir blok ve 42 bölüm, sonra kalanlar; süzülmüşse yalnız kalanlar düzeni.
    /// `oran`: eserin en / boy oranı (`w.r`); `ad`: görünen adı (dar eserin yanında yazı mı, altında mı)
    public static func duzen(_ l: [Basyapit], suzulmus: Bool, oran: (String) -> Double,
                             ad: (String) -> String = { _ in "" }) -> [SergiBlogu] {
        var bloklar: [SergiBlogu] = []
        var kalan = l.map(\.anahtar)
        if !suzulmus {
            var gercek: [String: String] = [:]
            for a in kalan where gercek[yalin(a)] == nil { gercek[yalin(a)] = a }
            var kullanilan = Set<String>()
            func al(_ l: [String]) -> [String] {
                l.compactMap { a in
                    guard let g = gercek[yalin(a)], !kullanilan.contains(g) else { return nil }
                    kullanilan.insert(g)
                    return g
                }
            }
            for s in kurulu {
                let e = al(s.eserler)
                guard !e.isEmpty else { continue }
                bloklar.append(.satir(s.stil.rawValue, SergiSatiri(stil: s.stil, eserler: e, baslik: s.baslik, numara: s.numara, not: s.not)))
            }
            for (i, b) in bolumler.enumerated() {
                let e = al(b.eserler)
                guard !e.isEmpty else { continue }
                bloklar.append(.bolum(i, bolumSatirlari(i, e, oran: oran, ad: ad)))
            }
            kalan = kalan.filter { !kullanilan.contains($0) }
        }
        for s in kuyruk(kalan, oran: oran) { bloklar.append(.satir("k-" + s.id, s)) }
        return bloklar
    }

    /// `folio()`: bölümün satırları. Tek kalan, çok geniş eser (> 1.56; yanındaki > 1.65) ya da ilk satırda tek sayıda
    /// eser varsa tekil satır: geniş (> 1.14) `wide`, dar (< 0.81) ve adı kısa (< 29) `aside`, değilse `solo`.
    /// Çiftler sırayla `intro` / `duo`.
    public static func bolumSatirlari(_ i: Int, _ e: [String], oran: (String) -> Double, ad: (String) -> String = { _ in "" })
        -> [SergiSatiri] {
        var a = e[...]
        var satirlar: [SergiSatiri] = []
        var row = 0
        while let w = a.first {
            let left = a.count
            let v = left > 1 ? a[a.index(after: a.startIndex)] : nil
            let num = left == 1 || oran(w) > 1.56 || (v.map { oran($0) > 1.65 } ?? true) || (row == 0 && left % 2 == 1) ? 1 : 2
            let stil: SergiStili
            if num == 1 {
                stil = oran(w) > 1.14 ? .wide : (oran(w) < 0.81 && ad(w).count < 29 ? .aside : .solo)
            } else {
                stil = (i + row) % 2 == 1 ? .intro : .duo
            }
            satirlar.append(SergiSatiri(stil: stil, eserler: Array(a.prefix(num))))
            a = a.dropFirst(num)
            row += 1
        }
        return satirlar
    }

    /// Kalan eserlerin düzeni (`while (a.length)`): çok geniş eser, eşi olmayan ya da her yedinin dördüncüsünde geniş
    /// eser tekil (`wide` > 1.4, değilse `solo`); çiftler altıda bir gece (`night alt0/alt2`), üçte bir `duo`, değilse
    /// `intro`.
    public static func kuyruk(_ l: [String], oran: (String) -> Double) -> [SergiSatiri] {
        var a = l[...]
        var num = 0
        var satirlar: [SergiSatiri] = []
        while let w = a.first {
            let v = a.count > 1 ? a[a.index(after: a.startIndex)] : nil
            if oran(w) > 1.6 || v == nil || oran(v!) > 1.8 || (num % 7 == 3 && oran(w) > 1) {
                satirlar.append(SergiSatiri(stil: oran(w) > 1.4 ? .wide : .solo, eserler: [w]))
                a = a.dropFirst()
            } else {
                let stil: SergiStili = num % 6 == 2 ? (num % 4 == 0 ? .nightAlt0 : .nightAlt2) : num % 3 == 1 ? .duo : .intro
                satirlar.append(SergiSatiri(stil: stil, eserler: Array(a.prefix(2))))
                a = a.dropFirst(2)
            }
            num += 1
        }
        return satirlar
    }

    /// `#jump`: hedefin bloğu (kurulu bölüm adı, "ch3" ya da bir eserin anahtarı)
    public static func hedefBlok(_ hedef: String, _ bloklar: [SergiBlogu]) -> String? {
        if let b = bloklar.first(where: { $0.id == hedef }) { return b.id }
        return bloklar.first { $0.anahtarlar.contains { yalin($0) == yalin(hedef) } }?.id
    }

    /// Öne çıkanlar: tasarımın beş eseri (listede olanlar); hiçbiri yoksa `yedek`
    public static func oneCikanlar(_ l: [Basyapit], yedek: () -> [Basyapit]) -> [Basyapit] {
        let f = oneCikanAnahtarlari.compactMap { a in l.first { yalin($0.anahtar) == a } }
        return f.isEmpty ? yedek() : f
    }

    /// `move(n)`: başa / sona sarar
    public static func adim(_ i: Int, _ fark: Int, adet: Int) -> Int { BasyapitVitrini.adim(i, fark, adet: adet) }

    /// Başlık parmakla kaydırılınca (`ontouchend`): 45 pt'den uzun ve dikeyden büyükse sola +1, sağa −1; değilse 0
    public static func kaydirma(dx: Double, dy: Double) -> Int {
        guard abs(dx) > 45, abs(dx) > abs(dy) else { return 0 }
        return dx < 0 ? 1 : -1
    }

    /// `#pages`: "01 / 05"
    public static func sayfa(_ i: Int, _ n: Int) -> String {
        String(format: "%02d / %02d", i + 1, n)
    }

    /// `hero()`: başlık uzunsa (> 18 harf) küçük yazı (genişliğin %7.9'u), değilse %12.3
    public static func baslikOrani(_ baslik: String) -> Double { baslik.count > 18 ? 0.079 : 0.123 }

    /// `header { height: clamp(350px, 111cqw, 535px) }`
    public static func baslikYuksekligi(_ genislik: Double) -> Double { min(535, max(350, genislik * 1.11)) }
}

/// `designs`: bölüm motifleri ve renkleri (zemin, ışık, mürekkep, yumuşak) ve 120 × 120'lik çizim
public enum SergiMotifi: String, Sendable, CaseIterable {
    case deniz, dalga, yildiz, ay, gunes, yaprak, kemer, elmas

    /// CSS renkleri: `--bg`, `--tint`, `--ink`, `--soft`
    public var renkler: (zemin: String, isik: String, murekkep: String, yumusak: String) {
        switch self {
        case .deniz: return ("#eddacc", "#dfb7a5", "#402423", "#784436")
        case .dalga: return ("#d5ded8", "#9ab8bb", "#192f3a", "#395968")
        case .yildiz: return ("#172735", "#354f67", "#f7edd8", "#e5c499")
        case .ay: return ("#232033", "#493b51", "#f9efd9", "#e0ba96")
        case .gunes: return ("#f0dfbd", "#dcb071", "#432d1f", "#78452a")
        case .yaprak: return ("#dfe1cd", "#acb998", "#2c3c30", "#495735")
        case .kemer: return ("#e6dbca", "#c6b19b", "#38291c", "#704d37")
        case .elmas: return ("#332023", "#673b37", "#fff1da", "#eec497")
        }
    }

    /// Koyu zeminli motif (yazılar açık)
    public var koyu: Bool { self == .yildiz || self == .ay || self == .elmas }

    /// Motifin yolu (`designs[...][4]`); iki çember ayrıca çizilir
    public var yol: String {
        switch self {
        case .deniz:
            return "M60 102Q-25 65 20 42Q16 23 38 24Q60 2 82 24Q104 23 100 42Q145 65 60 102ZM20 42L60 102L38 24M100 42L60 102L82 24M60 102V15"
        case .dalga:
            return "M0 65Q25 40 50 65T100 65T150 65M0 73Q25 48 50 73T100 73T150 73M0 81Q25 56 50 81T100 81T150 81M27 56A33 33 0 1 1 92 67M38 58A22 22 0 1 1 80 64"
        case .yildiz:
            return "M60 6L69 50L114 60L69 69L60 114L51 69L6 60L51 50ZM26 26L60 44L94 26L76 60L94 94L60 76L26 94L44 60Z"
        case .ay:
            return "M72 17A45 45 0 1 0 104 80A45 45 0 0 1 72 17ZM81 31L84 43L96 46L84 49L81 61L78 49L66 46L78 43Z"
        case .gunes:
            return Self.gunesYolu
        case .yaprak:
            return "M14 110Q41 48 109 15M30 83Q2 59 29 24Q47 61 30 83M47 62Q39 33 65 12Q72 38 47 62M28 89Q54 62 96 82Q57 103 28 89M56 54Q85 36 114 54Q75 70 56 54M77 35Q90 7 114 12Q110 34 77 35"
        case .kemer:
            return "M10 116V61A50 50 0 0 1 110 61V116M20 116V61A40 40 0 0 1 100 61V116M30 116V61A30 30 0 0 1 90 61V116M40 116V61A20 20 0 0 1 80 61V116M0 61H120"
        case .elmas:
            return "M8 60L60 8L112 60L60 112ZM26 26H94V94H26ZM60 8L94 94L8 60L94 26L60 112L26 26L112 60L26 94Z"
        }
    }

    /// Güneş: 32 ışın, 23'ten 55'e
    static let gunesYolu: String = (0..<32).map { i in
        let a = Double(i) * Double.pi / 16
        return String(format: "M%.3f %.3fl%.3f %.3f", 60 + 23 * cos(a), 60 + 23 * sin(a), 32 * cos(a), 32 * sin(a))
    }.joined()
}
