// Z21: dönem sayfasının folyosu (AtlasDonemler index.html `historyPart`, `essayHTML`; `.folio`, `.chron`, `.paper`, `.lens`,
// `.readings`): süs, dönemin hikâyesi (ilk paragrafın ilk harfi büyük), eserin hikâyesi (açılır), iki eserde üslup, süs,
// kaynaklar, süs. "Yakından bak" (Z21b, `DonemYakindan`) dönemin hikâyesinin sonunda; öne çıkan eser (Z21c,
// `DonemOneCikan`) ikinci süsten sonra; Yüksek Rönesans'ta eserin hikâyesinin ilk paragrafından sonra kopya (loss8).
import SwiftUI
import UIKit
import NoraCekirdek

struct DonemFolyosu: View {
    let o: DonemOrtami
    let genislik: CGFloat
    let goster: (DonemEseri?) -> Void
    /// "Yakından bak"ın "Ayrıntıyı büyüt"ü
    let buyut: (Eser, AyrintiKaydi, Int) -> Void
    /// Katalog dışı bir eseri (Giampietrino kopyası) tam ekranda açar
    let tamEkran: (Eser) -> Void
    /// Sayfayı bir bölüme kaydırır (ortaya)
    let odakla: (String) -> Void

    var body: some View {
        VStack(spacing: 0) {
            DonemBolumSusu(o: o)
            DonemHikayesi(o: o, goster: goster, buyut: buyut, tamEkran: tamEkran, odakla: odakla)
                .id("hikaye")
            // "Yakından bak" dönemin hikâyesinin son çocuğu (alt boşluğu yok): üslup kutusu her dönemde 36 pt aşağıda
            DonemUslup(o: o, goster: goster)
                .padding(.top, 36)
                .id("uslup")
            DonemBolumSusu(o: o)
            DonemOneCikan(o: o, alan: genislik * (1 - 2 * 0.067), goster: goster)
                .id("oneCikan")
            DonemKaynaklari(o: o)
            DonemBolumSusu(o: o)
        }
        // `.folio{margin:32px 6.7% 0}`
        .padding(.top, 32)
        .padding(.horizontal, genislik * 0.067)
    }
}

// MARK: - Ortak parçalar

/// `small`: Jost 11, büyük harf, aralıklı, altın
struct DonemEtiketi: View {
    let metin: String
    let o: DonemOrtami

    var body: some View {
        Text(metin.uppercased(with: Locale(identifier: "tr_TR")))
            .font(DonemYazi.font("j", 11, agirlik: 500, stil: .caption1))
            .tracking(2.15)
            .foregroundStyle(o.altin)
    }
}

/// `.folio h2`: ilk harfi altın (`h2:first-letter`); dönemin ölçülen yazısıyla
struct DonemBasligi: View {
    let o: DonemOrtami
    let metin: String
    var yazi = "e"
    var boy: CGFloat = 36
    var agirlik: CGFloat = 400
    var buyuk = false
    var aralik: CGFloat = -1
    var satir: CGFloat = 1.05
    var hiza: TextAlignment = .leading

