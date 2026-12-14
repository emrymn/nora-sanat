// Kaynak: Claude-Galeri 04-Konular (ClaudeAlbum.txt, folio.js `topicBook`, `select`, `tiles`, `topicCard`, `samples`,
// `illumination` renkleri, `turn`, folio.css). Sitede yok (Z7e). Prototipteki sıra numaraları yerine konu kimlikleri.
import Foundation

/// Galeri › Konular albümünün arayüzden bağımsız kuralları
public enum KonuAlbumu {
    /// Bir başlığın (konu türünün) albümdeki kimliği: örnek konusu (kapak ve soru), soru öbeği, kapak kırpımı, renkleri
    public struct Baslik: Equatable, Sendable {
        public let tur: String
        /// Örnek konunun kimliği (`samples[i][0]`): kapak görseli, soru ve "N eseri incele" bu konudan
        public let ornek: String
        /// "… nasıl resmettiler?" sorusunun öznesi (`samples[i][1]`)
        public let ozne: String
        /// Kemerli kapakta görselin odağı (`cuts`, yüzde)
        public let kirpim: [Double]
        /// `illumination` paleti: deniz, bal, gül; çizimlerin rengi (`colors`)
        public let deniz, bal, gul, murekkep: String
    }

    public static let basliklar: [Baslik] = [
        Baslik(tur: "eski_ahit", ornek: "adam-and-eve", ozne: "Âdem ile Havva’yı", kirpim: [48, 12],
               deniz: "c27753", bal: "d8ae53", gul: "88a082", murekkep: "6a7231"),
        Baslik(tur: "yeni_ahit", ornek: "madonna-and-child", ozne: "Meryem ve Çocuk İsa’yı", kirpim: [54, 52],
               deniz: "6f9dba", bal: "d5b45d", gul: "749988", murekkep: "35647b"),
        Baslik(tur: "aziz", ornek: "saint-jerome", ozne: "Aziz Hieronymus’u", kirpim: [52, 18],
               deniz: "c37851", bal: "dbab69", gul: "a56860", murekkep: "88512b"),
        Baslik(tur: "mitoloji", ornek: "birth-of-venus", ozne: "Venüs’ün doğuşunu", kirpim: [53, 16],
               deniz: "83b4ad", bal: "efba62", gul: "de8e78", murekkep: "337c80"),
        Baslik(tur: "tarih_edebiyat", ornek: "shakespeare", ozne: "Shakespeare’in oyunlarını", kirpim: [55, 35],
               deniz: "a07292", bal: "e9b070", gul: "ba654f", murekkep: "813956"),
        Baslik(tur: "diger", ornek: "dance-of-death", ozne: "Ölüm Dansı’nı", kirpim: [47, 35],
               deniz: "ac8d6c", bal: "d1b382", gul: "879278", murekkep: "564534"),
    ]

    /// Başlığın sırası (`GaleriKatalogu.turler`'deki yeri; bilinmeyen tür için nil)
    public static func sira(_ tur: String) -> Int? { basliklar.firstIndex { $0.tur == tur } }

    // MARK: Kapaklar

    /// Kemerli kapağın yeri: seçiliye göre -3…2 (`(i-k+9)%6-3`), yatay kayma (genişliğin oranı: komşu %94, öteki %84
    /// adım), ölçek (ortadaki 1, ötekiler 0,77), görünürlük (yalnız ortadaki ve iki komşusu)
    public struct Kapak: Equatable, Sendable {
        public let fark: Int
        public let kayma: Double
        public let olcek: Double
        public let gorunur: Bool
    }

    public static func kapak(_ i: Int, secili k: Int, adet: Int = 6) -> Kapak {
        guard adet > 0 else { return Kapak(fark: 0, kayma: 0, olcek: 1, gorunur: true) }
        let yari = adet / 2
        let fark = ((i - k + adet * 2 + yari) % adet) - yari
        let uzak = abs(fark)
        return Kapak(fark: fark, kayma: Double(fark) * (uzak == 1 ? 0.94 : 0.84), olcek: uzak == 0 ? 1 : 0.77, gorunur: uzak <= 1)
    }

    // MARK: Kartlar

