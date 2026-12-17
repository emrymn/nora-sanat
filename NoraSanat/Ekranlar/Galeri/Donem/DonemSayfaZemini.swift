// Z21: dönem sayfasının zemini (AtlasDonemler index.html `ground`; `main` ve `.back8`): paletin ve altının üç ışığı,
// 240 pt'den başlayıp 1400 pt'de bir yinelenen dört yıkama, kenarlarda gravür karoları ve iki yanda beş büyük gravür.
// Prototipteki yavaş salınım (`bloom`, `sway`) ve kâğıt dokusu yok; zemin durağan. Sayfa uzun olduğu için gravürlerin
// yandan sönümü maske yerine karonun kendisine çizilir (bütün sayfa boyunda maske katmanı yok).
import SwiftUI
import UIKit
import NoraCekirdek

struct DonemSayfaZemini: View {
    let o: DonemOrtami
    @Environment(\.displayScale) private var olcek

    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack(alignment: .topLeading) {
                isiklar(w, h)
                yikamalar(w, h)
                if let sira = DonemGravurKarosu.kenarlar(o.sayfa, genislik: w, olcek: olcek), h > 240 {
                    // `.back8:after`: 240 pt'den aşağı, iki yanda karolar (ortada sönük)
                    Image(uiImage: sira)
                        .resizable(resizingMode: .tile)
                        .frame(width: w, height: h - 240)
                        .opacity(o.sayfa.sira == 22 ? 0.28 : 0.43)
                        .offset(y: 240)
                }
                if let buyuk = DonemGravurKarosu.buyuk(o.sayfa, olcek: olcek) {
                    ForEach(0..<5, id: \.self) { v in
                        // `.back8 i`: tekler sağda (−156, −9°), çiftler solda aynalı (−152); %20 aralıkla aşağı
                        let sag = v % 2 == 0
                        Image(uiImage: buyuk)
                            .resizable()
                            .frame(width: 320, height: 320)
                            .rotationEffect(.degrees(sag ? -9 : 0))
                            .scaleEffect(x: sag ? 1 : -1, y: 1)
                            .opacity(0.32)
                            .offset(x: sag ? w - 164 : -152, y: (sag ? 420 : 300) + CGFloat(v) * 0.2 * h)
                    }
                }
            }
            .frame(width: w, height: h, alignment: .topLeading)
            .clipped()
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// `main{background}`: sağ üstte paletin ilk rengi, solda son rengi, sağ altta altın
    private func isiklar(_ w: CGFloat, _ h: CGFloat) -> some View {
        let r = o.renk
        return ZStack(alignment: .topLeading) {
            Self.isik(r.ton1, 0.3, x: 1.1 * w, y: 580, rx: 0.96 * w, ry: 490)
            Self.isik(r.ton2, 0.14, x: -0.16 * w, y: 0.44 * h, rx: 0.95 * w, ry: 760)
            Self.isik(r.altin, 0.19, x: 1.02 * w, y: 0.78 * h, rx: 0.98 * w, ry: 830)
        }
    }

    /// `.back8:before`: 1400 pt'lik dilimlerde dört yıkama (`--washA`, `--washB`); sayfanın son %18'inde söner
    /// (maske yerine her yıkamanın gücü merkezinin yerine göre azalır)
    private func yikamalar(_ w: CGFloat, _ h: CGFloat) -> some View {
        let alan = max(0, h - 240)
        let adet = Int((alan / 1400).rounded(.up))
        let guc = [9, 10, 11, 17, 18, 23, 24, 25, 26].contains(o.sayfa.sira) ? 0.48 : 0.37
        let a = o.renk.yikamaA, b = o.renk.yikamaB
        func sonum(_ y: CGFloat) -> Double {
            guard alan > 0 else { return 0 }
            let t = y / alan
            return t <= 0.82 ? 1 : max(0, Double((0.99 - t) / 0.17))
        }
        return VStack(spacing: 0) {
            ForEach(0..<adet, id: \.self) { i in
                let ust = CGFloat(i) * 1400
                ZStack(alignment: .topLeading) {
                    Self.isik(a, guc * sonum(ust + 250), x: 0, y: 250, rx: 0.88 * w, ry: 350)
                    Self.isik(b, guc * sonum(ust + 360), x: 1.04 * w, y: 360, rx: 0.8 * w, ry: 520)
                    Self.isik(a, guc * sonum(ust + 1130), x: 0.96 * w, y: 1130, rx: 0.62 * w, ry: 370)
                    Self.isik(b, guc * sonum(ust + 1250), x: -0.18 * w, y: 1250, rx: 0.8 * w, ry: 520)
                }
                .frame(width: w, height: 1400, alignment: .topLeading)
                .clipped()
            }
        }
        .frame(width: w, height: alan, alignment: .top)
        .clipped()
        .offset(y: 240)
    }

