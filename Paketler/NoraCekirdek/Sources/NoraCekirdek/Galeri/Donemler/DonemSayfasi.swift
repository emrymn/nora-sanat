// Kaynak: Emre'nin AtlasDonemler paketi (Claude-24-08-09, 01-Donemler) index.html: `const D`, `page`, `wall`, `historyPart`,
// `essayHTML`, `sampleHTML`, `feature7`/`init9`, `ground`, `motif`, `ornament`, `filigree`, `awaken`.
// Z21: Galeri › Akımlar'da bir döneme dokununca açılan iç sayfanın verisi. `donem_sayfalari.json` paketten
// `Testler/donemler/donustur.mjs` ile üretilir: paketteki dosya adları yerine sitenin katalog anahtarları (`q:QID`,
// `c:<commons>`) ve yerel görsel adları (16 hex) kullanılır. Görünüş ölçüleri prototipin 390 pt genişlikteki
// hesaplanmış stillerinden (`Testler/donemler/olc.mjs`).
import Foundation

/// Bütün dönem sayfaları (paketle gelen JSON)
public struct DonemSayfalari: Decodable, Sendable {
    public let surum: Int
    public let kaynak: String
    public let sekiller: Sekiller
    public let donemler: [DonemSayfasi]

    /// Dönemlerin ortak çizimleri (SVG yol verisi): madalyon motifleri (`motifs`), süs birimleri (`ornament` `unit`),
    /// kapak süsleri (`filigree`: kemer, dalga, yaprak, çerçeve)
    public struct Sekiller: Decodable, Sendable {
        public let motifler: [String]
        public let susler: [String]
        public let filigranlar: [String: String]
    }

    /// Uygulamayla gelen veri (bozuksa nil; sayfa eski akım sayfasına düşer)
    public static let paket: DonemSayfalari? = {
        guard let url = Bundle.module.url(forResource: "donem_sayfalari", withExtension: "json"),
              let d = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(DonemSayfalari.self, from: d)
    }()

    /// Akımın sayfası. Z21: Uluslararası Gotik, Gotik'le birleşik (`Birlesme`); D'de olmayan akımlarda nil.
    public func sayfa(_ akim: String) -> DonemSayfasi? {
        let ad = Birlesme.akimAdi(akim)
        return donemler.first { $0.akim == ad }
    }

    /// Alttaki "Sonraki akım": sıradaki dönem; sonuncudan sonra ilk (prototipte "Başa dön")
    public func sonraki(_ s: DonemSayfasi) -> (sayfa: DonemSayfasi, basaDon: Bool)? {
        guard let i = donemler.firstIndex(where: { $0.akim == s.akim }), !donemler.isEmpty else { return nil }
        return i + 1 < donemler.count ? (donemler[i + 1], false) : (donemler[0], true)
    }
}

public struct DonemSayfasi: Decodable, Sendable, Identifiable {
    /// Katalogdaki akım adı (`title`)
    public let akim: String
    /// Prototipteki sıra (`D` dizisinin indeksi; akimlar.json `sira`)
    public let sira: Int
    /// `era`
    public let donem: String
    /// Dönemin hikâyesi başlığı (`sub`)
    public let baslik: String
    /// Kapaktaki eserin tarihi (`date`)
    public let tarih: String
    /// Dönemin hikâyesi paragrafları (`body`)
    public let anlatim: [String]
    /// "İki eserde üslup" başlığı (`heading`)
    public let uslupBasligi: String
    /// `signs`
    public let isaretler: [Isaret]
    /// İki eserde üslup: `eserler` indeksleri (`pair`)
    public let cift: [Int]
    /// Öne çıkan eser: `eserler` indeksi (`pick`)
    public let secili: Int
    /// Akımları karşılaştır (`near`, adlarıyla)
    public let komsular: [String]
    /// Beş eser (`works`): 0 kapak, `secili` öne çıkan, 4 "Yakından bak"
    public let eserler: [DonemEseri]
    /// `people` + `ids` + kısa adlar (`nick`); paketten sonra kataloğa eklenenler `katalogla` ile sonda
    public internal(set) var sanatcilar: [DonemSanatcisi]
    public let renk: Renk
    /// Dönemin yazı tipi (`font`): gothic, cinzel, almendra, i, e, librecaslondisplay, petitformalscript, bodonimoda,
    /// fraunces, gloock, bigshouldersdisplay
    public let yazi: String
    public let sekil: Sekil
    public let gorunus: Gorunus
    /// `sources`
    public let kaynaklar: [Kaynak]
    public let inceleme: Inceleme
    public let yakindan: Yakindan
    public let hikaye: Hikaye
    public let oneCikan: OneCikan
    /// Yalnız Yüksek Rönesans: Giampietrino kopyası (`copy8`, loss8)
    public let kopya: Kopya?

