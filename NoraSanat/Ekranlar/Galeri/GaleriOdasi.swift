// Kaynak: Atlas-Sanatci paketi (Claude-Atlas-Sanatci.txt: `.oda`, `.vgduvar`, `.vghale` + `hale(j)`, `.askilik`, `.cer`,
// `.vgkunye`, `.gezelim`, `gez(j)`, `degis()`, `buyut()`, `.vgyakin`; Atlas-Hale.mp4; Atlas-Sanatci-Referans.pdf s. 5).
// Sitede henüz yok; Z5c. Haleler elle seçilmiş tonlar yerine tablonun renklerinden (`TabloRenkleri.hale`).
import NoraCekirdek
import SwiftUI

/// Galeri odasında ve tam ekranda kullanılan eğriler (prototipin `cubic-bezier`leri)
enum OdaEgrisi {
    /// Varsayılan `o()` eğrisi (.23,.7,.22,1)
    static func yumusak(_ sure: Double, _ gecikme: Double = 0) -> Animation { .timingCurve(0.23, 0.7, 0.22, 1, duration: sure).delay(gecikme) }
    /// Tam ekrana geçiş ve dönüş (.32,0,.16,1): açılış 630 ms, dönüş 480 ms
    static func tam(_ sure: Double) -> Animation { .timingCurve(0.32, 0, 0.16, 1, duration: sure) }
    /// Eski çerçevenin çıkışı (.45,0,.25,1) 535 ms
    static let cikis = Animation.timingCurve(0.45, 0, 0.25, 1, duration: 0.535)
    /// Yeni çerçevenin girişi (.35,0,.16,1) 650 ms, 45 ms gecikme
    static let giris = Animation.timingCurve(0.35, 0, 0.16, 1, duration: 0.65).delay(0.045)
    /// Işık geçişi (.42,0,.25,1) 1,25 sn
    static let isik = Animation.timingCurve(0.42, 0, 0.25, 1, duration: SanatciIsigi.sure)
}

/// `.cer`: odadaki kalın yaldızlı çerçeve (9 pt altın degrade pervaz, iki iç halka, kabartma kenar); gölge Gündüz'de kısalır
struct AltinCerceve<Icerik: View>: View {
    let koyu: Bool
    @ViewBuilder var icerik: Icerik

    var body: some View {
        icerik
            .overlay(Rectangle().strokeBorder(Color(RGBA(css: "#332015")!), lineWidth: 2))
            .padding(9)
            .background(LinearGradient(stops: [.init(color: Color(RGBA(css: "#ffe7a1")!), location: 0),
                                               .init(color: Color(RGBA(css: "#86511d")!), location: 0.33),
                                               .init(color: Color(RGBA(css: "#daae64")!), location: 0.64),
                                               .init(color: Color(RGBA(css: "#66401f")!), location: 1)],
                                       startPoint: UnitPoint(x: 0.2, y: 0), endPoint: UnitPoint(x: 0.8, y: 1)))
            .overlay(Rectangle().strokeBorder(Color(RGBA(css: "#ca9950")!), lineWidth: 5).padding(2))
            .overlay(Rectangle().strokeBorder(Color(RGBA(css: "#533416")!), lineWidth: 3).padding(2))
            .overlay(Rectangle().strokeBorder(
                LinearGradient(colors: [Color(RGBA(css: "#d9b67c")!), Color(RGBA(css: "#7a5a2c")!)], startPoint: .topLeading, endPoint: .bottomTrailing),
                lineWidth: 2))
            .shadow(color: Color(RGBA(css: "#100b09a1")!), radius: 2.5, y: 4)
            .shadow(color: Color(RGBA(css: "#0a080658")!), radius: 12, y: koyu ? 18 : 9)
    }
}

/// Odanın açılış bilgisi: seçkideki eserler (`eserler` içindeki sıralar), başlangıç ve dokunulan görselin ekrandaki yeri
struct OdaAcilisi: Equatable {
    var secki: [Int]
    var baslangic: Int
    var kaynak: CGRect?
}

