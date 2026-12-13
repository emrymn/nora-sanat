// Kaynak: Atlas-Sanatci-Guncel paketi, 02-Portre (Claude.txt; LorenzettiYeni.html `#cover`, `#hero`, `#medal`,
// `#flourish`, `pattern`, `decorate()`, `data-art`; LorenzettiYeni.jpg sağdaki görünüm; portreler.json). Sitede yok; Z5d.
// Düşük kaliteli ya da kötü kırpılmış portrelerde tam ekran kapağın yerine küçük portre kapağı: üstte sanatçının kendi
// eseri, ortada madalyon (ya da çerçevesiz gravür), iki yanda döneme göre ince çizgi motifleri.
import Foundation

public enum PortreKapagi {
    /// Kapak düzeni
    public enum Duzen: Equatable, Sendable {
        /// Mevcut tam ekran portre (net, iyi kadrajlı portreler aynen kalır)
        case tamEkran
        /// Küçük portre: üstte eser, ortada portre
        case kucuk(Madalyon)
    }

    /// Küçük kapakta portrenin biçimi
    public enum Madalyon: Equatable, Sendable {
        /// Oval madalyon (ince altın halkalı)
        case oval
        /// Gravürün kendi süslemeleri: dış kare çerçeve yok, kâğıt zemine karışır (`data-art="0"`)
        case gravur
    }

    /// Neden küçük kapak? (portreler.json `gerekce`)
    public enum Neden: String, Equatable, Sendable {
        case cerceveliGravur = "Çerçeveli gravür"
        case yuzKenarda = "Yüz kenara çok yakın"
        case grenli = "Yumuşak veya grenli"
        case ozgunSinir = "Özgün sınırı koru"
        case zayifKontrast = "Zayıf kontrast"
        case yuzKucuk = "Yüz küçük veya kenarda"
        case dusukCozunurluk = "Düşük çözünürlük"
    }

    /// Sanatçı kimliğiyle ayrı tercih (portreler.json'da "Küçük portre önerisi" olanlar; görsel inceleme). Listede olmayan
    /// sanatçıya yalnız çözünürlük kuralı uygulanır: bütün sanatçılara aynı tercih verilmez.
    public static let tercihler: [String: Neden] = [
        "cimabue": .cerceveliGravur, "duccio-di-buoninsegna": .cerceveliGravur, "simone-martini": .cerceveliGravur,
        "pietro-lorenzetti": .cerceveliGravur, "ambrogio-lorenzetti": .cerceveliGravur,
        "gentile-da-fabriano": .cerceveliGravur, "rogier-van-der-weyden": .cerceveliGravur,
        "marcantonio-raimondi": .cerceveliGravur, "daniele-da-volterra": .cerceveliGravur,
        "rosso-fiorentino": .cerceveliGravur, "canaletto": .cerceveliGravur,
        "masaccio": .yuzKenarda, "andrea-mantegna": .yuzKenarda, "fra-angelico": .yuzKenarda,
        "hans-holbein-genc": .yuzKenarda, "johannes-vermeer": .yuzKenarda, "louis-le-vau": .yuzKenarda,
        "emil-nolde": .yuzKenarda, "hannah-hoch": .yuzKenarda, "jean-arp": .yuzKenarda,
        "piero-della-francesca": .grenli, "jacopo-pontormo": .grenli, "agnolo-bronzino": .grenli,
        "john-constable": .grenli, "dante-gabriel-rossetti": .grenli, "paul-cezanne": .grenli, "joan-miro": .grenli,
        "leon-battista-alberti": .ozgunSinir, "donato-bramante": .ozgunSinir, "correggio": .ozgunSinir,
        "andre-charles-boulle": .ozgunSinir, "pierre-auguste-renoir": .ozgunSinir,
        "hans-baldung-grien": .zayifKontrast, "leonardo-da-vinci": .zayifKontrast, "mattia-preti": .zayifKontrast,
        "caspar-david-friedrich": .zayifKontrast, "katsushika-hokusai": .zayifKontrast,
        "charles-le-brun": .yuzKucuk, "utagawa-hiroshige": .yuzKucuk, "paul-signac": .yuzKucuk,
        "henri-de-toulouse-lautrec": .yuzKucuk, "fernand-khnopff": .yuzKucuk,
        "pablo-picasso": .dusukCozunurluk,
    ]