    var body: some View {
        let m = buyuk ? metin.uppercased(with: Locale(identifier: "tr_TR")) : metin
        DonemYazi.ilkHarfli(m, o.altin)
            .font(DonemYazi.font(yazi, boy, agirlik: agirlik, stil: .title1))
            .tracking(aralik)
            .lineSpacing(DonemYazi.satirArasi(yazi, boy, boy * satir))
            .multilineTextAlignment(hiza)
            .foregroundStyle(o.murekkep)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// `.folio .chron, .folio .lens`: yazının altında zemin renginden yumuşak bir leke (gravür okunurluğu bozmasın)
struct DonemOkumaZemini: View {
    let o: DonemOrtami

    var body: some View {
        // `radial-gradient(ellipse at center, bg 96% 2%, bg 70% 58%, transparent 80%)`; boy en uzak köşeye göre
        EllipticalGradient(stops: [.init(color: Color(o.renk.zemin, 0.96), location: 0.02),
                                   .init(color: Color(o.renk.zemin, 0.7), location: 0.58),
                                   .init(color: Color(o.renk.zemin, 0), location: 0.8)],
                           center: .center, startRadiusFraction: 0, endRadiusFraction: 0.7071)
            .allowsHitTesting(false)
    }
}

// MARK: - Dönemin hikâyesi

/// `.chron`: "Dönemin hikâyesi", başlık (`sub`), paragraflar (`body`) ve eserin hikâyesi. Gotik, Prerafaelitler ve
/// Art Nouveau'da çift çizgili çerçeve içinde.
struct DonemHikayesi: View {
    let o: DonemOrtami
    let goster: (DonemEseri?) -> Void
    let buyut: (Eser, AyrintiKaydi, Int) -> Void
    let tamEkran: (Eser) -> Void
    let odakla: (String) -> Void

    var body: some View {
        let s = o.sayfa
        let g = s.gorunus
        let b = g.hikayeBasligi
        let orta = b?.hiza == "orta"
        let c = g.cerceve
        VStack(alignment: orta ? .center : .leading, spacing: 0) {
            DonemEtiketi(metin: "Dönemin hikâyesi", o: o)
            DonemBasligi(o: o, metin: s.baslik, yazi: b?.yazi ?? "e", boy: CGFloat(b?.boy ?? 36),
                         agirlik: CGFloat(b?.agirlik ?? 400), buyuk: b?.buyuk == true, aralik: CGFloat(b?.aralik ?? -1),
                         satir: Self.baslikSatiri(s.sira), hiza: orta ? .center : .leading)
                .frame(maxWidth: .infinity, alignment: orta ? .center : .leading)
                .padding(.trailing, s.sira == 22 ? 27 : 0)
                .overlay(alignment: .trailing) {
                    // Ukiyo-e: `border-right: 6px double`
                    if s.sira == 22 {
                        HStack(spacing: 2) {
                            Rectangle().frame(width: 2)
                            Rectangle().frame(width: 2)
                        }
                        .foregroundStyle(Color(RGBA(css: "#ad3622") ?? o.renk.altin))
                    }
                }
                .padding(.top, 9)
                .padding(.bottom, 26)
            ForEach(Array(s.anlatim.enumerated()), id: \.offset) { i, p in
                Group {
                    if i == 0 {
                        DonemBasHarfli(metin: p, o: o)
                    } else {
                        Text(p)
                            .font(DonemYazi.font("e", 19.5))
                            .lineSpacing(DonemYazi.satirArasi("e", 19.5, 19.5 * 1.39))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .foregroundStyle(o.murekkep)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, i == s.anlatim.count - 1 ? 0 : 15)
            }
            DonemEserHikayesi(o: o, goster: goster, tamEkran: tamEkran, odakla: odakla)
                .padding(.top, 44)
                .padding(.bottom, 52)
            // `.sample{margin-top: 44px}`: eserin hikâyesinin alt boşluğuyla (52) birleşir
            DonemYakindan(o: o, goster: goster, buyut: buyut)
        }
        .padding(.vertical, CGFloat(c?.ic.first ?? 0))
        .padding(.horizontal, CGFloat(c?.ic.last ?? 0))
        .background { DonemOkumaZemini(o: o) }
        .overlay {
            if let c {
                DonemKenarCizgisi(cift: c.tur == "cift", kalinlik: CGFloat(c.kalinlik), renk: Color(DonemRenkleri.css(c.renk)),
                                  bicim: "kose")
            }
        }
        .overlay {
            // Gotik, Prerafaelitler: dışta ince bir çizgi daha (`outline: 1px solid var(--line); outline-offset: 5px`)
            if c != nil && s.sira != 25 { DonemKenarCizgisi(kalinlik: 1, renk: o.cizgi, bicim: "kose", disari: 5) }
        }
    }

    /// Başlığın satır yüksekliği (`.aN .chron h2{font: …/x}`)
    static func baslikSatiri(_ sira: Int) -> CGFloat {
        switch sira {
        case 2, 9, 10, 11, 14, 18, 25, 26: return 1
        case 4, 6, 13, 16, 19: return 1.2
        case 7, 8, 17, 24: return 1.15
        case 15: return 1.4
        case 21, 23: return 1.14
        default: return 1.05
        }
    }
}

/// `.folio .chron p:first-of-type:first-letter`: ilk harf 50 pt, altın, iki satır boyunca solda (`float: left`).
/// SwiftUI metni bir şeklin çevresinden akıtamadığı için TextKit'in dışlama yolu kullanılır; VoiceOver paragrafı bütün okur.
struct DonemBasHarfli: View {
    let metin: String
    let o: DonemOrtami
    @Environment(\.dynamicTypeSize) private var yaziBoyu

    var body: some View {
        let olcu = UIFontMetrics(forTextStyle: .body)
        let ozellik = UITraitCollection(preferredContentSizeCategory: Self.kategori(yaziBoyu))
        let govde = olcu.scaledFont(for: DonemYazi.ui("e", 19.5), compatibleWith: ozellik)
        let harf = olcu.scaledFont(for: DonemYazi.ui("e", 50), compatibleWith: ozellik)
        DonemBasHarfMetni(metin: metin, govde: govde, satir: govde.pointSize * 1.39, renk: UIColor(o.renk.murekkep),
                          harf: harf, harfRengi: UIColor(o.renk.altin))
    }

    /// Ortamın yazı boyu (uygulamanın "büyük yazı" ayarı da `.dynamicTypeSize` ile gelir) → UIKit karşılığı
    static func kategori(_ b: DynamicTypeSize) -> UIContentSizeCategory {
        switch b {
        case .xSmall: return .extraSmall
        case .small: return .small
        case .medium: return .medium
        case .large: return .large
        case .xLarge: return .extraLarge
        case .xxLarge: return .extraExtraLarge
        case .xxxLarge: return .extraExtraExtraLarge
        case .accessibility1: return .accessibilityMedium
        case .accessibility2: return .accessibilityLarge
        case .accessibility3: return .accessibilityExtraLarge
        case .accessibility4: return .accessibilityExtraExtraLarge
        case .accessibility5: return .accessibilityExtraExtraExtraLarge
        @unknown default: return .large
        }
    }
}

struct DonemBasHarfMetni: UIViewRepresentable {
    let metin: String
    let govde: UIFont
    let satir: CGFloat
    let renk: UIColor
    let harf: UIFont
    let harfRengi: UIColor

    func makeUIView(context: Context) -> DonemBasHarfGorunumu { DonemBasHarfGorunumu() }

    func updateUIView(_ v: DonemBasHarfGorunumu, context: Context) {
        v.kur(metin: metin, govde: govde, satir: satir, renk: renk, harf: harf, harfRengi: harfRengi)
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView v: DonemBasHarfGorunumu, context: Context) -> CGSize? {
        let w = proposal.width ?? 320
        guard w.isFinite, w > 0 else { return nil }
        return CGSize(width: w, height: v.yukseklik(w))
    }
}

final class DonemBasHarfGorunumu: UIView {
    private let depo = NSTextStorage()
    private let duzen = NSLayoutManager()
    private let kap = NSTextContainer(size: .zero)
    private var harf = NSAttributedString()
    /// Büyük harfin çizildiği yer ve metnin dışında kaldığı alan (`margin: 7px 5px 0 0`, satır kutusu 0.85 × boy)
    private var harfYeri = CGRect.zero
    private var harfAlani = CGRect.zero
    private var olculen: CGFloat = -1

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isOpaque = false
        contentMode = .redraw
        kap.lineFragmentPadding = 0
        duzen.addTextContainer(kap)
        depo.addLayoutManager(duzen)
        isAccessibilityElement = true
        accessibilityTraits = .staticText
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) kullanılmıyor") }

    func kur(metin: String, govde: UIFont, satir: CGFloat, renk: UIColor, harf harfYazisi: UIFont, harfRengi: UIColor) {
        // `::first-letter` baştaki noktalama işaretlerini de alır (“A…)
        var ilk = ""
        for c in metin {
            ilk.append(c)
            if !(c.isPunctuation || c.isWhitespace) { break }
        }
        let p = NSMutableParagraphStyle()
        p.lineSpacing = max(0, satir - govde.lineHeight)
        depo.setAttributedString(NSAttributedString(string: String(metin.dropFirst(ilk.count)),
                                                    attributes: [.font: govde, .foregroundColor: renk, .paragraphStyle: p]))
        harf = NSAttributedString(string: ilk, attributes: [.font: harfYazisi, .foregroundColor: harfRengi])
        let hs = harf.size()
        let kutu = harfYazisi.pointSize * 0.85
        harfAlani = CGRect(x: 0, y: 0, width: ceil(hs.width) + 5, height: 7 + kutu)
        harfYeri = CGRect(x: 0, y: 7 + (kutu - hs.height) / 2, width: ceil(hs.width), height: ceil(hs.height))
        accessibilityLabel = metin
        olculen = -1
        setNeedsDisplay()
    }

    func yukseklik(_ w: CGFloat) -> CGFloat {
        if olculen != w {
            kap.size = CGSize(width: w, height: .greatestFiniteMagnitude)
            kap.exclusionPaths = [UIBezierPath(rect: harfAlani)]
            olculen = w
        }
        duzen.ensureLayout(for: kap)
        return ceil(max(duzen.usedRect(for: kap).height, harfAlani.maxY))
    }

    override func draw(_ rect: CGRect) {
        _ = yukseklik(bounds.width)
        harf.draw(in: harfYeri)
        let aralik = duzen.glyphRange(for: kap)
        duzen.drawBackground(forGlyphRange: aralik, at: .zero)
        duzen.drawGlyphs(forGlyphRange: aralik, at: .zero)
    }
}

// MARK: - Eserin hikâyesi

/// `essayHTML` (`details.paper`): başlık, eserin şeridi, "eser · sanatçı"; dokununca hikâye açılır. Görsel `story.file`
/// (katalogdaki karşılığı); katalogda yoksa adıyla boş çerçeve ve "Tam ekranda incele" yok.
struct DonemEserHikayesi: View {
    let o: DonemOrtami
    let goster: (DonemEseri?) -> Void
    let tamEkran: (Eser) -> Void
    let odakla: (String) -> Void
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketi
    @State private var acik = false

    var body: some View {
        let h = o.sayfa.hikaye
        let sakin = HareketAzaltildi.mi(sistemHareketi, tema)
        VStack(spacing: 0) {
            Button {
                withAnimation(sakin ? nil : .easeOut(duration: 0.45)) { acik.toggle() }
            } label: {
                VStack(spacing: 0) {
                    DonemEtiketi(metin: "Eserin hikâyesi", o: o)
                    Text(h.baslik)
                        .font(DonemYazi.font("i", 34, stil: .title1))
                        .tracking(-0.6)
                        .lineSpacing(DonemYazi.satirArasi("i", 34, 34 * 1.02))
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 11)
                        .padding(.bottom, 16)
                    serit(h.eser)
                        .padding(.horizontal, -7)
                        .padding(.bottom, 14)
                    Text("\(h.eser.ad) · \(h.eser.sanatciAdi)")
                        .font(DonemYazi.font("i", 18))
                        .lineSpacing(DonemYazi.satirArasi("i", 18, 18 * 1.15))
                        .fixedSize(horizontal: false, vertical: true)
                    if !acik {
                        Text("Hikâyeyi oku\u{3000}⌄")
                            .font(DonemYazi.font("j", 15))
                            .padding(.top, 14)
                            .accessibilityHidden(true)
                    }
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
            }
            .buttonStyle(DonemBasmaStili())
            .accessibilityValue(acik ? "Açık" : "Kapalı")
            .accessibilityHint(acik ? "Hikâyeyi kapatır" : "Hikâyeyi açar")
            if acik {
                metin(h, sakin)
                    .transition(sakin ? .identity : .opacity.combined(with: .offset(y: 14)))
            }
        }
        .foregroundStyle(o.murekkep)
        .padding(.top, 15)
        .padding(.bottom, 7)
        .overlay(alignment: .top) { Rectangle().fill(o.cizgi).frame(height: 1) }
        .overlay(alignment: .bottom) { Rectangle().fill(o.cizgi).frame(height: 1) }
        .id("eserHikayesi")
    }

    /// `.strip`: kapalıyken en çok 143 pt yüksek, kırpılmış (odak %50 %40) ve gölgeli; açıkken en çok 410 pt, bütün
    private func serit(_ d: DonemEseri) -> some View {
        Color.clear
            .aspectRatio(CGFloat(max(d.oran, 0.1)), contentMode: .fit)
            .frame(maxHeight: acik ? 410 : 143)
            .overlay { DonemEserGorseli(o: o, d: d, boy: 1000, kip: acik ? .fit : .fill, odak: acik ? nil : [50, 40]) }
            .clipped()
            .shadow(color: acik ? .clear : Color(RGBA(css: "#170c0121") ?? RGBA(0, 0, 0, 0.13)), radius: 8, y: 7)
            .accessibilityHidden(true)
    }

    /// `article`: tam ekran düğmesi, paragraflar, kapat
    private func metin(_ h: DonemSayfasi.Hikaye, _ sakin: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if o.eser(h.eser) != nil {
                Button { goster(h.eser) } label: {
                    HStack(spacing: 7) {
                        Text("Tam ekranda incele")
                        GenisletSimgesi().stroke(style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                            .frame(width: 21, height: 21)
                    }
                    .font(DonemYazi.font("j", 15))
                    .frame(maxWidth: .infinity, minHeight: 46)
                    .contentShape(Rectangle())
                }
                .buttonStyle(DonemBasmaStili())
                .accessibilityLabel("Eseri tam ekranda incele: \(h.eser.kisaAd)")
            }
            ForEach(Array(h.anlatim.enumerated()), id: \.offset) { i, p in
                Text(p)
                    .font(DonemYazi.font("e", 20))
                    .lineSpacing(DonemYazi.satirArasi("e", 20, 20 * 1.4))
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, i == 0 ? 12 : 0)
                    .padding(.bottom, 18)
                // Yüksek Rönesans: ilk paragraftan sonra kopya ile bugünkü duvar resmi (loss8)
                if i == 0, o.sayfa.sira == 6, let k = o.kopyaKarsilastirmasi {
                    DonemKopyaKarsilastirmasi(o: o, bugun: k.bugun, kopya: k.kopya, kopyaOrani: k.oran, tamEkran: tamEkran)
                        .padding(.top, -18)
                        .padding(.bottom, 18)
                        .id("kopya")
                }
            }
            Button {
                withAnimation(sakin ? nil : .easeOut(duration: 0.3)) { acik = false }
                DispatchQueue.main.async {
                    if sakin {
                        odakla("eserHikayesi")
                    } else {
                        withAnimation(.easeInOut(duration: 0.4)) { odakla("eserHikayesi") }
                    }
                }
            } label: {
                Text("Hikâyeyi kapat ↑")
                    .font(DonemYazi.font("j", 15))
                    .frame(maxWidth: .infinity, minHeight: 46)
                    .contentShape(Rectangle())
            }
            .buttonStyle(DonemBasmaStili())
            .accessibilityLabel("Hikâyeyi kapat")
        }
        .multilineTextAlignment(.leading)
    }
}

// MARK: - İki eserde üslup

/// `.lens`: iki eser yan yana (dokununca tam ekran), altında dönemin iki işareti
struct DonemUslup: View {
    let o: DonemOrtami
    let goster: (DonemEseri?) -> Void