/// Galeri odası: duvarda yaldızlı çerçevede tek eser; Gündüz'de duvara tablonun renklerinden üç hale düşer. Önceki/sonraki
/// ve küçük resimlerle (ya da askıda yana kaydırarak) eser değişir; çerçeveye dokununca tam ekran.
struct GaleriOdasi: View {
    let s: Sanatci
    let eserler: [Eser]
    let resim: GaleriResim
    let acilis: OdaAcilisi
    let kapat: () -> Void
    let isikDegistir: () -> Void
    /// "Ayrıntılı incele": mevcut yüksek çözünürlüklü görüntüleyici
    let incele: (Eser) -> Void
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketi
    @State private var i = 0
    @State private var yon = 1
    @State private var geldi = false
    @State private var haleler: [Int: [RGBA]] = [:]
    @State private var tam: TamEkranAcilisi?

    init(s: Sanatci, eserler: [Eser], resim: GaleriResim, acilis: OdaAcilisi, kapat: @escaping () -> Void,
         isikDegistir: @escaping () -> Void, incele: @escaping (Eser) -> Void) {
        self.s = s; self.eserler = eserler; self.resim = resim; self.acilis = acilis
        self.kapat = kapat; self.isikDegistir = isikDegistir; self.incele = incele
        _i = State(initialValue: min(max(acilis.baslangic, 0), max(acilis.secki.count - 1, 0)))
    }

    private var sakin: Bool { HareketAzaltildi.mi(sistemHareketi, tema) }
    private var n: Int { acilis.secki.count }
    private var eser: Eser { eserler[acilis.secki[i]] }

    var body: some View {
        let r = tema.renkler
        GeometryReader { g in
            let ust = g.safeAreaInsets.top
            let h = g.size.height + ust
            let askiUst = ust + 56, askiBoy = max(300, h * 0.55 - 24)
            ZStack(alignment: .top) {
                OdaDuvari(koyu: r.koyu, zemin: Color(r.zemin))
                    .frame(height: h * 0.68)
                    .frame(maxHeight: .infinity, alignment: .top)
                OdaHalesi(renkler: haleler[i])
                    .opacity(r.koyu ? 0 : 1)
                    .id(i)
                    .transition(.opacity.animation(.easeInOut(duration: sakin ? 0 : 0.72)))
                VStack(spacing: 0) {
                    askilik(g.size.width, boy: askiBoy, merkezY: askiUst + askiBoy / 2)
                        .frame(height: askiBoy)
                        .padding(.top, askiUst)
                    kunye
                        .frame(maxHeight: .infinity)
                    gezelim(g.size.width)
                        .padding(.horizontal, 22).padding(.top, 13).padding(.bottom, 8)
                        .opacity(geldi || sakin ? 1 : 0)
                        .offset(y: geldi || sakin ? 0 : 12)
                }
                ustCubuk.padding(.top, ust + 8)
            }
            .frame(width: g.size.width, height: h)
            .background(Color(r.zemin))
            .ignoresSafeArea(edges: .top)
        }
        .task(id: i) { await haleHazirla(i) }
        .onAppear {
            if sakin { geldi = true } else { withAnimation(OdaEgrisi.yumusak(0.48, 0.24)) { geldi = true } }
        }
        .fullScreenCover(item: $tam) { t in
            TamEkranEser(sanatci: resim.bilinenAd(s.id), eser: t.eser, resim: resim, kaynak: t.kaynak,
                         kapat: { kapatTam() }, incele: { e in kapatTam(); incele(e) })
                .environment(tema)
                .presentationBackground(.clear)
        }
        .accessibilityAction(.escape) { kapat() }
    }

    /// Örtü kendi kayma animasyonu olmadan açılır; büyüme `TamEkranEser`'in içinde
    private func tamAc(_ t: TamEkranAcilisi) {
        var tr = Transaction(); tr.disablesAnimations = true
        withTransaction(tr) { tam = t }
    }

    private func kapatTam() {
        var t = Transaction(); t.disablesAnimations = true
        withTransaction(t) { tam = nil }
    }

    private func haleHazirla(_ j: Int) async {
        guard haleler[j] == nil, j < n else { return }
        let e = eserler[acilis.secki[j]]
        if let h = await TabloRengi.hale(resim.url(e, 400)) {
            if sakin { haleler[j] = h } else { withAnimation(.easeInOut(duration: 0.72)) { haleler[j] = h } }
        }
    }

    /// `adim(d)`: önceki/sonraki (döngülü)
    private func adim(_ d: Int) { git((i + d + n) % n, yon: d) }

