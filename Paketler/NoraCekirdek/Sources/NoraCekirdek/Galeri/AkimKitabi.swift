// Kaynak: Claude-Galeri paketi 02-Akimlar (Claude.txt, Atlas28.js, 28-Akim.pdf, Akis28.mp4, AkimlarGiris.mp4). Sitede yok (Z7d).
// Atlas28.js'deki `layouts`, `artDirection` ve `notes` satır sırasına bağlı; burada akımın adına (katalogdaki kimliği)
// bağlandı, sıra değişse de her akım kendi sayfa tasarımını korur.
import Foundation

/// Galeri › Akımlar kitabının arayüzden bağımsız kuralları: 28 sayfanın tasarımı, sayfa geçişi, dizin araması, kaydırıcı.
public enum AkimKitabi {
    /// `layouts[i][0]`: sayfanın temel düzeni
    public enum Tur: String, Sendable, CaseIterable {
        /// `margin`: görsel bir yanda, tarih dikey olarak öbür yanda
        case kenar
        /// `round`: yuvarlak görsel, ortalı yazı
        case yuvarlak
        /// `heading`: tarih, başlık, görsel, açıklama
        case baslik
        /// `cover`: görsel sayfayı kaplar, yazı altta koyu geçişin üstünde
        case kapak
        /// `wide`: başlık, geniş görsel, tarih, açıklama
        case genis
        /// `portrait`: dik görsel, altında tarih, başlık, açıklama
        case portre
    }

    /// `artDirection`: 5.–28. sayfaların özel görünüşü (adlar Atlas28.js'deki CSS sınıfları)
    public enum Yon: String, Sendable, CaseIterable {
        case laguna, elongated, chiaroscuro, still, flemish, window, classical, ceiling, rocaille, temple, storm, botanical
        case salon, valley, plein, print, canvas, dream, vienna, anxiety, planes, collage, surreal, postwar
    }

    /// Sayfadaki öğeler (dikey sırayla)
    public enum Parca: Sendable, Hashable { case tarih, baslik, gorsel, not }

    /// Başlığın yazı yüzü (`.entry:nth-child(3n+2)` italik, `3n` Newsreader, kalanı Bodoni)
    public enum BaslikYuzu: Sendable, Equatable { case serif, serifItalik, okuma }

    public struct Sayfa: Equatable, Sendable {
        public let tur: Tur
        /// Kâğıt ve mürekkep rengi (`#` olmadan, `layouts[i][1…2]`)
        public let kagit: String
        public let murekkep: String
        /// Görselin genişliği (sayfanın oranı) ve dikey odağı (`object-position` y)
        public let genislik: Double
        public let odak: Double
        public let yon: Yon?
        /// Editoryal kısa açıklama (`notes[i]`); yoksa ekran akımın sayısını yazar
        public let not: String?
    }

    // MARK: Tasarım tablosu

