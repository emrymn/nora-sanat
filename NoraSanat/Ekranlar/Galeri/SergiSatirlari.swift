// Z14a · Galeri › Başyapıtlar sergisinin satırları. Kaynak: Emre'nin yüklediği Basyapitlar-Claude.zip (Kaynak.html
// CSS'i: `#results section`, `.pair`, `.work`, `.line`, `.wide`, `.night`, `.print`, `.wood`, `.sun`, `.mirror`,
// `.bridge`, `.dance`, `.gold`, `.arch`, `.duo`, `.solo`, `.folio`, `.aside`, `.annotation`, `.compact`, `.sky`, `.sprig`,
// `.paint`; Basyapitlar.jpg, Basyapitlar-Secmeler.jpg). Ölçüler CSS pikseli (= nokta); yüzdeler sayfa genişliğinden.
// Düzen kuralları NoraCekirdek'te (`BasyapitSergisi`); yazılar ve görseller uygulamanın kataloğundan.
import NoraCekirdek
import SwiftUI
import UIKit

// MARK: Yazı ve renk

/// Paketin yazı tipleri: Bodoni Moda (büyük adlar), Newsreader (adlar, metin), Outfit (küçük etiketler)
enum SergiYazi {
    private static func f(_ y: YaziYuzu, _ b: CGFloat, italik: Bool, agirlik: CGFloat = 400, stil: UIFont.TextStyle) -> Font {
        Font(UIFontMetrics(forTextStyle: stil).scaledFont(for: Yazi.uiFont(y, b, agirlik: agirlik, italik: italik, serifYedek: y.italikVar)))
    }
    static func bodoni(_ b: CGFloat, italik: Bool = true) -> Font { f(.bodoni, b, italik: italik, stil: .title1) }
    static func news(_ b: CGFloat, italik: Bool = false, stil: UIFont.TextStyle = .body) -> Font { f(.newsreader, b, italik: italik, stil: stil) }
    static func outfit(_ b: CGFloat, agirlik: CGFloat = 400, stil: UIFont.TextStyle = .caption1) -> Font {
        f(.outfit, b, italik: false, agirlik: agirlik, stil: stil)
    }
}

/// Paketin sabit renkleri
enum SergiBoya {
    static func c(_ css: String) -> Color { Color(RGBA(css: css) ?? RGBA(0, 0, 0, 1)) }
    static let kagit = c("#f4eddf")
    static let murekkep = c("#33271f")
    static let etiket = c("#906538")
    static let say = c("#896847")
    static let cizgi = c("#88673d")
    static let baslik = c("#3e3023")
    static let alt = c("#795b41")
    static let onBaslik = c("#13201b")
}

/// SVG yolunu (`viewBox` birimleri) çizim yoluna çevirir
func sergiYolu(_ d: String) -> Path {
    var p = Path()
    for k in SVGYolu.komutlar(d: d) {
        switch k {
        case let .git(a): p.move(to: CGPoint(x: a.x, y: a.y))
        case let .cizgi(a): p.addLine(to: CGPoint(x: a.x, y: a.y))
        case let .egri(a, b, c): p.addCurve(to: CGPoint(x: c.x, y: c.y), control1: CGPoint(x: a.x, y: a.y), control2: CGPoint(x: b.x, y: b.y))
        case .kapat: p.closeSubpath()
        }
    }
    return p
}

// MARK: Kaynak ve belirme

/// Satırların veri kaynağı: anahtardan yakın okuma kaydı, eser, oran, görsel ve sanatçı adı
struct SergiKaynagi {
    let kayitlar: [String: Basyapit]
    let eserler: [String: Eser]
    let resim: GaleriResim

    init(galeri: GaleriKatalogu, il: Ilerleme) {
        resim = GaleriResim(galeri: galeri, il: il)
        var k: [String: Basyapit] = [:]
        var e: [String: Eser] = [:]
        for b in galeri.basyapitlar where k[b.anahtar] == nil {
            k[b.anahtar] = b
            e[b.anahtar] = BasyapitKurallari.eser(galeri.eserler[b.sanatci] ?? [], b)
        }
        kayitlar = k
        eserler = e
    }

    func eser(_ b: Basyapit) -> Eser? { eserler[b.anahtar] }
    /// `w.r`: en / boy (bilinmiyorsa 0.8)
    func oran(_ a: String) -> Double { eserler[a].flatMap(resim.oran) ?? 0.8 }
    func sanatci(_ b: Basyapit) -> String { resim.k.bilinenAd(b.sanatci) ?? resim.k.harita[b.sanatci]?.ad ?? "" }
    func akim(_ b: Basyapit) -> String { resim.k.harita[b.sanatci]?.akim ?? "" }
    /// Kartın alt satırı: "Sanatçı · yıl"
    func alt(_ b: Basyapit) -> String {
        let t = b.tarih.trimmingCharacters(in: .whitespaces)
        return t.isEmpty ? sanatci(b) : sanatci(b) + " · " + t
    }
}

