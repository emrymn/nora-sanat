// Z13 · Bugün yeni tasarımı ("Bugün · Ton"). Kaynak: Emre'nin yüklediği Bugun-Ton-Claude.zip (Claude-Bugun-Ton.txt,
// Bugun-Ton.html: `layout()`, `update()`, `load()`, `related()`, CSS; Bugun-Ton.mp4, Bugun-Ton.jpg). Paketteki HTML örnek
// verilerle çalışır; burada ölçüler ve kurallar, veri uygulamanın kendi modelinden (BugunTablosu, katalog, hikâyeler).
// Kâhin: Testler/kahin/bugun_ton.mjs (prototipin `layout`/`update` hesabı aynen) → Ornekler/bugun/ton.json.
import Foundation

/// Tam ekran tablonun "kamerası": kapak, her ayrıntının kadrajı ve son ayrıntıdan sonra tablonun tam kadraja dönüp
/// biyografiye geçişi. Dikey kaydırma konumundan (`y`) her şey hesaplanır; yukarı kaydırınca aynı yoldan geri döner.
public struct BugunSahnesi: Equatable, Sendable {
    /// Resmin ekrandaki yeri: sol üst köşe ve genişlik (yükseklik = `w / oran`)
    public struct Kare: Equatable, Sendable {
        public var x: Double, y: Double, w: Double
        /// Notun üstündeki alan (resmin görünür kısmı bu yüksekliğe kadar)
        public var alan: Double
        /// Tablonun tamamı (ilk not ve Hareketi Azalt'ta bütün notlar)
        public var butun: Bool
        public init(x: Double, y: Double, w: Double, alan: Double, butun: Bool) {
            self.x = x; self.y = y; self.w = w; self.alan = alan; self.butun = butun
        }
    }

    public struct Durum: Equatable, Sendable {
        /// Kaçıncı adım (0: kapak, 1: tablonun tamamı, n: n − 1. ayrıntı); ara değerler geçiş
        public var k: Double
        /// Son ayrıntıdan sonra çıkış (0 → 1, ekran yüksekliği boyunca)
        public var cikis: Double
        public var resim: Kare
        /// `--glow`: tablodan yayılan bulanık renk
        public var parilti: Double
        public var resimOpak: Double
        /// `--veil`: biyografinin koyu zemini
        public var perde: Double
        public var baslikOpak: Double
        public var adOpak: Double
        public var govdeOpak: Double
        /// `--wipe`: imzanın sağdan kalan gizli payı (0 … 1)
        public var silme: Double
        /// `--rise` (pt)
        public var yukselme: Double
        /// `--hero`: kapak yazıları ve kapak gölgesi
        public var kapak: Double
        /// Sahnenin alttan kırpılan payı (pt)
        public var kirpAlt: Double
        /// Maske: bu yüksekliğe kadar tam, `maskeSon`'da saydam
        public var maskeDolu: Double
        public var maskeSon: Double
        /// "↑ Bugün · Hayatı ↓" şeridi
        public var icBaslik: Double
        let azHareket: Bool

        /// n. notun (0 tabanlı) saydamlığı: yalnız o adımdaki not görünür
        public func notOpak(_ j: Int) -> Double {
            (k.rounded() == Double(j + 1) ? 1 : 0) * (1 - BugunSahnesi.sinirla(cikis * 6))
        }

        /// n. notun dikey kayması (pt): gelirken alttan, giderken üste ±16
        public func notKayma(_ j: Int) -> Double {
            azHareket ? 0 : min(16, max(-16, -(k - Double(j) - 1) * 32))
        }

        public var kapakEtkin: Bool { kapak >= 0.35 }
        public var icEtkin: Bool { !(kapak > 0.4 || cikis > 0.12) }
    }

    public let genislik: Double, yukseklik: Double, oran: Double
    public let kirp: [Double]
    public let azHareket: Bool
    /// Bir adımın kaydırma boyu (`stride`)
    public let adim: Double
    /// Biyografinin sahnenin üstüne bindiği pay (`overlap`)
    public let bindirme: Double
    public let kareler: [Kare]

    /// Not sayısı (tablonun tamamı + ayrıntılar)
    public var notSayisi: Int { kareler.count - 1 }
    /// Sahnenin kaydırma bölümünün yüksekliği (`#tour`)
    public var turYuksekligi: Double { adim * Double(notSayisi) + yukseklik + bindirme }
    /// Biyografinin başladığı kaydırma konumu (`#paper` offsetTop)
    public var kagitUstu: Double { turYuksekligi - bindirme }