    /// Atlas28.js `layouts` + `artDirection` + `notes`, prototipteki sırayla (28-Akim.pdf)
    static let tablo: [(ad: String, tur: Tur, kagit: String, murekkep: String, w: Double, odak: Double, yon: Yon?, not: String)] = [
        ("Gotik", .kenar, "f7efdf", "732d19", 80, 31, nil,
         "Altın zemin üzerinde ince çizgiler, uzun figürler ve kutsal hikâyeler."),
        ("Erken Rönesans", .yuvarlak, "f5e4d7", "79382a", 87, 50, nil,
         "Perspektif, resmin düz yüzeyinde derinlik yanılsaması yaratıyor."),
        ("Kuzey Rönesansı", .baslik, "e3ebe5", "173d38", 78, 48, nil,
         "Yağlıboyanın saydam katmanlarında ışık, kumaş ve gündelik hayat."),
        ("Yüksek Rönesans", .kapak, "ebe3cd", "43341c", 100, 28, nil,
         "İnsan bedeni, doğa ve mimari aynı kompozisyonda dengeye kavuşuyor."),
        ("Venedik Rönesansı", .genis, "e4e8ef", "263b60", 94, 43, .laguna,
         "Venedik’in değişken ışığında biçimleri renk kuruyor."),
        ("Maniyerizm", .portre, "eee1d9", "762d38", 69, 24, .elongated,
         "Uzayan bedenler ve beklenmedik renklerle bozulan klasik denge."),
        ("İtalyan Barok ve Caravaggizm", .kapak, "ece0ce", "582b17", 94, 35, .chiaroscuro,
         "Karanlığın içinden gelen ışık, sahnenin en gergin anını seçiyor."),
        ("İspanyol Barok", .genis, "e8e4d9", "34291e", 85, 55, .still,
         "Sade nesnelerde ve portrelerde ışığın sessiz gücü."),
        ("Flaman Barok", .baslik, "f1e2d6", "692621", 100, 38, .flemish,
         "Hareketli bedenler, kıvrılan kumaşlar ve yoğun renkler."),
        ("Hollanda Altın Çağı", .kenar, "f1e6cc", "503721", 77, 29, .window,
         "Pencereden düşen ışık, ev içleri ve kent hayatı."),
        ("Fransız Klasisizmi", .genis, "e7ebed", "314963", 100, 40, .classical,
         "Antik anlatılar, ölçülü hareketler ve düzenli kompozisyonlar."),
        ("Geç İtalyan Barok", .portre, "efdee1", "603247", 75, 50, .ceiling,
         "Tavan resimleri mimarinin sınırlarını gökyüzüne açıyor."),
        ("Rokoko", .baslik, "f7e6e1", "7d4657", 92, 50, .rocaille,
         "Pastel renkler ve kıvrımlı çizgiler arasında saray hayatı."),
        ("Neoklasisizm", .genis, "e6e4db", "363c4b", 89, 46, .temple,
         "Antik dünyanın öyküleri kesin çizgilerle yeniden anlatılıyor."),
        ("Romantizm", .kapak, "eee3d9", "692d20", 100, 52, .storm,
         "Doğanın görkemi karşısında korku, hayranlık ve yalnızlık."),
        ("Prerafaelitler", .portre, "e0e9dd", "294c37", 62, 32, .botanical,
         "Şiir ve efsaneler, doğadan alınan ince ayrıntılarla buluşuyor."),
        ("Akademizm ve Oryantalizm", .baslik, "efe4d4", "634127", 96, 48, .salon,
         "Akademik resim geleneğinde tarih ve hayal edilen Doğu."),
        ("Barbizon ve Realizm", .genis, "e4ebdf", "304535", 92, 48, .valley,
         "Kır yaşamı ve emek, büyük tuvallerin merkezine yerleşiyor."),
        ("Empresyonizm", .kenar, "e3edf0", "345677", 84, 46, .plein,
         "Kısa fırça darbeleriyle gün ışığının geçici renkleri."),
        ("Ukiyo-e (Japon baskısı)", .genis, "f6f1e2", "173961", 98, 45, .print,
         "Ahşap baskılarda keskin konturlar, dalgalar ve kent hayatı."),
        ("Post-Empresyonizm", .kapak, "f1e5cb", "654b22", 97, 38, .canvas,
         "Renk ve biçim, kişisel bir anlatım diline dönüşüyor."),
        ("Sembolizm", .baslik, "eee0cf", "69362b", 85, 40, .dream,
         "Düşler ve mitler, görünmeyen duygulara biçim veriyor."),
        ("Art Nouveau ve Viyana Secession", .portre, "f3e9d1", "50422a", 71, 29, .vienna,
         "Bitkisel çizgilerle geometrik desenler yüzeyi kaplıyor."),
        ("Ekspresyonizm", .kenar, "f3dfcf", "7b331b", 76, 46, .anxiety,
         "İç dünyanın gerilimi renkleri ve yüzleri dönüştürüyor."),
        ("Kübizm", .genis, "ebeae6", "222222", 95, 48, .planes,
         "Bir nesnenin farklı bakış açıları aynı yüzeyde birleşiyor."),
        ("Dada", .baslik, "f6e5cb", "a22b19", 87, 50, .collage,
         "Gündelik nesneler sanatın sınırlarını sorguluyor."),
        ("Sürrealizm", .kapak, "dbe7df", "1d4043", 100, 29, .surreal,
         "Rüyaların mantığı gündelik dünyanın içine sızıyor."),
        ("Savaş sonrası figürasyon", .genis, "eee0dc", "6b2526", 90, 50, .postwar,
         "Savaşın ardından beden, hafıza ve kırılganlık."),
    ]

    static let adla: [String: Int] = Dictionary(tablo.enumerated().map { ($1.ad, $0) }, uniquingKeysWith: { a, _ in a })

    /// Akımın sayfası. Tabloda olmayan (yeni) akım, kitaptaki sırasına göre tablonun temel düzenini alır; özel görünüşü
    /// ve açıklaması olmaz.
    public static func sayfa(_ ad: String, sira: Int) -> Sayfa {
        if let i = adla[ad] {
            let t = tablo[i]
            return Sayfa(tur: t.tur, kagit: t.kagit, murekkep: t.murekkep, genislik: t.w / 100, odak: t.odak / 100, yon: t.yon, not: t.not)
        }
        let t = tablo[((sira % tablo.count) + tablo.count) % tablo.count]
        return Sayfa(tur: t.tur, kagit: t.kagit, murekkep: t.murekkep, genislik: t.w / 100, odak: t.odak / 100, yon: nil, not: nil)
    }

