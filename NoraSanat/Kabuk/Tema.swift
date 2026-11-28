import CoreText
import NoraCekirdek
import SwiftUI
import UIKit

/// Uygulamanın teması (ISLER.md K5): sitenin renkleri ve yazı tipleri.
///
/// - Renkler: Z2c-2'den beri siteden okunmaz; `TemaHesabi` ayarlardan ve günün tablosundan sitenin kurallarıyla
///   hesaplar (renkli Gündüz ve tablonun vurgusu dahil). İlk hesaba kadar css/app.css'teki sabit tablo (`TemaRenkleri.gece`).
/// - Ekranlar `@Environment(TemaDeposu.self) var tema` ile okur: `Color(tema.renkler.murekkep)`, `Yazi.serif(28)`.
@MainActor
@Observable
final class TemaDeposu {
    static let shared = TemaDeposu()

    /// Sitenin renk değişkenleri
    private(set) var renkler: TemaRenkleri = .gece
    /// Sitenin görünüş ayarları (tema, hareket, yazı)
    private(set) var ayar = TemaAyari()
    /// Sitenin `theme-color`'ı (`temaZemini()`): pencerenin zemini ve durum çubuğu
    private(set) var siteRengi = UIColor(TemaRenkleri.gece.zemin)
    /// Z3m: renkli Gündüz paleti (ekranın kendi vurgusu `EkranRengi` bununla aynı temayı yeniden hesaplar)
    private(set) var gunduz: GunduzPaleti?

    init() {}

    /// Z3m: bir ekranın kendi rengi (`EkranRengi`): temanın aynısı, vurgu o ekranın eserinden
    init(renkler: TemaRenkleri, ayar: TemaAyari, siteRengi: UIColor, gunduz: GunduzPaleti?) {
        self.renkler = renkler; self.ayar = ayar; self.siteRengi = siteRengi; self.gunduz = gunduz
    }

    /// Durum çubuğu ve sistem öğeleri koyu zemine göre mi
    var koyu: Bool {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        siteRengi.getRed(&r, green: &g, blue: &b, alpha: &a)
        return 0.299 * r + 0.587 * g + 0.114 * b < 0.5
    }

    /// `TemaHesabi`'nın sonucu
    func uygula(_ r: TemaRenkleri, ayar a: TemaAyari, zemin: RGBA, gunduz g: GunduzPaleti? = nil) {
        if a != ayar { ayar = a }
        if g != gunduz { gunduz = g }
        if r != renkler { renkler = r }
        let yeni = UIColor(zemin)
        if !yeni.isEqual(siteRengi) { siteRengi = yeni }
    }
}

extension Color {
    init(_ c: RGBA) { self.init(.sRGB, red: c.r, green: c.g, blue: c.b, opacity: c.a) }
}

extension UIColor {
    convenience init(_ c: RGBA) { self.init(red: c.r, green: c.g, blue: c.b, alpha: c.a) }
}

// MARK: - Yazı tipleri

/// Uygulamanın yazı tipleri (NoraSanat/YaziTipleri, OFL). Z4k–Z4n: Emre üç takımın (sitenin Bodoni/Newsreader/Archivo,
/// v0'daki Playfair/EB Garamond/Outfit ve Syne/EB Garamond/Jost) ekran görüntülerinden parça parça seçti; bu "karma"
/// tek takım oldu (Ayarlar'daki deneme seçeneği kalktı). Hangi yüzün nerede kullanıldığı `Aile.yuz`'da.
/// Değişken yazı tipleri ağırlık (`wght`) ve, Bodoni ile Newsreader'da, optik boyut (`opsz`) ekseniyle verilir. Boyut
/// Dinamik Yazı'yla ölçeklenir (`stil`). Yazı tipi yüklenemezse sistemin benzeri (serif / varsayılan) kullanılır.
/// Tek bir yazı tipi yüzü: dosyadaki adları ve değişken eksenlerinin sınırları (fvar)
struct YaziYuzu {
    let duz: String
    let italik: String?            // yoksa eğilerek üretilir
    let agirlikAraligi: ClosedRange<CGFloat>
    var optikAraligi: ClosedRange<CGFloat>? = nil

    func ad(italik i: Bool) -> String { i ? (italik ?? duz) : duz }
    var italikVar: Bool { italik != nil }

    static let bodoni = YaziYuzu(duz: "BodoniModa-Regular", italik: "BodoniModa-Italic", agirlikAraligi: 400...900, optikAraligi: 6...96)
    static let newsreader = YaziYuzu(duz: "Newsreader16pt-Regular", italik: "Newsreader16pt-Italic", agirlikAraligi: 200...800, optikAraligi: 6...72)
    static let playfair = YaziYuzu(duz: "PlayfairDisplay-Regular", italik: "PlayfairDisplay-Italic", agirlikAraligi: 400...900)
    static let ebGaramond = YaziYuzu(duz: "EBGaramond-Regular", italik: "EBGaramond-Italic", agirlikAraligi: 400...800)
    static let outfit = YaziYuzu(duz: "Outfit-Thin", italik: nil, agirlikAraligi: 100...900)
    static let jost = YaziYuzu(duz: "Jost-Regular", italik: "Jost-Italic", agirlikAraligi: 100...900)
}

enum Yazi {
    enum Aile {
        case serif, sans, okuma

