// Z21c: dönem sayfasındaki "Öne çıkan eser" etkileşimi (AtlasDonemler index.html `feature7`, `init9`, `draw`,
// `perspective`, `move9`). Sürükleme, sürgü ve üç başlık tek bir ilerlemeyi (0–1) paylaşır; her kip bu ilerlemeden
// görselin üstündeki katmanı hesaplar. Koordinatlar görselin sol üstünden yüzde (0–100); kılavuz yalnız aynı kırpım ve
// en-boy oranındaki görsele uygulanır (`DonemEseri.kilavuzUyar`). Puan, tahmin, doğru cevap ya da renk ayırma yok.
import Foundation

public extension DonemSayfasi.Lab {
    /// Kipin görselin üstüne koyduğu katman
    enum Katman: Equatable, Sendable {
        /// fold: iki kanat orta panelin üstüne kapanır
        case kanatlar
        /// rays: perspektif çizgileri ve kaçış noktası
        case isinlar
        /// axis, beam, trail, fall, scale: üç durak arasında kayan aydınlık bir elips (ve varsa çizgi)
        case alanlar
        /// ranks, horizon, echo: üç iz sırayla çizilir
        case izler
        /// bands (yatay), depth (dikey): karanlığın içinde kayan aydınlık bir şerit
        case serit
        /// veil (üstten), frame (sağdan): zemin renginde bir perde çekilir
        case perde
        /// silhouette: figürün dışı karartılır, karartı açılır
        case siluet
        /// distance: yakından uzağa
        case uzaklik
        /// contrast: yumuşaktan serte
        case karsitlik
        /// Bilinmeyen kip: yalnız notlar
        case yok
    }

    var katman: Katman {
        switch tur {
        case "fold": return .kanatlar
        case "rays": return .isinlar
        case "axis", "beam", "trail", "fall", "scale": return .alanlar
        case "ranks", "horizon", "echo": return .izler
        case "bands", "depth": return .serit
        case "veil", "frame": return .perde
        case "silhouette": return .siluet
        case "distance": return .uzaklik
        case "contrast": return .karsitlik
        default: return .yok
        }
    }

    /// `.explain9`
    var yonerge: String {
        tur == "rays" ? "Alttaki sürgüyü sağa kaydır, sonra birleşme noktasını taşı."
            : "Görseli yatay sürükle veya aşağıdan bir bölüm seç."
    }

    /// Açılıştaki ilerleme (`draw(mode==='distance'?.22:0)`)
    var baslangic: Double { tur == "distance" ? 0.22 : 0 }

    /// Katman görselin kırpımına bağlı mı (karşıtlık bütün görsele aynı uygulanır)
    var kilavuzGerekir: Bool { katman != .karsitlik && katman != .yok }

    /// Başlığın ilerlemesi (`move9(i*50)`)
    static func baslikIlerlemesi(_ i: Int) -> Double { Double(i) * 0.5 }

    /// Etkin başlık (`activeView`)
    static func durak(_ t: Double) -> Int { t < 0.255 ? 0 : t < 0.745 ? 1 : 2 }

    /// Elipsin o anki yeri ve boyu (`p3(points, t)`): ilk yarıda 1→2, ikinci yarıda 2→3. durak
    func alan(_ t: Double) -> Alan? {
        guard let a = alanlar, a.count == 3 else { return nil }
        let t = Self.sinirla(t)
        let (p, q, u) = t > 0.5 ? (a[1], a[2], t * 2 - 1) : (a[0], a[1], t * 2)
        return Alan(x: Self.karistir(p.x, q.x, u), y: Self.karistir(p.y, q.y, u), en: Self.karistir(p.en, q.en, u),
                    boy: Self.karistir(p.boy, q.boy, u))
    }

    /// Elipsle birlikte çizilen çizgi: axis ve fall kendi yolu, trail üç durağı birleştirir
    var alanCizgisi: String? {
        switch tur {
        case "axis", "fall": return cizgi
        case "trail":
            guard let a = alanlar, !a.isEmpty else { return nil }
            return "M" + a.map { "\(Self.sayi($0.x)) \(Self.sayi($0.y))" }.joined(separator: " L")
        default: return nil
        }
    }

    /// İzlerin çizilen payı (`[1, lim((t-.08)*2.55), lim((t-.55)*2.4)]`)
    static func izIlerlemesi(_ t: Double) -> [Double] {
        [1, sinirla((t - 0.08) * 2.55), sinirla((t - 0.55) * 2.4)]
    }

    /// Işınların çizilen payı (`perspective`): ilk ikisi köşegen, gerisi tavandan ortadan dışa doğru
    static func isinIlerlemesi(_ t: Double, sayi: Int) -> [Double] {
        var pay: [Double] = []
        for i in 0..<max(0, sayi) {
            if i < 2 {
                pay.append(0.34 + 0.66 * t)
            } else {
                let gecikme: Double = 0.13 + Double(abs(5 - i)) * 0.045
                pay.append(sinirla((t - gecikme) * 1.41))
            }
        }
        return pay
    }

    /// Kaçış noktasındaki halkanın görünürlüğü
    static func gozOpakligi(_ t: Double) -> Double { sinirla((t - 0.79) * 6) }

    /// Kanatların açısı (derece, dikey eksende): başta sağ kanat kapalı, ortada ikisi açık, sonda sol kanat kapalı
    static func kanatAcilari(_ t: Double) -> (sol: Double, sag: Double) {
        (-74 * sinirla((t - 0.5) * 2), 74 * sinirla(1 - 2 * t))
    }