    public var id: String { akim }

    /// Kapaktaki eser (`works[0]`)
    public var kapakEseri: DonemEseri? { eserler.first }
    /// Öne çıkan eser (`works[pick]`)
    public var oneCikanEser: DonemEseri? { eserler.indices.contains(secili) ? eserler[secili] : nil }
    /// "İki eserde üslup" eserleri (`pair`)
    public var ciftEserleri: [DonemEseri] { cift.compactMap { eserler.indices.contains($0) ? eserler[$0] : nil } }

    /// "Kaynaklar": önce görsellerin kaynağı ve lisansı (`[r.detail, ...Object.values(r.extra)]`: `baslik · lisans atıf`),
    /// sonra dönemin kaynakları (`sources`)
    public var kaynakSatirlari: [Kaynak] {
        let ekler = inceleme.ekler.sorted { (Int($0.key) ?? 0) < (Int($1.key) ?? 0) }.map(\.value)
        let gorseller = [(yakindan.eserBasligi, yakindan.lisans, yakindan.atif, yakindan.kaynak)]
            + ekler.map { ($0.baslik, $0.lisans, $0.atif, $0.kaynak) }
        return gorseller.filter { !$0.3.isEmpty }.map { b, l, a, k in
            Kaynak(ad: "\(b) · \(l) \(a)".trimmingCharacters(in: .whitespaces), adres: k)
        } + kaynaklar
    }

    // MARK: Parçalar

    public struct Isaret: Decodable, Sendable, Hashable {
        public let eser: String
        public let metin: String
    }

    public struct Kaynak: Decodable, Sendable, Hashable {
        public let ad: String
        public let adres: String
    }

    /// Eser üzerinde bir nokta (yüzde, görselin sol üstünden)
    public struct Nokta: Decodable, Sendable, Hashable {
        public let ad: String
        public let x: Double
        public let y: Double
        public let not: String
    }

    public struct Renk: Decodable, Sendable, Hashable {
        /// `ink`
        public let murekkep: String
        /// `bg`
        public let zemin: String
        /// `gold`
        public let altin: String
        /// `colors`: palet şeridi (altı renk; ilki ve sonuncusu `--hue1`/`--hue2`)
        public let palet: [String]
        /// `ground(j)`: zeminin iki renk yıkaması (`--washA`, `--washB`)
        public let yikama: [String]
    }

    public struct Sekil: Decodable, Sendable, Hashable {
        /// `motif(j)`: kaç kez döndürüldüğü ve hangi şekil (`sekiller.motifler`)
        public let motif: Motif
        /// `ornament()`: süs birimi (`sekiller.susler` indeksi)
        public let sus: Int
        /// `ground(j)`: zeminin gravürü
        public let gravur: Gravur
        /// `filigree(j)`: kemer | yaprak | dalga | cerceve
        public let filigran: String
        /// `awaken`: rozet (Gotik, Prerafaelitler, Art Nouveau) | motif
        public let madalyon: String
        /// Kapak açılışının maskesi (`page`: `--mask`): elips | perde | kose
        public let maske: String
        /// Kapaktaki toz (`page` `dust`): hale | su | yaprak | toz
        public let toz: String
        /// Kapak görselinin dikey odağı (`object-position` y, yüzde)
        public let kapakOdagi: Double

        public struct Motif: Decodable, Sendable, Hashable {
            public let adet: Int
            public let tur: Int
        }

        public struct Gravur: Decodable, Sendable, Hashable {
            public let yol: String
            public let adet: Int
            public let renk: String
            public let kalinlik: Double
        }
    }

