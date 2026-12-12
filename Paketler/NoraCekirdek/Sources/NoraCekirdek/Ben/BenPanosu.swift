// Kaynak: sanat-atlasi js/ekranlar/ilerleme.js, js/ekranlar/pano.js, js/ekranlar/ayarlar.js @ a866b86
import Foundation

public struct AkimBasarisi: Identifiable {
    public let id: String
    public var sanatci = 0, dogru = 0, toplam = 0, kalici = 0, vade = 0
    public var oran: Double? { toplam > 0 ? Double(dogru) / Double(toplam) : nil }
}

public struct SanatciBasarisi: Identifiable {
    public let id: String
    public let dogru, toplam, kutu: Int
    public var oran: Double { Double(dogru) / Double(toplam) }
}

public struct BenPanosu {
    public let akimlar: [AkimBasarisi]
    public let zayiflar: [SanatciBasarisi]
    public let acik, kalici, vade: Int

    public init(_ il: Ilerleme, sanatcilar: [Sanatci], akimlar: [Akim], bugun: String) {
        let skorlar = il.skorlar
        let aciklar = il.acikSanatcilar(sanatcilar)
        let kurstakiler = Set(Kilit.acikSanatcilar(sanatcilar, islenen: il.islenenKume).map(\.id))
        var satirlar: [String: AkimBasarisi] = [:]
        var zayif: [SanatciBasarisi] = []
        var kalici = 0, vade = 0
        for s in aciklar {
            let kayit = skorlar[s.id]
            let skor: [Skor] = [kayit?.sanatci, kayit?.akim].compactMap { $0 }
            let gorulen = skor.filter { Leitner.goruldu($0) }
            let kutu = gorulen.map(\.kutu).min() ?? -1
            let vadeli = gorulen.contains { Leitner.vadesiGeldi($0, bugun) }
            var a = satirlar[s.akim] ?? AkimBasarisi(id: s.akim)
            a.sanatci += 1
            for x in skor {
                a.dogru += x.dogru
                a.toplam += x.dogru + x.yanlis
            }
            if kutu >= 4 { a.kalici += 1; kalici += 1 }
            if vadeli { a.vade += 1 }
            satirlar[s.akim] = a
            guard kurstakiler.contains(s.id) else { continue }
            if vadeli { vade += 1 }
            let dg = gorulen.reduce(0) { $0 + $1.dogru }
            let tp = gorulen.reduce(0) { $0 + $1.dogru + $1.yanlis }
            if tp > 0 && (dg < tp || kutu <= 1) {
                zayif.append(SanatciBasarisi(id: s.id, dogru: dg, toplam: tp, kutu: kutu))
            }
        }
        self.akimlar = Kilit.akimDurumlari(akimlar, sanatcilar, islenen: il.islenenKume)
            .filter(\.acik).compactMap { satirlar[$0.ad] }
        self.zayiflar = Array(zayif.sorted { ($0.oran, $0.kutu, -$0.toplam) < ($1.oran, $1.kutu, -$1.toplam) }.prefix(10))
        self.acik = aciklar.count
        self.kalici = kalici
        self.vade = vade
    }

    // MARK: Pano yazıları (A2: Ben "Tekrar 0" ↔ Çalış "8 kart" karışıklığı)

    /// "Kalıcı"ya dokununca çıkan açıklama. Kalıcı: görülen sorularının en zayıfı en az 4. kutuda (`kutu >= 4`).
    public static var kaliciAciklamasi: String {
        "Kalıcı: hem sanatçı hem dönem sorusunda en az \(Leitner.araliklar[4]) günlük aralığa çıkmış sanatçılar. "
            + "Bunlar seyrek sorulur; yanlış cevapta başa döner."
    }

    /// Panodaki tur düğmesinin başlığı: tekrarı gelen kart varsa "Tekrar bekliyor", yalnız yeni kart varsa "Yeni kartlar"
    public static func turBasligi(_ o: TurOzeti) -> String {
        o.tekrar > 0 ? "Tekrar bekliyor" : o.yeni > 0 && o.yeni == o.toplam ? "Yeni kartlar" : "Bugünün turu"
    }

    public static func isaretle(_ nolar: [Int], islendi: Bool, il: inout Ilerleme) {
        var s = il.islenenKume
        if islendi { s.formUnion(nolar) } else { s.subtract(nolar) }
        il.islenen = s.sorted()
    }

    /// "1–N arası hepsi işlendi"in önizlemesi (A1b): yalnız henüz işlenmemiş konular değişir; zaten işlenmişlere
    /// dokunulmaz. `yeniSanatci`: bu işaretlemeyle tekrar sırasına girecek sanatçı sayısı.
    public struct TopluIsleme: Equatable {
        public let konular: [Int]
        public let yeniSanatci: Int
        public var bos: Bool { konular.isEmpty }

        /// Onay penceresinin metni
        public var onayMetni: String {
            let liste = konular.count <= 8 ? konular.map(String.init).joined(separator: ", ")
                : konular.prefix(6).map(String.init).joined(separator: ", ") + " … \(konular.last!)"
            var m = "\(konular.count) konu işlendi sayılacak (\(liste))."
            if yeniSanatci > 0 { m += " \(yeniSanatci) yeni sanatçı tekrar sırana girecek." }
            return m + " Önceden işlenmiş konulara dokunulmaz."
        }
    }

    public static func topluIsleme(_ nolar: [Int], il: Ilerleme, sanatcilar: [Sanatci]) -> TopluIsleme {
        let islenen = il.islenenKume
        var gorulen = Set<Int>()
        let yeni = nolar.filter { !islenen.contains($0) && gorulen.insert($0).inserted }.sorted()
        guard !yeni.isEmpty else { return TopluIsleme(konular: [], yeniSanatci: 0) }
        var sonra = il
        isaretle(yeni, islendi: true, il: &sonra)
        let once = Set(il.acikSanatcilar(sanatcilar).map(\.id))
        let acilan = sonra.acikSanatcilar(sanatcilar).filter { !once.contains($0.id) }.count
        return TopluIsleme(konular: yeni, yeniSanatci: acilan)
    }

    public static func kart(_ fark: Int, il: inout Ilerleme) {
        let n = il.ayar("gunlukKart")?.tamSayi ?? 20
        il.ayarla("gunlukKart", .sayi(max(5, min(100, n + fark))))
    }

    public static func sec(_ alan: String, _ deger: String, il: inout Ilerleme) {
        il.ayarla(alan, .metin(deger))
        if alan == "gunduzRenk" { il.ayarla("tema", .metin("gunduz")) }
    }
}