    /// - Parameters:
    ///   - oran: genişlik / yükseklik
    ///   - kirp: `[x, y, w, h]` (0…1), yoksa bütün resim
    ///   - odak: kapakta resmin odağı (0…1)
    ///   - noktalar: ayrıntıların resimdeki kutuları (0…1)
    ///   - notUstleri: her notun sahnedeki üst kenarı (pt); ilki tablonun tamamı, sonrakiler ayrıntılar
    public init(genislik W: Double, yukseklik H: Double, oran ham: Double, kirp k: [Double]?, odak: (x: Double, y: Double),
                yakin: Double, noktalar: [CGRect], notUstleri: [Double], azHareket: Bool) {
        genislik = W; yukseklik = H; oran = max(0.01, ham); self.azHareket = azHareket
        let kr = (k?.count == 4 && (k?[2] ?? 0) > 0 && (k?[3] ?? 0) > 0) ? k! : [0, 0, 1, 1]
        kirp = kr
        adim = (H * 0.74).rounded()
        bindirme = azHareket ? 0 : (H * 0.7).rounded()
        let R = oran
        let (cx, cy, cw, ch) = (kr[0], kr[1], kr[2], kr[3])
        func cerceve(_ x: Double, _ y: Double, _ w: Double, _ alan: Double) -> Kare {
            let h = w / R
            func yer(_ z: Double, _ a: Double, _ b: Double) -> Double { a > b ? (a + b) / 2 : Self.sinirla(z, a, b) }
            return Kare(x: yer(W / 2 - x * w, W - (cx + cw) * w, -cx * w),
                        y: yer(alan * 0.46 - y * h, alan - (cy + ch) * h, -cy * h), w: w, alan: alan, butun: false)
        }
        func butun(_ alan: Double) -> Kare {
            let w = min(W * 0.94, (alan - 69) * R)
            return Kare(x: (W - w) / 2, y: 60 + (alan - 60 - w / R) / 2, w: w, alan: alan, butun: true)
        }
        var ilk = cerceve(odak.x, odak.y, max(W / cw, H * R / ch) * yakin, H)
        ilk.y = Self.sinirla(H * 0.36 - odak.y * ilk.w / R, H - (cy + ch) * ilk.w / R, -cy * ilk.w / R)
        var liste = [ilk]
        for (i, ust) in notUstleri.enumerated() {
            let alan = ust - 18
            // Hareketi Azalt: yakınlaşma yok (Emre); her not tablonun tamamıyla, ayrıntı çerçeveyle gösterilir
            if i == 0 || azHareket || i - 1 >= noktalar.count {
                liste.append(butun(alan))
                continue
            }
            let p = noktalar[i - 1]
            let (px, py) = (Double(p.midX), Double(p.midY))
            var w = min(W * 0.92 / Double(p.width), (alan - 42) * R * 0.93 / Double(p.height), W * 5.5)
            w = max(w, W / cw)
            var f = cerceve(px, py, w, alan)
            if px > cx + cw || px < cx { f.x = Self.sinirla(W / 2 - px * w, W - w, 0) }
            if py > cy + ch || py < cy { f.y = Self.sinirla(alan / 2 - py * w / R, alan - w / R, 0) }
            liste.append(f)
        }
        kareler = liste
    }