/// Bir kez oynayan belirmelerin kaydı (sayfa kaydıkça satırlar yeniden kurulsa da yeniden oynamaz)
final class SergiGorulenler {
    var ids = Set<String>()
}

/// `.appear`: 16 pt aşağıdan saydamlıkla (550 ms); hareket azaltılmışsa ya da daha önce oynadıysa hemen görünür
struct SergiBelirme: ViewModifier {
    let id: String
    let kutu: SergiGorulenler
    let sakin: Bool
    var gecikme = 0.0
    var sure = 0.55
    @State private var acik: Bool

    init(id: String, kutu: SergiGorulenler, sakin: Bool, gecikme: Double = 0, sure: Double = 0.55) {
        self.id = id; self.kutu = kutu; self.sakin = sakin; self.gecikme = gecikme; self.sure = sure
        _acik = State(initialValue: sakin || kutu.ids.contains(id))
    }

    func body(content: Content) -> some View {
        content
            .opacity(acik ? 1 : 0)
            .offset(y: acik ? 0 : 16)
            .onAppear {
                kutu.ids.insert(id)
                guard !acik else { return }
                withAnimation(.timingCurve(0.25, 0.1, 0.25, 1, duration: sure).delay(gecikme)) { acik = true }
            }
    }
}

// MARK: Satırın görünüşü

/// Bir satırın CSS'ten çevrilmiş ölçüleri
struct SatirUslubu {
    var yan: CGFloat = 0.055          // `--pad: 5.5%`
    var ust: CGFloat = 28
    var alt: CGFloat = 12
    var kesir: (CGFloat, CGFloat) = (1.12, 1)
    var ikinciUst: CGFloat = 0.19     // ikinci eserin üst payı (sütun genişliğinin oranı)
    var orta = false                  // `align-items: center`
    var murekkep = SergiBoya.murekkep
    var altRenk = SergiBoya.alt
    var cizgiRenk = SergiBoya.cizgi
    var baslikRenk = SergiBoya.baslik
    var baslikBoyu: CGFloat = 31
    var numaraBoyu: CGFloat = 9.5
    var numaraAralik: CGFloat = 1.65
    var ipucuRenk = SergiBoya.murekkep

    static func al(_ s: SergiStili, en: CGFloat, motif: SergiMotifi?) -> SatirUslubu {
        var u = SatirUslubu()
        let cq = en
        switch s {
        case .intro:
            break
        case .duo:
            u.ust = 19; u.alt = 19; u.kesir = (1, 1); u.ikinciUst = 0; u.orta = true
        case .solo, .aside:
            u.ust = 18; u.alt = 18
        case .wide:
            u.yan = 0; u.ust = 22; u.alt = 27
        case .night, .nightAlt0, .nightAlt2:
            u.ust = 32; u.alt = 32; u.kesir = (0.94, 1.15); u.ikinciUst = 0.42
            u.murekkep = SergiBoya.c("#f7edda"); u.altRenk = SergiBoya.c("#dec395"); u.cizgiRenk = SergiBoya.c("#dec395")
            u.baslikRenk = SergiBoya.c("#fff2d6")
        case .print:
            u.yan = 0; u.ust = 0; u.alt = 22
            u.murekkep = SergiBoya.c("#173955"); u.altRenk = SergiBoya.c("#5b5544")
        case .wood:
            u.ust = 36; u.alt = 26; u.kesir = (0.94, 1.1); u.ikinciUst = 0.40
            u.baslikRenk = SergiBoya.c("#293e33"); u.cizgiRenk = SergiBoya.c("#475a43"); u.altRenk = SergiBoya.c("#475a43")
            u.baslikBoyu = cq * 0.071; u.numaraBoyu = min(10, max(8, cq * 0.023)); u.numaraAralik = 1.3
            u.ipucuRenk = SergiBoya.c("#2f4435")
        case .sun:
            u.yan = 0; u.ust = 28; u.alt = 28
            u.murekkep = SergiBoya.c("#323937"); u.altRenk = SergiBoya.c("#4d4a42")
        case .mirror:
            u.ust = 32; u.alt = 28; u.kesir = (1, 1.12); u.ikinciUst = 0.22
            u.murekkep = SergiBoya.c("#253e36"); u.baslikRenk = SergiBoya.c("#273f39"); u.cizgiRenk = SergiBoya.c("#4b6357")
            u.altRenk = SergiBoya.c("#4b6357"); u.baslikBoyu = cq * 0.0725; u.numaraBoyu = 9; u.numaraAralik = 1.1
            u.ipucuRenk = SergiBoya.c("#253e36")
        case .bridge:
            u.ust = 26; u.alt = 26; u.kesir = (0.8, 1.25); u.ikinciUst = 0.31
            u.baslikRenk = SergiBoya.c("#2e4151"); u.baslikBoyu = cq * 0.071
            u.numaraBoyu = min(10, max(8, cq * 0.023)); u.numaraAralik = 1.3
        case .dance:
            u.ust = 32; u.alt = 32; u.kesir = (0.9, 1.15); u.ikinciUst = 0.28
            u.baslikBoyu = cq * 0.071; u.numaraBoyu = min(10, max(8, cq * 0.023)); u.numaraAralik = 1.3
        case .gold:
            u.yan = 0; u.ust = 36; u.alt = 32
            u.murekkep = SergiBoya.c("#faebcc"); u.altRenk = SergiBoya.c("#e1bb77"); u.ipucuRenk = SergiBoya.c("#e9d7b8")
        case .arch:
            u.yan = 0; u.ust = 28; u.alt = 28; u.ipucuRenk = SergiBoya.c("#553c29")
        }
        if let m = motif {
            // `.folio section { padding-top: 14px; padding-bottom: 20px }`; çiftler ortada (intro hariç)
            let r = m.renkler
            u.ust = 14; u.alt = 20
            u.murekkep = SergiBoya.c(r.murekkep); u.altRenk = SergiBoya.c(r.yumusak)
            if s == .duo || s == .intro { u.orta = s == .duo; u.ikinciUst = s == .intro ? 0.20 : 0 }
        }
        return u
    }
}

