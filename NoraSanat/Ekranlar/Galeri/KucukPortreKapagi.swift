// Kaynak: Atlas-Sanatci-Guncel paketi, 02-Portre (Claude.txt; LorenzettiYeni.html `#cover`, `#hero`, `#medal`,
// `#flourish`, `#identity`, `#down`, `data-art="0"`, `@keyframes reveal/enter/draw/linework`; LorenzettiYeni.jpg sağdaki
// görünüm). Sitede yok; Z5d. Önizlemenin karşılaştırma ve örnek değiştirme düğmeleri alınmadı; geri, ışık ve kaydırma
// uygulamanın kendi kapağındaki gibi. Karar (`PortreKapagi.duzen`), motifler ve tercihler NoraCekirdek'te.
import NoraCekirdek
import SwiftUI

/// Küçük portre kapağı: üstte sanatçının kendi eseri (odak noktasına göre, dokununca tam eser), altında kemerli kâğıt;
/// ortada madalyon ya da çerçevesiz gravür, iki yanında döneme göre ince çizgi motifleri; dönem, ad (telaffuz düğmesiyle),
/// yıllar, imza ve "Hayatı ve eserleri".
struct KucukPortreKapagi: View {
    let s: Sanatci
    let galeri: GaleriKatalogu
    let resim: GaleriResim
    let madalyon: PortreKapagi.Madalyon
    let portre: URL?
    /// Üst alandaki eser (yoksa dönem rengi ve motifler)
    let eser: Eser?
    let yukseklik: CGFloat
    let ustBosluk: CGFloat
    let geri: () -> Void
    let isikDegistir: () -> Void
    let hayati: () -> Void
    let eserAc: (Eser, CGRect?) -> Void
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketi
    @State private var acik = false
    @State private var hale: RGBA?
    @State private var ipaGorunur = false
    @State private var ipaGorevi: Task<Void, Never>?

    private var kayit: JSONDeger? { galeri.kunye?[s.id] }
    private var sakin: Bool { HareketAzaltildi.mi(sistemHareketi, tema) }
    private var gravur: Bool { madalyon == .gravur }
    private var motif: PortreMotifi { PortreMotifi.motif(akim: s.akim) }

    var body: some View {
        let r = tema.renkler
        let H = yukseklik
        let W = UIScreen.main.bounds.width
        // `#hero`: max(43dvh, 254px); gravürde max(37dvh, 220px)
        let ust = gravur ? max(H * 0.37, 220) : max(H * 0.43, 254)
        // `#medal --w`: clamp(102px, 14.6dvh, 134px) × 1.22; gravürde clamp(106px, 16dvh, 150px) × 1.32
        let mw = gravur ? min(150, max(106, H * 0.16)) : min(134, max(102, H * 0.146))
        let mh = mw * (gravur ? 1.32 : 1.22)
        let kisa = H < 720
        VStack(spacing: 0) {
            ustAlan(W, ust)
            ZStack(alignment: .top) {
                // Oval madalyonda motifin üstü madalyonun %52'sinde, gravürde ortası gravürün ortasında
                motifler(W)
                    .frame(height: min(W, 480) * 122 / 390)
                    .offset(y: gravur ? mh * 0.5 - min(W, 480) * 61 / 390 : mh * 0.52)
                portreGorunumu(mw, mh)
            }
            .padding(.top, gravur ? -6 : -mw * 0.79)
            .birKezBelir(0, dy: 9, sure: 0.68, etkin: !sakin)
            .zIndex(2)
            kimlik(r, kisa: kisa)
                .frame(maxHeight: .infinity)
                .padding(.top, gravur ? 14 : (kisa ? 12 : 21))
                .birKezBelir(0.13, dy: 9, sure: 0.68, etkin: !sakin)
            asagi(r)
                .birKezBelir(0.37, dy: 9, sure: 0.68, etkin: !sakin)
                // Sekme çubuğunun üstünde kalsın
                .padding(.bottom, 96)
        }
        .frame(height: H, alignment: .top)
        .frame(maxWidth: .infinity)
        .background { zemin(r) }
        .clipped()
        .overlay(alignment: .top) { ustDugmeler(r) }
        .task(id: eser?.anahtar) {
            guard let e = eser, let h = await TabloRengi.hale(resim.url(e, 400)), let ilk = h.first else { return }
            if sakin { hale = ilk } else { withAnimation(.easeInOut(duration: 0.72)) { hale = ilk } }
        }
        .onAppear {
            guard !acik else { return }
            if sakin { acik = true } else { withAnimation(.easeOut(duration: 0.85)) { acik = true } }
        }
        .onDisappear {
            ipaGorevi?.cancel()
            AdOkuyucu.shared.durdur()
        }
    }