    private func git(_ j: Int, yon d: Int? = nil) {
        guard j != i, n > 0 else { return }
        Titresim.secim()
        yon = d ?? (j > i ? 1 : -1)
        // Geçiş yönü önce yazılır; çerçeve bir sonraki çizimde değişir (çıkan çerçeve doğru yöne gider)
        Task { @MainActor in
            if sakin { i = j } else { withAnimation(OdaEgrisi.giris) { i = j } }
        }
    }

    /// Üst çubuk: geri · "GALERİ · 01 / 05" · ışık
    private var ustCubuk: some View {
        let r = tema.renkler
        return HStack {
            Button(action: kapat) { GaleriIkon(simge: .geri, boyut: 20, kalinlik: 1.5) }
                .buttonStyle(CamDugme())
                .accessibilityLabel("Sanatçıya dön")
            Spacer()
            Text("GALERİ  ·  " + SeckiKurallari.sayac(i, n)).font(Yazi.sans(11, agirlik: 600, stil: .caption2)).tracking(2.2)
                .foregroundStyle(Color(r.pirinc))
                .accessibilityLabel("Galeri, \(i + 1). eser, \(n) eserden")
            Spacer()
            Button(action: isikDegistir) {
                Image(systemName: r.koyu ? "sun.max" : "moon").font(.system(size: 18, weight: .regular))
                    .id(r.koyu)
                    .transition(.asymmetric(insertion: .modifier(active: SimgeDonusu(aci: -65, opaklik: 0),
                                                                 identity: SimgeDonusu(aci: 0, opaklik: 1))
                                                .animation(sakin ? nil : .easeOut(duration: 0.61)),
                                            removal: .identity))
            }
            .buttonStyle(CamDugme())
            .accessibilityLabel(r.koyu ? "Gündüze geç" : "Geceye geç")
        }
        .padding(.horizontal, 20)
    }