/// Bir satır: başlık çizgisi, bir ya da iki eser, ipucu; zemini ve süslemesi stile göre
struct SergiSatirGorunumu: View {
    let satir: SergiSatiri
    let en: CGFloat
    var motif: SergiMotifi? = nil
    var ilk = false
    let kaynak: SergiKaynagi
    let gorulen: SergiGorulenler
    let sakin: Bool
    let ac: (Basyapit) -> Void
    /// Z14b: satırın keşfi açık mı; Monet paletinde seçili ton
    @State private var kesifAcik = false
    @State private var ton = -1

    private var kesif: SergiKesfi? { SergiKesfi.bul(satir, folyoda: motif != nil) }

    var body: some View {
        let u = SatirUslubu.al(satir.stil, en: en, motif: motif)
        let yan = en * u.yan
        VStack(alignment: .leading, spacing: 0) {
            if !satir.baslik.isEmpty {
                SergiCizgisi(baslik: satir.baslik, numara: satir.numara, u: u)
                    .padding(.horizontal, yan == 0 ? en * 0.055 : 0)
                    .padding(.bottom, 18)
            }
            eserler(u, yan: yan)
            if kesif == .palet {
                KesifPaleti(ton: $ton, en: en)
            } else if satir.stil == .sun && motif == nil {
                SergiPaleti(en: en)
            }
            if !satir.not.isEmpty { ipucu(u) }
            if let k = kesif, k != .palet {
                KesifPaneli(kesif: k, acik: $kesifAcik, satir: satir, en: en, motif: motif, kaynak: kaynak, sakin: sakin)
                    .padding(.horizontal, k.eser != nil ? -yan : 0)
            }
        }
        .padding(.horizontal, yan)
        .padding(.top, u.ust)
        .padding(.bottom, u.alt)
        .frame(width: en, alignment: .leading)
        .background { zemin }
        .overlay(alignment: .topTrailing) { suslemeUst }
        .overlay(alignment: .bottomTrailing) { suslemeAlt }
        .clipped()
        // `.night { margin: 8px 0 6px }`, `.print { margin-top: -6px }`
        .padding(.top, motif != nil ? 0 : satir.stil == .night ? 8 : satir.stil == .print ? -6 : 0)
        .padding(.bottom, motif == nil && satir.stil == .night ? 6 : 0)
        .modifier(SergiBelirme(id: satir.id, kutu: gorulen, sakin: sakin))
    }

    // MARK: Eserler

    @ViewBuilder private func eserler(_ u: SatirUslubu, yan: CGFloat) -> some View {
        let l = satir.eserler.compactMap { kaynak.kayitlar[$0] }
        let ic = en - 2 * yan
        if l.count == 2 {
            let ara = ic * 0.05
            let w0 = (ic - ara) * u.kesir.0 / (u.kesir.0 + u.kesir.1)
            let w1 = ic - ara - w0
            HStack(alignment: u.orta ? .center : .top, spacing: ara) {
                kart(l[0], genislik: w0)
                kart(l[1], genislik: w1)
                    .padding(.top, w1 * u.ikinciUst)
                    .modifier(SergiBelirme(id: satir.id + "-2", kutu: gorulen, sakin: sakin, gecikme: 0.1, sure: 0.7))
            }
        } else if let b = l.first {
            if satir.stil == .aside {
                yanYazili(b, ic)
            } else if satir.stil == .gold && motif == nil {
                kart(b, genislik: ic * 0.82).frame(maxWidth: .infinity)
            } else {
                kart(b, genislik: ic)
            }
        }
    }

    private var tekil: Bool { satir.eserler.count == 1 }