    /// Prototipin 390 pt genişlikte ölçülen, dönemden döneme değişen görünüşü (yoksa ortak değerler)
    public struct Gorunus: Decodable, Sendable, Hashable {
        /// Kapak yüksekliği (390 pt'de)
        public let kapak: Double?
        public let baslik: Baslik?
        public let hikayeBasligi: Yazi?
        /// Dönemin hikâyesinin çift çizgili çerçevesi (Gotik, Prerafaelitler, Art Nouveau)
        public let cerceve: Cerceve?
        /// İlk üç sanatçının kemeri
        public let kemer: Kemer?
        /// Öbür sanatçıların yuvarlak yüzü
        public let yuz: Yuz?
        /// İlk üç sanatçının imzası
        public let imza: Yazi?
        /// "İki eserde üslup" başlığı (yalnız farklıysa)
        public let uslupBasligi: Yazi?
        /// Öne çıkan eserin başlığı büyük harf (Ekspresyonizm)
        public let oneCikanBuyuk: Bool?
        /// "Sanatçılar" başlığı (`.salon h2`)
        public let duvarBasligi: Yazi?
        /// İlk üç kemerin yüksekliği, dikey kayması, eğimi ve genişlik payı (`flex`)
        public let kemerler: [KemerAyari]?
        public let kemerAraligi: Double?
        /// Kemerin dış çizgisi (`outline`)
        public let kemerCizgisi: Kenar?
        /// Palet şeridi (`.pal`)
        public let palet: Palet?
        /// "İki eserde üslup" kutusu (`.lens`): kenar, köşe yuvarlaklığı, iç boşluk (dikey, yatay)
        public let uslupKutusu: Kutu?
        /// Kapağın alt çizgisi (Erken Rönesans)
        public let kapakAlti: Kenar?

        public struct Baslik: Decodable, Sendable, Hashable {
            public let boy: Double
            /// orta | sol
            public let hiza: String
            public let buyuk: Bool
            /// Ukiyo-e: dikey kartuş (sağda)
            public let dikey: Bool?
            public let alt: Double
            public let sol: Double
            public let kartus: Kartus?
            /// Başlığın solundaki çizgi (Art Nouveau) ve iç boşluğu
            public let cizgi: Cizgi?
            /// Başlığın dönüşü (derece; Ekspresyonizm)
            public let aci: Double?
        }

        public struct Cizgi: Decodable, Sendable, Hashable {
            public let tur: String
            public let kalinlik: Double
            public let renk: String
            public let ic: Double
        }

        public struct KemerAyari: Decodable, Sendable, Hashable {
            public let boy: Double
            public let kayma: Double
            public let egim: Double
            public let oran: Double
        }

        public struct Palet: Decodable, Sendable, Hashable {
            public let boy: Double
            public let ara: Double
            public let yuvarlak: Bool
            public let egim: Bool
        }

        public struct Kutu: Decodable, Sendable, Hashable {
            public let kenar: Kenar?
            public let yuvarlak: Double
            public let ic: [Double]
        }

        public struct Kartus: Decodable, Sendable, Hashable {
            public let zemin: String
            public let yazi: String
            public let kenar: Kenar?
        }

        public struct Yazi: Decodable, Sendable, Hashable {
            public let yazi: String
            public let boy: Double
            public let hiza: String?
            public let buyuk: Bool?
            public let agirlik: Double?
            public let aralik: Double?
            public let renk: String?
        }

        public struct Kenar: Decodable, Sendable, Hashable {
            /// cift | duz
            public let tur: String
            public let kalinlik: Double
            public let renk: String
        }

        public struct Cerceve: Decodable, Sendable, Hashable {
            public let tur: String
            public let kalinlik: Double
            public let renk: String
            /// İç boşluk: dikey, yatay
            public let ic: [Double]
        }

        public struct Kemer: Decodable, Sendable, Hashable {
            /// kemer:<dikey yüzde> | kubbe:<üst>:<alt> | elips | kose | leke
            public let bicim: String
            public let en: Double
            public let boy: Double
            public let kenar: Kenar?
        }

        public struct Yuz: Decodable, Sendable, Hashable {
            public let bicim: String
            public let boy: Double
            public let kenar: Kenar?
        }
    }