    /// CSS `radial-gradient(ellipse rx ry at x y, renk, transparent)`
    static func isik(_ c: RGBA, _ p: Double, x: CGFloat, y: CGFloat, rx: CGFloat, ry: CGFloat) -> some View {
        EllipticalGradient(stops: [.init(color: Color(c, p), location: 0), .init(color: Color(c, 0), location: 1)],
                           center: .center, startRadiusFraction: 0, endRadiusFraction: 0.5)
            .frame(width: 2 * rx, height: 2 * ry)
            .offset(x: x - rx, y: y - ry)
    }
}

/// Dönemin gravürü (`ground(j)`: `--engraving`, 106 birimlik kutuda döndürülmüş şekil) bir kez resme çizilir
/// (yalnız ana iş parçacığında, görünümlerin gövdesinden; `MotifYollari` gibi)
enum DonemGravurKarosu {
    private static var onbellek: [String: UIImage] = [:]

    /// `.back8:after{background: var(--engraving) 0 0 / 68px}` (Ukiyo-e 90 × 45, Art Nouveau 43, İzlenimcilik 55 × 32) ve
    /// `mask-image: linear-gradient(90deg, #000, transparent 23%, transparent 77%, #000)`: genişlik boyunca bir sıra
    static func kenarlar(_ s: DonemSayfasi, genislik w: CGFloat, olcek: CGFloat) -> UIImage? {
        guard w > 0 else { return nil }
        let karo: CGSize
        switch s.sira {
        case 22: karo = CGSize(width: 90, height: 45)
        case 25: karo = CGSize(width: 43, height: 43)
        case 21: karo = CGSize(width: 55, height: 32)
        default: karo = CGSize(width: 68, height: 68)
        }
        let anahtar = "kenar|\(s.akim)|\(w)|\(olcek)"
        if let r = onbellek[anahtar] { return r }
        guard let c = MotifYollari.cizim(DonemCizimleri.gravur(s)) else { return nil }
        let r = ciz(CGSize(width: w, height: karo.height), olcek) { g in
            var x: CGFloat = 0
            while x < w {
                sekil(g, c, s, CGRect(origin: CGPoint(x: x, y: 0), size: karo))
                x += karo.width
            }
            sondur(g, CGSize(width: w, height: karo.height), [(0, 1), (0.23, 0), (0.77, 0), (1, 1)])
        }
        onbellek[anahtar] = r
        return r
    }

    /// `.back8 i`: 320 × 320, sayfanın ortasına doğru sönen (`linear-gradient(90deg, transparent, #000 48%)`)
    static func buyuk(_ s: DonemSayfasi, olcek: CGFloat) -> UIImage? {
        let anahtar = "buyuk|\(s.akim)|\(olcek)"
        if let r = onbellek[anahtar] { return r }
        guard let c = MotifYollari.cizim(DonemCizimleri.gravur(s)) else { return nil }
        let boy = CGSize(width: 320, height: 320)
        let r = ciz(boy, olcek) { g in
            sekil(g, c, s, CGRect(origin: .zero, size: boy))
            sondur(g, boy, [(0, 0), (0.48, 1), (1, 1)])
        }
        onbellek[anahtar] = r
        return r
    }

    private static func ciz(_ boy: CGSize, _ olcek: CGFloat, _ icerik: (CGContext) -> Void) -> UIImage {
        let f = UIGraphicsImageRendererFormat()
        f.scale = olcek
        f.opaque = false
        return UIGraphicsImageRenderer(size: boy, format: f).image { icerik($0.cgContext) }
    }

    /// Şekli kutunun ortasına sığdırarak çizer (SVG'nin `preserveAspectRatio` varsayılanı)
    private static func sekil(_ g: CGContext, _ c: MotifYollari.Cizim, _ s: DonemSayfasi, _ kutu: CGRect) {
        guard c.kutu.width > 0, c.kutu.height > 0 else { return }
        let o = min(kutu.width / c.kutu.width, kutu.height / c.kutu.height)
        g.saveGState()
        g.translateBy(x: kutu.minX + (kutu.width - c.kutu.width * o) / 2, y: kutu.minY + (kutu.height - c.kutu.height * o) / 2)
        g.scaleBy(x: o, y: o)
        g.translateBy(x: -c.kutu.minX, y: -c.kutu.minY)
        g.setStrokeColor(UIColor(DonemRenkleri.css(s.sekil.gravur.renk)).cgColor)
        g.setLineWidth(CGFloat(s.sekil.gravur.kalinlik))
        g.setLineJoin(.round)
        for p in c.parcalar { g.addPath(p.yol.cgPath) }
        g.strokePath()
        g.restoreGState()
    }

    /// Yatay saydamlık geçişi (`mask-image: linear-gradient(90deg, …)`): çizilenin üstüne `destinationIn`
    private static func sondur(_ g: CGContext, _ boy: CGSize, _ duraklar: [(CGFloat, CGFloat)]) {
        let renkler = duraklar.map { UIColor(white: 0, alpha: $0.1).cgColor } as CFArray
        var yerler = duraklar.map { $0.0 }
        guard let gecis = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: renkler, locations: &yerler) else { return }
        g.saveGState()
        g.setBlendMode(.destinationIn)
        g.drawLinearGradient(gecis, start: .zero, end: CGPoint(x: boy.width, y: 0),
                             options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        g.restoreGState()
    }
}