    private func kart(_ b: Basyapit, genislik: CGFloat) -> some View {
        let s = satir.stil
        let genis = tekil && (s == .wide || s == .arch)
        let merkez = genis || (s == .gold && motif == nil)
        let u = SatirUslubu.al(s, en: en, motif: motif)
        let folio = motif != nil
        let ciftBoyu = folio ? min(22, max(18, en * 0.05)) : 20
        return Button { ac(b) } label: {
            VStack(alignment: merkez ? .center : .leading, spacing: 0) {
                SergiGorseli(b: b, kaynak: kaynak, genislik: genislik, golge: !(s == .sun && motif == nil) && kesif != .ayna,
                             kenarSolma: s == .sun && motif == nil)
                    .modifier(KesifGorseli(kesif: kesif, sira: satir.eserler.firstIndex(of: b.anahtar) ?? 0, acik: kesifAcik, ton: ton,
                                           b: b, kaynak: kaynak, sakin: sakin, bitti: { kesifAcik = false }))
                Group {
                    if s == .print && motif == nil {
                        baslik(b, SergiYazi.bodoni(en * 0.071), u.murekkep, izleme: -1.3, ust: 20)
                            .padding(.leading, genislik * 0.06).padding(.trailing, genislik * 0.21)
                        altYazi(b, SergiYazi.news(15.5, italik: true), u.altRenk).padding(.leading, genislik * 0.06)
                    } else if s == .sun && motif == nil {
                        baslik(b, SergiYazi.bodoni(29, italik: false), u.murekkep, izleme: -1.1, ust: 0)
                            .padding(.leading, genislik * 0.06)
                        altYazi(b, SergiYazi.news(17, italik: true), u.altRenk).padding(.leading, genislik * 0.06)
                    } else if s == .gold && motif == nil {
                        baslik(b, SergiYazi.bodoni(41), u.murekkep, izleme: -2, ust: 13)
                        altYazi(b, SergiYazi.news(19, italik: true), u.altRenk)
                    } else if genis {
                        baslik(b, SergiYazi.bodoni(31), u.murekkep, izleme: -1.4, ust: 19).padding(.horizontal, 22)
                        altYazi(b, SergiYazi.news(18, italik: true), u.altRenk).padding(.horizontal, folio ? 18 : 0)
                    } else if tekil {
                        baslik(b, SergiYazi.news(25), u.murekkep, izleme: -0.55, ust: 13)
                        altYazi(b, SergiYazi.news(15.5, italik: true), u.altRenk)
                    } else {
                        baslik(b, SergiYazi.news(ciftBoyu), u.murekkep, izleme: -0.55, ust: 13)
                        altYazi(b, SergiYazi.news(s == .mirror ? 15 : 15.5, italik: true), u.altRenk)
                    }
                }
                .multilineTextAlignment(merkez ? .center : .leading)
            }
            .frame(width: genislik, alignment: merkez ? .center : .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(b.gorunenBaslik + ", " + kaynak.alt(b))
        .accessibilityAddTraits(.isButton)
        .accessibilityHint("Eserin ayrıntısını açar")
    }

    private func baslik(_ b: Basyapit, _ f: Font, _ renk: Color, izleme: CGFloat, ust: CGFloat) -> some View {
        Text(b.gorunenBaslik).font(f).tracking(izleme).foregroundStyle(renk)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, ust).padding(.bottom, 5)
    }

    private func altYazi(_ b: Basyapit, _ f: Font, _ renk: Color) -> some View {
        Text(kaynak.alt(b)).font(f).foregroundStyle(renk).lineSpacing(2)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// `.folio .aside`: görsel solda (%53), ad ve sanatçı yanında, ortada
    private func yanYazili(_ b: Basyapit, _ ic: CGFloat) -> some View {
        let u = SatirUslubu.al(.aside, en: en, motif: motif)
        let w = ic * 0.53
        return Button { ac(b) } label: {
            HStack(alignment: .center, spacing: ic * 0.05) {
                SergiGorseli(b: b, kaynak: kaynak, genislik: w)
                VStack(alignment: .leading, spacing: 0) {
                    Text(b.gorunenBaslik).font(SergiYazi.news(26)).tracking(-0.55).foregroundStyle(u.murekkep)
                        .padding(.bottom, 5)
                    Text(kaynak.alt(b)).font(SergiYazi.news(15.5, italik: true)).foregroundStyle(u.altRenk)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(b.gorunenBaslik + ", " + kaynak.alt(b))
        .accessibilityAddTraits(.isButton)
    }

    // MARK: İpucu

    /// `.cue` (19/1.38, ortada, en çok 32ch) ya da `.wide p` (18/1.36, #644d3d), aynada sola yaslı (18/1.3)
    @ViewBuilder private func ipucu(_ u: SatirUslubu) -> some View {
        switch satir.stil {
        case .wide:
            Text(satir.not).font(SergiYazi.news(18)).lineSpacing(6).foregroundStyle(SergiBoya.c("#644d3d"))
                .multilineTextAlignment(.center).frame(maxWidth: 300).frame(maxWidth: .infinity).padding(.top, 16)
        case .mirror:
            Text(satir.not).font(SergiYazi.news(18)).lineSpacing(5).foregroundStyle(u.ipucuRenk)
                .frame(maxWidth: 340, alignment: .leading).padding(.top, 20)
        default:
            Text(satir.not).font(SergiYazi.news(19)).lineSpacing(7).foregroundStyle(u.ipucuRenk)
                .multilineTextAlignment(.center)
                .frame(maxWidth: satir.stil == .gold ? en * 0.86 : 310).frame(maxWidth: .infinity).padding(.top, 23)
        }
    }

    // MARK: Zemin ve süsler

    @ViewBuilder private var zemin: some View {
        if motif != nil {
            Color.clear
        } else {
            switch satir.stil {
            case .intro where ilk:
                ZStack {
                    RadialGradient(colors: [SergiBoya.c("#bb96551f"), .clear], center: UnitPoint(x: 0.9, y: 0.32),
                                   startRadius: 0, endRadius: en * 0.6)
                    SergiHalkalar(renk: SergiBoya.c("#855b2510"))
                }
            case .night:
                ZStack {
                    SergiBoya.c("#14262e")
                    RadialGradient(colors: [SergiBoya.c("#344864"), SergiBoya.c("#34486400")], center: UnitPoint(x: 0.85, y: 0.2),
                                   startRadius: 0, endRadius: en * 0.75)
                }
            case .nightAlt0:
                RadialGradient(colors: [SergiBoya.c("#56362b"), SergiBoya.c("#271d19")], center: UnitPoint(x: 0.8, y: 0.25),
                               startRadius: 0, endRadius: en * 0.9)
            case .nightAlt2:
                RadialGradient(colors: [SergiBoya.c("#465548"), SergiBoya.c("#172b28")], center: UnitPoint(x: 0.8, y: 0.25),
                               startRadius: 0, endRadius: en * 0.9)
            case .print:
                SergiBoya.c("#e8ddc4")
            case .wood:
                LinearGradient(stops: [.init(color: SergiBoya.c("#e8ddc4"), location: 0), .init(color: SergiBoya.c("#dedec9"), location: 0.36),
                                       .init(color: SergiBoya.c("#b7c4ae"), location: 1)], startPoint: .top, endPoint: .bottom)
            case .sun:
                LinearGradient(stops: [.init(color: SergiBoya.c("#b7c4ae"), location: 0), .init(color: SergiBoya.c("#a4b6b1"), location: 0.3),
                                       .init(color: SergiBoya.c("#d7c6ae"), location: 1)], startPoint: .top, endPoint: .bottom)
            case .mirror:
                ZStack {
                    LinearGradient(stops: [.init(color: SergiBoya.c("#d7c6ae"), location: 0), .init(color: SergiBoya.c("#e9dfc9"), location: 0.4),
                                           .init(color: SergiBoya.c("#b8c9bf"), location: 1)],
                                   startPoint: UnitPoint(x: 0.33, y: 0), endPoint: UnitPoint(x: 0.67, y: 1))
                    RadialGradient(colors: [SergiBoya.c("#e2e4d2"), SergiBoya.c("#e2e4d200")], center: UnitPoint(x: 0.9, y: 0.25),
                                   startRadius: 0, endRadius: en * 0.6)
                }
            case .bridge:
                ZStack {
                    LinearGradient(colors: [SergiBoya.c("#dedbd3"), SergiBoya.c("#c6d2d8")],
                                   startPoint: UnitPoint(x: 0.25, y: 0), endPoint: UnitPoint(x: 0.75, y: 1))
                    SergiTaramasi()
                }
            case .dance:
                ZStack {
                    SergiBoya.c("#f4e5d7")
                    RadialGradient(colors: [SergiBoya.c("#cd9b814d"), SergiBoya.c("#cd9b8100")], center: UnitPoint(x: 0.15, y: 0.9),
                                   startRadius: 0, endRadius: en * 0.8)
                }
            case .gold:
                ZStack {
                    RadialGradient(colors: [SergiBoya.c("#725529"), SergiBoya.c("#241f17")], center: UnitPoint(x: 0.5, y: 0.35),
                                   startRadius: 0, endRadius: en * 0.95)
                    SergiAltinDesen()
                }
            case .arch:
                LinearGradient(colors: [SergiBoya.c("#d5c1a6"), SergiBoya.c("#f1dfce")], startPoint: .top, endPoint: .bottom)
            default:
                Color.clear
            }
        }
    }

    @ViewBuilder private var suslemeUst: some View {
        if motif == nil {
            if satir.stil == .night {
                SergiGokyuzu().frame(width: en * 0.57, height: en * 0.57 * 125 / 210)
                    .padding(.top, 0).offset(x: en * 0.04, y: 40)
                    .allowsHitTesting(false)
            } else if satir.stil == .wood {
                SergiDal(sakin: sakin).frame(width: en * 0.45, height: en * 0.45 * 120 / 210)
                    .offset(y: 65).allowsHitTesting(false)
            }
        }
    }

    @ViewBuilder private var suslemeAlt: some View {
        if motif == nil && satir.stil == .print {
            SergiYarimTon().frame(width: en * 0.27, height: en * 0.27).offset(x: en * 0.02, y: -12).allowsHitTesting(false)
        }
    }
}

/// `.line`: başlık, ortasında küçük elmas olan ince çizgi, "KARŞILAŞMALAR 01"
struct SergiCizgisi: View {
    let baslik: String
    let numara: String
    let u: SatirUslubu

    var body: some View {
        HStack(alignment: .center, spacing: 9) {
            Text(baslik).font(SergiYazi.news(u.baslikBoyu, stil: .title2)).tracking(-0.9).foregroundStyle(u.baslikRenk)
                .lineLimit(1).minimumScaleFactor(0.7).layoutPriority(1)
                .accessibilityAddTraits(.isHeader)
            ZStack {
                Rectangle().fill(u.cizgiRenk.opacity(0.4)).frame(height: 1)
                Rectangle().fill(u.cizgiRenk).frame(width: 5, height: 5).rotationEffect(.degrees(45))
            }
            .frame(minWidth: 8)
            .accessibilityHidden(true)
            Text(numara.uppercased(with: Locale(identifier: "tr_TR"))).font(SergiYazi.outfit(u.numaraBoyu)).tracking(u.numaraAralik)
                .foregroundStyle(u.cizgiRenk).lineLimit(1).fixedSize()
        }
        .accessibilityElement(children: .combine)
    }
}

/// `.work img`: kırpılmadan (oranında), gölgeli; yüklenene dek hafif zemin
struct SergiGorseli: View {
    let b: Basyapit
    let kaynak: SergiKaynagi
    let genislik: CGFloat
    var golge = true
    var kenarSolma = false
    var kare = false

    var body: some View {
        let e = kaynak.eser(b)
        let oran = kare ? 1 : CGFloat(kaynak.oran(b.anahtar))
        let boy = genislik / max(0.2, oran)
        ZStack {
            SergiBoya.c("#96764c22")
            if let e {
                UzakGorsel(url: kaynak.resim.url(e, genislik > 260 ? 1000 : 600), icerik: .fill, yedek: kaynak.resim.yedek(e))
            }
        }
        .frame(width: genislik, height: boy)
        .clipped()
        .mask {
            if kenarSolma {
                LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.16),
                                       .init(color: .black, location: 0.84), .init(color: .clear, location: 1)],
                               startPoint: .top, endPoint: .bottom)
            } else {
                Rectangle()
            }
        }
        .shadow(color: SergiBoya.c("#362a1c28"), radius: golge ? 6 : 0, y: golge ? 5 : 0)
        .shadow(color: SergiBoya.c("#291b101f"), radius: golge ? 1 : 0, y: golge ? 1 : 0)
        .accessibilityHidden(true)
    }
}

// MARK: Tematik bölüm (folio)

/// `.folio`: kâğıt rengi ve ışık, motifli başlık ("KARŞILAŞMALAR 07", Bodoni italik ad), satırlar; ipucu ilk satırdan sonra
struct SergiBolumGorunumu: View {
    let sira: Int
    let satirlar: [SergiSatiri]
    let en: CGFloat
    let kaynak: SergiKaynagi
    let gorulen: SergiGorulenler
    let sakin: Bool
    let ac: (Basyapit) -> Void

    var body: some View {
        let b = BasyapitSergisi.bolumler[sira]
        let r = b.motif.renkler
        let soft = SergiBoya.c(r.yumusak)
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Text("KARŞILAŞMALAR " + String(format: "%02d", sira + 7))
                    .font(SergiYazi.outfit(10)).tracking(2.2).foregroundStyle(soft)
                Text(b.baslik).font(SergiYazi.bodoni(min(42, max(30, en * 0.089)))).tracking(-0.052 * min(42, max(30, en * 0.089)))
                    .foregroundStyle(SergiBoya.c(r.murekkep))
                    .frame(maxWidth: en * 0.83 * 0.88, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 13)
                    .accessibilityAddTraits(.isHeader)
            }
            .padding(.horizontal, en * 0.06).padding(.top, 38).padding(.bottom, 23)
            .frame(width: en, alignment: .leading)
            .background(alignment: .topTrailing) {
                SergiMotifCizimi(motif: b.motif).frame(width: en * 0.43, height: en * 0.43)
                    .foregroundStyle(soft).opacity(0.35)
                    .offset(x: en * 0.08, y: -en * 0.43 * 0.2)
                    .accessibilityHidden(true)
            }
            .clipped()
            ForEach(Array(satirlar.enumerated()), id: \.element.id) { i, s in
                SergiSatirGorunumu(satir: s, en: en, motif: b.motif, kaynak: kaynak, gorulen: gorulen, sakin: sakin, ac: ac)
                if i == 0 {
                    (Text("✧  ").foregroundStyle(soft) + Text(b.not))
                        .font(SergiYazi.news(19)).lineSpacing(6).foregroundStyle(SergiBoya.c(r.murekkep))
                        .frame(maxWidth: 340, alignment: .leading)
                        .padding(.horizontal, en * 0.06).padding(.top, 4).padding(.bottom, 15)
                }
            }
        }
        .padding(.bottom, 21)
        .frame(width: en)
        .background {
            ZStack {
                SergiBoya.c(r.zemin)
                RadialGradient(colors: [SergiBoya.c(r.isik), SergiBoya.c(r.isik).opacity(0)], center: UnitPoint(x: 0.9, y: 0),
                               startRadius: 0, endRadius: max(en * 0.9, 360))
                    .scaleEffect(x: 1, y: 360 / max(en * 0.9, 360), anchor: .top)
            }
        }
        .clipped()
    }
}

