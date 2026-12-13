// Z6: Çalış'ın ders girişi, 28 dönemin kendine özgü görünüşüyle (Claude-Calis-28 paketi, Kaynak/index.html
// `items`, `pathsByEra`, `shapes`, `wing`, `.seal`). Her dönemin rengi (mavi + altın), kapak odağı, mühür yaprakları,
// madalya biçimi, kenar süsü ve kapak eserine özgü ipucu burada. Motifler `pathsByEra`'nın değerlendirilmiş hâli
// (`repeat()` açıldı). Kapak eseri uygulamanın gerçek verisinden gelir (`dersKapakEseri`); paketteki örnek eser
// uygulamanın kapağıyla aynı değilse esere özgü ipucu ve odak kullanılmaz (genel adım açıklaması, ortadan odak).
import Foundation

public struct DonemTasarimi: Equatable, Sendable {
    public var sira: Int
    public var akim: String
    /// Paketteki örnek kapak eseri (odak ve ipucu bu esere göre)
    public var eser: String
    public var sanatci: String
    /// `--blue`, `--gold` (0xRRGGBB)
    public var mavi: UInt32
    public var altin: UInt32
    /// `object-position` / `transform-origin`, yüzde
    public var odakX: Double
    public var odakY: Double
    /// Mühürdeki yaprak sayısı ve yaprak/madalya biçimi (`shapes`, 0–4)
    public var yaprak: Int
    public var bicim: Int
    /// Esere özgü ipucu (ilk adımda)
    public var ipucu: String
    /// `.art.full`: resim kırpılmaz, arkada bulanık kopyası
    public var tamGoster: Bool
    /// Kenar süsünün yolu (390×160'lık kutunun sol yarısı; sağa aynalanır). Boşsa ilk dönemin kanat süsü.
    public var motif: String
}

public enum DonemTasarimlari {
    public static func tasarim(akim: String) -> DonemTasarimi? {
        hepsi.first { $0.akim == akim }
    }

    /// Kapak eseri paketteki örnek eserle aynı mı? Parantez içi (özgün ad) ve büyük/küçük harf, aksan farkı yok sayılır;
    /// iki adın ana kısmı eşitse aynıdır.
    public static func eserEslesir(_ t: DonemTasarimi, eserAdi: String) -> Bool {
        let a = anaAd(t.eser), b = anaAd(eserAdi)
        return !a.isEmpty && a == b
    }