    /// Öğelerin sayfadaki sırası (Atlas28.js'de `sheets` kurulumu ve `artDirection`'dan sonraki taşımalar, CSS `order`).
    /// `kapak` türünde ilk öğe görseldir, kalanı görselin üstünde altta durur.
    public static func parcalar(_ s: Sayfa) -> [Parca] {
        switch s.yon {
        case .laguna, .classical, .temple, .valley, .print, .planes, .postwar:
            return [.baslik, .tarih, .gorsel, .not]
        case .elongated, .ceiling, .botanical, .vienna:
            return [.tarih, .gorsel, .not, .baslik]
        case .flemish, .rocaille, .salon, .dream, .collage:
            return [.gorsel, .tarih, .baslik, .not]
        case .still:
            return [.tarih, .gorsel, .baslik, .not]
        default:
            break
        }
        switch s.tur {
        case .kenar: return [.gorsel, .baslik, .not]
        case .yuvarlak: return [.gorsel, .tarih, .baslik, .not]
        case .baslik: return [.tarih, .baslik, .gorsel, .not]
        case .kapak, .portre: return [.gorsel, .tarih, .baslik, .not]
        case .genis: return [.baslik, .gorsel, .tarih, .not]
        }
    }

    /// `margin` sayfalarında tarih görselin yanında dikey durur (tek sayfada solda, çiftte sağda)
    public static func tarihYanda(_ s: Sayfa) -> Bool { s.tur == .kenar }

    /// `.entry:nth-child(even)`: çift sayfa (1'den sayınca); görsel ve tarih yer değiştirir
    public static func cift(_ i: Int) -> Bool { i % 2 == 1 }

    public static func baslikYuzu(_ i: Int) -> BaslikYuzu {
        switch (i + 1) % 3 {
        case 2: return .serifItalik
        case 0: return .okuma
        default: return .serif
        }
    }

    /// `--size`: ad 19 harften uzunsa ekranın %8'i, 10'dan uzunsa %10'u, değilse %15'i; en çok 68
    public static func baslikBoyu(_ ad: String, ekran: Double) -> Double {
        let n = ad.count
        return min(ekran * (n > 19 ? 0.08 : n > 10 ? 0.10 : 0.15), 68)
    }

    // MARK: Geçiş

    /// Bir sayfanın geçişteki durumu. `delta` = sayfanın sırası − kitabın konumu (ör. 3,4'te 4. sayfa için 0,6).
    /// İki sayfa aynı alanda durur, parmağın yalnız %6'sı kadar kayar (`translateY(-delta*94%)` kaydırmanın üstüne);
    /// gelen sayfayı alttan yukarı ilerleyen yumuşak kenarlı maske açar: maskenin merkezi sayfa yüksekliğinin
    /// 1,14 − 1,28 × ilerleme'si, kenar genişliği %28. Görünmeyen sayfa (|delta| ≥ 1) için nil.
    public struct Gecis: Equatable, Sendable {
        /// Sayfanın dikey kayması (sayfa yüksekliğinin oranı)
        public let kayma: Double
        /// Maskenin saydamdan siyaha geçtiği aralık (yukarıdan aşağı, yüksekliğin oranı); nil: maske yok
        public let maske: ClosedRange<Double>?
    }

    public static func gecis(_ delta: Double) -> Gecis? {
        guard abs(delta) < 1 else { return nil }
        guard delta > 0 else { return Gecis(kayma: delta * 0.06, maske: nil) }
        let merkez = 1.14 - 1.28 * (1 - delta)
        return Gecis(kayma: delta * 0.06, maske: (merkez - 0.14)...(merkez + 0.14))
    }

    /// Hareketi Azalt: standart sayfalama (sayfa tam boyu kadar kayar, maske yok)
    public static func sadeGecis(_ delta: Double) -> Gecis? {
        abs(delta) < 1 ? Gecis(kayma: delta, maske: nil) : nil
    }

    /// Kâğıdın rengi: konumun altındaki ve üstündeki sayfaların karışımı (`color-mix`), karışım oranı (0…1)
    public static func kagitKarisimi(_ konum: Double, adet: Int) -> (alt: Int, ust: Int, oran: Double) {
        guard adet > 0 else { return (0, 0, 0) }
        let p = min(Double(adet - 1), max(0, konum))
        let alt = Int(p.rounded(.down))
        return (alt, min(alt + 1, adet - 1), p - Double(alt))
    }

    /// Bırakılınca gidilecek sayfa (`scroll-snap-stop: always`: bir seferde en çok bir sayfa). `tahmin` sürüklemenin
    /// hızıyla beklenen bitiş konumu; yarım sayfayı geçerse komşu sayfaya gidilir.
    public static func hedef(baslangic: Int, tahmin: Double, adet: Int) -> Int {
        guard adet > 0 else { return 0 }
        let fark = tahmin - Double(baslangic)
        let adim = abs(fark) >= 0.5 ? (fark > 0 ? 1 : -1) : 0
        return min(adet - 1, max(0, baslangic + adim))
    }

