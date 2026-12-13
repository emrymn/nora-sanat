// Kaynak: sanat-atlasi js/zaman.js, js/ekranlar/zaman.js @ a866b86
import Foundation

public enum ZamanKadrani {
    public static func sinirla(_ yil: Double) -> Int { Int(max(1250,min(2000,yil.rounded()))) }
    /// Cetvelin kapsadığı yıllar (`sinirla` ile aynı)
    public static let aralik = 1250...2000
    /// Yıl girişi (yeni, sitede yok; Nora-Inceleme 10): rakam dışını atar; aralık dışı ya da boşsa nil
    public static func yilCoz(_ metin: String) -> Int? {
        let rakam = metin.filter(\.isASCII).filter(\.isNumber)
        guard !rakam.isEmpty, rakam.count <= 4, let y = Int(rakam), aralik.contains(y) else { return nil }
        return y
    }
    public static func baslangic(_ sanatcilar: [Sanatci], islenen: Set<Int>) -> Int {
        let yillar = sanatcilar.filter { islenen.contains($0.konu ?? -1) }.compactMap(\.dogum)
        return yillar.isEmpty ? 1500 : sinirla(Double(yillar.reduce(0,+))/Double(yillar.count) + 35)
    }
    public static func evre(_ yil: Int) -> String {
        let yuzyil = (yil-1)/100+1
        let sira = (yil-1)%100
        let roma = ["","I","II","III","IV","V","VI","VII","VIII","IX"]
        return String(repeating: "X", count: yuzyil/10) + roma[yuzyil%10] + ". yüzyıl " + (sira < 33 ? "başı" : sira < 66 ? "ortası" : "sonu")
    }
    public struct Yasam: Identifiable {
        public var id: String { sanatci.id }
        public let sanatci: Sanatci
        public let bas, son: Int
        public func pay(_ yil: Int) -> Double { son == bas ? 1 : max(0,min(1,Double(yil-bas)/Double(son-bas))) }
        public func yas(_ yil: Int) -> String {
            guard let dogum = sanatci.dogum else { return "yaşı bilinmiyor" }
            if yil == dogum { return "doğduğu yıl" }
            return "\(yil-dogum) yaşında" + (sanatci.olum == yil ? " öldü" : "")
        }
    }
    public static func yasayanlar(_ sanatcilar: [Sanatci], yil: Int) -> [Yasam] {
        sanatcilar.compactMap { s -> Yasam? in
            guard let bas = s.dogum ?? s.olum.map({ $0-60 }), let son = s.olum ?? s.dogum.map({ $0+60 }),
                  bas <= yil, yil <= son else { return nil }
            return Yasam(sanatci: s, bas: bas, son: son)
        }.sorted { ($0.bas,$0.son) < ($1.bas,$1.son) }
    }
    public struct Cubuk: Identifiable {
        public let id, sayi: Int
        public let akim: String?
        public let acik: Bool
    }
    public static func yogunluk(_ sanatcilar: [Sanatci], islenen: Set<Int>) -> [Cubuk] {
        stride(from: 1250, to: 2000, by: 10).map { yil in
            let liste = yasayanlar(sanatcilar, yil: yil+5)
            let sayilar = Dictionary(grouping: liste, by: { $0.sanatci.akim }).mapValues(\.count)
            let en = sayilar.values.max()
            return Cubuk(id: yil, sayi: liste.count, akim: liste.first { sayilar[$0.sanatci.akim] == en }?.sanatci.akim,
                         acik: liste.contains { islenen.contains($0.sanatci.konu ?? -1) })
        }
    }

    // MARK: Aynı çağda (Z7b; Claude-Galeri 05-Zaman: Zaman.js `timeline`, Zaman.css `.lives`)

    /// Yaşam çizgilerinin ortak ekseni: seçili yılın 25 yıl öncesi/sonrası ile bilinen doğum ve ölümleri kapsar,
    /// onluk yıllara yuvarlanır (`Math.floor(min/10)*10`, `Math.ceil(max/10)*10`). Bilinmeyen tarih yerine seçili yıl.
    public static func cagEkseni(_ liste: [Yasam], yil: Int) -> ClosedRange<Int> {
        let bas = ([yil - 25] + liste.map { $0.sanatci.dogum ?? yil }).min() ?? yil - 25
        let son = ([yil + 25] + liste.map { $0.sanatci.olum ?? yil }).max() ?? yil + 25
        let alt = Int((Double(bas) / 10).rounded(.down)) * 10
        let ust = Int((Double(son) / 10).rounded(.up)) * 10
        return alt...max(ust, alt + 10)
    }

    /// Bir sanatçının çizgisi eksende 0…1 aralığında. Tarihler yalnız kayıttan: bilinmeyen doğum ya da ölüm
    /// türetilmez; çizgi o uçta seçili yılda başlar/biter ve `tahmini` (solarak çizilir). `yilKonumu`: kırmızı işaret.
    public struct Cizgi: Equatable, Sendable {
        public let bas, son, yilKonumu: Double
        public let dogumBilinmiyor, olumBilinmiyor: Bool
        public var tahmini: Bool { dogumBilinmiyor || olumBilinmiyor }
    }

    public static func cizgi(_ s: Sanatci, yil: Int, eksen: ClosedRange<Int>) -> Cizgi {
        let w = Double(max(1, eksen.upperBound - eksen.lowerBound))
        func pay(_ v: Int) -> Double { max(0, min(1, Double(v - eksen.lowerBound) / w)) }
        let bas = s.dogum.map(pay) ?? pay(yil)
        let son = s.olum.map(pay) ?? pay(yil)
        return Cizgi(bas: min(bas, son), son: max(bas, son), yilKonumu: pay(yil),
                     dogumBilinmiyor: s.dogum == nil, olumBilinmiyor: s.olum == nil)
    }

    /// Sağdaki yıllar: "1370 – 1427", bilinmeyen "?" ("? – 1416")
    public static func yillar(_ s: Sanatci) -> String {
        (s.dogum.map { String($0) } ?? "?") + " – " + (s.olum.map { String($0) } ?? "?")
    }
}