/// `designs` motifi: iki çember ve bölümün çizimi (120 × 120)
struct SergiMotifCizimi: View {
    let motif: SergiMotifi

    var body: some View {
        Canvas { ctx, boyut in
            let s = boyut.width / 120
            ctx.scaleBy(x: s, y: s)
            var p = Path()
            p.addEllipse(in: CGRect(x: 6, y: 6, width: 108, height: 108))
            p.addEllipse(in: CGRect(x: 10, y: 10, width: 100, height: 100))
            p.addPath(sergiYolu(motif.yol))
            ctx.stroke(p, with: .foreground, lineWidth: 0.78)
        }
    }
}

// MARK: Süslemeler

/// `.night .sky`: gezegen yörüngeleri ve yıldız (210 × 125)
struct SergiGokyuzu: View {
    var body: some View {
        Canvas { ctx, boyut in
            let s = boyut.width / 210
            ctx.scaleBy(x: s, y: s)
            let renk = GraphicsContext.Shading.color(SergiBoya.c("#f7d39888"))
            let dolgu = GraphicsContext.Shading.color(SergiBoya.c("#f4dba8"))
            func elips(_ rx: CGFloat, _ ry: CGFloat, _ aci: CGFloat) -> Path {
                let p = Path(ellipseIn: CGRect(x: 107 - rx, y: 74 - ry, width: 2 * rx, height: 2 * ry))
                let t = CGAffineTransform(translationX: 107, y: 74).rotated(by: aci * .pi / 180).translatedBy(x: -107, y: -74)
                return p.applying(t)
            }
            ctx.stroke(elips(93, 24, -19), with: renk, lineWidth: 0.55)
            ctx.stroke(elips(91, 33, -17), with: renk, lineWidth: 0.55)
            ctx.stroke(Path(ellipseIn: CGRect(x: 49, y: 16, width: 116, height: 116)), with: renk, lineWidth: 0.55)
            ctx.stroke(Path(ellipseIn: CGRect(x: 54, y: 21, width: 106, height: 106)), with: renk, lineWidth: 0.55)
            ctx.fill(sergiYolu("M107 28Q108 45 121 46Q108 47 107 64Q106 47 93 46Q106 45 107 28M159 19l2 7 6 2-6 1-2 7-1-7-6-1 6-2z"), with: dolgu)
            ctx.fill(Path(ellipseIn: CGRect(x: 46, y: 60, width: 4, height: 4)), with: dolgu)
        }
        .accessibilityHidden(true)
    }
}