    /// `y`: dikey kaydırma konumu (pt)
    public func durum(_ y: Double) -> Durum {
        let W = genislik, H = yukseklik, N = Double(notSayisi)
        let k = Self.sinirla(y / adim, 0, N)
        let i = Int(k.rounded(.down))
        let a = kareler[i], b = kareler[min(i + 1, notSayisi)]
        let t = azHareket ? (k - Double(i)).rounded() : Self.yumusak(Self.sinirla((k - Double(i) - 0.105) / 0.79))
        func karis(_ x: Double, _ z: Double) -> Double { x + (z - x) * t }
        let alan = karis(a.alan, b.alan)
        let gen = exp(karis(log(a.w), log(b.w)))
        func konum(_ xEkseni: Bool) -> Double {
            let A = xEkseni ? W / 2 : a.alan / 2, B = xEkseni ? W / 2 : b.alan / 2
            let av = xEkseni ? a.x : a.y, bv = xEkseni ? b.x : b.y
            return karis(A, B) + gen * karis((av - A) / a.w, (bv - B) / b.w)
        }
        let cikis = azHareket ? 0 : Self.sinirla((y - adim * N) / H)
        let cek = Self.yumusak(Self.sinirla(cikis / 0.64))
        func harman(_ v: Double, _ w: Double) -> Double { v + (w - v) * cek }
        let sig = min(W * 0.9, H * 0.35 * oran)
        let w = harman(gen, sig)
        let resim = Kare(x: harman(konum(true), (W - sig) / 2), y: harman(konum(false), (H * 0.45 - sig / oran) / 2),
                         w: w, alan: alan, butun: t > 0.5 ? b.butun : a.butun)
        func evre(_ taban: Double, _ aralik: Double) -> Double {
            azHareket ? 1 : Self.yumusak(Self.sinirla((cikis - taban) / aralik))
        }
        let op = Self.sinirla(1 - k * 1.8)
        let gorunen = harman(alan, H * 0.51)
        return Durum(
            k: k, cikis: cikis, resim: resim, parilti: cek * 0.56,
            resimOpak: azHareket ? 1 : 1 - evre(0.38, 0.48),
            perde: evre(0.025, 0.235), baslikOpak: evre(0.21, 0.25), adOpak: evre(0.29, 0.28),
            govdeOpak: evre(0.39, 0.29),
            silme: azHareket ? 0 : 1 - Self.yumusak(Self.sinirla((cikis - 0.24) / 0.41)),
            yukselme: azHareket ? 0 : 24 * (1 - Self.yumusak(Self.sinirla(cikis / 0.49))),
            kapak: op, kirpAlt: max(0, H - gorunen - 12),
            maskeDolu: gorunen - 54 * (1 - op) * (1 - cek), maskeSon: gorunen + 14,
            icBaslik: (1 - op) * (1 - Self.sinirla(cikis * 5)), azHareket: azHareket)
    }

    /// n. adımın kaydırma konumu (`step(i)`: `(i + 1) · stride`; 0 kapak)
    public func adimKonumu(_ n: Int) -> Double { Double(max(0, min(n, notSayisi))) * adim }

    /// Kaydırmanın durakları: kapak, her not (`adimKonumu`) ve biyografinin başı (`kagitUstu`)
    public var duraklar: [Double] { (0...notSayisi).map(adimKonumu) + [kagitUstu] }

    /// Parmak bırakılınca kaydırmanın varacağı yer (Emre: "her iniş daha yavaş olsun, yanlışlıkla iki sayfa iniyor").
    /// Prototipte kaydırma serbestti; burada bir el hareketi sahnede en çok bir durak ilerler: savurmak da yalnız bir
    /// sonraki nota (ya da son nottan biyografinin başına) götürür. Kısa bir çekiş (`adim`ın %12'sinden az) bulunduğu
    /// durağa geri bırakır. Biyografinin içinde kaydırma serbesttir; aşağıdan yukarı savrulunca biyografinin başında
    /// durur.
    /// - Parameters:
    ///   - baslangic: el hareketi başlarken kaydırma konumu
    ///   - hedef: sistemin önerdiği varış (hız dahil)
    public func yaslanma(baslangic y0: Double, hedef y1: Double) -> Double {
        let kagit = kagitUstu
        let pay = 1.0
        if y0 > kagit + pay { return max(y1, kagit) }
        let d = duraklar
        let fark = y1 - y0
        if abs(fark) < adim * 0.12 {
            if y0 >= kagit - pay, y1 >= kagit { return y1 }
            return d.min { abs($0 - y0) < abs($1 - y0) } ?? y1
        }
        if fark > 0 {
            guard let sonraki = d.first(where: { $0 > y0 + pay }) else { return y1 }
            return sonraki
        }
        return d.last(where: { $0 < y0 - pay }) ?? 0
    }

    // MARK: Yardımcılar

    /// `clamp(v, l, h) = max(l, min(h, v))`
    static func sinirla(_ v: Double, _ l: Double = 0, _ h: Double = 1) -> Double { max(l, min(h, v)) }
    /// `ease(t) = t²(3 − 2t)`
    static func yumusak(_ t: Double) -> Double { t * t * (3 - 2 * t) }
}

/// Bugün ekranının yazı, ölçü ve renk kuralları (prototipin CSS'i ve `load()`'u)
public enum BugunTonu {
    /// Gövde metni, vurgular ve imza (Emre'nin notu)
    public static let govde = "#e2d8c9"
    public static let vurgu = "#e1bb82"
    public static let imza = "#ecc997"

    /// CSS `clamp(a, b·vw, c)`
    public static func olcek(_ genislik: Double, _ en: Double, _ vw: Double, _ cok: Double) -> Double {
        min(cok, max(en, genislik * vw / 100))
    }

