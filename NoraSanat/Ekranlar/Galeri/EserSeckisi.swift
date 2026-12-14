// Kaynak: Atlas-Sanatci paketi (Claude-Atlas-Sanatci.txt: `.vgakis` seçki, `.vgamb` arka ışık, `.vgasma` yaldızlı
// çerçeve, `.vgiz` küçük resimler, `.vgarsiv` tüm eserler; Atlas-Sanatci-Referans.pdf s. 3–4). Sitede henüz yok; Z5b.
// Z5c: "Galeride gez" galeri odasını açar (GaleriOdasi.swift).
// Z5d (03-Eser): çerçeveye ve Tümü'ndeki esere tek dokunuş doğrudan eser detayını açar (EserDetayi.swift); aradaki siyah
// tam ekran ve "Ayrıntılı incele" kalktı.
// Kurallar (seçki, sayaç, arama, yıl sırası, büyük/ikili sıralar): NoraCekirdek `SeckiKurallari`.
import NoraCekirdek
import SwiftUI

/// Yaldızlı çerçeve: tablonun çevresinde ince halkalar (`box-shadow` yığını) ve altında gölge. Tablo kırpılmaz, piksellerine
/// filtre uygulanmaz; çerçeve tablonun dışına taşar (yerleşimde yer kaplamaz).
struct YaldizCercevesi: ViewModifier {
    enum Tur {
        /// Seçki: 2 #38220f, 3 #f4d48b, 5 #825328, 6 #c59955, 8 #483320, 9 #c7a161; 1 px #281a0c çizgi; 0 16 26 #0008
        case secki
        /// Tümü'nde büyük eser: 2 #412610, 3 #d6b379, 5 #503a1e, 6 #c2a165; 0 9 21 #0005
        case katalog
    }
    var tur: Tur = .secki

    private var halkalar: [(CGFloat, String)] {
        switch tur {
        case .secki: [(9, "#c7a161"), (8, "#483320"), (6, "#c59955"), (5, "#825328"), (3, "#f4d48b"), (2, "#38220f"), (1, "#281a0c")]
        case .katalog: [(6, "#c2a165"), (5, "#503a1e"), (3, "#d6b379"), (2, "#412610")]
        }
    }

    func body(content: Content) -> some View {
        content.background {
            ZStack {
                ForEach(Array(halkalar.enumerated()), id: \.offset) { _, h in
                    Rectangle().fill(Color(RGBA(css: h.1)!)).padding(-h.0)
                }
            }
            .compositingGroup()
            .shadow(color: .black.opacity(tur == .secki ? 0.53 : 0.33), radius: tur == .secki ? 13 : 10.5, y: tur == .secki ? 16 : 9)
            .accessibilityHidden(true)
        }
    }
}

/// Sanatçı sayfasındaki "Eserler" seçkisi: en bilinen beş eser yatay sayfalarda, yaldızlı çerçevede; altında sayaç, ad,
/// "tarih · müze", eşzamanlı küçük resimler ve "Galeride gez". Arkada seçili eserin bulanık ışığı 0,65 sn'de değişir.
struct EserSeckisi: View {
    let s: Sanatci
    let eserler: [Eser]
    let resim: GaleriResim
    /// Tümü ekranı
    let tumu: () -> Void
    /// Galeri odası (Z5c): seçki (`eserler` içindeki sıralar) ve başlangıç; "Galeride gez" seçili eserden açar
    let gez: (OdaAcilisi) -> Void
    /// Z5d: çerçeveye dokununca eser detayı (dokunulan çerçevenin ekrandaki yeriyle)
    let ac: (Eser, CGRect?) -> Void
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketi
    @State private var secili: Int? = 0

    private var secki: [Int] { SeckiKurallari.secki(eserler) { resim.url($0) != nil } }
    private var sakin: Bool { HareketAzaltildi.mi(sistemHareketi, tema) }
    private var ekran: CGSize { UIScreen.main.bounds.size }
    /// `.vgasma` yüksekliği: clamp(242px, 37dvh, 340px)
    private var askiBoyu: CGFloat { min(340, max(242, ekran.height * 0.37)) }
    /// Tablonun en çok yüksekliği: clamp(214px, 33dvh, 308px); genişliği ekranın %83'ü
    private var tabloBoyu: CGFloat { min(308, max(214, ekran.height * 0.33)) }