    // MARK: Üst alan

    /// `#hero`: eser kırpılarak (odağına göre) üstü doldurur; üstte düğmeler için koyu, altta hafif gölge; altında kâğıdın
    /// kemeri ve ince altın çizgisi. Eser yoksa dönem rengi ve motifler.
    private func ustAlan(_ W: CGFloat, _ h: CGFloat) -> some View {
        let r = tema.renkler
        return ZStack(alignment: .bottom) {
            if let e = eser {
                resim.odakli(e, 1280)
                    .frame(width: W, height: h)
                    .clipped()
                    .brightness(acik || sakin ? 0 : -0.45)
                    .overlay(GeometryReader { g in
                        Color.clear.contentShape(Rectangle())
                            .onTapGesture { Titresim.secim(); eserAc(e, g.frame(in: .global)) }
                    })
                    .accessibilityElement()
                    .accessibilityLabel(e.gorunenAd)
                    .accessibilityHint("Eseri açar")
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction { eserAc(e, nil) }
            } else {
                // Eser yoksa dönemin rengi ve ince motifler
                ZStack {
                    Color(RGBA(css: resim.akimRengi(s.akim)) ?? r.yuzey)
                    LinearGradient(colors: [.black.opacity(0.18), .clear, .black.opacity(0.28)], startPoint: .top, endPoint: .bottom)
                    MotifCizgisi(motif: motif, ciz: true)
                        .stroke(Color.white.opacity(0.32), style: StrokeStyle(lineWidth: 0.9, lineCap: .round, lineJoin: .round))
                        .frame(width: W, height: W * 122 / 390)
                        .frame(maxHeight: .infinity, alignment: .bottom)
                        .padding(.bottom, 26)
                }
                .frame(width: W, height: h)
                .accessibilityHidden(true)
            }
            // `#hero:after`: linear-gradient(#120d0cb0, transparent 33%, transparent 72%, #180e0e33)
            LinearGradient(stops: [.init(color: Color(RGBA(css: "#120d0cb0")!), location: 0), .init(color: .clear, location: 0.33),
                                   .init(color: .clear, location: 0.72), .init(color: Color(RGBA(css: "#180e0e33")!), location: 1)],
                           startPoint: .top, endPoint: .bottom)
                .allowsHitTesting(false)
            // `#hero:before`: %120 genişlikte kâğıt renginde kemer (52 px, 18 px'i görünür), üstünde 3 px altın gölge
            ZStack {
                Ellipse().fill(Color(RGBA(css: "#ddbd8388")!)).offset(y: -3)
                Ellipse().fill(Color(r.zemin))
            }
            .frame(width: W * 1.2, height: 104)
            .offset(y: 104 - 18)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
        .frame(width: W, height: h)
        .clipped()
    }

    /// Kâğıt zemin; sol ortada eserin renginden, sağda altından hafif hale (`#cover` arka planı)
    private func zemin(_ r: TemaRenkleri) -> some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                Color(r.zemin)
                if let c = hale {
                    EllipticalGradient(colors: [Color(RGBA(c.r, c.g, c.b, r.koyu ? 0.2 : 0.27)), .clear],
                                       center: .center, startRadiusFraction: 0, endRadiusFraction: 0.5)
                        .frame(width: w * 1.4, height: h * 0.8)
                        .position(x: 0, y: h * 0.62)
                }
                EllipticalGradient(colors: [Color(RGBA(css: "#dbb37c35")!), .clear], center: .center,
                                   startRadiusFraction: 0, endRadiusFraction: 0.5)
                    .frame(width: w * 1.3, height: h * 0.8)
                    .position(x: w, y: h * 0.74)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: Portre ve motifler

    @ViewBuilder
    private func portreGorunumu(_ mw: CGFloat, _ mh: CGFloat) -> some View {
        let r = tema.renkler
        if gravur {
            // `data-art="0"`: dış kare çerçeve yok; gravürün kendi süslemeleri kalır, kâğıdı zemine karışır. Çizgiler
            // aydınlıktan saydamlığa çevrilip sepya (Gece'de açık altın) mürekkeple boyanır.
            Rectangle()
                .fill(Color(RGBA(css: r.koyu ? "#ecd3a2" : "#4f2c14")!))
                .mask {
                    DuzResim(url: portre)
                        .brightness(0.05).contrast(1.25)
                        .colorInvert()
                        .luminanceToAlpha()
                }
                .opacity(r.koyu ? 0.88 : 0.92)
                .frame(width: mw, height: mh)
                .accessibilityElement()
                .accessibilityLabel("\(s.ad) portresi")
        } else {
            // Oval madalyon: kâğıt zemin, 6 pt boşluk, ince altın halka ve içte ikinci halka
            UzakGorsel(url: portre, icerik: .fill, odak: [50, 30])
                .clipShape(Ellipse())
                .padding(6)
                .background(Ellipse().fill(Color(r.zemin)))
                .overlay(Ellipse().strokeBorder(Color(RGBA(css: "#b38848aa")!), lineWidth: 1).padding(3))
                .overlay(Ellipse().strokeBorder(Color(RGBA(css: "#c69b61")!), lineWidth: 1))
                .shadow(color: Color(RGBA(css: "#48280626")!), radius: 8, y: 5)
                .frame(width: mw, height: mh)
                .accessibilityLabel("\(s.ad) portresi")
        }
    }

    /// `#flourish`: madalyonun iki yanında motif (ortası maskeyle boş), çizgiler 1,6 sn'de çizilir
    private func motifler(_ W: CGFloat) -> some View {
        let r = tema.renkler
        let w = min(W, 480)
        let renk = r.koyu ? Color(r.pirinc) : Color(RGBA(css: motif.renk)!)
        let (a, b, c, d): (CGFloat, CGFloat, CGFloat, CGFloat) = gravur ? (0.15, 0.32, 0.68, 0.85) : (0.22, 0.34, 0.66, 0.78)
        return MotifCizgisi(motif: motif, ciz: acik || sakin)
            .stroke(renk, style: StrokeStyle(lineWidth: 1.03 * w / 390, lineCap: .round, lineJoin: .round))
            .animation(sakin ? nil : .easeInOut(duration: 1.6).delay(0.1), value: acik)
            .frame(width: w, height: w * 122 / 390)
            .opacity(gravur ? 0.37 : 0.46)
            .mask(LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black, location: a),
                                         .init(color: .clear, location: b), .init(color: .clear, location: c),
                                         .init(color: .black, location: d), .init(color: .black, location: 1)],
                                 startPoint: .leading, endPoint: .trailing))
            .frame(maxWidth: .infinity)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    // MARK: Kimlik

    private func kimlik(_ r: TemaRenkleri, kisa: Bool) -> some View {
        let p = galeri.katalog.adParcalari(s)
        let W = UIScreen.main.bounds.width
        // h1: min(17vw, clamp(52px, 8dvh, 79px)); gravürde clamp(40px, 13.6vw, 60px); kısa ekranda 47 / 41
        let ad: CGFloat = gravur ? (kisa ? 41 : min(60, max(40, W * 0.136)))
                                 : (kisa ? 47 : min(W * 0.17, min(79, max(52, yukseklik * 0.08))))
        let ilk = min(32, max(22, yukseklik * 0.034))
        return VStack(spacing: 0) {
            Text(s.akim.uppercased(with: Locale(identifier: "tr_TR")))
                .font(Yazi.sans(W < 365 ? 10 : 11, stil: .caption1)).tracking(2.45)
                .foregroundStyle(Color(r.pirinc))
                .multilineTextAlignment(.center)
            VStack(spacing: 3) {
                if !p.ilk.isEmpty {
                    Text(p.ilk).font(Yazi.okuma(ilk, italik: true, stil: .title2)).tracking(-0.4)
                        .foregroundStyle(Color(r.murekkep))
                }
                Text(p.son).font(Yazi.serif(ad, stil: .largeTitle)).tracking(-0.052 * ad)
                    .foregroundStyle(Color(r.murekkep))
                    .multilineTextAlignment(.center)
                    .lineLimit(2).minimumScaleFactor(0.5)
                    .accessibilityAddTraits(.isHeader)
                    // `#sound`: adın sağında, 44 pt
                    .overlay(alignment: .bottomTrailing) {
                        if SesOzelligi.acik, kayit?["dil"]?.metin != nil { hoparlor(r).offset(x: 48, y: -2) }
                    }
            }
            .padding(.top, kisa ? 9 : 14)
            .padding(.horizontal, 52)
            if ipaGorunur, let ipa = kayit?["ipa"]?["yazi"]?.metin ?? kayit?["ipa"]?.metin {
                Text(ipa).font(.system(size: 16, design: .serif)).foregroundStyle(Color(r.murekkep2))
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .padding(.top, 6)
                    .transition(.opacity)
                    .accessibilityLabel("Okunuşu: \(ipa)")
            }
            Text(s.yillar.replacingOccurrences(of: "–", with: " – "))
                .font(Yazi.okuma(18, stil: .body)).tracking(2)
                .foregroundStyle(Color(r.murekkep))
                .padding(.top, kisa ? 9 : 15)
                .accessibilityLabel(s.yillar)
            if galeri.imzalar?[s.id]?.doluMetin != nil {
                SanatciImzasi(id: s.id, enCok: 110, boy: kisa ? 31 : 40, renk: Color(r.murekkep).opacity(0.87))
                    .mask(alignment: .leading) {
                        Rectangle().scaleEffect(x: acik || sakin ? 1 : 0, anchor: .leading)
                            .animation(sakin ? nil : .easeOut(duration: 1.1).delay(0.55), value: acik)
                    }
                    .padding(.top, kisa ? 13 : min(30, max(13, yukseklik * 0.027)))
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func hoparlor(_ r: TemaRenkleri) -> some View {
        Button {
            AdOkuyucu.shared.oku(id: s.id, ad: s.ad, kunye: kayit)
            ipaGorevi?.cancel()
            withAnimation(.easeOut(duration: 0.2)) { ipaGorunur = true }
            ipaGorevi = Task {
                try? await Task.sleep(for: .seconds(3.2))
                guard !Task.isCancelled else { return }
                withAnimation(.easeOut(duration: 0.3)) { ipaGorunur = false }
            }
        } label: {
            GaleriIkon(simge: .ses, boyut: 19, kalinlik: 1.4)
                .foregroundStyle(Color(r.pirinc))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(s.ad): adın okunuşunu dinle")
    }

    /// `#down`: "Hayatı ve eserleri" ve aşağı ok tek düğme
    private func asagi(_ r: TemaRenkleri) -> some View {
        Button(action: hayati) {
            VStack(spacing: 7) {
                Text("Hayatı ve eserleri").font(Yazi.okuma(18, italik: true, stil: .body))
                    .foregroundStyle(Color(r.murekkep))
                GaleriIkon(simge: .asagi, boyut: 17, kalinlik: 1.4)
                    .foregroundStyle(Color(r.pirinc))
            }
            .frame(minWidth: 160, minHeight: 56)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.top, 18)
        .accessibilityHint("Biyografiye iner")
    }

    private func ustDugmeler(_ r: TemaRenkleri) -> some View {
        HStack {
            Button(action: geri) { GaleriIkon(simge: .geri, boyut: 20, kalinlik: 1.7) }
                .buttonStyle(CamDugme())
                .accessibilityLabel("Geri")
            Spacer()
            Button(action: isikDegistir) {
                Image(systemName: r.koyu ? "sun.max" : "moon").font(.system(size: 18, weight: .regular))
            }
            .buttonStyle(CamDugme())
            .accessibilityLabel(r.koyu ? "Gündüz ışığı" : "Gece ışığı")
        }
        .padding(.horizontal, 20)
        .padding(.top, ustBosluk + 8)
    }
}

/// Motifin iki yanı: sol yol ve sağ yol (yoksa sol yol aynalanır), 390 × 122 kutuya ölçeklenir. `ciz` ile 0 → 1 çizilir.
struct MotifCizgisi: Shape {
    let motif: PortreMotifi
    var ciz: Bool
    var oran: Double

    init(motif: PortreMotifi, ciz: Bool) {
        self.motif = motif
        self.ciz = ciz
        self.oran = ciz ? 1 : 0
    }

    var animatableData: Double {
        get { oran }
        set { oran = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let kutu = CGSize(width: PortreMotifi.kutu.w, height: PortreMotifi.kutu.h)
        let sol = KutuSekli(komutlar: SVGYolu.komutlar(d: motif.sol), kutu: kutu).path(in: rect)
        var p = sol.trimmedPath(from: 0, to: oran)
        if let sag = motif.sag {
            p.addPath(KutuSekli(komutlar: SVGYolu.komutlar(d: sag), kutu: kutu).path(in: rect).trimmedPath(from: 0, to: oran))
        } else {
            // `transform="translate(390 0) scale(-1 1)"`
            let ayna = CGAffineTransform(translationX: rect.minX * 2 + rect.width, y: 0).scaledBy(x: -1, y: 1)
            p.addPath(sol.trimmedPath(from: 0, to: oran), transform: ayna)
        }
        return p
    }
}

/// Kırpılmadan sığdırılan görsel; yüklenene kadar boş (arkasına zemin çizmez)
private struct DuzResim: View {
    let url: URL?
    @State private var resim: UIImage?

    var body: some View {
        Group {
            if let resim { Image(uiImage: resim).resizable().scaledToFit() } else { Color.clear }
        }
        .task(id: url) { resim = await GorselCozucu.shared.resim(url, piksel: 800) }
    }
}
