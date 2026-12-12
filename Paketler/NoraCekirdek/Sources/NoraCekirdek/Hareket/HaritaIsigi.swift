// Kaynak: ChatGPT animasyon önerisi, "Harita hareketleri" (skyPoints, rivers, sunlit, weather, wash, atmosphere;
// 2026-12-12). Yalnız mevcut dönem resminin içindeki yıldız, su ve güneşli yerlerde yavaş ışık. Koordinatlar dönem
// resminin 390 × 1170 biriminde.
import Foundation

public enum HaritaIsigi {
    /// Bir ışık lekesi: merkez, yarıçaplar, renk ve yoğunluk (`wash`; radyal, ortada `miktar`, %55'te üçte biri, kenarda 0)
    public struct Leke: Equatable, Sendable {
        public var x, y, rx, ry: Double
        public var renk: Renk
        public var miktar: Double
    }

    public enum Renk: Sendable, Equatable {
        /// 252,223,158 (barokta 252,148,62)
        case gunes, gunesBarok
        /// 255,217,135 ve 255,245,185
        case yildiz, yildizOz
        /// 245,236,205 ve 232,241,224
        case su, suParilti

        public var rgb: (Double, Double, Double) {
            switch self {
            case .gunes: return (252, 223, 158)
            case .gunesBarok: return (252, 148, 62)
            case .yildiz: return (255, 217, 135)
            case .yildizOz: return (255, 245, 185)
            case .su: return (245, 236, 205)
            case .suParilti: return (232, 241, 224)
            }
        }
    }

    /// `rnd(i)`: sabit tohumlu sözde rastgele (0…1)
    static func rnd(_ i: Double) -> Double {
        let k = sin(i * 139.62 + 2.5) * 18627.487
        return k - floor(k)
    }

    static let gokNoktalari: [(Double, Double)] = [(21,21),(44,10),(59,22),(75,10),(96,42),(112,9),(135,40),(156,10),(175,46),(192,9),(210,21),(228,9),(254,41),(276,11),(297,25),(320,12),(344,49),(361,10),(379,50),(39,57),(11,68),(158,55),(197,56),(109,76),(343,71)]

    /// Su yüzeylerinin yatay kesitleri: [yükseklik, sol kıyı, sağ kıyı]
    static let nehirler: [String: [[[Double]]]] = [
        "ortacag": [[[127,255,257],[139,241,245],[146,233,239],[155,241,248],[161,264,278],[169,295,307],[184,323,335],[193,333,347],[201,365,377],[209,386,389]]],
        "ronesans": [[[388,320,340],[396,253,375],[417,287,367],[439,293,329],[450,293,301]],[[753,75,84],[770,105,118],[788,105,139],[812,92,139],[830,40,117],[842,14,95],[861,24,61]]],
        "barok": [[[135,141,148],[154,105,168],[168,91,111]]],
        "barok2": [[[657,106,112],[694,92,122],[730,111,123]]],
        "romantik": [[[729,232,358],[748,239,351],[776,283,308]]],
        "empresyonizm": [[[446,285,357],[488,222,370],[534,253,355],[607,297,350],[696,269,325]],[[865,88,148],[920,67,137],[951,97,132]]],
        "postempresyonizm": [[[380,94,159],[407,106,166],[434,123,158]],[[847,227,352],[867,235,371],[884,269,330]]],
    ]

    /// Güneşli yerler: x, y, en, boy
    static let gunesli: [String: [[Double]]] = [
        "ortacag": [[103,665,58,53],[195,788,36,34],[40,832,76,48],[312,856,64,42],[319,1094,75,43],[297,215,104,49],[65,489,88,82],[317,532,95,91],[158,174,64,41]],
        "ronesans": [[47,643,55,67],[74,729,87,50],[160,866,42,53],[311,1008,81,44],[60,1083,59,75],[98,147,92,66],[157,258,56,45],[329,480,42,51]],
        "barok": [[82,241,46,61],[276,688,53,43],[170,941,73,84]],
        "barok2": [[157,201,115,75],[314,589,76,54],[126,1010,85,65]],
        "aydinlanma": [[285,355,90,83],[93,697,60,155],[279,784,89,101],[76,1028,109,86]],
        "romantik": [[69,646,76,69],[271,333,79,48],[225,96,116,51]],
        "empresyonizm": [[61,201,100,117],[305,350,85,63],[105,530,99,85],[75,1002,73,90]],
        "postempresyonizm": [[93,535,88,66],[231,672,70,79],[273,946,92,49]],
        "modern": [[151,126,101,45],[324,350,67,44],[288,956,87,46]],
    ]