    /// Büyütme oranı bunu aşarsa küçük kapak (Claude.txt: "oranların büyüğü 3'ü aştığında")
    public static let esik = 3.0
    /// Kalibrasyon: 3x ekranlarda portre 2x yoğunlukta yeterince net görünür. Sitenin 600 × 792 portreleri 393 × 852
    /// pt'lik iPhone'da 2,15 büyür (tam ekran kalır); Picasso'nun 278 × 367'si 4,64 (küçük kapak). 3x yoğunlukla bütün
    /// portreler 3,23'te eşiği aşardı.
    public static let enCokYogunluk = 2.0
    /// Sitenin portreleri 600 × 792 kırpılır (`gorseller/portre`); künyede yalnız genişlik (`portre_en`) var
    public static let portreOrani = 792.0 / 600.0

    /// Kaynağın gerçek boyutu: künyedeki genişlik ve sitenin portre oranı
    public static func kaynakBoyutu(portreEn: Double?) -> (w: Double, h: Double)? {
        guard let en = portreEn, en > 0 else { return nil }
        return (en, (en * portreOrani).rounded())
    }

    /// Hedef ekranı doldurmak için gereken piksel genişliği ve yüksekliği, kaynağın boyutlarına ayrı ayrı bölünür; büyüğü
    public static func buyutme(kaynak: (w: Double, h: Double), hedef: (w: Double, h: Double), olcek: Double) -> Double {
        guard kaynak.w > 0, kaynak.h > 0 else { return .infinity }
        let d = min(max(olcek, 1), enCokYogunluk)
        return max(hedef.w * d / kaynak.w, hedef.h * d / kaynak.h)
    }

    /// Kapak düzeni. Karar yalnız veriden verilir (görsel inmeden): yüksek çözünürlüklü dosya gelince düzen değişmez.
    /// - portreVar: künyede portre var mı (yoksa mevcut tam ekran kapak eserle açılır)
    /// - hedef: kapağın nokta (pt) boyutu, olcek: ekran ölçeği
    public static func duzen(sanatci id: String, portreVar: Bool, portreEn: Double?,
                             hedef: (w: Double, h: Double), olcek: Double) -> Duzen {
        guard portreVar else { return .tamEkran }
        if let n = tercihler[id] { return .kucuk(n == .cerceveliGravur ? .gravur : .oval) }
        if let k = kaynakBoyutu(portreEn: portreEn), buyutme(kaynak: k, hedef: hedef, olcek: olcek) > esik {
            return .kucuk(.oval)
        }
        return .tamEkran
    }
}

// MARK: Motifler

/// Küçük kapakta madalyonun iki yanındaki ince çizgi motifleri (`pattern`, 390 × 122 viewBox). Sol yol solda çizilir;
/// sağ yol yoksa sol yol aynalanır. Sanatçının akımına göre seçilir.
public enum PortreMotifi: Int, CaseIterable, Sendable {
    /// Gotik kemerler ve kubbeler (`data-art="0"`)
    case kemerler
    /// Kırık düzlemler ve göz (Kübizm, `1`)
    case kirikDuzlem
    /// Masa, figürler, natürmort (Post-Empresyonizm, `2`)
    case masa
    /// Tepeler, ağaçlar, kent (Erken Rönesans, `3`)
    case manzara

    public static let kutu = (w: 390.0, h: 122.0)

