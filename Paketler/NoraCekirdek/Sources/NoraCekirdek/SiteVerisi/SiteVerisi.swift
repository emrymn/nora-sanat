// Kaynak: sanat-atlasi js/app.js basla() (hangi dosyalar yüklenir) @ a866b86 (site 1.90.3)
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Sitenin `data/*.json` dosyalarını indirir ve diskte saklar (K3: veri uygulamaya gömülmez).
/// Dosya `omur`'dan eskiyse yeniden indirilir; indirilemezse (internet yok) son inen kullanılır.
/// Widget da aynı katmanı kendi klasörüyle kullanır (App Group yok, veri paylaşılmaz).
public actor SiteVerisi {
    /// Z4r: site Cloudflare Pages'te aynı; uygulama onu Emre'nin alan adından okur. `sanat-atlasi.pages.dev`
    /// Türkiye'de 25 Kasım 2025'ten beri erişime kapalı (Emre'nin Mac'inde ve telefonunda, Wi-Fi'de de mobil veride de
    /// açılmadı); telefon bunu eski kopyalarla saklıyordu, yeni kurulumda Bugün "yüklenemedi" diyordu.
    /// Görsellerin sitedeki adresleri ve widget da buradan türer. Gizli site (`WebKabugu.adres`) bilerek eski adreste.
    public static let site = URL(string: "https://atlas.noracloud.ai/")!

    /// `SiteKatalogu`'nun kurulduğu dosyalar (js/app.js basla() sırasıyla; ilk üçü zorunlu)
    public static let katalogDosyalari = [
        "sanatcilar.json", "akimlar.json", "konular.json", "eser_turleri.json", "eser_adlari_tr.json",
        "yerel_gorseller.json", "gorsel_oranlari.json", "gorsel_kaynagi.json", "kopya_eserler.json",
        "cikarilan_gorseller.json", "eser_duzeltmeleri.json", "kisa_adlar.json", "eserler_onbellek.json",
    ]
    static let zorunlu: Set<String> = ["sanatcilar.json", "akimlar.json", "konular.json"]

    public enum Hata: Error, Equatable { case yok(String) }

    public let klasor: URL
    public let omur: TimeInterval
    let kok: URL
    let oturum: URLSession
    /// Z10b: bütün örneklerin ortak oturumu. Önceden her `SiteVerisi()` (her ekran, her görüntüleyici açılışı) kendi
    /// `URLSession`'ını kuruyordu; hiçbiri kapatılmadığı için oturumlar bellekte birikiyordu.
    static let ortakOturum: URLSession = {
        let ayar = URLSessionConfiguration.default
        ayar.timeoutIntervalForRequest = 20
        ayar.requestCachePolicy = .reloadIgnoringLocalCacheData
        return URLSession(configuration: ayar)
    }()
    /// Z10b: aynı klasör ve kökten kurulan katalog bütün örneklerde ortak (bkz. `OrtakBellek`)
    static let kataloglar = OrtakBellek<SiteKatalogu>()
    nonisolated var katalogAnahtari: String { klasor.path + "|" + kok.absoluteString }
    /// Z4q: son başarısız indirmenin nedeni ("sunucu: neden"; `AgHatasi`). İndirilemeyen dosyada eski kopya dönse de
    /// yazılır; ekran hata gösterirken nedenini buradan alır. `sonHatayiSil` ile sıfırlanır.
    public private(set) var sonHata: String?

    public func sonHatayiSil() { sonHata = nil }

    /// - Parameters:
    ///   - klasor: önbellek klasörü (varsayılan: Caches/SiteVerisi)
    ///   - omur: dosya bu kadar eskiyince yeniden indirilir
    ///   - kok: sitenin kökü (testlerde yerel sunucu)
    public init(klasor: URL? = nil, omur: TimeInterval = 6 * 3600, kok: URL = SiteVerisi.site) {
        let k = klasor ?? FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("SiteVerisi", isDirectory: true)
        try? FileManager.default.createDirectory(at: k, withIntermediateDirectories: true)
        self.klasor = k
        self.omur = omur
        self.kok = kok
        oturum = Self.ortakOturum
    }

    func yerel(_ dosya: String) -> URL {
        klasor.appendingPathComponent(dosya.replacingOccurrences(of: "/", with: "_"))
    }

    /// Diskteki kopyanın yaşı (yoksa sonsuz)
    public nonisolated func yas(_ dosya: String) -> TimeInterval {
        let u = klasor.appendingPathComponent(dosya.replacingOccurrences(of: "/", with: "_"))
        let t = (try? u.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate
        return t.map { Date().timeIntervalSince($0) } ?? .infinity
    }

    /// `data/<dosya>`: taze kopya ya da yeni indirilen; indirilemezse eski kopya; hiç yoksa nil.
    /// `zorla`: yaşına bakmadan indirmeyi dene.
    public func veri(_ dosya: String, zorla: Bool = false) async -> Data? {
        let u = yerel(dosya)
        if !zorla, yas(dosya) < omur, let d = try? Data(contentsOf: u) { return d }
        if let d = await indir(dosya) {
            try? d.write(to: u, options: .atomic)
            return d
        }
        return try? Data(contentsOf: u)
    }

    /// "Yeni sürüm var mı?": diskteki bütün kopyalar eskimiş sayılır; her dosya ilk istendiğinde yeniden indirilir
    /// (indirilemezse eski kopya kullanılmaya devam eder). Yalnız katalog değil, Bugün'ün yürüyüş ve odak dosyaları da.
    public func hepsiniEskit() async {
        let fm = FileManager.default
        for u in (try? fm.contentsOfDirectory(at: klasor, includingPropertiesForKeys: nil)) ?? [] {
            try? fm.setAttributes([.modificationDate: Date.distantPast], ofItemAtPath: u.path)
        }
        await Self.kataloglar.unut(katalogAnahtari)
    }

    /// Birden çok dosya aynı anda; dönen sözlükte yalnız elde edilenler var
    public func veriler(_ dosyalar: [String], zorla: Bool = false) async -> [String: Data] {
        await withTaskGroup(of: (String, Data?).self) { g in
            for f in dosyalar { g.addTask { (f, await self.veri(f, zorla: zorla)) } }
            var s: [String: Data] = [:]
            for await (f, d) in g { if let d { s[f] = d } }
            return s
        }
    }

    /// Sitenin verisi (`d`). Dosyalar tazeyse bellekteki katalog yeniden kurulmaz. Z10b: katalog aynı klasör ve kökü
    /// kullanan bütün örneklerde ortak; aynı anda istenirse bir kez indirilip kurulur.
    public func katalog(zorla: Bool = false) async throws -> SiteKatalogu {
        try await Self.kataloglar.deger(katalogAnahtari, omur: omur, zorla: zorla) {
            let d = await self.veriler(Self.katalogDosyalari, zorla: zorla)
            for z in Self.zorunlu where d[z] == nil { throw Hata.yok(z) }
            return try SiteKatalogu(dosyalar: d)
        }
    }

    /// Sitenin kökünden bir dosya (`data/` dışında; G3: `basyapit-dersleri/eserler/<klasör>/DERS_ORTA.md`).
    /// `veri` gibi önbelleğe alınır; .json değilse JSON denetimi yapılmaz.
    public func kokDosyasi(_ yol: String, zorla: Bool = false) async -> Data? {
        let ad = "kok/" + yol
        let u = yerel(ad)
        if !zorla, yas(ad) < omur, let d = try? Data(contentsOf: u) { return d }
        if let d = await indir(yol, onek: "", json: yol.hasSuffix(".json")) {
            try? d.write(to: u, options: .atomic)
            return d
        }
        return try? Data(contentsOf: u)
    }

    /// İndirme: 200 ve geçerli JSON ise veri, değilse nil
    func indir(_ dosya: String, onek: String = "data/", json: Bool = true) async -> Data? {
        guard let url = URL(string: onek + dosya, relativeTo: kok) else { return nil }
        let istek = URLRequest(url: url)
        let sonuc: Result<(Data, URLResponse), Error> = await withCheckedContinuation { devam in
            oturum.dataTask(with: istek) { d, y, h in
                if let d, let y, h == nil { devam.resume(returning: .success((d, y))) }
                else { devam.resume(returning: .failure(h ?? URLError(.badServerResponse))) }
            }.resume()
        }
        let ad = (url.host.map { $0 + ": " } ?? "") + onek + dosya
        switch sonuc {
        case .failure(let h):
            sonHata = ad + " · " + AgHatasi.neden(h)
            return nil
        case .success(let (d, y)):
            let durum = (y as? HTTPURLResponse)?.statusCode ?? 0
            guard durum == 200 else {
                sonHata = ad + " · " + AgHatasi.neden(durum: durum)
                return nil
            }
            guard !json || (try? JSONDeger.coz(d)) != nil else {
                sonHata = ad + " · JSON değil (araya giren bir sayfa olabilir)"
                return nil
            }
            return d
        }
    }
}