    /// "İncele" (kapak eserinde çizgiler ve mercek; Z21b)
    public struct Inceleme: Decodable, Sendable, Hashable {
        /// Kapak eserinin üzerine çizilen kılavuz (`svg`, 0–100 kutusunda)
        public let cizgi: String
        /// `why`
        public let aciklama: String
        /// `observation`
        public let gozlem: String
        /// `lesson`
        public let ders: String
        /// Kapak eserindeki noktalar (`points`)
        public let noktalar: [Nokta]
        /// Eser indeksine göre not (`insight`)
        public let icgoruler: [String: String]
        /// Öbür eserlerdeki noktalar (`extra`)
        public let ekler: [String: Ek]

        public struct Ek: Decodable, Sendable, Hashable {
            public let noktalar: [Nokta]
            /// Kaynaklar satırı: eserin adı, lisansı, kaynağı, atıf
            public let baslik: String
            public let lisans: String
            public let kaynak: String
            public let atif: String
        }
    }

    /// "Yakından bak" (`detail`; Z21b): beşinci eser, 48 nokta notu
    public struct Yakindan: Decodable, Sendable, Hashable {
        public let baslik: String
        public let eser: DonemEseri
        /// Kaynaklar satırındaki eser adı (`detail.ref.baslik`)
        public let eserBasligi: String
        public let noktalar: [Nokta]
        public let lisans: String
        public let kaynak: String
        public let atif: String
        public let dayanak: [Kaynak]
    }

    /// "Eserin hikâyesi" (`story`): dönemin anlatımından ayrı bölüm
    public struct Hikaye: Decodable, Sendable, Hashable {
        public let baslik: String
        public let eser: DonemEseri
        public let anlatim: [String]
        public let dayanak: [Kaynak]
    }

    /// "Öne çıkan eser" (`feature7`, `lab`, `focus7`; Z21c)
    public struct OneCikan: Decodable, Sendable, Hashable {
        /// Tam ekranda yakınlaşılacak nokta (`focus7`)
        public let odak: Nokta
        public let lab: Lab

        public struct Nokta: Decodable, Sendable, Hashable {
            public let x: Double
            public let y: Double
            public let ad: String
        }
    }

    /// Öne çıkan eser etkileşimi (`lab` + `init9`'daki dönem tabloları)
    public struct Lab: Decodable, Sendable, Hashable {
        /// `lab.mode`
        public let tur: String
        public let ad: String
        /// Üç başlık
        public let basliklar: [String]
        public let notlar: [String]
        /// `init9` `points[n]`: üç durak (merkez ve boyut, yüzde)
        public let alanlar: [Alan]?
        /// `init9` `tracks[n]`: üç iz (SVG yolu, 0–100)
        public let izler: [String]?
        /// rays: ışınların dış uçları ve kaçış noktası
        public let isinlar: [XY]?
        public let kacis: XY?
        /// fold: kanatların kenarı (yüzde)
        public let kenar: Double?
        /// silhouette: çokgen
        public let siluet: [XY]?
        /// depth: başlangıç ve yol (yüzde)
        public let derinlik: [Double]?
        /// axis, fall: tek çizgi
        public let cizgi: String?

        public struct Alan: Decodable, Sendable, Hashable {
            public let x: Double
            public let y: Double
            public let en: Double
            public let boy: Double
        }

        public struct XY: Decodable, Sendable, Hashable {
            public let x: Double
            public let y: Double
        }

        /// Prototipin bildiği 17 kip
        public static let kipler: Set<String> = [
            "fold", "axis", "rays", "beam", "trail", "bands", "ranks", "horizon", "fall", "depth", "scale", "frame",
            "echo", "distance", "veil", "silhouette", "contrast",
        ]
    }

    /// Yüksek Rönesans: Giampietrino'nun yaklaşık 1520 tarihli kopyası
    public struct Kopya: Decodable, Sendable, Hashable {
        public let ad: String
        public let sanatciAdi: String
        public let oran: Double
        public let kaynak: String
        /// Görselin sitedeki yerel adı (sanat-atlasi #321)
        public let gorsel: String?
        public let katalogDisi: String?