    public var sol: String {
        switch self {
        case .kemerler: "M0 106V37Q15 30 26 12Q37 30 52 37V106M4 106V40Q17 32 26 19Q37 32 48 40V106M52 106V50Q64 42 75 27Q85 43 98 50V106M56 106V53Q69 44 75 34Q81 45 94 53V106M98 106V65L113 45L128 65V106M0 72H52M0 76H52M52 81H98M52 85H98M8 106V75A18 18 0 0 1 44 75V106M60 106V85A15 15 0 0 1 90 85V106M103 106V83A10 10 0 0 1 123 83V106M15 52L26 36L37 52M26 37V55M20 43H32M68 63L75 51L82 63M0 106H135M0 110H120M0 114H101"
        case .kirikDuzlem: "M0 32L14 65L40 70L28 48L52 55Q64 68 83 59L100 44L95 70L72 79L67 106L37 101L42 83L30 65M40 71L73 77L53 91ZM45 78L51 76L54 82ZM54 95L40 96L61 102M0 88L32 109L74 104L115 66L89 112L124 101"
        case .masa: "M0 85Q42 74 128 105M0 91Q43 80 112 106M25 86L17 49L54 39L57 51M22 54L52 46M42 89L35 59L71 47L88 95M48 89L41 63L68 54L82 93M53 70Q48 61 58 66Q65 57 65 69L61 80ZM91 92L103 78L115 96M0 105L102 112"
        case .manzara: "M0 69L19 52L34 66L58 46L78 69L92 62L124 93M0 57L19 46L34 61M0 82Q34 68 62 81T128 97M0 92Q45 74 75 96L108 104M12 92L15 49M12 85Q-1 65 16 29Q33 57 12 85M45 103L47 78M45 98Q32 84 45 62Q60 79 45 98M0 112Q61 89 123 110"
        }
    }

    /// Sağdaki yol (nil: sol yol aynalanır)
    public var sag: String? {
        switch self {
        case .kemerler: nil
        case .kirikDuzlem: "M267 98L316 61L370 103L390 56M280 68Q318 29 366 63Q331 99 280 68ZM310 64A13 13 0 1 0 336 64A13 13 0 1 0 310 64M317 63A6 6 0 1 0 329 63A6 6 0 1 0 317 63M299 53L284 37M311 48L306 29M325 46L330 24M342 50L354 34M355 57L384 45M357 74L388 91L366 110L314 94"
        case .masa: "M264 103Q326 78 390 86M275 106Q326 84 390 92M319 90L337 42L374 55L362 85M325 89L340 49L368 58L357 86M339 71L349 62L352 75L342 81ZM293 97L299 59L315 61L313 88M300 59L304 53L307 35H314L313 54L315 61M306 39H314M298 72L314 74M290 112L390 102"
        case .manzara: "M264 104L295 81L310 85V60L339 42L377 57V105M310 60L350 70L377 57M350 70V111M318 101V78Q330 66 332 82V108M359 84V75L368 69V79ZM333 57V26L346 16L359 29V50M333 27L347 32L359 29M347 32V45M277 110L303 99L349 112L390 96M350 110L390 102M377 62L390 55M275 90L294 69L310 73"
        }
    }

    /// Çizgi rengi (Gündüz; `#cover[data-art] #flourish{color}`)
    public var renk: String {
        switch self {
        case .kemerler: "#9e5825"
        case .kirikDuzlem: "#455467"
        case .masa: "#446757"
        case .manzara: "#a14f25"
        }
    }

    /// Sanatçının akımına göre motif: Orta Çağ ve antik yapılar kemer, modern kırılmalar düzlem, ışık ve masa başı
    /// resim natürmort, Rönesans'tan Realizm'e manzara ve kent.
    public static func motif(akim: String) -> PortreMotifi {
        let a = akim.lowercased(with: Locale(identifier: "tr_TR"))
        let kemer = ["gotik", "romanesk", "antik", "bizans", "orta çağ", "ortaçağ"]
        let kirik = ["kübizm", "dada", "sürrealizm", "ekspresyonizm", "fütürizm", "soyut", "savaş sonrası", "art nouveau",
                     "sembolizm"]
        let masa = ["empresyonizm", "post-empresyonizm", "ukiyo-e", "hollanda altın çağı", "realizm", "barbizon"]
        if kemer.contains(where: { a.contains($0) }) { return .kemerler }
        if kirik.contains(where: { a.contains($0) }) { return .kirikDuzlem }
        if masa.contains(where: { a.contains($0) }) { return .masa }
        return .manzara
    }
}