    var body: some View {
        let r = tema.renkler
        let l = secki
        let etkin = min(max(secili ?? 0, 0), max(l.count - 1, 0))
        if !l.isEmpty {
            VStack(spacing: 0) {
                // `.vgbaslik`: "Eserler" ve "Tümü (n) →"
                HStack(alignment: .center) {
                    Text("Eserler").font(Yazi.serif(38, stil: .title1)).tracking(-1.5)
                        .foregroundStyle(Color(r.murekkep))
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 12)
                    Button(action: tumu) {
                        HStack(spacing: 6) {
                            Text("Tümü (\(eserler.count))").font(Yazi.sans(13, stil: .footnote))
                            GaleriIkon(simge: .ileri, boyut: 17, kalinlik: 1.5)
                        }
                        .foregroundStyle(Color(r.pirinc))
                        .frame(minHeight: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Tüm eserler, \(eserler.count)")
                }
                .padding(.horizontal, BenOlcu.yan)
                .padding(.bottom, 20)

                ScrollView(.horizontal) {
                    LazyHStack(alignment: .top, spacing: 0) {
                        ForEach(Array(l.enumerated()), id: \.offset) { j, i in
                            sayfa(j, eserler[i], toplam: l.count) { ac(eserler[i], $0) }
                                .containerRelativeFrame(.horizontal)
                                .id(j)
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.paging)
                .scrollPosition(id: $secili)
                .scrollIndicators(.hidden)

                // `.vgbag` (sütun ters): küçük resimler, altında "Galeride gez"
                VStack(spacing: 14) {
                    if l.count > 1 {
                        HStack(spacing: 11) {
                            ForEach(Array(l.enumerated()), id: \.offset) { j, i in kucuk(j, eserler[i], etkin: etkin == j) }
                        }
                    }
                    Button { Titresim.secim(); gez(OdaAcilisi(secki: l, baslangic: etkin, kaynak: nil)) } label: {
                        HStack(spacing: 6) {
                            Text("Galeride gez").font(Yazi.sans(14, stil: .subheadline))
                            GaleriIkon(simge: .ileri, boyut: 17, kalinlik: 1.5)
                        }
                        .foregroundStyle(Color(r.pirinc))
                        .frame(minHeight: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("Galeriyi \(eserler[l[etkin]].gorunenAd) ile başlatır")
                }
                .padding(.top, 25)
            }
            .padding(.top, 46).padding(.bottom, 44)
            .background { arkaIsik(l, etkin: etkin) }
            .padding(.horizontal, -BenOlcu.yan)
        }
    }

    /// Bir seçki sayfası: askı (çerçeveli tablo), "01 / 05", ad ve "tarih · müze"
    private func sayfa(_ j: Int, _ e: Eser, toplam: Int, dokun: @escaping (CGRect?) -> Void) -> some View {
        let r = tema.renkler
        let oran = CGFloat(resim.oran(e) ?? 0.75)
        let enGenis = ekran.width * 0.83
        let w = min(enGenis, tabloBoyu * oran), h = w / oran
        let alt = SeckiKurallari.altSatir(e)
        // Z10a: `scrollTransition` kapanışı Sendable; ana aktördeki `sakin` önceden okunur (Swift 6'da hata olurdu)
        let sakin = sakin
        return VStack(spacing: 0) {
            UzakGorsel(url: resim.url(e, 800), icerik: .fit, yedek: resim.yedek(e))
                .frame(width: w, height: h)
                .modifier(YaldizCercevesi())
                .overlay(GeometryReader { g in
                    Color.clear.contentShape(Rectangle())
                        .onTapGesture { Titresim.secim(); dokun(g.frame(in: .global)) }
                })
                .frame(maxWidth: .infinity)
                .frame(height: askiBoyu)
                // Kaydırırken askı hafifçe döner: perspective(900px) rotateY(−11° × uzaklık)
                .scrollTransition(.interactive, axis: .horizontal) { v, faz in
                    v.rotation3DEffect(.degrees(sakin ? 0 : -11 * faz.value), axis: (x: 0, y: 1, z: 0), perspective: 0.45)
                }
                .accessibilityElement()
                .accessibilityLabel(e.gorunenAd)
                .accessibilityHint("Eser detayını açar")
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { dokun(nil) }
            // `.vgsay`: iki yanında kısa çizgi
            HStack(spacing: 12) {
                Rectangle().frame(width: 36, height: 1).opacity(0.5)
                Text(SeckiKurallari.sayac(j, toplam)).font(.custom("Georgia", size: 12, relativeTo: .caption)).tracking(2)
                Rectangle().frame(width: 36, height: 1).opacity(0.5)
            }
            .foregroundStyle(Color(r.pirinc))
            .padding(.top, 19).padding(.bottom, 10)
            .accessibilityHidden(true)
            Text(e.gorunenAd).font(Yazi.serif(min(34, max(24, ekran.width * 0.075)), stil: .title1)).tracking(-0.8)
                .lineSpacing(2)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color(r.murekkep))
                .lineLimit(3).minimumScaleFactor(0.7)
                .padding(.horizontal, 14)
            if !alt.isEmpty {
                Text(alt).font(Yazi.okuma(16, italik: true)).opacity(0.84)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color(r.murekkep))
                    .padding(.top, 12).padding(.horizontal, 14)
            }
        }
        .frame(maxWidth: .infinity)
    }

    /// `.vgiz button`: 46 × 55, 3 iç boşluk; seçili olan altın kenarlı ve tam opak
    private func kucuk(_ j: Int, _ e: Eser, etkin: Bool) -> some View {
        Button {
            Titresim.secim()
            if sakin { secili = j } else { withAnimation(.timingCurve(0.23, 0.7, 0.22, 1, duration: 0.6)) { secili = j } }
        } label: {
            UzakGorsel(url: resim.url(e, 200), icerik: .fill, yedek: resim.yedek(e))
                .frame(width: 38, height: 47).clipped()
                .opacity(etkin ? 1 : 0.68)
                .padding(3)
                .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .strokeBorder(etkin ? Color(tema.renkler.pirinc) : .clear, lineWidth: 1))
                .frame(minWidth: 46, minHeight: 55)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(e.gorunenAd)
        .accessibilityAddTraits(etkin ? .isSelected : [])
    }

    /// `.vgamb`: seçili eserin bulanık kopyası (blur 36, doygunluk 1,5, %55), üstte sıcak bir ışık, altta zemine erime.
    /// Eserin kendisine değil, arkadaki ışığa uygulanır.
    private func arkaIsik(_ l: [Int], etkin: Int) -> some View {
        let r = tema.renkler
        return GeometryReader { g in
            ZStack(alignment: .top) {
                ForEach(Array(l.enumerated()), id: \.offset) { j, i in
                    UzakGorsel(url: resim.url(eserler[i], 200), icerik: .fill, yedek: resim.yedek(eserler[i]))
                        .frame(width: g.size.width * 1.2, height: g.size.height * 0.92)
                        .clipped()
                        .blur(radius: 36)
                        .saturation(1.5)
                        .opacity(etkin == j ? 0.55 : 0)
                        .animation(sakin ? nil : .easeInOut(duration: 0.65), value: etkin)
                        .frame(width: g.size.width)
                }
                // radial-gradient(ellipse 60% 80% at 52% 2%, #ffdb9e40, transparent 85%)
                EllipticalGradient(colors: [Color(RGBA(css: "#ffdb9e40")!), .clear], center: UnitPoint(x: 0.52, y: 0.02),
                                   startRadiusFraction: 0, endRadiusFraction: 0.85)
                    .frame(width: g.size.width * 1.2, height: g.size.height * 1.6)
                    .frame(width: g.size.width, height: g.size.height, alignment: .top)
                LinearGradient(stops: [.init(color: .clear, location: 0.38), .init(color: Color(r.zemin), location: 0.82)],
                               startPoint: .top, endPoint: .bottom)
            }
            .frame(width: g.size.width, height: g.size.height, alignment: .top)
            .clipped()
            .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.23),
                                         .init(color: .black, location: 0.61), .init(color: .clear, location: 0.98)],
                                 startPoint: .top, endPoint: .bottom))
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: Tüm eserler

/// Tüm eserler (Referans s. 4): yapışkan üst çubuk (geri, sanatçının adı, arama), "Eserler", "n eser" ve "Yıla göre
/// sırala"; her beşinci eser yaldızlı çerçevede tam genişlikte, aradakiler ikişer. İlk altı kart 55 ms arayla belirir.
struct TumEserler: View {
    let s: Sanatci
    let galeri: GaleriKatalogu
    let il: Ilerleme
    let eylem: GaleriEylemleri
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketi
    @State private var aramaAcik = false
    @State private var arama = ""
    @State private var yilaGore = false
    @FocusState private var odak: Bool
    /// Z5d: esere dokununca eser detayı (tüm eserler, şimdiki sırayla)
    @State private var detay: EserDetayAcilisi?

    var body: some View {
        let r = tema.renkler
        let eserler = galeri.eserler[s.id] ?? []
        let resim = GaleriResim(galeri: galeri, il: il)
        let liste = SeckiKurallari.katalog(eserler, arama: arama, yilaGore: yilaGore)
        let siraliEserler = liste.map { eserler[$0] }
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if aramaAcik {
                    TextField("", text: $arama, prompt: Text("Eser adı veya yıl").foregroundColor(Color(r.murekkep2)))
                        .font(Yazi.okuma(20))
                        .foregroundStyle(Color(r.murekkep))
                        .focused($odak)
                        .submitLabel(.search)
                        .autocorrectionDisabled()
                        .padding(.vertical, 12)
                        .overlay(alignment: .bottom) { Rectangle().fill(Color(r.kenar)).frame(height: 1) }
                        .accessibilityLabel("Eser adı veya yıl")
                }
                Text("Eserler").font(Yazi.serif(41, stil: .largeTitle)).tracking(-1)
                    .foregroundStyle(Color(r.murekkep))
                    .padding(.top, 9)
                    .accessibilityAddTraits(.isHeader)
                HStack {
                    Text(SeckiKurallari.sayiMetni(liste.count)).font(Yazi.okuma(18, italik: true)).opacity(0.78)
                        .foregroundStyle(Color(r.murekkep))
                    Spacer(minLength: 12)
                    Button { Titresim.secim(); yilaGore.toggle() } label: {
                        Text(yilaGore ? "Önerilen sıraya dön" : "Yıla göre sırala").font(Yazi.sans(14, stil: .subheadline))
                            .foregroundStyle(Color(r.pirinc))
                            .frame(minHeight: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.bottom, 18)
                LazyVStack(alignment: .leading, spacing: 29) {
                    ForEach(SeckiKurallari.siralar(liste.count), id: \.self) { sira in
                        if sira.count == 1 && SeckiKurallari.buyuk(sira[0]) {
                            buyukKart(siraliEserler[sira[0]], resim: resim) { detayAc(siraliEserler[sira[0]], eserler, $0) }
                                .modifier(Bel(j: sira[0], sakin: sakin))
                        } else {
                            HStack(alignment: .center, spacing: 17) {
                                ForEach(sira, id: \.self) { j in
                                    kucukKart(siraliEserler[j], resim: resim) { detayAc(siraliEserler[j], eserler, $0) }
                                        .modifier(Bel(j: j, sakin: sakin))
                                }
                                if sira.count == 1 { Color.clear.frame(maxWidth: .infinity, maxHeight: 1) }
                            }
                        }
                    }
                }
                // Arama ya da sıralama değişince kartlar yeniden belirir
                .id("\(arama)|\(yilaGore)")
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 130)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.immediately)
        .safeAreaInset(edge: .top, spacing: 0) { ustCubuk(resim.bilinenAd(s.id)) }
        .eserDetayi($detay, sanatci: resim.bilinenAd(s.id), akim: s.akim, resim: resim, tema: tema,
                    konuAc: { eylem.git(.konu($0)) })
        .background {
            ZStack(alignment: .top) {
                Color(r.zemin)
                // `.vgarsiv:before`: ilk eserin bulanık ışığı (blur 40, doygunluk 1,6, %34), 35 pt aşağıdan 560 pt
                if let ilk = siraliEserler.first {
                    UzakGorsel(url: resim.url(ilk, 200), icerik: .fill, yedek: resim.yedek(ilk))
                        .frame(height: 560).clipped()
                        .blur(radius: 40).saturation(1.6).opacity(0.34)
                        .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.38),
                                                     .init(color: .clear, location: 1)], startPoint: .top, endPoint: .bottom))
                        .padding(.top, 35)
                        .animation(.easeInOut(duration: 0.4), value: ilk.anahtar)
                }
            }
            .ignoresSafeArea()
            .accessibilityHidden(true)
        }
    }

    private var sakin: Bool { HareketAzaltildi.mi(sistemHareketi, tema) }

    /// Eser tüm koleksiyonda kalıcı kimliğiyle bulunur; liste aramasız, şimdiki sırayla (önerilen ya da yıl)
    private func detayAc(_ e: Eser, _ eserler: [Eser], _ kaynak: CGRect?) {
        let tumu = SeckiKurallari.katalog(eserler, arama: "", yilaGore: yilaGore).map { eserler[$0] }
        let sira = EserDetayKurallari.sira(e, tumu: tumu) ?? 0
        animasyonsuz { detay = EserDetayAcilisi(eserler: tumu, sira: sira, kaynak: kaynak) }
    }

    /// `.vgust`: geri · SANATÇI ADI · ara (44 × 44), zemin renginde, kaydırınca üstte kalır
    private func ustCubuk(_ ad: String) -> some View {
        let r = tema.renkler
        return HStack {
            Button(action: eylem.geri) { GaleriIkon(simge: .geri, boyut: 22, kalinlik: 1.4).frame(width: 44, height: 44).contentShape(Rectangle()) }
                .buttonStyle(.plain)
                .accessibilityLabel("Sanatçıya dön")
            Spacer(minLength: 8)
            Text(ad.uppercased(with: Locale(identifier: "tr_TR"))).font(Yazi.sans(11, agirlik: 600, stil: .caption2)).tracking(2.2)
                .foregroundStyle(Color(r.pirinc))
                .lineLimit(1).minimumScaleFactor(0.7)
            Spacer(minLength: 8)
            Button {
                Titresim.secim()
                aramaAcik.toggle()
                if aramaAcik { odak = true } else { arama = ""; odak = false }
            } label: {
                GaleriIkon(simge: aramaAcik ? .kapat : .ara, boyut: 21, kalinlik: 1.5).frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(aramaAcik ? "Aramayı kapat" : "Eser ara")
        }
        .foregroundStyle(Color(r.murekkep))
        .padding(.horizontal, 20 - 10)
        .padding(.vertical, 14 - 6)
        .background(Color(r.zemin).ignoresSafeArea(edges: .top))
    }

    /// `.vgana`: tam genişlik, en çok ekranın %52'si yükseklikte, kırpmasız; altta ad (Bodoni 25) ve altın yıl
    private func buyukKart(_ e: Eser, resim: GaleriResim, ac: @escaping (CGRect?) -> Void) -> some View {
        let r = tema.renkler
        let oran = CGFloat(resim.oran(e) ?? 0.75)
        let enGenis = UIScreen.main.bounds.width - 40 - 16
        let w = min(enGenis, UIScreen.main.bounds.height * 0.52 * oran), h = w / oran
        return VStack(alignment: .leading, spacing: 0) {
            UzakGorsel(url: resim.url(e, 800), icerik: .fit, yedek: resim.yedek(e))
                .frame(width: w, height: h)
                .modifier(YaldizCercevesi(tur: .katalog))
                .overlay(GeometryReader { g in
                    Color.clear.contentShape(Rectangle())
                        .onTapGesture { Titresim.secim(); ac(g.frame(in: .global)) }
                })
                .frame(maxWidth: .infinity)
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(e.gorunenAd).font(Yazi.serif(25, stil: .title2)).tracking(-0.6)
                    .foregroundStyle(Color(r.murekkep))
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if !e.tarih.isEmpty {
                    Text(e.tarih).font(Yazi.sans(13, stil: .footnote)).foregroundStyle(Color(r.pirinc))
                }
            }
            .padding(.top, 8)
        }
        .padding(8)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([e.gorunenAd, e.tarih].filter { !$0.isEmpty }.joined(separator: ", "))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { ac(nil) }
    }

    /// İkili sırada bir eser: resim (gölge, 1 px çizgi), ad (Newsreader 19), yıl
    private func kucukKart(_ e: Eser, resim: GaleriResim, ac: @escaping (CGRect?) -> Void) -> some View {
        let r = tema.renkler
        let oran = CGFloat(resim.oran(e) ?? 0.75)
        let w = (UIScreen.main.bounds.width - 40 - 17) / 2
        return VStack(alignment: .leading, spacing: 5) {
            UzakGorsel(url: resim.url(e, 400), icerik: .fit, yedek: resim.yedek(e))
                .frame(width: w, height: w / oran)
                .overlay(Rectangle().strokeBorder(Color(r.kenar), lineWidth: 1))
                .shadow(color: .black.opacity(0.13), radius: 7, y: 4)
                .overlay(GeometryReader { g in
                    Color.clear.contentShape(Rectangle())
                        .onTapGesture { Titresim.secim(); ac(g.frame(in: .global)) }
                })
            Text(e.gorunenAd).font(Yazi.okuma(19)).foregroundStyle(Color(r.murekkep))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            if !e.tarih.isEmpty {
                Text(e.tarih).font(Yazi.sans(13, stil: .footnote)).opacity(0.7).foregroundStyle(Color(r.murekkep))
            }
        }
        .frame(width: w, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([e.gorunenAd, e.tarih].filter { !$0.isEmpty }.joined(separator: ", "))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { ac(nil) }
    }
}

/// `bel(b, 55 × j + 80)`: ilk altı kart 12 pt aşağıdan, saydamdan 480 ms'de belirir
private struct Bel: ViewModifier {
    let j: Int
    let sakin: Bool
    func body(content: Content) -> some View {
        content.birKezBelir(Double(55 * j + 80) / 1000, dy: 12, sure: 0.48, etkin: j < 6 && !sakin)
    }
}