    var body: some View {
        let s = o.sayfa
        let g = s.gorunus
        let k = g.uslupKutusu
        let yuvarlak = CGFloat(k?.yuvarlak ?? 0)
        // Rokoko, Sembolizm: sol üst ve sağ alt köşe yuvarlak (`border-radius: 55px 0 55px 0`)
        let bicim = yuvarlak > 0 ? "koseler:\(yuvarlak):0:\(yuvarlak):0" : "kose"
        let tamKenar = yuvarlak > 0 || k?.kenar?.tur == "cift"
        let genis = [9, 10, 11, 14].contains(s.sira)
        let ub = g.uslupBasligi
        VStack(alignment: .leading, spacing: 0) {
            DonemEtiketi(metin: "İki eserde üslup", o: o)
            DonemBasligi(o: o, metin: s.uslupBasligi, yazi: ub?.yazi ?? "e", boy: CGFloat(ub?.boy ?? 36),
                         agirlik: s.sira == 26 ? 700 : 400, buyuk: ub?.buyuk == true, aralik: ub == nil ? -1 : 0,
                         satir: ub == nil ? 1.05 : 1)
                .padding(.top, 9)
                .padding(.bottom, 17)
            HStack(alignment: .top, spacing: 10) {
                ForEach(Array(s.ciftEserleri.enumerated()), id: \.offset) { _, d in ikiz(d) }
            }
            .padding(.vertical, 15)
            ForEach(Array(s.isaretler.enumerated()), id: \.offset) { _, n in
                VStack(alignment: .leading, spacing: 7) {
                    Text(n.eser)
                        .font(DonemYazi.font("i", 23))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(n.metin)
                        .font(DonemYazi.font("e", 19.5))
                        .lineSpacing(DonemYazi.satirArasi("e", 19.5, 19.5 * 1.41))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 21)
                .accessibilityElement(children: .combine)
            }
        }
        .foregroundStyle(o.murekkep)
        .padding(.vertical, CGFloat(k?.ic.first ?? 23))
        .padding(.horizontal, CGFloat(k?.ic.last ?? 0))
        .background {
            ZStack {
                DonemOkumaZemini(o: o)
                arkaPlan(s.sira)
            }
            .clipShape(DonemKenarSekli(bicim: bicim))
        }
        .overlay {
            if let kenar = k?.kenar {
                if tamKenar {
                    DonemKenarCizgisi(kenar: kenar, bicim: bicim)
                } else {
                    // `border-block`: yalnız üstte ve altta
                    VStack {
                        DonemYatayCizgi(kenar: kenar)
                        Spacer(minLength: 0)
                        DonemYatayCizgi(kenar: kenar)
                    }
                }
            }
        }
        // Barok dönemlerde kutu kenarlara taşar (`margin-inline: -14px`)
        .padding(.horizontal, genis ? -14 : 0)
    }