/// `.wood .sprig`: dal; açılınca çizilir (2.6 s)
struct SergiDal: View {
    let sakin: Bool
    @State private var cizildi = false
    static let yol = "M0 111Q82 39 211 46M54 75Q62 37 105 10M89 60Q136 76 158 97M151 47Q163 26 201 14M53 75Q11 73 10 35Q42 50 53 75M70 44Q47 26 61 5Q74 22 70 44M73 43Q89 16 125 33Q93 34 73 43M72 64Q99 31 141 46Q94 49 72 64M112 70Q115 104 141 109Q134 86 112 70M123 75Q168 59 192 83Q155 75 123 75M167 29Q150 13 164 2Q177 15 167 29M166 46Q196 31 208 44Q185 52 166 46"

    var body: some View {
        GeometryReader { g in
            let s = g.size.width / 210
            sergiYolu(Self.yol)
                .trim(from: 0, to: cizildi || sakin ? 1 : 0)
                .stroke(SergiBoya.c("#5a7046"), lineWidth: 1 / s)
                .scaleEffect(s, anchor: .topLeading)
        }
        .opacity(0.65)
        .onAppear {
            guard !sakin, !cizildi else { return }
            withAnimation(.easeInOut(duration: 2.6)) { cizildi = true }
        }
        .accessibilityHidden(true)
    }
}