    /// `.askilik`: çerçeve; açılışta dokunulan küçük görselden 690 ms'de yerine gelir, eser değişince eskisi kayarak çıkar
    private func askilik(_ w: CGFloat, boy: CGFloat, merkezY: CGFloat) -> some View {
        let oran = CGFloat(resim.oran(eser) ?? 0.75)
        let enGenis = w * 0.84 - 18, enYuksek = min(UIScreen.main.bounds.height * 0.36, 330, boy - 30)
        let tw = min(enGenis, enYuksek * oran), th = tw / oran
        let k = acilis.kaynak
        let ilk = !geldi && !sakin && k != nil
        return ZStack {
            AltinCerceve(koyu: tema.renkler.koyu) {
                UzakGorsel(url: resim.url(eser, 800), icerik: .fit, yedek: resim.yedek(eser))
                    .frame(width: tw, height: th)
            }
            .overlay(GeometryReader { g in
                Color.clear.contentShape(Rectangle()).onTapGesture {
                    Titresim.secim()
                    tamAc(TamEkranAcilisi(eser: eser, kaynak: g.frame(in: .global)))
                }
            })
            .accessibilityElement()
            .accessibilityLabel(eser.gorunenAd)
            .accessibilityHint("Tam ekran açar")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { tamAc(TamEkranAcilisi(eser: eser, kaynak: nil)) }
            .id(i)
            .transition(sakin ? .identity : .asymmetric(
                insertion: .modifier(active: CerceveKaymasi(x: CGFloat(yon) * 1.12 * w, aci: Double(-yon) * 13, opaklik: 0),
                                     identity: CerceveKaymasi(x: 0, aci: 0, opaklik: 1)),
                removal: .modifier(active: CerceveKaymasi(x: CGFloat(-yon) * 1.1 * w, aci: Double(yon) * 13, opaklik: 0),
                                   identity: CerceveKaymasi(x: 0, aci: 0, opaklik: 1)).animation(OdaEgrisi.cikis)))
            .scaleEffect(ilk ? 0.42 : 1)
            .offset(x: ilk ? (k!.midX - w / 2) : 0, y: ilk ? (k!.midY - merkezY) : 0)
            .animation(sakin ? nil : OdaEgrisi.yumusak(0.69), value: geldi)
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        // Askıda yana kaydırma (45 pt): önceki/sonraki
        .gesture(DragGesture(minimumDistance: 20).onEnded { d in
            if abs(d.translation.width) > 45 { adim(d.translation.width < 0 ? 1 : -1) }
        })
    }

    /// `.vgkunye`: sanatçı (altın küçük harf), eser adı (Bodoni 34), "yıl · akım"; her eserde 230 ms sonra belirir
    private var kunye: some View {
        let r = tema.renkler
        let alt = [eser.tarih, s.akim].filter { !$0.isEmpty }.joined(separator: "  ·  ")
        return VStack(spacing: 0) {
            Text(resim.bilinenAd(s.id).uppercased(with: Locale(identifier: "tr_TR")))
                .font(Yazi.sans(11, agirlik: 600, stil: .caption2)).tracking(2.2)
                .foregroundStyle(Color(r.pirinc))
            Text(eser.gorunenAd).font(Yazi.serif(34, stil: .title1)).tracking(-1)
                .multilineTextAlignment(.center).lineLimit(3).minimumScaleFactor(0.7)
                .foregroundStyle(Color(r.murekkep))
                .padding(.top, 8).padding(.bottom, 10)
            if !alt.isEmpty {
                Text(alt).font(Yazi.okuma(19, italik: true)).opacity(0.84).foregroundStyle(Color(r.murekkep))
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, 16)
        .accessibilityElement(children: .combine)
        .id(i)
        .transition(sakin ? .identity : .asymmetric(
            insertion: .opacity.combined(with: .offset(y: 12)).animation(OdaEgrisi.yumusak(0.48, 0.23)),
            removal: .identity))
    }

    /// `.gezelim`: ‹ küçük resimler ›
    private func gezelim(_ w: CGFloat) -> some View {
        let r = tema.renkler
        let mw = min(40, max(27, w * 0.08))
        return HStack {
            Button { adim(-1) } label: { GaleriIkon(simge: .geri, boyut: 20, kalinlik: 1.5) }
                .buttonStyle(CamDugme())
                .accessibilityLabel("Önceki eser")
            Spacer(minLength: 4)
            HStack(spacing: 7) {
                ForEach(Array(acilis.secki.enumerated()), id: \.offset) { j, x in
                    let e = eserler[x]
                    Button { git(j) } label: {
                        UzakGorsel(url: resim.url(e, 200), icerik: .fill, yedek: resim.yedek(e))
                            .frame(width: mw, height: 43)
                            .clipShape(RoundedRectangle(cornerRadius: 2, style: .continuous))
                            .padding(3)
                            .overlay(RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .strokeBorder(i == j ? Color(r.pirinc) : .clear, lineWidth: 1))
                            .frame(minHeight: 49)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(e.gorunenAd)
                    .accessibilityAddTraits(i == j ? .isSelected : [])
                }
            }
            Spacer(minLength: 4)
            Button { adim(1) } label: { GaleriIkon(simge: .ileri, boyut: 20, kalinlik: 1.5) }
                .buttonStyle(CamDugme())
                .accessibilityLabel("Sonraki eser")
        }
    }
}

private struct SimgeDonusu: ViewModifier {
    let aci: Double
    let opaklik: Double
    func body(content: Content) -> some View { content.rotationEffect(.degrees(aci)).opacity(opaklik) }
}

/// Çerçevenin yana kayması: translateX ve rotateY (perspective 900px)
private struct CerceveKaymasi: ViewModifier {
    let x: CGFloat
    let aci: Double
    let opaklik: Double
    func body(content: Content) -> some View {
        content.rotation3DEffect(.degrees(aci), axis: (x: 0, y: 1, z: 0), perspective: 0.45)
            .offset(x: x).opacity(opaklik)
    }
}

/// `.vgduvar`: Gece yeşil-gri (#293831), Gündüz kâğıt (#e7d5b7) duvar; ince dikey çizgiler, tepeden sıcak ışık, altta
/// zemine erime. Gündüz'de çapraz parıltı, Gece'de tepede daha dar ışık. Renk ışık geçişiyle birlikte 1,25 sn'de değişir.
struct OdaDuvari: View {
    let koyu: Bool
    let zemin: Color

    var body: some View {
        ZStack {
            Color(RGBA(css: koyu ? "#293831" : "#e7d5b7")!)
            Canvas { c, boyut in
                var x: CGFloat = 0
                while x < boyut.width {
                    c.fill(Path(CGRect(x: x, y: 0, width: 1, height: boyut.height)), with: .color(.black.opacity(0.027)))
                    x += 5
                }
            }
            LinearGradient(stops: [.init(color: .clear, location: 0.65), .init(color: zemin, location: 1)], startPoint: .top, endPoint: .bottom)
            GeometryReader { g in
                // radial-gradient(ellipse 55% 115% at 50% 0%, #ffdc9355, transparent 82%)
                EllipticalGradient(stops: [.init(color: Color(RGBA(css: "#ffdc9355")!), location: 0), .init(color: .clear, location: 0.82)],
                                   center: .center, startRadiusFraction: 0, endRadiusFraction: 0.5)
                    .frame(width: g.size.width * 1.1, height: g.size.height * 2.3)
                    .position(x: g.size.width / 2, y: 0)
                // Gündüz: linear-gradient(119deg, …) parıltı
                LinearGradient(stops: [.init(color: .clear, location: 0.18), .init(color: Color(RGBA(css: "#fffbe864")!), location: 0.36),
                                       .init(color: .clear, location: 0.52), .init(color: Color(RGBA(css: "#fffbe837")!), location: 0.59),
                                       .init(color: .clear, location: 0.7)],
                               startPoint: UnitPoint(x: 0.1, y: 0.25), endPoint: UnitPoint(x: 0.9, y: 0.75))
                    .opacity(koyu ? 0 : 1)
                // Gece: radial-gradient(ellipse at 50% 0%, #ffe3a746, transparent 62%)
                EllipticalGradient(stops: [.init(color: Color(RGBA(css: "#ffe3a746")!), location: 0), .init(color: .clear, location: 0.62)],
                                   center: .center, startRadiusFraction: 0, endRadiusFraction: 0.5)
                    .frame(width: g.size.width * 2, height: g.size.height * 2)
                    .position(x: g.size.width / 2, y: 0)
                    .opacity(koyu ? 1 : 0)
            }
        }
        .clipped()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// `.vghale`: tablonun üç renginden dört geniş hale (sol üst, sağ üst, sağ orta, sol orta). Renk yoksa çizilmez.
struct OdaHalesi: View {
    let renkler: [RGBA]?

    var body: some View {
        GeometryReader { g in
            if let r = renkler, r.count >= 3 {
                let w = g.size.width, h = g.size.height
                ZStack {
                    hale(r[0], 0x94, rx: 0.84, ry: 0.47, x: 0.04, y: 0.23, son: 0.85, w: w, h: h)
                    hale(r[1], 0x9a, rx: 0.78, ry: 0.45, x: 0.97, y: 0.13, son: 0.88, w: w, h: h)
                    hale(r[2], 0x62, rx: 0.81, ry: 0.45, x: 0.87, y: 0.54, son: 0.89, w: w, h: h)
                    hale(r[1], 0x43, rx: 0.80, ry: 0.35, x: 0, y: 0.64, son: 0.9, w: w, h: h)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func hale(_ c: RGBA, _ alfa: Int, rx: CGFloat, ry: CGFloat, x: CGFloat, y: CGFloat, son: CGFloat, w: CGFloat, h: CGFloat) -> some View {
        EllipticalGradient(stops: [.init(color: Color(RGBA(c.r, c.g, c.b, Double(alfa) / 255)), location: 0),
                                   .init(color: .clear, location: son)],
                           center: .center, startRadiusFraction: 0, endRadiusFraction: 0.5)
            .frame(width: 2 * rx * w, height: 2 * ry * h)
            .position(x: x * w, y: y * h)
    }
}

// MARK: Tam ekran

struct TamEkranAcilisi: Identifiable {
    let eser: Eser
    let kaynak: CGRect?
    var id: String { eser.anahtar }
}

/// `.vgyakin`: koyu zeminde tablo; dokunulan çerçeveden 630 ms'de büyür, kapanışta 480 ms'de aynı yere döner. Zemin 510 /
/// 440 ms, yazı ve kapat düğmesi 310 ms sonra 335 ms'de (dönüşte 175 ms) gelir. "Ayrıntılı incele" mevcut görüntüleyiciyi
/// açar.
struct TamEkranEser: View {
    let sanatci: String
    let eser: Eser
    let resim: GaleriResim
    let kaynak: CGRect?
    let kapat: () -> Void
    let incele: (Eser) -> Void
    @Environment(\.accessibilityReduceMotion) private var sistemHareketi
    @Environment(TemaDeposu.self) private var tema
    @State private var acik = false
    @State private var zemin = false
    @State private var metin = false
    @State private var donuyor = false

    private var sakin: Bool { HareketAzaltildi.mi(sistemHareketi, tema) }
    private let yazi = Color(RGBA(css: "#fff6e5")!)

    var body: some View {
        GeometryReader { g in
            let W = g.size.width, H = g.size.height
            let kisa = H < 650
            let oran = CGFloat(resim.oran(eser) ?? 0.75)
            let tw = min(W, H * (kisa ? 0.5 : 0.59) * oran), th = tw / oran
            let k = kaynak
            ZStack {
                RadialGradient(colors: [Color(RGBA(css: "#252320")!), Color(RGBA(css: "#0e0e0d")!)],
                               center: UnitPoint(x: 0.5, y: 0.44), startRadius: 0, endRadius: max(W, H) * 0.62)
                    .opacity(zemin ? 1 : 0)
                UzakGorsel(url: resim.url(eser, 1280), icerik: .fit, yedek: resim.yedek(eser))
                    .frame(width: tw, height: th)
                    .scaleEffect(acik || k == nil ? 1 : k!.width / tw)
                    .offset(x: acik || k == nil ? 0 : k!.midX - W / 2, y: acik || k == nil ? 0 : k!.midY - H / 2)
                    .opacity(k == nil && !acik ? 0 : 1)
                    .position(x: W / 2, y: H / 2)
                    .accessibilityLabel(eser.gorunenAd)
                VStack(spacing: 0) {
                    Text(sanatci.uppercased(with: Locale(identifier: "tr_TR"))).font(Yazi.sans(11, agirlik: 600, stil: .caption2)).tracking(2.2)
                        .foregroundStyle(Color(RGBA(css: "#dab67a")!))
                    Text([eser.gorunenAd, eser.tarih].filter { !$0.isEmpty }.joined(separator: " · "))
                        .font(Yazi.okuma(kisa ? 19 : 24)).foregroundStyle(yazi)
                        .multilineTextAlignment(.center)
                        .padding(.top, kisa ? 4 : 8).padding(.bottom, kisa ? 4 : 14)
                    Button { incele(eser) } label: {
                        HStack(spacing: 8) {
                            Text("Ayrıntılı incele").font(Yazi.sans(13, stil: .footnote))
                            Image(systemName: "plus.magnifyingglass").font(.system(size: 15))
                        }
                        .foregroundStyle(yazi)
                        .padding(.horizontal, 17).padding(.vertical, 10)
                        .overlay(Capsule().strokeBorder(Color.white.opacity(0.26), lineWidth: 1))
                        .frame(minHeight: 44).contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .frame(maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, H * (kisa ? 0.02 : 0.05))
                .opacity(metin ? 1 : 0).offset(y: metin ? 0 : 8)
                Button { geri() } label: {
                    GaleriIkon(simge: .kapat, boyut: 20, kalinlik: 1.5).foregroundStyle(yazi)
                        .frame(width: 44, height: 44)
                        .overlay(Circle().strokeBorder(Color.white.opacity(0.28), lineWidth: 1))
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Galeriye dön")
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding(.top, max(22, g.safeAreaInsets.top)).padding(.trailing, 20)
                .opacity(metin ? 1 : 0).offset(y: metin ? 0 : 8)
            }
            .ignoresSafeArea()
        }
        .ignoresSafeArea()
        .onAppear {
            if sakin { acik = true; zemin = true; metin = true; return }
            withAnimation(OdaEgrisi.tam(0.63)) { acik = true }
            withAnimation(.easeOut(duration: 0.51)) { zemin = true }
            withAnimation(.easeOut(duration: 0.335).delay(0.31)) { metin = true }
        }
        .accessibilityAction(.escape) { geri() }
    }

    private func geri() {
        guard !donuyor else { return }
        donuyor = true
        if sakin { kapat(); return }
        withAnimation(.easeOut(duration: 0.175)) { metin = false }
        withAnimation(.easeIn(duration: 0.44)) { zemin = false }
        withAnimation(OdaEgrisi.tam(0.48)) { acik = false }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(480))
            kapat()
        }
    }
}
