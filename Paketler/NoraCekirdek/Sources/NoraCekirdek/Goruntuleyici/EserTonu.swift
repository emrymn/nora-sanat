// Z23 · Nora ortak tam ekran (Emre: Nora-Tam-Ekran-Claude.zip, Eser.html). Prototipte her eserin elle verilmiş açık bir
// vurgu rengi var (`tint`: e1b881, a7c9e9 …; `--gold`). Uygulamada eserin kendi renginden türetilir.
import Foundation

public enum EserTonu {
    /// Rengi bilinmeyen eserin vurgusu (prototipin ilk eseri: #e1b881)
    public static let varsayilan = RGBA(225 / 255, 184 / 255, 129 / 255)

    /// Tablonun baskın renginden koyu zeminde okunan açık vurgu: tonu korunur, doygunluk 0,30–0,62 arasına, açıklık
    /// 0,68'e çekilir (prototipin tint'leri HSL'de bu aralıkta). Griye yakın tablo (doygunluk < 0,06) varsayılan altını alır.
    public static func vurgu(_ c: RGBA?) -> RGBA {
        guard let c else { return varsayilan }
        let mx = max(c.r, c.g, c.b), mn = min(c.r, c.g, c.b)
        let l = (mx + mn) / 2
        let d = mx - mn
        guard d > 0.0001 else { return varsayilan }
        let s = d / (1 - abs(2 * l - 1))
        guard s >= 0.06 else { return varsayilan }
        var h: Double
        if mx == c.r { h = ((c.g - c.b) / d).truncatingRemainder(dividingBy: 6) }
        else if mx == c.g { h = (c.b - c.r) / d + 2 }
        else { h = (c.r - c.g) / d + 4 }
        h *= 60
        if h < 0 { h += 360 }
        return hsl(h, min(0.62, max(0.30, s)), 0.68)
    }

    static func hsl(_ h: Double, _ s: Double, _ l: Double) -> RGBA {
        let c = (1 - abs(2 * l - 1)) * s
        let x = c * (1 - abs((h / 60).truncatingRemainder(dividingBy: 2) - 1))
        let m = l - c / 2
        let (r, g, b): (Double, Double, Double)
        switch h {
        case ..<60: (r, g, b) = (c, x, 0)
        case ..<120: (r, g, b) = (x, c, 0)
        case ..<180: (r, g, b) = (0, c, x)
        case ..<240: (r, g, b) = (0, x, c)
        case ..<300: (r, g, b) = (x, 0, c)
        default: (r, g, b) = (c, 0, x)
        }
        return RGBA(r + m, g + m, b + m)
    }
}