/// `.intro:first-child:before`: sağda iç içe ince halkalar (yumuşak kenarlı)
struct SergiHalkalar: View {
    let renk: Color
    var body: some View {
        Canvas { ctx, b in
            let mx = b.width * 0.93, my = b.height * 0.47
            var r: CGFloat = 14
            while r < b.width * 0.7 {
                let ry = r * 0.58 / 0.65 * (b.height / max(1, b.width))
                ctx.stroke(Path(ellipseIn: CGRect(x: mx - r, y: my - ry, width: 2 * r, height: 2 * ry)), with: .color(renk), lineWidth: 1)
                r += 15
            }
        }
        .mask {
            RadialGradient(colors: [.black, .clear], center: UnitPoint(x: 0.96, y: 0.5), startRadius: 0, endRadius: 260)
        }
        .accessibilityHidden(true)
    }
}

/// `.bridge:before`: 117°'lik ince yağmur çizgileri, sağ alta doğru belirir
struct SergiTaramasi: View {
    var body: some View {
        Canvas { ctx, b in
            let aci = 117 * CGFloat.pi / 180
            let dx = cos(aci), dy = sin(aci)
            var p = Path()
            let uzun = b.width + b.height
            var t = -uzun
            while t < uzun * 2 {
                let x = t
                p.move(to: CGPoint(x: x - dx * uzun, y: -dy * uzun))
                p.addLine(to: CGPoint(x: x + dx * uzun, y: dy * uzun))
                t += 11
            }
            ctx.stroke(p, with: .color(SergiBoya.c("#32587628")), lineWidth: 1)
        }
        .mask {
            LinearGradient(stops: [.init(color: .clear, location: 0.37), .init(color: .black, location: 1)],
                           startPoint: UnitPoint(x: 0.33, y: 1), endPoint: UnitPoint(x: 0.67, y: 0))
        }
        .accessibilityHidden(true)
    }
}