    /// Sağ kenar kaydırıcısı: dokunulan yerin oranından (0 üst, 1 alt) sayfa
    public static func kaydirici(_ oran: Double, adet: Int) -> Int {
        guard adet > 1 else { return 0 }
        return min(adet - 1, max(0, Int((Double(adet - 1) * oran).rounded())))
    }

    /// Kaydırıcının balonu: "1210–1427    ·    1 / 28"
    public static func ipucu(tarih: String, _ i: Int, adet: Int) -> String {
        "\(tarih)    ·    \(i + 1) / \(adet)"
    }

    // MARK: Ölçüler (Z7f)

    /// Sayfanın ölçüleri sayfa alanının gerçek yüksekliğinden (pt). Prototipte sayfa alanı görünür yüksekliğin %80'i
    /// (başlık ve alt çubuk 168 px / 844); `vh` bu yüzden sayfa yüksekliğinin 1/80'i. Kısa sayfada (`sikis` < 1)
    /// bütün `vh`'lik ölçüler birlikte küçülür; dip satırı ve içeriğin dibe bıraktığı pay da yükseklikten.
    public struct Olcu: Equatable, Sendable {
        /// Prototipin `vh` birimi (küçültme uygulanmış)
        public let vh: Double
        /// Küçültme: 676 pt'lik sayfada (prototip, 844 pt ekran) ve üstünde 1; kısaldıkça en çok 0,8'e iner
        public let sikis: Double
        /// "01 / 28 — Sonraki akım" satırının yüksekliği (34…42)
        public let dip: Double
        /// İçeriğin altta dip satırına bıraktığı yer
        public let altPay: Double
    }

    /// Prototipin sayfa yüksekliği (844 − 168)
    public static let referansSayfa: Double = 676

    public static func olcu(sayfaYuksekligi h: Double) -> Olcu {
        let h = max(h, 1)
        let sikis = min(1, max(0.8, 0.35 + 0.65 * h / referansSayfa))
        let dip = min(42, max(34, h * 0.062))
        let altPay = dip + min(10, max(4, h * 0.015))
        return Olcu(vh: h / 80 * sikis, sikis: sikis, dip: dip, altPay: altPay)
    }

    /// Sayfa alanının altı sekme çubuğunun üstüne (6 pt boşlukla) taşıyorsa kısaltılacak pay. `sayfaAlti` ekranın
    /// tepesinden; çubuğun yeri `SekmeCubugu.Yerlesim` ile aynı kural (`max(12, alt güvenli alan)` + 62).
    public static func cubukTasmasi(sayfaAlti: Double, ekranYuksekligi: Double, altGuvenli: Double) -> Double {
        let cubukUstu = ekranYuksekligi - max(SekmeCubugu.Olcu.enAzAlt, altGuvenli) - SekmeCubugu.Olcu.yukseklik - 6
        return max(0, sayfaAlti - cubukUstu)
    }

    /// Sayfanın dibi: "01 / 28", "Sonraki akım" (sonda "Başa dön")
    public static func dip(_ i: Int, adet: Int) -> (sayi: String, eylem: String) {
        let n = i + 1
        return ((n < 10 ? "0\(n)" : "\(n)") + " / \(adet)", i == adet - 1 ? "Başa dön" : "Sonraki akım")
    }

    // MARK: Dizin

    /// "Akım veya yıl ara": adında ya da yıllarında geçen, ya da yazılan yıl akımın yılları arasında kalan sayfalar
    public static func ara(adlar: [String], tarihler: [String], _ sorgu: String) -> [Int] {
        let q = BasyapitVitrini.duz(sorgu.trimmingCharacters(in: .whitespacesAndNewlines))
        guard !q.isEmpty else { return Array(adlar.indices) }
        let yil = Int(q)
        return adlar.indices.filter { i in
            let tarih = i < tarihler.count ? tarihler[i] : ""
            if BasyapitVitrini.duz(adlar[i] + " " + tarih).contains(q) { return true }
            let y = yillar(tarih)
            if let yil, y.count >= 2 { return yil >= y[0] && yil <= y[1] }
            return false
        }
    }

    /// Metindeki dört haneli yıllar (`/\d{4}/g`)
    static func yillar(_ s: String) -> [Int] {
        var l: [Int] = []
        var parca = ""
        for c in s + " " {
            if c.isASCII, c.isNumber { parca.append(c); continue }
            if parca.count == 4, let n = Int(parca) { l.append(n) }
            parca = ""
        }
        return l
    }
}