    /// Barok (ışık şeridi) ve Hollanda, Realizm, İzlenimcilik, Post-Empresyonizm (altın yıkama) kutularının zemini
    @ViewBuilder private func arkaPlan(_ sira: Int) -> some View {
        switch sira {
        case 9, 10, 11, 14:
            // `linear-gradient(144deg, transparent 10%, #e4ad5621 42%, transparent 62%)`
            let isik = RGBA(css: "#e4ad5621") ?? RGBA(0.89, 0.68, 0.34, 0.13)
            LinearGradient(stops: [.init(color: Color(isik, 0), location: 0.1), .init(color: Color(isik), location: 0.42),
                                   .init(color: Color(isik, 0), location: 0.62)],
                           startPoint: UnitPoint(x: 0.206, y: 0.095), endPoint: UnitPoint(x: 0.794, y: 0.905))
        case 12, 20, 21, 23:
            LinearGradient(colors: [Color(o.renk.altin, 0.11), Color(o.renk.altin, 0)], startPoint: .topLeading,
                           endPoint: .bottomTrailing)
        default:
            EmptyView()
        }
    }

    /// `.twins button`: görsel (142 pt, bütün) ve "sanatçı ↗"
    private func ikiz(_ d: DonemEseri) -> some View {
        Button { goster(d) } label: {
            VStack(spacing: 6) {
                DonemEserGorseli(o: o, d: d, boy: 600, kip: .fit)
                    .frame(maxWidth: .infinity)
                    .frame(height: 142)
                    .background(Color(RGBA(css: "#78653f10") ?? RGBA(0.47, 0.4, 0.25, 0.06)))
                Text("\(d.sanatciAdi) ↗")
                    .font(DonemYazi.font("i", 17))
                    .opacity(0.87)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(DonemBasmaStili())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(d.kisaAd), \(d.sanatciAdi)")
        .accessibilityHint("Eseri tam ekranda açar")
        .accessibilityAddTraits(.isButton)
    }
}

/// Yatay kenar çizgisi (düz ya da çift)
struct DonemYatayCizgi: View {
    let kenar: DonemSayfasi.Gorunus.Kenar

    var body: some View {
        let w = CGFloat(kenar.kalinlik)
        let renk = Color(DonemRenkleri.css(kenar.renk))
        if kenar.tur == "cift" {
            let ince = max(1, (w / 3).rounded())
            VStack(spacing: w - 2 * ince) {
                Rectangle().fill(renk).frame(height: ince)
                Rectangle().fill(renk).frame(height: ince)
            }
        } else {
            Rectangle().fill(renk).frame(height: w)
        }
    }
}

// MARK: - Kaynaklar

/// `details.readings`: görsellerin kaynağı ve lisansı, dönemin kaynakları; sonra eserin hikâyesinin dayanakları.
/// Bağlantılar Safari'de açılır.
struct DonemKaynaklari: View {
    let o: DonemOrtami

    var body: some View {
        let satirlar = Self.satirlar(o.sayfa)
        DonemAcilir(baslik: "Kaynaklar", o: o, yazi: "e", boy: 20) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(satirlar, id: \.adres) { k in
                    if let u = URL(string: k.adres) {
                        Link(destination: u) {
                            Text("\(k.ad) ↗")
                                .font(DonemYazi.font("j", 16))
                                .lineSpacing(DonemYazi.satirArasi("j", 16, 16 * 1.4))
                                .underline()
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                                .foregroundStyle(o.murekkep)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.vertical, 10)
                        }
                        .accessibilityHint("Safari'de açılır")
                    }
                }
            }
        }
    }

    static func satirlar(_ s: DonemSayfasi) -> [DonemSayfasi.Kaynak] {
        var gorulen = Set<String>()
        return (s.kaynakSatirlari + s.hikaye.dayanak).filter { gorulen.insert($0.adres).inserted }
    }
}