    /// "Herkül (Herakles)" → ad ve italik alt satır (`/^(.+?) \(([^()]+)\)$/`)
    public static func adParcalari(_ ad: String) -> (ad: String, diger: String?) {
        guard ad.hasSuffix(")"), let ac = ad.lastIndex(of: "("), ac > ad.startIndex else { return (ad, nil) }
        let once = ad[..<ac]
        guard once.hasSuffix(" ") else { return (ad, nil) }
        let ic = ad[ad.index(after: ac)..<ad.index(before: ad.endIndex)]
        guard !ic.isEmpty, !ic.contains("("), !ic.contains(")") else { return (ad, nil) }
        return (String(once.dropLast()), String(ic))
    }

    /// İç sayfanın sırası: örnek konu başa (aramada değil), kalanı verideki sırayla
    public static func siralama(_ kimlikler: [String], ornek: String, aramada: Bool) -> [String] {
        guard !aramada, let i = kimlikler.firstIndex(of: ornek), i > 0 else { return kimlikler }
        var l = kimlikler
        l.insert(l.remove(at: i), at: 0)
        return l
    }

    /// Tam genişlikteki kart (`panorama`): aramada değilse ilk kart; tek kart; son satırda tek kalan
    public static func genisMi(_ i: Int, adet: Int, aramada: Bool) -> Bool {
        if !aramada && i == 0 { return true }
        if adet == 1 { return true }
        // İlk kart tek başına bir satır olunca kalanlar çifttir: tek kalan son kart tek sayıda kartta
        return i == adet - 1 && adet % 2 == (aramada ? 1 : 0)
    }

    /// Izgaranın satırları (kartların sırası): geniş kart tek başına, ötekiler ikişer
    public static func satirlar(adet: Int, aramada: Bool) -> [[Int]] {
        var l: [[Int]] = []
        var bekleyen: [Int] = []
        for i in 0..<max(adet, 0) {
            if genisMi(i, adet: adet, aramada: aramada) {
                if !bekleyen.isEmpty { l.append(bekleyen); bekleyen = [] }
                l.append([i])
            } else {
                bekleyen.append(i)
                if bekleyen.count == 2 { l.append(bekleyen); bekleyen = [] }
            }
        }
        if !bekleyen.isEmpty { l.append(bekleyen) }
        return l
    }

    /// Arama: başlığın adı ve konunun adı birlikte (Türkçe, aksansız); boş sorgu hepsi
    public static func eslesir(baslik: String, konu: String, _ sorgu: String) -> Bool {
        let q = BasyapitVitrini.duz(sorgu.trimmingCharacters(in: .whitespacesAndNewlines))
        return q.isEmpty || BasyapitVitrini.duz(baslik + " " + konu).contains(q)
    }

    /// Kartta görselin odağı (`topicCard` `focus`; yüzde); tam genişlikteki kartta ayrıca `panoramaOdak`
    static let odaklar: [String: [Double]] = [
        "birth-of-venus": [53, 13], "hercules": [17, 35], "bacchus": [55, 15], "cupid": [43, 18],
        "madonna-and-child": [50, 52], "adam-and-eve": [50, 7], "saint-jerome": [50, 21], "shakespeare": [50, 32],
        "dance-of-death": [50, 23],
    ]

    public static func odak(_ konu: String, genis: Bool) -> [Double] {
        if genis, konu == "madonna-and-child" { return [50, 55] }
        if genis, konu == "saint-jerome" { return [50, 17] }
        return odaklar[konu] ?? [50, 30]
    }

    /// Tam genişlikteki kartın görsel oranı (`.panorama img{aspect-ratio:2.28}`; Meryem ve Çocuk İsa 2.02)
    public static func panoramaOrani(_ konu: String) -> Double { konu == "madonna-and-child" ? 2.02 : 2.28 }

    // MARK: Sürükleme

    /// Kapaktan sola sürükleme ilerlemesi (0 kapak, 1 iç sayfa)
    public static func ilerleme(acik: Bool, fark: Double, genislik: Double) -> Double {
        guard genislik > 0 else { return acik ? 1 : 0 }
        return min(1, max(0, (acik ? 1 : 0) + fark / genislik))
    }

    /// Bırakınca: kapaktan genişliğin %24'ü geçilmişse açılır; içeriden %24 geri çekilmişse kapağa döner
    public static func acilsinMi(acik: Bool, ilerleme: Double) -> Bool {
        acik ? ilerleme > 0.76 : ilerleme > 0.24
    }