    /// Yan boşluk `--p: clamp(20px, 6.7vw, 34px)`
    public static func yan(_ genislik: Double) -> Double { olcek(genislik, 20, 6.7, 34) }

    /// Kapaktaki adın boyu: uzun ad (20 harften çok) küçük, imzasız sanatçının adı büyük
    public static func kapakAdBoyu(genislik w: Double, ad: String, imzali: Bool) -> Double {
        let uzun = ad.count > 20
        switch (imzali, uzun) {
        case (true, false): return olcek(w, 40, 11.2, 57)
        case (true, true): return olcek(w, 33, 9, 46)
        case (false, false): return olcek(w, 44, 13.6, 69)
        case (false, true): return olcek(w, 36, 10.7, 56)
        }
    }

    /// Kapakta "Eser · yıl" satırı: başlık 42 harften uzunsa 16, değilse 20
    public static func eserSatiriBoyu(_ baslik: String) -> Double { baslik.count > 42 ? 16 : 20 }

    /// Kısa ekran (`max-height: 704px`) ve orta (`730px`)
    public static func kisa(_ yukseklik: Double) -> Bool { yukseklik <= 704 }

    /// Kapak yazısının alt payı: `99px + güvenli alan` (kısa ekranda 82); sekme çubuğu ve ayar dilinin üstünde kalır
    public static func kapakAlti(yukseklik h: Double, altGuvenli: Double) -> Double {
        let tasarim = (h <= 730 ? 82 : 99) + altGuvenli
        return max(tasarim, cubukUstu(altGuvenli: altGuvenli) + 14)
    }

    /// Sekme çubuğu ve ortadaki ayar dilinin ekranın altından yüksekliği
    public static func cubukUstu(altGuvenli: Double) -> Double {
        max(SekmeCubugu.Olcu.enAzAlt, altGuvenli) + SekmeCubugu.Olcu.yukseklik
            + SekmeCubugu.Olcu.dilYukseklik - SekmeCubugu.Olcu.dilBindirme
    }

    /// Eser seçkisinin alt payı (`106px + güvenli alan`): son satır sekme çubuğunun üstünde
    public static func galeriAlti(altGuvenli: Double) -> Double {
        max(106 + altGuvenli, cubukUstu(altGuvenli: altGuvenli) + 24)
    }

    /// Notların alt payı (`6.4svh + güvenli alan`, kısa ekranda 34)
    public static func notAlti(yukseklik h: Double, altGuvenli: Double) -> Double {
        kisa(h) ? 34 : h * 0.064 + altGuvenli
    }

    public struct NotYazisi: Equatable, Sendable {
        public var baslik: Double, metin: Double, satir: Double
    }

    /// Notun başlık ve metin boyu; `sikisik`: not ekranın %37'sinden uzun ya da başlığı 45 harften uzun
    public static func notYazisi(genislik w: Double, yukseklik h: Double, sikisik: Bool) -> NotYazisi {
        switch (kisa(h), sikisik) {
        case (false, false): return NotYazisi(baslik: olcek(w, 29, 8.4, 42), metin: olcek(w, 17, 4.8, 22), satir: 1.35)
        case (false, true): return NotYazisi(baslik: 25, metin: 16, satir: 1.22)
        case (true, false): return NotYazisi(baslik: 26, metin: 16, satir: 1.22)
        case (true, true): return NotYazisi(baslik: 23, metin: 15, satir: 1.22)
        }
    }

    public static func sikisikMi(baslik: String, notBoyu: Double, yukseklik: Double) -> Bool {
        baslik.count > 45 || notBoyu > yukseklik * 0.37
    }

    /// Notun üst yazısı: tablonun notu künye; ayrıntılarda eserin adı (40 harften kısaysa) ya da "Resmin içinde"
    public static func notEtiketi(_ j: Int, eser: String, kunye: String) -> String {
        j == 0 ? kunye : (eser.count < 40 ? eser : "Resmin içinde")
    }

    /// Biyografideki ad: son boşluktan (parantez varsa parantezden) ikiye; ilk parça eğik ve küçük
    public static func kagitAdi(_ ad: String) -> (ilk: String, son: String) {
        if let r = ad.range(of: " (") {
            return (String(ad[..<r.lowerBound]), String(ad[ad.index(after: r.lowerBound)...]))
        }
        if let r = ad.range(of: " ", options: .backwards) {
            return (String(ad[..<r.lowerBound]), String(ad[r.upperBound...]))
        }
        return ("", ad)
    }