/// `.print:after`: sağ altta iç içe halkalı yarım ton
struct SergiYarimTon: View {
    var body: some View {
        Canvas { ctx, b in
            let m = CGPoint(x: b.width / 2, y: b.height / 2)
            var r: CGFloat = 5.9
            while r < b.width * 0.75 {
                ctx.stroke(Path(ellipseIn: CGRect(x: m.x - r, y: m.y - r, width: 2 * r, height: 2 * r)),
                           with: .color(SergiBoya.c("#29466755")), lineWidth: 0.8)
                r += 7
            }
        }
        .mask { LinearGradient(colors: [.clear, .black], startPoint: .bottomLeading, endPoint: .topTrailing) }
        .accessibilityHidden(true)
    }
}

/// `.gold:before`: altın çizgili döşeme (52 × 75), aşağı doğru solar
struct SergiAltinDesen: View {
    var body: some View {
        Canvas { ctx, b in
            var p = Path()
            p.addPath(sergiYolu("M4 4h15v35H4zM9 9h5v25H9zM28 38h18v29H28z"))
            p.addEllipse(in: CGRect(x: 26, y: 7, width: 20, height: 20))
            p.addEllipse(in: CGRect(x: 31, y: 12, width: 10, height: 10))
            p.addEllipse(in: CGRect(x: 3, y: 47, width: 18, height: 18))
            var y: CGFloat = 0
            while y < b.height {
                var x: CGFloat = 0
                while x < b.width {
                    ctx.stroke(p.applying(CGAffineTransform(translationX: x, y: y)), with: .color(SergiBoya.c("#e6bd6f")), lineWidth: 1)
                    x += 52
                }
                y += 75
            }
        }
        .opacity(0.48)
        .mask {
            LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black, location: 0.5), .init(color: .clear, location: 0.8)],
                           startPoint: .top, endPoint: .bottom)
        }
        .accessibilityHidden(true)
    }
}

/// `.paint`: Monet'nin paleti (beş leke, sağda etiket); Z14b'de keşfin düğmeleri olur
struct SergiPaleti: View {
    let en: CGFloat
    static let renkler = ["#345059", "#657d84", "#91a6a8", "#c3a699", "#e16737"]

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            ForEach(Array(Self.renkler.enumerated()), id: \.offset) { i, c in
                SergiLeke(renk: SergiBoya.c(c), cift: i % 2 == 1).frame(width: en * 0.08 * 0.88, height: en * 0.08 * 0.88)
            }
            Spacer(minLength: 6)
            Text("MONET’NİN PALETİ").font(SergiYazi.outfit(9)).tracking(1).foregroundStyle(SergiBoya.c("#594430"))
                .multilineTextAlignment(.trailing).frame(maxWidth: en * 0.27, alignment: .trailing)
        }
        .padding(.horizontal, en * 0.06)
        .padding(.top, 18)
        .accessibilityHidden(true)
    }
}

/// `.paint i`: yuvarlak olmayan boya lekesi (border-radius 55% 44% 63% 41%), eğik
struct SergiLeke: View {
    let renk: Color
    let cift: Bool

    var body: some View {
        Ellipse().fill(renk)
            .scaleEffect(x: 1, y: 0.88)
            .rotationEffect(.degrees(cift ? 23 : -31))
    }
}