    /// Yatay hareket mi: dikey 8'i geçip yataydan büyükse kaydırmadır; yatay 7'yi geçince hareket başlar
    public static func yonu(dx: Double, dy: Double) -> Bool? {
        if abs(dy) > 8 && abs(dy) > abs(dx) { return false }
        if abs(dx) < 7 { return nil }
        return true
    }

    // MARK: Kapak şeridinde yana kaydırma (Z7f)

    /// Kapakların üstünde yana kaydırma bırakılınca: sola (fark < 0) sonraki başlık, sağa önceki, yetmezse 0.
    /// Eşik genişliğin %18'i; kısa ama hızlı itişte parmağın tahmini bitiş yeri sayılır.
    public static func kapakAdimi(fark: Double, tahmini: Double, genislik: Double) -> Int {
        guard genislik > 0 else { return 0 }
        let esik = genislik * 0.18
        let v = abs(fark) >= esik ? fark : tahmini
        guard abs(v) >= esik else { return 0 }
        return v < 0 ? 1 : -1
    }

    /// Adım atılınca yeni başlık (uçlarda sarar: Diğer'den sonra Eski Ahit)
    public static func sonraki(_ k: Int, adim: Int, adet: Int = 6) -> Int {
        guard adet > 0 else { return 0 }
        return ((k + adim) % adet + adet) % adet
    }

    /// Sürüklerken kapakların parmağı izleyen kayması: yarı hızla, genişliğin yarısında durur
    public static func kapakKaymasi(fark: Double, genislik: Double) -> Double {
        let s = max(0, genislik) * 0.5
        return min(s, max(-s, fark * 0.6))
    }

    // MARK: Zamanlama

    /// CSS `cubic-bezier(x1, y1, x2, y2)`: t (zaman oranı) için ilerleme
    public static func bezier(_ t: Double, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double) -> Double {
        guard t > 0 else { return 0 }
        guard t < 1 else { return 1 }
        func b(_ u: Double, _ p1: Double, _ p2: Double) -> Double {
            let v = 1 - u
            return 3 * v * v * u * p1 + 3 * v * u * u * p2 + u * u * u
        }
        var alt = 0.0, ust = 1.0, u = t
        for _ in 0..<40 {
            u = (alt + ust) / 2
            if b(u, x1, x2) < t { alt = u } else { ust = u }
        }
        return b(u, y1, y2)
    }

    /// Prototipin bütün hareketlerinin eğrisi (`gesture`: `cubic-bezier(.23,.66,.23,1)`)
    public static func egri(_ t: Double) -> Double { bezier(t, 0.23, 0.66, 0.23, 1) }

    /// Bir hareketin o andaki ilerlemesi (0…1, eğriyle): `zaman` ms, `gecikme` ve `sure` ms
    public static func asama(_ zaman: Double, gecikme: Double = 0, sure: Double) -> Double {
        guard sure > 0 else { return zaman >= gecikme ? 1 : 0 }
        return egri((zaman - gecikme) / sure)
    }

    /// İç sayfanın açılışı (`unfold`) bu kadar ms sürer: yedinci kart 375 + 6 × 65 ms'de başlar, 450 ms sürer
    public static let acilisSuresi = 1215.0
    /// Sürüklerken açılışın parmağa bağlı bölümü (`progress * 770`)
    public static let parmakSuresi = 770.0
    /// Kapakta çizim hareketlerinin (`ink`) en uzunu: Mitoloji'nin dalgaları 10 × 45 + 1320 ms
    public static let murekkepSuresi = 1800.0

    /// Sayfa çevirme süresi (`220 + distance * 340` ms)
    public static func cevirmeSuresi(_ mesafe: Double) -> Double { (220 + abs(mesafe) * 340) / 1000 }

    // MARK: Yazılar

    public static let neden = "Aynı konuyu farklı sanatçıların gözünden keşfet."
    public static let rehber = "Bir konu seç ve o konuyu işleyen eserleri gör."

    public static func soru(_ b: Baslik) -> String { "\(b.ozne) nasıl resmettiler?" }

    /// "37 eseri incele"
    public static func incele(_ eserSayisi: Int) -> String { "\(eserSayisi) eseri incele" }

    public static func kaydir(_ konuSayisi: Int) -> String { "\(konuSayisi) konuyu görmek için sola kaydır" }
}
