// Z15 · Hikâye kitabı: sanat-atlasi data/hikaye_kitabi.json (Atlas toplu metin paketi, 01-Hikayeler/book.json;
// içerik temeli af282ec). Biçim:
//   {docs: [{id, name, subtitle, artist, short: [satır], full: [satır], sources: [{baslik, adres}]}],
//    works: {anahtar: {q, name, artist, year, museum, url, width, height}}}
//   satır: {title, era, ps: [paragraf], note, kind ("turn" = dönüm noktası), q (works anahtarı ya da null), source}
// Kurallar (paketin Claude.txt'si): 66 sanatçı hikâyesi ve 36 dizi bölümü `id` ile eşleşir. `full` eski uzun metnin
// yerine geçer; `short` seçkidir (kısa sürüm), ikisi birbirine eklenmez. Her sürüm kendi satır sırasıyla: başlıklı
// satır yeni bölüm açar, başlıksız satır önceki bölümün devamıdır; `q` doluysa eser o satırın metninin hemen ardından
// (paragrafı boşsa önceki paragrafın ardından). Görseller sona taşınmaz, yeniden sıralanmaz. Anahtarlar aynen korunur
// ("london", "c…" gibi Wikidata olmayan anahtarlar dahil). Dosya yoksa uygulama eski hikâyeleri gösterir.
import Foundation

/// Paketin `works` kaydı: katalogda bulunamayan eserin görseli ve künyesi
public struct HikayeKitabiEseri: Equatable, Hashable, Sendable {
    public var anahtar: String
    public var ad: String
    public var sanatci: String
    public var yil: String
    public var muze: String
    public var url: String
    public var en: Int?
    public var boy: Int?

    public init(anahtar: String, ad: String, sanatci: String = "", yil: String = "", muze: String = "", url: String,
                en: Int? = nil, boy: Int? = nil) {
        self.anahtar = anahtar; self.ad = ad; self.sanatci = sanatci; self.yil = yil; self.muze = muze; self.url = url
        self.en = en; self.boy = boy
    }

    /// Wikidata kimliği mi (Q + rakam)? Öbür anahtarlar ("london", "c3832…") yardımcı anahtardır.
    public var qidMi: Bool { HikayeKitabiVerisi.qidMi(anahtar) }

    /// Görselin en/boy oranı
    public var oran: Double? {
        guard let en, let boy, en > 0, boy > 0 else { return nil }
        return Double(en) / Double(boy)
    }
}

/// Bir sürümün satırı
public struct HikayeKitabiSatiri: Equatable, Sendable {
    public var baslik: String
    public var donem: String
    public var paragraflar: [String]
    public var not: String
    public var donum: Bool
    public var eser: String?

    public init(baslik: String = "", donem: String = "", paragraflar: [String] = [], not: String = "",
                donum: Bool = false, eser: String? = nil) {
        self.baslik = baslik; self.donem = donem; self.paragraflar = paragraflar; self.not = not; self.donum = donum
        self.eser = eser
    }
}

/// Bir yazının (sanatçı hikâyesi ya da dizi bölümü) iki sürümü
public struct HikayeKitabiKaydi: Equatable, Sendable {
    public enum Surum: String, Sendable { case kisa, uzun }

    public var id: String
    public var ad: String
    public var altBaslik: String
    public var sanatciMi: Bool
    public var kisa: [HikayeKitabiSatiri]
    public var uzun: [HikayeKitabiSatiri]
    public var kaynaklar: [HikayeKaynagi]

    public init(id: String, ad: String, altBaslik: String, sanatciMi: Bool, kisa: [HikayeKitabiSatiri],
                uzun: [HikayeKitabiSatiri], kaynaklar: [HikayeKaynagi]) {
        self.id = id; self.ad = ad; self.altBaslik = altBaslik; self.sanatciMi = sanatciMi
        self.kisa = kisa; self.uzun = uzun; self.kaynaklar = kaynaklar
    }

    public func satirlar(_ s: Surum) -> [HikayeKitabiSatiri] { s == .kisa ? kisa : uzun }
}

/// Ayrıştırılmış dosya
public struct HikayeKitabiVerisi: Equatable, Sendable {
    public static let dosya = "hikaye_kitabi.json"
    /// Bölüm başındaki küçük yazı: dönüm noktası satırında `"Dönüm noktası · <dönem>"`
    public static let donumEtiketi = "Dönüm noktası"

    public var kayitlar: [String: HikayeKitabiKaydi]
    public var eserler: [String: HikayeKitabiEseri]

    public init(kayitlar: [String: HikayeKitabiKaydi] = [:], eserler: [String: HikayeKitabiEseri] = [:]) {
        self.kayitlar = kayitlar
        self.eserler = eserler
    }

    public var bosMu: Bool { kayitlar.isEmpty }

    public static func qidMi(_ s: String) -> Bool {
        s.count > 1 && s.first == "Q" && s.dropFirst().allSatisfy(\.isNumber)
    }

