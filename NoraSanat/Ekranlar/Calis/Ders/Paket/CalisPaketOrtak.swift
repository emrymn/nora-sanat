// Z22c · Çalış paketinin (Atlas-Claude-Dore 02-Calis) ekranlarının ortak parçaları: eserin katalog kaydı ve görseli,
// dönemin renkleri (designs.json: zemin, metin, çizgi).
import NoraCekirdek
import SwiftUI
import UIKit

@MainActor
enum PaketEseri {
    /// Görüntüleyici kaydı: katalogdaki eser (paketteki görsel başta); katalogda yoksa nil
    static func eser(_ e: DonemEseri, katalog: SiteKatalogu?) -> Eser? {
        if let p = e.paketEseri { return p }
        guard let katalog, let sid = e.sanatci else { return nil }
        return e.katalogEseri(katalog.eserler(sid), adresler: katalog.gorsel)
    }

    /// Ekrandaki görselin adresi (yerel adla, 1280'lik kopya)
    static func adres(_ e: DonemEseri, katalog: SiteKatalogu?) -> URL? {
        guard let katalog, let g = e.gorsel else { return nil }
        return URL(string: katalog.gorsel.yuruyusAdresleri(ad: g, buyuk: nil).kucuk)
    }
}

/// Dönemin renkleri (`--bg`, `--fg`, `--trim`). Koyu temada açık zeminli dönemler koyu zemine döner: metin rengi
/// koyulaşıp zemin olur, zemin metin olur.
struct PaketRenkleri {
    let zemin: Color
    let metin: Color
    let cizgi: Color
    /// `--hair`: çizginin %42'si
    let ince: Color
    /// Ana sayfadaki karışımlar için (`color-mix`)
    let zeminRGBA: RGBA
    let cizgiRGBA: RGBA

    init(_ g: CalisDonemi.Gorunus, koyu: Bool) {
        var z = RGBA(css: g.zemin) ?? RGBA(0.08, 0.16, 0.26)
        var m = RGBA(css: g.metin) ?? RGBA(0.98, 0.91, 0.72)
        let c = RGBA(css: g.cizgi) ?? RGBA(0.86, 0.67, 0.33)
        if koyu, Self.parlaklik(z) > Self.parlaklik(m) {
            let eski = z
            z = RGBA(m.r * 0.55, m.g * 0.55, m.b * 0.55)
            m = eski
        }
        zemin = Color(z)
        metin = Color(m)
        cizgi = Color(c)
        ince = Color(c, 0.42)
        zeminRGBA = z
        cizgiRGBA = c
    }

    static func parlaklik(_ c: RGBA) -> Double { 0.299 * c.r + 0.587 * c.g + 0.114 * c.b }
}

/// Görsel yoksa (katalogda olmayan eser ya da çevrimdışı) adıyla boş çerçeve; görsel uydurulmaz
struct PaketGorselYok: View {
    let ad: String
    let sanatci: String
    var renk: Color = .white

    var body: some View {
        VStack(spacing: 4) {
            Text(ad)
                .font(Yazi.okuma(17, italik: true))
                .multilineTextAlignment(.center)
            Text(sanatci)
                .font(Yazi.giris(12))
                .opacity(0.75)
        }
        .foregroundStyle(renk)
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
    }
}