        /// Görüntüleyici için eser kaydı (görsel yerel adıyla)
        public var eser: Eser? { gorsel.map { DonemEseri.paketEseri(ad: ad, sanatci: nil, gorsel: $0) } }
    }
}

/// Dönem sayfasındaki bir eser: katalogdaki karşılığı (sanatçı kimliği + anahtar + yerel görsel)
public struct DonemEseri: Decodable, Sendable, Hashable {
    /// Paketteki Türkçe ad
    public let ad: String
    /// Sanatçı kimliği (katalogda)
    public let sanatci: String?
    public let sanatciAdi: String
    /// Paketteki görselin en / boy oranı: kılavuzlar yalnız bu kırpımdaki görsele uygulanır
    public let oran: Double
    /// Katalogdaki eser anahtarı (`Eser.anahtar`)
    public let anahtar: String?
    /// Paketteki görselin katalogdaki yerel adı (16 hex)
    public let gorsel: String?
    /// Katalogda yoksa nedeni; görseli o zaman sitede yalnız yerel adıyla (`gorsel`, sanat-atlasi #321)
    public let katalogDisi: String?
    /// Katalogdaki görsel paketteki görselden farklı kırpılmış (kılavuz uygulanmaz)
    public let farkliKirpim: Bool?

    /// Ekrandaki ad: parantezli özgün ad atılır (`title.split(' (')[0]`)
    public var kisaAd: String { ad.components(separatedBy: " (").first ?? ad }

    /// Katalogdaki karşılığı: önce anahtar, sonra paketteki görselin yerel adı
    public func bul(_ eserler: [Eser], adresler: GorselAdresleri) -> Eser? {
        guard katalogDisi == nil else { return nil }
        if let a = anahtar, let e = eserler.first(where: { $0.anahtar == a }) { return e }
        guard let g = gorsel else { return nil }
        return eserler.first { $0.gorseller.contains { adresler.yerelAd($0) == g } }
    }

    /// Katalog dışı eser için Görüntüleyici kaydı: paketteki görselin kendisi, sitede yerel adıyla. Kataloğa eklenmez.
    public var paketEseri: Eser? {
        guard katalogDisi != nil, let g = gorsel else { return nil }
        return Self.paketEseri(ad: ad, sanatci: sanatci, gorsel: g)
    }

    static func paketEseri(ad: String, sanatci: String?, gorsel: String) -> Eser {
        var e = Eser(anahtar: "\(Gorsel.yerelTur):\(gorsel)", kaynak: "paket", kaynaklar: ["paket"], baslik: ad, tarih: "",
                     yil: nil, muze: "", kursKonu: nil, qid: nil, gorseller: [Gorsel(k: Gorsel.yerelTur, i: gorsel)],
                     pekistirme: false, sl: 0)
        e.sid = sanatci ?? ""
        return e
    }

    /// Paketteki görselle aynı yerel görsel (kılavuzlar ona göre); yoksa nil
    public func ayniGorsel(_ e: Eser, adresler: GorselAdresleri) -> Gorsel? {
        guard let g = gorsel else { return nil }
        return e.gorseller.first { adresler.yerelAd($0) == g }
    }

    /// Katalog eseri, paketteki görsel başta: kart, tam ekran ve kılavuzlar aynı görseli kullanır (`secilen` ilk görseldir)
    public func katalogEseri(_ eserler: [Eser], adresler: GorselAdresleri) -> Eser? {
        guard var e = bul(eserler, adresler: adresler) else { return nil }
        if let g = gorsel, let i = e.gorseller.firstIndex(where: { adresler.yerelAd($0) == g }), i > 0 {
            let x = e.gorseller.remove(at: i)
            e.gorseller.insert(x, at: 0)
        }
        return e
    }

    /// Yüzde koordinatlı kılavuz bu görsele uygulanabilir mi: aynı yerel görsel ve aynı en-boy oranı (%3)
    public func kilavuzUyar(_ gorselOrani: Double?) -> Bool {
        guard farkliKirpim != true, let o = gorselOrani, o > 0, oran > 0 else { return false }
        return abs(o - oran) / oran <= 0.03
    }
}