    /// `weather()`: her su yüzeyine 62 parıltı noktası (x, y, en, evre)
    static let havuzlar: [String: [(Double, Double, Double, Double)]] = {
        var sonuc = [String: [(Double, Double, Double, Double)]]()
        for (r, alanlar) in nehirler {
            var liste = [(Double, Double, Double, Double)]()
            for kiyi in alanlar {
                for j in 0..<62 {
                    let jd = Double(j)
                    let y = Hareket.ara(kiyi[0][0], kiyi[kiyi.count - 1][0], rnd(32 + jd))
                    var i = 1
                    while i < kiyi.count - 1 && y > kiyi[i][0] { i += 1 }
                    let a = kiyi[i - 1], b = kiyi[i]
                    let f = b[0] == a[0] ? 0 : (y - a[0]) / (b[0] - a[0])
                    let l = Hareket.ara(a[1], b[1], f), h = Hareket.ara(a[2], b[2], f)
                    let x = Hareket.ara(l, h, 0.14 + 0.72 * rnd(jd + 573))
                    let w = min((h - l) * 0.13, 1.2 + 4.1 * rnd(jd + 11))
                    liste.append((x, y, w, rnd(jd + 3) * 2 * .pi))
                }
            }
            sonuc[r] = liste
        }
        return sonuc
    }()

    /// `atmosphere(r, t, top)`: `t` saniye; yalnız `ust…ust+746` arasında (görünür bölge) çizilecek lekeler.
    /// Ekran karışımıyla (`screen`) çizilir.
    public static func lekeler(_ bolge: String, t: Double, ust: Double, boy: Double = 746) -> [Leke] {
        var l = [Leke]()
        let renk: Renk = bolge == "barok" ? .gunesBarok : .gunes
        for (i, a) in (gunesli[bolge] ?? []).enumerated() {
            let (x, y, w, h) = (a[0], a[1], a[2], a[3])
            if y + h < ust || y - h > ust + boy { continue }
            let f = Double(i) * 8.73 + t * 0.69
            ekle(&l, x + sin(f) * w * 0.18, y + cos(f * 0.92) * h * 0.14, w, h, renk, 0.034 + 0.028 * sin(f))
            for n in 0..<9 {
                let nd = Double(n)
                let teta = rnd(10 * nd + Double(i)) * 2 * .pi, k = 0.18 + 0.56 * rnd(nd + 1)
                let ax = x + cos(teta) * w * k + sin(f * 0.8 + nd) * 1.65, by = y + sin(teta) * h * k
                ekle(&l, ax, by, w * 0.2, h * 0.16, renk, 0.046 * pow(max(0, cos(f * 1.5 + nd)), 2))
            }
        }
        if bolge == "ortacag" && ust < 95 {
            for (j, (x, y)) in gokNoktalari.enumerated() {
                let jd = Double(j)
                let guc = pow(max(0, sin(t * (1.05 + 0.38 * rnd(jd)) + jd * 3.58)), 4)
                ekle(&l, x, y, 5.4, 5.4, .yildiz, guc * 0.29)
                ekle(&l, x, y, 1.7, 1.65, .yildizOz, guc * 0.59)
            }
        }
        for (x, y, w, p) in havuzlar[bolge] ?? [] {
            if y < ust || y > ust + boy { continue }
            let v = t * 1.87 + p + y * 0.07, parilti = pow(max(0, cos(v)), 2.5)
            if parilti < 0.025 { continue }
            let sol = x + sin(v) * w * 0.43, py = y + 0.37 * sin(p + t)
            ekle(&l, sol, py, w * (0.62 + 0.56 * parilti), 0.66, .su, parilti * 0.32)
            if w > 3 { ekle(&l, sol + w * 0.32, py + 1.34, w * 0.5, 0.48, .suParilti, parilti * 0.14) }
        }
        return l
    }

    private static func ekle(_ l: inout [Leke], _ x: Double, _ y: Double, _ rx: Double, _ ry: Double, _ renk: Renk, _ miktar: Double) {
        if miktar >= 0.002 { l.append(Leke(x: x, y: y, rx: rx, ry: ry, renk: renk, miktar: miktar)) }
    }

    /// Işığı olan dönemler
    public static func isikli(_ bolge: String) -> Bool { gunesli[bolge] != nil || nehirler[bolge] != nil }
}