    /// Şeridin ortası (0–1): bands soldan sağa (`17+66t`), depth aşağıdan yukarı (`derinlik[0] − derinlik[1]·t`, üstten)
    func seritMerkezi(_ t: Double) -> Double {
        if tur == "bands" { return (17 + 66 * t) / 100 }
        let d = derinlik ?? [80, 51]
        return ((d.first ?? 80) - (d.count > 1 ? d[1] : 51) * t) / 100
    }

    /// Şeridin geçişi (`#100b05a6 c−26%, transparent c−12%, transparent c+12%, #100b05a6 c+26%`), 0–1 aralığına
    /// kırpılmış: (konum, karartının payı 0–1). Uçlardaki değer aradaki doğrudan okunur.
    static func seritDuraklari(_ c: Double) -> [(konum: Double, koyu: Double)] {
        let ham: [(Double, Double)] = [(c - 0.26, 1), (c - 0.12, 0), (c + 0.12, 0), (c + 0.26, 1)]
        func deger(_ x: Double) -> Double {
            if x <= ham[0].0 { return 1 }
            if x >= ham[3].0 { return 1 }
            for k in 0..<3 where x <= ham[k + 1].0 {
                let (a, va) = ham[k], (b, vb) = ham[k + 1]
                return b == a ? vb : va + (vb - va) * (x - a) / (b - a)
            }
            return 1
        }
        var s: [(konum: Double, koyu: Double)] = [(0, deger(0))]
        for (x, v) in ham where x > 0 && x < 1 { s.append((x, v)) }
        s.append((1, deger(1)))
        return s
    }

    /// Perdenin boyu (görselin payı): veil üstten aşağı (yükseklik `69(1−t)%`), frame sağdan (genişlik `62(1−t)²%`)
    func perde(_ t: Double) -> (en: Double, boy: Double) {
        tur == "veil" ? (1, 0.69 * (1 - t)) : (0.62 * (1 - t) * (1 - t), 1)
    }

    /// Siluetin o anki çokgeni (yüzde): ilk yarıda kenarlara açılır, ikinci yarıda alt kenar aşağı iner
    func siluetCokgeni(_ t: Double) -> [XY] {
        guard let s = siluet else { return [] }
        let h = Self.sinirla(t * 2)
        let alt = 82 + 18 * Self.sinirla((t - 0.5) * 2)
        return s.map { (n: XY) -> XY in
            let hedefX: Double = n.x < 48 ? 0 : 100
            let hedefY: Double = n.y < 22 ? 0 : (n.y > 77 ? alt : n.y)
            return XY(x: Self.karistir(n.x, hedefX, h), y: Self.karistir(n.y, hedefY, h))
        }
    }

    /// Uzaklık: büyütme ve kayma (görselin boyunun payı; `translate((z-1)*7%, (z-1)*-9%) scale(z)`)
    static func uzaklik(_ t: Double) -> (olcek: Double, dx: Double, dy: Double) {
        let z = t <= 0.5 ? 4.1 - 6.2 * t : 1 - (t - 0.5) * 1.12
        return (z, (z - 1) * 0.07, (z - 1) * -0.09)
    }

    /// Karşıtlık (`contrast(...)`)
    static func karsitlik(_ t: Double) -> Double { t < 0.5 ? 0.52 + t * 0.96 : 1 + (t - 0.5) * 2.55 }

    /// Başlığa geçiş (`move9`): 770 ms, `u²(3−2u)`
    static let gecisSuresi = 0.77
    static func yumusak(_ u: Double) -> Double { let u = sinirla(u); return u * u * (3 - 2 * u) }

    /// Işınlar bırakılınca kaçış noktasına dönüş (`settle`): 640 ms, `1−(1−k)³`
    static let donusSuresi = 0.64
    static func donus(_ k: Double) -> Double { let k = sinirla(k); return 1 - pow(1 - k, 3) }

    static func sinirla(_ x: Double) -> Double { max(0, min(1, x)) }
    static func karistir(_ a: Double, _ b: Double, _ p: Double) -> Double { a + (b - a) * p }

    private static func sayi(_ x: Double) -> String {
        x == x.rounded() ? String(Int(x)) : String(x)
    }
}

/// Yüksek Rönesans (loss8): Giampietrino kopyası ile bugünkü duvar resmi aynı kutuda (`.slide8`, en/boy 2,35).
/// Görseller kutudan geniş ve kaydırılmış: masanın altındaki ayaklar ortada. Değerler kutunun payı.
public enum DonemKopyaKutusu {
    public static let oran = 2.35
    /// Açılışta çizgi (`--cut: 27%`)
    public static let baslangic = 0.27

    /// Görselin kutudaki çerçevesi (x, y, en, boy; kutu eni 1): en `genislik` kat, yatayda `kayma` payı sola,
    /// dikeyde üstü `0,57 − dikey × boy`
    public static func yer(gorselOrani: Double, genislik: Double, kayma: Double, dikey: Double)
        -> (x: Double, y: Double, en: Double, boy: Double) {
        let en = genislik
        let boy = en / max(gorselOrani, 0.01)
        let kutuBoyu = 1 / oran
        return (0.5 - kayma * en, 0.57 * kutuBoyu - dikey * boy, en, boy)
    }

    /// Bugünkü duvar resmi (`.now8`: en %214, `translate(-50%, -79%)`)
    public static func bugun(_ gorselOrani: Double) -> (x: Double, y: Double, en: Double, boy: Double) {
        yer(gorselOrani: gorselOrani, genislik: 2.14, kayma: 0.5, dikey: 0.79)
    }

    /// Kopya (`.old8 img`: en %198, `translate(-51%, -75%)`)
    public static func kopya(_ gorselOrani: Double) -> (x: Double, y: Double, en: Double, boy: Double) {
        yer(gorselOrani: gorselOrani, genislik: 1.98, kayma: 0.51, dikey: 0.75)
    }
}