    /// Dosya okunamazsa ya da bozuksa boş kitap (uygulama eski hikâyelerle sürer)
    public static func coz(_ veri: Data?) -> HikayeKitabiVerisi {
        guard let v = veri, let j = try? JSONDeger.coz(v) else { return HikayeKitabiVerisi() }
        func metin(_ d: JSONDeger?) -> String {
            guard let d else { return "" }
            if case .bos = d { return "" }
            return d.jsMetni.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        var eserler: [String: HikayeKitabiEseri] = [:]
        for (k, w) in j["works"]?.nesne?.ciftler ?? [] {
            guard !k.isEmpty, let u = w["url"]?.doluMetin else { continue }
            eserler[k] = HikayeKitabiEseri(anahtar: k, ad: metin(w["name"]), sanatci: metin(w["artist"]),
                                           yil: metin(w["year"]), muze: metin(w["museum"]), url: u,
                                           en: w["width"]?.tamSayi, boy: w["height"]?.tamSayi)
        }
        func satirlar(_ d: JSONDeger?) -> [HikayeKitabiSatiri] {
            (d?.dizi ?? []).map { r in
                HikayeKitabiSatiri(
                    baslik: metin(r["title"]), donem: metin(r["era"]),
                    paragraflar: (r["ps"]?.dizi ?? []).compactMap { $0.metin?.trimmingCharacters(in: .whitespacesAndNewlines) }
                        .filter { !$0.isEmpty },
                    not: metin(r["note"]), donum: r["kind"]?.metin == "turn", eser: r["q"]?.doluMetin)
            }
        }
        var kayitlar: [String: HikayeKitabiKaydi] = [:]
        for d in j["docs"]?.dizi ?? [] {
            guard let id = d["id"]?.doluMetin else { continue }
            let kaynaklar = (d["sources"]?.dizi ?? []).compactMap { k -> HikayeKaynagi? in
                guard let a = k["adres"]?.doluMetin, a.hasPrefix("http") else { return nil }
                return HikayeKaynagi(baslik: k["baslik"]?.doluMetin ?? HikayeAkisi.alanAdi(a), adres: a)
            }
            let k = HikayeKitabiKaydi(id: id, ad: metin(d["name"]), altBaslik: metin(d["subtitle"]),
                                      sanatciMi: d["artist"]?.dogru ?? false, kisa: satirlar(d["short"]),
                                      uzun: satirlar(d["full"]), kaynaklar: kaynaklar)
            guard !k.uzun.isEmpty || !k.kisa.isEmpty else { continue }
            kayitlar[id] = k
        }
        return HikayeKitabiVerisi(kayitlar: kayitlar, eserler: eserler)
    }

    /// Satırlar → bölümler. Başlıklı satır yeni bölüm açar (dönüm noktasında yıllar satırı "Dönüm noktası · dönem");
    /// başlıksız satır önceki bölümün devamı (baştakiler başlıksız bir bölümde). Eser satırın son paragrafının hemen
    /// ardından; satırın paragrafı yoksa önceki paragrafın ardından (bölümün başındaysa başlıktan sonra). Not, eserin notu.
    public func bolumler(_ satirlar: [HikayeKitabiSatiri]) -> [HikayeBolumu] {
        var l: [HikayeBolumu] = []
        for s in satirlar {
            if !s.baslik.isEmpty || l.isEmpty {
                let yillar = s.donum ? [Self.donumEtiketi, s.donem].filter { !$0.isEmpty }.joined(separator: " · ") : s.donem
                l.append(HikayeBolumu(baslik: s.baslik, yillar: yillar, paragraflar: [], eserler: [], donum: s.donum))
            }
            l[l.count - 1].paragraflar += s.paragraflar
            if let q = s.eser {
                let w = eserler[q]
                l[l.count - 1].eserler.append(HikayeEseri(qid: Self.qidMi(q) ? q : "", bag: s.not,
                                                           sonra: l[l.count - 1].paragraflar.count - 1, kitap: w))
            } else if !s.not.isEmpty {
                // Eseri olmayan satırın notu metnin parçası olarak kalır
                l[l.count - 1].paragraflar.append(s.not)
            }
        }
        return l
    }

    /// Eski kayıttan (başlık, bağlantılar, dizi bilgisi korunur) kitabın sürümüyle yeni hikâye. Kayıt yoksa nil.
    /// Sanatçı hikâyesinde paketin `name`'i sanatçının adı olduğundan eski başlık kalır, alt başlık paketin;
    /// dizi bölümünde ad ve alt başlık paketin. Giriş ve kapanış bölümlere dağılmıştır (boş).
    public func hikaye(_ eski: SanatciHikayesi, _ surum: HikayeKitabiKaydi.Surum) -> SanatciHikayesi? {
        guard let k = kayitlar[eski.id] else { return nil }
        let satirlar = k.satirlar(surum)
        guard !satirlar.isEmpty else { return nil }
        var h = eski
        if !k.sanatciMi, !k.ad.isEmpty { h.baslik = k.ad }
        if !k.altBaslik.isEmpty { h.altBaslik = k.altBaslik }
        h.giris = []
        h.kapanis = []
        h.bolumler = bolumler(satirlar)
        if !k.kaynaklar.isEmpty { h.kaynaklar = k.kaynaklar }
        h.kelime = h.paragraflar.reduce(0) { $0 + $1.split(whereSeparator: \.isWhitespace).count }
        return h
    }

    /// Dizi kataloğunun bölümlerine kitabın sürümü (dizi ve sıra korunur)
    public func dizi(_ k: DiziKatalogu, _ surum: HikayeKitabiKaydi.Surum) -> DiziKatalogu {
        var y = k
        for (id, b) in k.bolumler {
            if let h = hikaye(b.hikaye, surum) { y.bolumler[id] = DiziBolumu(id: b.id, dizi: b.dizi, sira: b.sira, hikaye: h) }
        }
        return y
    }

    /// Dönüm noktası bölümünün sırası (yoksa nil)
    public static func donumBolumu(_ h: SanatciHikayesi) -> Int? { h.bolumler.firstIndex(where: \.donum) }
}