        /// Z4k · karma (Emre üç takımın ekran görüntülerinden parça parça seçti; Z4n'de tek takım):
        /// - büyük adlar (serif ≥ 28: sanatçı adı) → Bodoni Moda; küçük başlıklar (dizi satırı, eser adı) → Playfair Display
        /// - okuma başlıkları (okuma ≥ 24: hikâye başlığı) → Newsreader; okuma metni → EB Garamond
        /// - arayüz (künye satırları, etiketler) → Jost; hikâyenin giriş cümlesi (`Yazi.giris`) → Outfit
        func yuz(boyut: CGFloat) -> YaziYuzu {
            switch self {
            case .serif: return boyut >= 28 ? .bodoni : .playfair
            case .okuma: return boyut >= 24 ? .newsreader : .ebGaramond
            case .sans: return .jost
            }
        }
    }

    private static let wght = 0x7767_6874 as NSNumber   // 'wght'
    private static let opsz = 0x6F70_737A as NSNumber   // 'opsz'
    private static var kayitli = false

    /// Uygulamayla gelen yazı tiplerini bu süreç için kaydeder (açılışta bir kez)
    static func kaydet() {
        guard !kayitli else { return }
        kayitli = true
        for url in Bundle.main.urls(forResourcesWithExtension: "ttf", subdirectory: nil) ?? [] {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }

    /// Yazı tipi yüklendi mi (DEBUG tema ekranı gösterir)
    static func yuklu(_ aile: Aile) -> Bool { UIFont(name: aile.yuz(boyut: 17).ad(italik: false), size: 12) != nil }

    static func uiFont(_ aile: Aile, _ boyut: CGFloat, agirlik: CGFloat = 400, italik: Bool = false) -> UIFont {
        uiFont(aile.yuz(boyut: boyut), boyut, agirlik: agirlik, italik: italik, serifYedek: aile != .sans)
    }

    static func uiFont(_ aile: YaziYuzu, _ boyut: CGFloat, agirlik: CGFloat = 400, italik: Bool = false,
                       serifYedek: Bool = false) -> UIFont {
        kaydet()
        let ad = aile.ad(italik: italik)
        guard UIFont(name: ad, size: boyut) != nil else {
            let sistem = UIFont.systemFont(ofSize: boyut, weight: sistemAgirligi(agirlik))
            var tanim = sistem.fontDescriptor
            if serifYedek, let s = tanim.withDesign(.serif) { tanim = s }
            if italik, let i = tanim.withSymbolicTraits(.traitItalic) { tanim = i }
            return UIFont(descriptor: tanim, size: boyut)
        }
        var eksen: [NSNumber: CGFloat] = [wght: min(max(agirlik, aile.agirlikAraligi.lowerBound), aile.agirlikAraligi.upperBound)]
        if let o = aile.optikAraligi { eksen[opsz] = min(max(boyut, o.lowerBound), o.upperBound) }
        let tanim = UIFontDescriptor(fontAttributes: [
            .name: ad,
            UIFontDescriptor.AttributeName(rawValue: kCTFontVariationAttribute as String): eksen,
        ])
        // Z3l: Archivo'nun eğik hali yok; tarayıcı `<i>`'yi eğerek üretir (WebKit: 14°). Uygulamada `.italic()` özel yazı
        // tipinde hiçbir şey yapmıyordu (Galeri "Arkadaki eser"de eser adı düz kalıyordu).
        if italik, !aile.italikVar {
            let egik = tanim.withMatrix(CGAffineTransform(a: 1, b: 0, c: tan(14 * .pi / 180), d: 1, tx: 0, ty: 0))
            return UIFont(descriptor: egik, size: boyut)
        }
        return UIFont(descriptor: tanim, size: boyut)
    }

    private static func sistemAgirligi(_ w: CGFloat) -> UIFont.Weight {
        switch w {
        case ..<250: return .light
        case ..<450: return .regular
        case ..<550: return .medium
        case ..<650: return .semibold
        default: return .bold
        }
    }

    /// `boyut` CSS pikseli (= nokta); `stil` Dinamik Yazı ölçeği için
    static func font(_ aile: Aile, _ boyut: CGFloat, agirlik: CGFloat = 400, italik: Bool = false,
                     stil: UIFont.TextStyle = .body) -> Font {
        Font(UIFontMetrics(forTextStyle: stil).scaledFont(for: uiFont(aile, boyut, agirlik: agirlik, italik: italik)))
    }

    /// Hikâyenin giriş cümlesi (alt başlık): Outfit
    static func giris(_ boyut: CGFloat, agirlik: CGFloat = 400, stil: UIFont.TextStyle = .body) -> Font {
        return Font(UIFontMetrics(forTextStyle: stil).scaledFont(for: uiFont(.outfit, boyut, agirlik: agirlik)))
    }

    /// Bodoni Moda (sitede başlıklar 400–500)
    static func serif(_ boyut: CGFloat, agirlik: CGFloat = 400, italik: Bool = false, stil: UIFont.TextStyle = .title2) -> Font {
        font(.serif, boyut, agirlik: agirlik, italik: italik, stil: stil)
    }

    /// Archivo (arayüz; sitede 400–700)
    static func sans(_ boyut: CGFloat, agirlik: CGFloat = 400, italik: Bool = false, stil: UIFont.TextStyle = .body) -> Font {
        font(.sans, boyut, agirlik: agirlik, italik: italik, stil: stil)
    }

    /// Newsreader (okuma metni; sitede 400–500)
    static func okuma(_ boyut: CGFloat, agirlik: CGFloat = 400, italik: Bool = false, stil: UIFont.TextStyle = .body) -> Font {
        font(.okuma, boyut, agirlik: agirlik, italik: italik, stil: stil)
    }
}