    /// Biyografinin özeti ve devamı: 180. harften sonraki ilk cümle sonu (450'yi geçmezse); yoksa 400 harften uzun
    /// metinde 360'tan önceki son boşluk (sonuna "…"), değilse metnin tamamı.
    public static func biyografi(_ metin: String) -> (ozet: String, devam: String) {
        let t = Array(metin.trimmingCharacters(in: .whitespacesAndNewlines))
        var kes = -1
        if t.count > 180 {
            for i in 180..<t.count where ".!?".contains(t[i]) {
                guard i + 1 == t.count || t[i + 1].isWhitespace else { continue }
                // `(?<=.{180})`: önündeki 180 harfte satır sonu yok
                guard !t[(i - 180)..<i].contains(where: \.isNewline) else { continue }
                kes = i
                break
            }
        }
        if kes < 0 || kes > 450 {
            if t.count > 400 {
                kes = -1
                var j = min(360, t.count - 1)
                while j >= 0 { if t[j] == " " { kes = j; break }; j -= 1 }
            } else {
                kes = t.count
            }
        }
        let son = min(t.count, kes + 1)
        let ozet = String(t[0..<max(0, son)]) + (kes >= 0 && kes < t.count && t[kes] == " " ? "…" : "")
        let devam = son < t.count ? String(t[son...]).trimmingCharacters(in: .whitespacesAndNewlines) : ""
        return (ozet, devam)
    }

    /// Yatay şeritte görünen kart (1 tabanlı): `1 + round(scrollLeft / (kart + aralık))`
    public static func sira(kayma: Double, kart: Double, aralik: Double, adet: Int) -> Int {
        guard adet > 0, kart + aralik > 0 else { return 1 }
        return min(adet, max(1, 1 + Int((kayma / (kart + aralik)).rounded())))
    }

    /// Sekme çubuğu: kapakta ve eser seçkisinde görünür; arada aşağı inerken saklanır, yukarı çıkarken görünür
    public static func cubukGizli(y: Double, sahne: BugunSahnesi, galeriUstu: Double, asagi: Bool) -> Bool {
        let H = sahne.yukseklik
        let k = BugunSahnesi.sinirla(y / sahne.adim, 0, Double(sahne.notSayisi))
        return y > H * 0.14 && y < galeriUstu - H * 0.12
            && (k < Double(sahne.notSayisi) || y < sahne.kagitUstu || asagi)
    }

    /// Tablodan örneklenen rengi biyografinin zeminine uygun koyulaştırır (0…1): renk tonu korunur, en parlak kanal
    /// ~0,29'a iner, gri tablolarda biraz ısıtılır.
    public static func pigment(_ r: Double, _ g: Double, _ b: Double) -> (r: Double, g: Double, b: Double) {
        let enCok = max(r, g, b, 0.001)
        let o = min(0.29 / enCok, 0.5)
        let (rr, gg, bb) = (r * o, g * o, b * o)
        // Doygunluğu düşük renklerde biraz sıcaklık (prototipin tonları kahveye çalar)
        let doygunluk = (enCok - min(r, g, b)) / enCok
        let sicak = max(0, 0.25 - doygunluk) * 0.12
        return (min(1, rr + sicak), min(1, gg + sicak * 0.55), bb)
    }
}

/// "Hikâyelerde" şeridinin kartları: sanatçının kendi hikâyesi, sonra sanatçının geçtiği dizi bölümleri
public struct BugunYapragi: Equatable, Sendable, Identifiable {
    public var id: String { hikaye.id }
    /// Üst yazı: "Sanatçının hikâyesi" ya da dizinin adı
    public var etiket: String
    public var hikaye: SanatciHikayesi
    public var bolum: DiziBolumu?

    public static func liste(sanatci: String, hikaye: SanatciHikayesi?, bolumler: [DiziBolumu],
                             diziAdi: (String) -> String?) -> [BugunYapragi] {
        var l: [BugunYapragi] = []
        if let h = hikaye, h.id == sanatci { l.append(BugunYapragi(etiket: "Sanatçının hikâyesi", hikaye: h, bolum: nil)) }
        for b in bolumler where b.sanatcilar.contains(sanatci) && !l.contains(where: { $0.id == b.id }) {
            l.append(BugunYapragi(etiket: diziAdi(b.dizi) ?? "Hikâye dizisi", hikaye: b.hikaye, bolum: b))
        }
        return l
    }
}