extension DonemSayfasi {
    /// Paket (AtlasDonemler) hazırlandıktan sonra kataloğa eklenen sanatçılar (ör. Gustave Doré, sanat-atlasi #322)
    /// paketin listesinden sonra, katalog sırasıyla eklenir; paketteki sıra, kısa adlar ve kemerdeki üçlü değişmez.
    /// `katalog`: sitenin görünen sanatçıları (`SiteKatalogu.sanatcilar`).
    public func katalogla(_ katalog: [Sanatci]) -> DonemSayfasi {
        let varolan = Set(sanatcilar.map(\.id))
        let ek = katalog.filter { Birlesme.akimAdi($0.akim) == akim && !varolan.contains($0.id) }
        guard !ek.isEmpty else { return self }
        var s = self
        s.sanatcilar += ek.map { k in
            DonemSanatcisi(id: k.id, ad: k.ad, kisa: k.ad.split(separator: " ").last.map(String.init) ?? k.ad, portre: false)
        }
        return s
    }
}

public struct DonemSanatcisi: Decodable, Sendable, Hashable {
    public let id: String
    public let ad: String
    /// Kısa ad (`nick`): ilk üç kemerde
    public let kisa: String
    /// Sitenin künyesinde portresi var mı (yoksa sanatçının eseri)
    public let portre: Bool
}

// MARK: - Düzen kuralları (wall, page)

public enum DonemDuzeni {
    /// `wall()`: ilk üç sanatçı kemerde, kalanlar yuvarlak yüzle iki sütunda
    public static func kemerdekiler(_ s: DonemSayfasi) -> [DonemSanatcisi] { Array(s.sanatcilar.prefix(3)) }
    public static func digerleri(_ s: DonemSayfasi) -> [DonemSanatcisi] { Array(s.sanatcilar.dropFirst(3)) }

    /// Kemerdeki ad: ikiden fazla sanatçı varsa kısa ad (`i<3&&l>2?nick[p]:p`)
    public static func imza(_ s: DonemSayfasi, _ i: Int) -> String {
        guard s.sanatcilar.indices.contains(i) else { return "" }
        return i < 3 && s.sanatcilar.count > 2 ? s.sanatcilar[i].kisa : s.sanatcilar[i].ad
    }

    /// `wall()` `--cover`: sanatçı sayısına göre kapak yüksekliği (ölçü yoksa)
    public static func kapakYuksekligi(_ s: DonemSayfasi) -> Double {
        if let k = s.gorunus.kapak { return k }
        let l = s.sanatcilar.count
        return l >= 10 ? 269 : l > 6 ? 299 : 338
    }

    /// `wall()` `--panel`: kemerin yüksekliği (ölçü yoksa)
    public static func kemerYuksekligi(_ s: DonemSayfasi) -> Double {
        if let k = s.gorunus.kemer?.boy { return k }
        let l = s.sanatcilar.count
        return l > 9 ? 140 : l > 4 ? 154 : 190
    }

    /// Baş harfler (`face`: portre ve eser yoksa)
    public static func basHarfler(_ ad: String) -> String {
        ad.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined()
    }

    /// Kapak başlığının boyu: prototip `cqw` ile genişliğe bağlı; 390 pt'deki ölçüden oranla
    public static func baslikBoyu(_ s: DonemSayfasi, genislik: Double) -> Double {
        let olcu = s.gorunus.baslik?.boy ?? {
            let n = s.akim.count
            return (n > 24 ? 9 : n > 15 ? 9.5 : n > 10 ? 11 : 16) * 3.9
        }()
        return s.gorunus.baslik?.dikey == true ? olcu : olcu * genislik / 390
    }
}

// MARK: - Çizimler (SVG metni; ekranda `SVGCizim` ile okunur)

public enum DonemCizimleri {
    /// `motif(j)`: şekil `adet` kez döndürülür (viewBox -46 -46 92 92). İki daire (r 11, r 37 kesikli) ayrıca çizilir.
    public static func motif(_ s: DonemSayfasi, _ k: DonemSayfalari.Sekiller) -> String {
        let m = s.sekil.motif
        guard k.motifler.indices.contains(m.tur), m.adet > 0 else { return bos(-46, -46, 92, 92) }
        let yol = k.motifler[m.tur]
        let parca = (0..<m.adet).map { "<g transform=\"rotate(\(sayi(Double($0) * 360 / Double(m.adet))))\"><path d=\"\(yol)\"/></g>" }
        return "<svg viewBox=\"-46 -46 92 92\">\(parca.joined())</svg>"
    }