    static func anaAd(_ s: String) -> String {
        var m = s
        while let ac = m.firstIndex(of: "("), let ka = m[ac...].firstIndex(of: ")") {
            m.removeSubrange(ac...ka)
        }
        let tr = Locale(identifier: "tr")
        return m.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: tr)
            .lowercased(with: tr)
            .replacingOccurrences(of: "’", with: "'")
            .split(whereSeparator: { $0 == " " || $0 == "\u{a0}" })
            .joined(separator: " ")
    }

    /// Kapak odağı (yüzde) ve ipucu: eser örnekle aynıysa pakettekiler, değilse nil (ortadan odak, genel açıklama).
    public static func eserOzel(_ t: DonemTasarimi, eserAdi: String?) -> (odak: [Double], ipucu: String, tam: Bool)? {
        guard let eserAdi, eserEslesir(t, eserAdi: eserAdi) else { return nil }
        return ([t.odakX, t.odakY], t.ipucu, t.tamGoster)
    }

    /// Adımların genel açıklaması (`steps[k][2]`)
    public static func adimIpucu(_ adim: String) -> String {
        switch adim {
        case "gor": return "Yakından gördüğün parçayı tabloda bul."
        case "ogren": return "İpuçlarından sanatçıyı tanı."
        case "ayirt": return "Benzer eserleri karşılaştır, farklarını bul."
        default: return "Dersi bitirince harita sınavı açılır."
        }
    }

    /// Birincil düğmenin yazısı (`steps[k][3]`; Öğren tek sanatçıda "Sanatçıyı öğren")
    public static func dugmeYazisi(_ adim: String, sanatciSayisi: Int) -> String {
        switch adim {
        case "gor": return "Derse başla"
        case "ogren": return sanatciSayisi == 1 ? "Sanatçıyı öğren" : "Sanatçıları öğren"
        case "ayirt": return "Karşılaştırmaya başla"
        default: return "Haritayı gör"
        }
    }

    // MARK: Arama (`#search`: dönem ve sanatçı adı, Türkçe küçük harf)

    public static func eslesir(sorgu: String, akim: String, sanatcilar: [String]) -> Bool {
        let tr = Locale(identifier: "tr")
        let q = sorgu.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(with: tr)
        guard !q.isEmpty else { return true }
        return ([akim] + sanatcilar).contains { $0.lowercased(with: tr).contains(q) }
    }

    // MARK: Çizimler (komutlar SVG kutusunun koordinatlarında)

    /// `shapes[bicim]` yaprak yolu (40×40'lık mühürde, tepede)
    static let yapraklar = [
        "M20 18Q9 10 20 4Q31 10 20 18", "M20 18L14 11L20 3L26 11Z", "M20 18Q6 6 20 5T20 18",
        "M20 19C2 5 31 0 20 11", "M20 18L12 9L21 4Z",
    ]

    /// Mühür (40×40): dış çember ve `yaprak` kez döndürülmüş yaprak. İlk dönem özgün mühür: iç çember + 8 dolu yaprak.
    public static func muhur(_ t: DonemTasarimi) -> (cizgi: [YolKomutu], dolgu: [YolKomutu]) {
        let merkez = Nokta(20, 20)
        var cizgi = SVGYolu.daire(cx: 20, cy: 20, r: 19)
        if t.motif.isEmpty {
            cizgi += SVGYolu.daire(cx: 20, cy: 20, r: 3)
            let yaprak = SVGYolu.komutlar(d: "M20 17Q13 11 20 3Q27 11 20 17Z")
            var dolgu: [YolKomutu] = []
            for i in 0..<8 { dolgu += donustur(yaprak) { dondur($0, aci: Double(i) * 45, merkez: merkez) } }
            return (cizgi + dolgu, dolgu)
        }
        let n = max(1, t.yaprak)
        let yaprak = SVGYolu.komutlar(d: yapraklar[min(max(0, t.bicim), yapraklar.count - 1)])
        for i in 0..<n { cizgi += donustur(yaprak) { dondur($0, aci: Double(i) * 360 / Double(n), merkez: merkez) } }
        return (cizgi, [])
    }

    /// Kenar süsü (390×160): sol yarı ve sağa aynası. İlk dönem özgün kanat süsü (yaprakları hafif dolu).
    public static func sus(_ t: DonemTasarimi) -> (cizgi: [YolKomutu], dolgu: [YolKomutu]) {
        let ayna = { (k: [YolKomutu]) in donustur(k) { Nokta(390 - $0.x, $0.y) } }
        if t.motif.isEmpty {
            let k = kanat()
            return (k.cizgi + ayna(k.cizgi), k.dolgu + ayna(k.dolgu))
        }
        let yol = SVGYolu.komutlar(d: t.motif)
        return (yol + ayna(yol), [])
    }

    /// `wing`: üç kıvrım, altı yaprak (translate + rotate) ve iki tomurcuk
    static func kanat() -> (cizgi: [YolKomutu], dolgu: [YolKomutu]) {
        var cizgi = SVGYolu.komutlar(d: "M-4 113Q41 80 36 44Q33 25 17 25Q7 25 8 35Q11 43 18 39Q23 34 17 31M22 86Q64 55 85 62T109 44Q108 35 99 40T102 49M-3 124Q23 118 35 97T72 84")
        let yaprak = SVGYolu.komutlar(d: "M0 0Q-10-14 1-23Q10-7 0 0Z M0 0V-15")
        var dolgu: [YolKomutu] = []
        for i in 0..<6 {
            let tx = Double(i * 12 + 32), ty = 72 - sin(Double(i) * 0.46) * 13
            let aci = Double(i * 12 - 33)
            let y = donustur(yaprak) { p in
                let d = dondur(p, aci: aci, merkez: Nokta(0, 0))
                return Nokta(d.x + tx, d.y + ty)
            }
            cizgi += y
            dolgu += y
        }
        cizgi += SVGYolu.komutlar(d: "M7 91Q3 66 19 51Q30 66 7 91ZM2 64Q18 57 8 48Q-4 42 2 64Z")
        return (cizgi, dolgu)
    }

    static func dondur(_ p: Nokta, aci: Double, merkez m: Nokta) -> Nokta {
        let r = aci * .pi / 180, c = cos(r), s = sin(r)
        let x = p.x - m.x, y = p.y - m.y
        return Nokta(m.x + x * c - y * s, m.y + x * s + y * c)
    }

    static func donustur(_ k: [YolKomutu], _ f: (Nokta) -> Nokta) -> [YolKomutu] {
        k.map {
            switch $0 {
            case let .git(a): return .git(f(a))
            case let .cizgi(a): return .cizgi(f(a))
            case let .egri(a, b, c): return .egri(f(a), f(b), f(c))
            case .kapat: return .kapat
            }
        }
    }

    /// 28 dönem, ders sırasıyla (`items`, `pathsByEra`)
    public static let hepsi: [DonemTasarimi] = [
        DonemTasarimi(sira: 0, akim: "Gotik", eser: "Meleklerle Çevrili Görkemli Meryem ile Çocuk İsa", sanatci: "Cimabue", mavi: 0x213e60, altin: 0x905a23,
                      odakX: 51, odakY: 30, yaprak: 8, bicim: 0, ipucu: "Yakından gördüğün parçayı tabloda bul.", tamGoster: false,
                      motif: ""),
        DonemTasarimi(sira: 1, akim: "Erken Rönesans", eser: "Vergi Parası", sanatci: "Masaccio", mavi: 0x893d28, altin: 0x805d35,
                      odakX: 46, odakY: 53, yaprak: 6, bicim: 1, ipucu: "Figürlerin bakışlarını ve el hareketlerini izle.", tamGoster: false,
                      motif: "M0 8L102 80L0 150M0 38L102 80L0 120M0 60L102 80L0 99M18 21V137M40 36V123M66 55V104"),
        DonemTasarimi(sira: 2, akim: "Kuzey Rönesansı", eser: "Arnolfini Portresi (Arnolfini Portrait)", sanatci: "van Eyck", mavi: 0x214f42, altin: 0x87562b,
                      odakX: 58, odakY: 34, yaprak: 12, bicim: 2, ipucu: "İki figürün arasındaki aynaya dikkat et.", tamGoster: false,
                      motif: "M0 14A67 67 0 0 1 0 148M0 20A61 61 0 0 1 0 142M0 35A46 46 0 0 1 0 127"),
        DonemTasarimi(sira: 3, akim: "Yüksek Rönesans", eser: "Son Akşam Yemeği", sanatci: "Leonardo", mavi: 0x494964, altin: 0x83592d,
                      odakX: 50, odakY: 52, yaprak: 3, bicim: 1, ipucu: "Duvar çizgilerinin buluştuğu noktayı bul.", tamGoster: true,
                      motif: "M0 12H70V148H0M0 20H62V140H0M0 80H95L0 24M95 80L0 136M25 20V140M50 20V140"),
        DonemTasarimi(sira: 4, akim: "Venedik Rönesansı", eser: "Kana'da Düğün", sanatci: "Veronese", mavi: 0x235563, altin: 0x975131,
                      odakX: 51, odakY: 57, yaprak: 10, bicim: 3, ipucu: "Kalabalığın ortasındaki müzisyenleri bul.", tamGoster: false,
                      motif: "M0 24H74M0 32H74M0 130H74M8 130V70A28 28 0 0 1 64 70V130M15 130V70A21 21 0 0 1 57 70V130M0 78H23M48 78H74"),
        DonemTasarimi(sira: 5, akim: "Maniyerizm", eser: "Satranç Oynayan Sanatçının Kız Kardeşlerinin Portresi", sanatci: "Anguissola", mavi: 0x763443, altin: 0x73532c,
                      odakX: 47, odakY: 45, yaprak: 5, bicim: 4, ipucu: "Bakışları satranç tahtasından yüzlere taşı.", tamGoster: false,
                      motif: "M-4 144C120 86 -18 10 53 16C96 20 57 108 34 73C9 35 109 48 79 121M0 141C88 100 -19 8 47 10"),
        DonemTasarimi(sira: 6, akim: "İtalyan Barok ve Caravaggizm", eser: "Aziz Matta'nın Çağrılışı", sanatci: "Caravaggio", mavi: 0x633429, altin: 0x8b5527,
                      odakX: 53, odakY: 55, yaprak: 12, bicim: 0, ipucu: "Işığın izlediği yolu takip et.", tamGoster: false,
                      motif: "M0 15L99 34M0 26L99 34M0 37L99 34M0 48L99 34M0 59L99 34M0 70L99 34M0 81L99 34M0 92L99 34M0 103L99 34M0 114L99 34M0 125L99 34M0 136L99 34M5 22H60V53H5ZM32 22V53M5 39H60"),
        DonemTasarimi(sira: 7, akim: "İspanyol Barok", eser: "Nedimeler (Las Meninas)", sanatci: "Velázquez", mavi: 0x483338, altin: 0x865228,
                      odakX: 50, odakY: 62, yaprak: 8, bicim: 4, ipucu: "Arka plandaki açık kapıyı bul.", tamGoster: false,
                      motif: "M0 17H70V143H0M0 23H64V137H0M0 33H54V127H0M0 44H43V116H0M0 59H29V101H0"),
        DonemTasarimi(sira: 8, akim: "Flaman Barok", eser: "I. Charles'ın Üç Pozisyonda Portresi", sanatci: "van Dyck", mavi: 0x393f58, altin: 0x854c39,
                      odakX: 51, odakY: 32, yaprak: 6, bicim: 2, ipucu: "Üç farklı açıdan aynı yüze bak.", tamGoster: false,
                      motif: "M0 126Q24 0 4 34M0 126Q31 14 4 34M0 126Q38 28 4 34M0 126Q45 42 4 34M0 126Q52 56 4 34M0 126Q59 70 4 34M0 126Q66 84 4 34M0 126Q73 98 4 34M0 126Q80 112 4 34"),
        DonemTasarimi(sira: 9, akim: "Hollanda Altın Çağı", eser: "Süt Boşaltan Kadın", sanatci: "Vermeer", mavi: 0x204d65, altin: 0x8b551f,
                      odakX: 49, odakY: 37, yaprak: 4, bicim: 1, ipucu: "Soldan gelen ışığın düştüğü yerleri bul.", tamGoster: false,
                      motif: "M0 16H62V142H0M0 23H55V135H0M27 23V135M0 60H55M0 100H55M0 135L55 100L0 60L55 23M0 23L55 60L0 100L55 135"),
        DonemTasarimi(sira: 10, akim: "Fransız Klasisizmi", eser: "Arkadya'da Ben de Varım (Et in Arcadia ego)", sanatci: "Poussin", mavi: 0x415744, altin: 0x87552e,
                      odakX: 51, odakY: 55, yaprak: 8, bicim: 0, ipucu: "Taşın üzerindeki yazıya uzanan eli bul.", tamGoster: false,
                      motif: "M0 30H74V37H0M0 43H61V50H0M0 119H61V126H0M0 132H74V139H0M11 50v69M18 50v69M25 50v69M32 50v69M39 50v69M46 50v69"),
        DonemTasarimi(sira: 11, akim: "Geç İtalyan Barok", eser: "Talih Alegorisi", sanatci: "Rosa", mavi: 0x304b47, altin: 0x8b4d35,
                      odakX: 52, odakY: 36, yaprak: 9, bicim: 3, ipucu: "Kumaş kıvrımlarının yönünü izle.", tamGoster: false,
                      motif: "M0 138C106 104 78 9 22 24S5 101 34 74S14 49 20 68M0 132C106 104 78 18 22 24S5 101 34 74S14 49 20 68M0 126C106 104 78 27 22 24S5 101 34 74S14 49 20 68M0 120C106 104 78 36 22 24S5 101 34 74S14 49 20 68M0 114C106 104 78 45 22 24S5 101 34 74S14 49 20 68"),
        DonemTasarimi(sira: 12, akim: "Rokoko", eser: "Salıncak (L'Escarpolette)", sanatci: "Fragonard", mavi: 0x843f59, altin: 0x775127,
                      odakX: 50, odakY: 58, yaprak: 5, bicim: 3, ipucu: "Havada süzülen ayakkabıyı bul.", tamGoster: false,
                      motif: "M0 140Q81 116 42 81C-6 41 75 10 63 44S23 38 53 30M1 129Q43 87 15 70T30 27M0 118C59 121 100 64 59 69S64 113 69 87M0 105Q49 92 13 82"),
        DonemTasarimi(sira: 13, akim: "Neoklasisizm", eser: "Horas Kardeşlerin Yemini (Le Serment des Horaces)", sanatci: "David", mavi: 0x703329, altin: 0x78532c,
                      odakX: 48, odakY: 44, yaprak: 6, bicim: 1, ipucu: "Kılıçlarla uzanan kolları takip et.", tamGoster: false,
                      motif: "M0 43L12 28L81 43H0V50H76M6 54H61V60H6M6 113H61V121H6M0 125H74V131H0M12 60v53h6V60M25 60v53h6V60M38 60v53h6V60M51 60v53h6V60"),
        DonemTasarimi(sira: 14, akim: "Romantizm", eser: "Sis Denizi Üzerinde Gezgin (Der Wanderer über dem Nebelmeer)", sanatci: "Friedrich", mavi: 0x354f61, altin: 0x755538,
                      odakX: 50, odakY: 42, yaprak: 7, bicim: 2, ipucu: "Sis arasından yükselen kayaları bul.", tamGoster: false,
                      motif: "M-5 30l19 -11 12 9 17 -14 15 13 28 5M-5 49l19 -11 12 9 17 -14 15 13 28 5M-5 68l19 -11 12 9 17 -14 15 13 28 5M-5 87l19 -11 12 9 17 -14 15 13 28 5M-5 106l19 -11 12 9 17 -14 15 13 28 5"),
        DonemTasarimi(sira: 15, akim: "Prerafaelitler", eser: "Ophelia", sanatci: "Millais", mavi: 0x275640, altin: 0x89472e,
                      odakX: 42, odakY: 58, yaprak: 5, bicim: 0, ipucu: "Suyun yüzeyindeki çiçekleri ara.", tamGoster: false,
                      motif: "M0 145Q73 57 25 24M24 106Q-6 103 11 78Q30 85 24 106M36 74Q40 43 67 49Q68 71 36 74M32 96Q63 69 76 112Q56 126 32 96M30 35Q4 57 8 22Q25 10 30 35"),
        DonemTasarimi(sira: 16, akim: "Akademizm ve Oryantalizm", eser: "I. Napolyon İmparatorluk Tahtında", sanatci: "Ingres", mavi: 0x6c2a39, altin: 0x885623,
                      odakX: 50, odakY: 31, yaprak: 12, bicim: 0, ipucu: "Tahtın dairesel hatlarını izle.", tamGoster: false,
                      motif: "M0 16A65 63 0 0 1 0 142M0 25A58 54 0 0 1 0 133M0 34A51 45 0 0 1 0 124M0 43A44 36 0 0 1 0 115M0 52A37 27 0 0 1 0 106M0 61A30 18 0 0 1 0 97"),
        DonemTasarimi(sira: 17, akim: "Barbizon ve Realizm", eser: "Başak Toplayanlar (Des glaneuses)", sanatci: "Millet", mavi: 0x694831, altin: 0x695324,
                      odakX: 52, odakY: 55, yaprak: 6, bicim: 4, ipucu: "Üç figürün duruşlarını karşılaştır.", tamGoster: false,
                      motif: "M0 145L53 27M13 116q-23 -7 -11 -24q13 6 11 24q21 6 28 -7q-14 -11 -28 7M19 103q-23 -7 -11 -24q13 6 11 24q21 6 28 -7q-14 -11 -28 7M25 90q-23 -7 -11 -24q13 6 11 24q21 6 28 -7q-14 -11 -28 7M31 77q-23 -7 -11 -24q13 6 11 24q21 6 28 -7q-14 -11 -28 7M37 64q-23 -7 -11 -24q13 6 11 24q21 6 28 -7q-14 -11 -28 7M43 51q-23 -7 -11 -24q13 6 11 24q21 6 28 -7q-14 -11 -28 7"),
        DonemTasarimi(sira: 18, akim: "Empresyonizm", eser: "İzlenim, Gün Doğumu (Impression, soleil levant)", sanatci: "Monet", mavi: 0x265a62, altin: 0x9c4426,
                      odakX: 55, odakY: 49, yaprak: 9, bicim: 2, ipucu: "Güneşin sudaki yansımasını bul.", tamGoster: false,
                      motif: "M7 55A21 21 0 1 0 49 55A21 21 0 1 0 7 55M0 74h60m6 0h10M7 80h57m6 0h10M14 86h54m6 0h10M0 92h51m6 0h10M7 98h48m6 0h10M14 104h45m6 0h10M0 110h42m6 0h10M7 116h39m6 0h10M14 122h36m6 0h10M0 128h33m6 0h10"),
        DonemTasarimi(sira: 19, akim: "Ukiyo-e (Japon baskısı)", eser: "Kanagawa Açıklarında Büyük Dalga (Kanagawa oki nami ura)", sanatci: "Hokusai", mavi: 0x153f68, altin: 0x85502b,
                      odakX: 43, odakY: 50, yaprak: 3, bicim: 3, ipucu: "Dalganın altında kalan Fuji’yi bul.", tamGoster: false,
                      motif: "M0 79q27 -67 54 0T108 79M0 91q27 -67 54 0T108 91M0 103q27 -67 54 0T108 103M0 115q27 -67 54 0T108 115M0 127q27 -67 54 0T108 127"),
        DonemTasarimi(sira: 20, akim: "Post-Empresyonizm", eser: "Yıldızlı Gece", sanatci: "van Gogh", mavi: 0x293f78, altin: 0x80581a,
                      odakX: 54, odakY: 41, yaprak: 10, bicim: 2, ipucu: "Gökyüzündeki kıvrımları takip et.", tamGoster: false,
                      motif: "M0 138C101 119 80 25 33 39S8 102 33 85S17 59 22 77M0 130C101 119 80 20 33 39S8 102 33 85S17 59 22 77M0 122C101 119 80 15 33 39S8 102 33 85S17 59 22 77M0 114C101 119 80 10 33 39S8 102 33 85S17 59 22 77M0 106C101 119 80 5 33 39S8 102 33 85S17 59 22 77"),
        DonemTasarimi(sira: 21, akim: "Sembolizm", eser: "Ölüler Adası", sanatci: "Böcklin", mavi: 0x354941, altin: 0x81512c,
                      odakX: 49, odakY: 51, yaprak: 6, bicim: 0, ipucu: "Kayalıkların arasındaki kayığı bul.", tamGoster: false,
                      motif: "M0 129H83M0 136H61M0 119H72M15 119Q-4 88 15 23Q31 87 15 119M39 119Q19 71 39 10Q59 83 39 119M60 119Q43 89 60 52Q74 89 60 119"),
        DonemTasarimi(sira: 22, akim: "Art Nouveau ve Viyana Secession", eser: "Öpücük (Der Kuss)", sanatci: "Klimt", mavi: 0x4e4a25, altin: 0x815020,
                      odakX: 49, odakY: 12, yaprak: 4, bicim: 1, ipucu: "Kumaştaki kare ve daireleri karşılaştır.", tamGoster: false,
                      motif: "M3 25h17v21h-17Zm4 5h9v11h-9ZM24 25h17v21h-17Zm4 5h9v11h-9ZM45 25h17v21h-17Zm4 5h9v11h-9ZM3 51h17v21h-17Zm4 5h9v11h-9ZM24 51h17v21h-17Zm4 5h9v11h-9ZM45 51h17v21h-17Zm4 5h9v11h-9ZM3 77h17v21h-17Zm4 5h9v11h-9ZM24 77h17v21h-17Zm4 5h9v11h-9ZM45 77h17v21h-17Zm4 5h9v11h-9ZM3 103h17v21h-17Zm4 5h9v11h-9ZM24 103h17v21h-17Zm4 5h9v11h-9ZM45 103h17v21h-17Zm4 5h9v11h-9Z"),
        DonemTasarimi(sira: 23, akim: "Ekspresyonizm", eser: "Çığlık (The Scream)", sanatci: "Munch", mavi: 0x813e32, altin: 0x364d61,
                      odakX: 49, odakY: 48, yaprak: 7, bicim: 3, ipucu: "Gökyüzüyle figürün çizgilerini karşılaştır.", tamGoster: false,
                      motif: "M0 22c34 25 43 -8 79 27M0 39c34 25 43 -8 79 27M0 56c34 25 43 -8 79 27M0 73c34 25 43 -8 79 27M0 90c34 25 43 -8 79 27M0 107c34 25 43 -8 79 27"),
        DonemTasarimi(sira: 24, akim: "Kübizm", eser: "Guernica", sanatci: "Picasso", mavi: 0x363640, altin: 0x695348,
                      odakX: 50, odakY: 50, yaprak: 4, bicim: 4, ipucu: "Üstteki ampulü ve göz biçimini bul.", tamGoster: true,
                      motif: "M0 10L63 47L0 88L83 136L12 110L36 28L67 118L0 150M0 46L80 75L0 115L66 26L0 65"),
        DonemTasarimi(sira: 25, akim: "Dada", eser: "Weimar Cumhuriyeti'nin Bira Göbeğini Mutfak Bıçağıyla Kesmek", sanatci: "Höch", mavi: 0x643a26, altin: 0x60503a,
                      odakX: 50, odakY: 42, yaprak: 8, bicim: 1, ipucu: "Kolajda fotoğraf ve yazının izini sür.", tamGoster: false,
                      motif: "M0 15L62 40L27 134L0 118M0 58L52 19L71 76L0 116M5 50L35 44L47 117L17 123Z"),
        DonemTasarimi(sira: 26, akim: "Sürrealizm", eser: "Belleğin Azmi (The Persistence of Memory)", sanatci: "Dalí", mavi: 0x20525a, altin: 0x8c5329,
                      odakX: 47, odakY: 55, yaprak: 5, bicim: 2, ipucu: "Eriyen saatlerde zamanın izini sür.", tamGoster: false,
                      motif: "M0 50C14 8 61 28 55 58S70 125 42 127S41 78 18 81S-9 63 0 50M22 37L25 58L43 49M4 54H12M32 89L39 90M43 110H50"),
        DonemTasarimi(sira: 27, akim: "Savaş sonrası figürasyon", eser: "Çarmıha Geriliş'in Dibindeki Figürler İçin Üç Çalışma (Three Studies for Figures at the Base of a Crucifixion)", sanatci: "Bacon", mavi: 0x79372c, altin: 0x6f4934,
                      odakX: 49, odakY: 48, yaprak: 3, bicim: 4, ipucu: "Üç paneldeki figürleri karşılaştır.", tamGoster: true,
                      motif: "M0 26H67V138H0M21 26V138M44 26V138M0 91Q6 36 14 88T38 80T61 67"),
    ]
}