    /// `ground(j)`: zeminin gravürü (viewBox -53 -53 106 106), `adet` kez döndürülmüş yol
    public static func gravur(_ s: DonemSayfasi) -> String {
        let g = s.sekil.gravur
        let parca = (0..<max(g.adet, 1)).map {
            "<g transform=\"rotate(\(sayi(360 * Double($0) / Double(max(g.adet, 1)))))\"><path d=\"\(g.yol)\"/></g>"
        }
        return "<svg viewBox=\"-53 -53 106 106\">\(parca.joined())</svg>"
    }

    /// `ornament()`: 18 birimlik yedi süs, sağda aynalanmış yedi süs, ortada baklava (viewBox 0 0 320 28)
    public static func sus(_ s: DonemSayfasi, _ k: DonemSayfalari.Sekiller) -> String {
        guard k.susler.indices.contains(s.sekil.sus) else { return bos(0, 0, 320, 28) }
        let b = k.susler[s.sekil.sus]
        let yarim = (0..<7).map { "<g transform=\"translate(\(18 * $0) 0)\"><path d=\"\(b)\"/></g>" }.joined()
        return "<svg viewBox=\"0 0 320 28\"><g transform=\"translate(0 2)\">\(yarim)</g>"
            + "<g transform=\"translate(320 2) scale(-1 1)\">\(yarim)</g>"
            + "<path d=\"M128 14h64M160 1l12 13-12 13-12-13ZM160 7l5 7-5 7-5-7Z\"/></svg>"
    }

    /// `filigree(j)`: kapağın süsü (viewBox 0 0 200 200, `preserveAspectRatio=none`)
    public static func filigran(_ s: DonemSayfasi, _ k: DonemSayfalari.Sekiller) -> String {
        let tur = s.sekil.filigran
        let yol = k.filigranlar[tur] ?? k.filigranlar["cerceve"] ?? ""
        var ek: String
        switch tur {
        case "dalga":
            ek = "<g transform=\"translate(0 4)\"><path d=\"\(yol)\"/></g><g transform=\"translate(0 9)\"><path d=\"\(yol)\"/></g>"
        case "yaprak":
            ek = "<g transform=\"translate(200 0) scale(-1 1)\"><path d=\"\(yol)\"/></g>"
        case "kemer":
            ek = ""
        default:
            ek = "<path d=\"M73 9H127M100 3L106 9L100 15L94 9Z\"/>"
        }
        if s.sira == 25 {
            // Art Nouveau: üstte on iki küçük baklava (`<rect … rotate(45)>`)
            ek = (0..<12).map { i -> String in
                let x = 8 + 16 * i
                return "<g transform=\"rotate(45 \(x + 4) 11)\"><path d=\"M\(x) 7h8v8h-8Z\"/></g>"
            }.joined()
        }
        return "<svg viewBox=\"0 0 200 200\"><path d=\"\(yol)\"/>\(ek)</svg>"
    }

    /// `awaken` rozeti (Gotik, Prerafaelitler, Art Nouveau): 16 yaprak (viewBox 0 0 200 200; daireler ayrıca)
    public static let rozet: String = {
        let yaprak = "M100 8Q81 26 100 47Q119 26 100 8ZM100 16L96 27L100 38L104 27ZM100 50Q83 65 100 88Q117 65 100 50Z"
        let l = (0..<16).map { "<g transform=\"rotate(\(sayi(22.5 * Double($0))) 100 100)\"><path d=\"\(yaprak)\"/></g>" }
        return "<svg viewBox=\"0 0 200 200\">\(l.joined())</svg>"
    }()

    static func bos(_ x: Double, _ y: Double, _ w: Double, _ h: Double) -> String {
        "<svg viewBox=\"\(sayi(x)) \(sayi(y)) \(sayi(w)) \(sayi(h))\"></svg>"
    }

    static func sayi(_ x: Double) -> String {
        x == x.rounded() ? String(Int(x)) : String(format: "%.4f", x)
    }
}
