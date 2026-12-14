// Kaynak: Claude-Galeri 04-Konular (ClaudeAlbum.txt, folio.js `topicBook`, `select`, `turn`, `tiles`, `topicCard`,
// `decorateAlbum`, `unfold`, `illumination`; gestures.js `ink`, `arrive`, `revealCards`; folio.css, motifs.css,
// inner.css, cards.css). Sitede yok; uygulamaya özel (Z7e). Kurallar `NoraCekirdek/Galeri/KonuAlbumu.swift`'te.
//
// Galeri › Konular: altı başlığın kemerli kapakları (ortadaki tam boy, komşular %77), başlığın örnek sorusu, ayraç ve
// metinle altı başlık; sola sürükleyince ya da ortadaki kapağa dokununca başlığın konuları albüm sayfası olarak açılır.
// Sayfalar basılı kâğıt gibi açık renkte kalır (tasarımda koyu tema yok); üst şerit temanın zeminini alır.
import NoraCekirdek
import SwiftUI

struct KonuAlbumuGorunumu: View {
    let galeri: GaleriKatalogu
    let il: Ilerleme
    let eylem: GaleriEylemleri
    /// Galeri üstü; verilen kapanış bölümün kendi aramasını açar
    let ust: (@escaping () -> Void) -> GaleriUst
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketAz

    @State private var secili: Int
    /// Mantıksal durum: iç sayfa açık mı
    @State private var acik: Bool
    /// Sayfanın yeri (0 kapak, 1 iç sayfa); dokununca ve bırakınca yaylanır
    @State private var konum: Double
    /// Sürüklerken parmağa bağlı yer (nil değilse `konum`un yerine)
    @State private var surukleme: Double?
    @State private var yatay: Bool?
    /// Z7f: kapakların üstünde başlayan yana kaydırma başlıklar arasında gezer (albümü açmaz); parmağı izleyen kayma
    @State private var kapakSurukleme: Bool?
    @State private var kapakKaymasi: CGFloat = 0
    /// Kapak şeridinin sahnedeki yeri (sürüklemenin nerede başladığını ayırmak için)
    @State private var kapakAlani: CGRect = .zero
    /// Z11b: yana kaydırınca parmak kalktığında düğmeler dokunma saymaz (kaydırınca albüm ya da konu açılıyordu)
    @State private var dokunma = DokunmaSuzgeci()
    /// Hareket saatleri: kapakların ilk gelişi, başlık seçiminin çizimleri, iç sayfanın açılışı, kapağa dönüş
    @State private var giris: Saat?
    @State private var murekkep: Saat?
    @State private var ilkMurekkep = true
    @State private var acilis: Saat?
    @State private var donus: Saat?
    @State private var saatAcik = false
    @State private var saatJetonu = 0
    @State private var aramaAcik = false
    @State private var sorgu = ""
    @FocusState private var aramaOdak: Bool

    struct Saat {
        var bas = Date()
        var taban: Double = 0
        var ms: Double { taban + Date().timeIntervalSince(bas) * 1000 }
    }

    init(galeri: GaleriKatalogu, il: Ilerleme, grup: String, eylem: GaleriEylemleri,
         ust: @escaping (@escaping () -> Void) -> GaleriUst) {
        self.galeri = galeri
        self.il = il
        self.eylem = eylem
        self.ust = ust
        let s = KonuAlbumu.sira(grup)
        _secili = State(initialValue: s ?? 3)
        _acik = State(initialValue: s != nil)
        _konum = State(initialValue: s != nil ? 1 : 0)
    }

    // MARK: Renkler (basılı kâğıt)

    static let kagit = RGBA(css: "#fcf6e9")!
    static let icKagit = RGBA(css: "#fbf6ea")!
    static let yazi = RGBA(css: "#30281e")!
    static let neden = RGBA(css: "#65533e")!
    static let soru = RGBA(css: "#50402f")!
    static let baglanti = RGBA(css: "#854323")!
    static let etiket = RGBA(css: "#6c5b46")!
    static let etiketSecili = RGBA(css: "#8c4124")!
    static let etiketCizgi = RGBA(css: "#b18654")!
    static let kaydirRenk = RGBA(css: "#90562e")!
    static let cizgi = RGBA(css: "#ac7f48a8")!
    static let kapakKenar = RGBA(css: "#b39868")!
    static let resimZemin = RGBA(css: "#e6ddca")!
    static let kart = RGBA(css: "#fffaf0")!
    static let rehberRenk = RGBA(css: "#463a28")!
    static let digerRenk = RGBA(css: "#725a47")!
    /// `.front .s0…s5`: kapağın üstündeki kemer çiziminin rengi
    static let kemerRenkleri = ["52642d", "9a702d", "895928", "b25051", "882642", "564534"].map { RGBA(css: "#" + $0)! }
    /// `.front .s0{top:-5%}`, `.s4,.s5{top:-4%}`, ötekiler -10%
    static let kemerUst: [CGFloat] = [-0.05, -0.10, -0.10, -0.10, -0.04, -0.04]

    private static func renk(_ hex: String) -> RGBA { RGBA(css: "#" + hex) ?? RGBA(0.5, 0.5, 0.5, 1) }

    // MARK: Veri

    private var resim: GaleriResim { GaleriResim(galeri: galeri, il: il) }
    private var az: Bool { HareketAzaltildi.mi(sistemHareketAz, tema) }
    private var baslik: KonuAlbumu.Baslik { KonuAlbumu.basliklar[secili] }

    /// Başlıkların konuları (verideki sırayla)
    private var gruplar: [[GaleriKonusu]] {
        KonuAlbumu.basliklar.map { b in galeri.konular.filter { $0.tur == b.tur } }
    }

    private func ad(_ i: Int) -> String { GaleriKatalogu.turAdlari[GaleriKatalogu.turler.firstIndex(of: KonuAlbumu.basliklar[i].tur) ?? 0] }

    private func konu(_ id: String) -> GaleriKonusu? { galeri.konular.first { $0.id == id } }

    private func kapak(_ k: GaleriKonusu) -> Eser? { galeri.konuKapagi(galeri.konuEserleri(k)) }

    // MARK: Gövde

    var body: some View {
        let r = tema.renkler
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                ust { aramaDegistir() }
                    .padding(.horizontal, BenOlcu.yan)
                    .padding(.top, 12)
                if aramaAcik { aramaSatiri }
            }
            .background(Color(r.zemin))
            TimelineView(.animation(paused: !saatAcik || az)) { _ in
                if aramada {
                    aramaSonuclari
                } else {
                    GeometryReader { g in sahne(g.size) }
                }
            }
        }
        .onAppear {
            guard !az, !acik else { return }
            giris = Saat()
            murekkep = Saat()
            saatiCalistir(1900)
        }
    }

    private var aramada: Bool { aramaAcik && !sorgu.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    private var gorunenKonum: Double { az ? (acik ? 1 : 0) : (surukleme ?? konum) }

    @ViewBuilder private func sahne(_ boy: CGSize) -> some View {
        let p = gorunenKonum
        let w = boy.width
        ZStack(alignment: .topLeading) {
            kapakSayfasi(boy)
                .offset(x: -0.38 * w * p)
                .opacity(1 - 0.8 * p)
                .allowsHitTesting(!acik)
                .accessibilityHidden(acik)
            if p > 0 || acik {
                icSayfa(boy)
                    .offset(x: w * (1 - p))
                    .shadow(color: Color(RGBA(css: "#341b0c")!, p > 0 && p < 1 ? 0.094 : 0), radius: 10, x: -8)
                    .allowsHitTesting(acik)
                    .accessibilityHidden(!acik)
            }
        }
        .frame(width: boy.width, height: boy.height, alignment: .topLeading)
        .clipped()
        .coordinateSpace(name: Self.sahneAlani)
        .simultaneousGesture(surukle(w))
    }

    // MARK: Hareket

    /// Düğme eylemi yalnız gerçek dokunmada (yana kaydırmanın sonunda değil)
    private func dokun(_ f: () -> Void) {
        guard dokunma.gecerli() else { return }
        f()
    }

    private func saatiCalistir(_ ms: Double) {
        guard !az else { return }
        saatAcik = true
        saatJetonu += 1
        let j = saatJetonu
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: UInt64(ms * 1_000_000))
            if j == saatJetonu { saatAcik = false }
        }
    }

    /// `select(k)`: yeni başlık; eski hareketler iptal, yenileri baştan
    private func sec(_ k: Int) {
        guard k != secili else { return }
        withAnimation(az ? nil : .timingCurve(0.2, 0.65, 0.18, 1, duration: 0.64)) { secili = k }
        ilkMurekkep = false
        giris = nil
        if !az {
            murekkep = Saat()
            saatiCalistir(1900)
        }
    }

    /// `turn(target)`: kapak ile iç sayfa arası; kalan yolu `220 + mesafe × 340` ms'de
    private func cevir(_ hedef: Bool) {
        let p = surukleme ?? konum
        if hedef != acik {
            if hedef {
                acilis = az ? nil : Saat(taban: surukleme.map { $0 * KonuAlbumu.parmakSuresi } ?? 0)
                saatiCalistir(KonuAlbumu.acilisSuresi + 100)
            } else {
                acilis = nil
                donus = az ? nil : Saat()
                saatiCalistir(700)
            }
        }
        acik = hedef
        let egri: Animation? = az ? nil : .timingCurve(0.2, 0.68, 0.22, 1,
                                                       duration: KonuAlbumu.cevirmeSuresi((hedef ? 1 : 0) - p))
        withAnimation(egri) {
            surukleme = nil
            konum = hedef ? 1 : 0
        }
    }

    static let sahneAlani = "konuAlbumuSahnesi"

    /// Yatay sürükleme: kapakların üstünde başlarsa başlıklar arasında gezer (sola sonraki, sağa önceki); başka yerde
    /// kapaktan sola sürükleme albümü açar, içeriden sağa sürükleme kapağa döner. Dikey hareket kaydırmaya kalır.
    private func surukle(_ w: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 7, coordinateSpace: .named(Self.sahneAlani))
            .onChanged { v in
                let dx = -Double(v.translation.width), dy = -Double(v.translation.height)
                if yatay == nil {
                    guard let y = KonuAlbumu.yonu(dx: dx, dy: dy) else { return }
                    yatay = y
                    kapakSurukleme = y && !acik && kapakAlani.contains(v.startLocation)
                }
                guard yatay == true else { return }
                dokunma.kaydiriyor()
                var t = Transaction()
                t.disablesAnimations = true
                if kapakSurukleme == true {
                    guard !az else { return }
                    withTransaction(t) {
                        kapakKaymasi = CGFloat(KonuAlbumu.kapakKaymasi(fark: Double(v.translation.width), genislik: Double(w)))
                    }
                    return
                }
                withTransaction(t) { surukleme = KonuAlbumu.ilerleme(acik: acik, fark: dx, genislik: Double(w)) }
            }
            .onEnded { v in
                defer {
                    yatay = nil
                    kapakSurukleme = nil
                }
                guard yatay == true else { return }
                dokunma.bitti()
                if kapakSurukleme == true {
                    let adim = KonuAlbumu.kapakAdimi(fark: Double(v.translation.width),
                                                     tahmini: Double(v.predictedEndTranslation.width), genislik: Double(w))
                    withAnimation(az ? nil : .timingCurve(0.2, 0.65, 0.18, 1, duration: 0.42)) { kapakKaymasi = 0 }
                    if adim != 0 { sec(KonuAlbumu.sonraki(secili, adim: adim)) }
                    return
                }
                guard let p = surukleme else { return }
                cevir(KonuAlbumu.acilsinMi(acik: acik, ilerleme: p))
            }
    }

    /// `arrive(el, gecikme, mesafe, süre)`: yukarı süzülerek belirme
    private func gelis(_ s: Saat?, _ gecikme: Double, _ mesafe: CGFloat = 8, _ sure: Double = 420) -> (opaklik: Double, kayma: CGFloat) {
        guard let s, !az else { return (1, 0) }
        let t = KonuAlbumu.asama(s.ms, gecikme: gecikme, sure: sure)
        return (t, mesafe * CGFloat(1 - t))
    }

    // MARK: Kapak sayfası

    private func kapakSayfasi(_ boy: CGSize) -> some View {
        let w = boy.width
        let ekran = UIScreen.main.bounds.height
        let kisa = ekran <= 750
        // Z11c: kapak sayfanın kendi yüksekliğinden; altındaki yazılar ve kaydırma ipucu ekrana sığar
        let kapakBoyu = CGFloat(KonuAlbumu.kapakBoyu(sayfa: Double(boy.height), kisa: kisa))
        let l = gruplar
        let b = baslik
        let ornek = konu(b.ornek)
        let m = murekkep
        let ilk = ilkMurekkep
        return ZStack(alignment: .top) {
            kapakZemini(boy)
            ScrollView {
                VStack(spacing: 0) {
                    let nd = gelis(ilk ? m : nil, 40)
                    Text(KonuAlbumu.neden)
                        .font(Yazi.okuma(kisa ? 16 : 17))
                        .tracking(-0.2)
                        .foregroundStyle(Color(Self.neden))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 22)
                        .padding(.top, 1)
                        .opacity(nd.opaklik).offset(y: nd.kayma)
                    kapaklar(w, kapakBoyu, l)
                        .padding(.top, kisa ? 12 : 21)
                    baslikDugmesi(l, kisa: kisa, w: w)
                    if let ornek {
                        let o = gelis(m, ilk ? 375 : 160, 6)
                        VStack(spacing: 0) {
                            Text(KonuAlbumu.soru(b))
                                .font(Yazi.okuma(kisa ? 16 : 18))
                                .foregroundStyle(Color(Self.soru))
                                .multilineTextAlignment(.center)
                            Button { dokun { eylem.git(.konu(ornek.id)) } } label: {
                                HStack(spacing: 9) {
                                    Text(KonuAlbumu.incele(ornek.baglar.count)).font(Yazi.okuma(17, italik: true))
                                    AlbumOku().stroke(style: StrokeStyle(lineWidth: 1.15, lineCap: .round, lineJoin: .round))
                                        .frame(width: 23, height: 15)
                                }
                                .foregroundStyle(Color(Self.baglanti))
                                .frame(minHeight: 35)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 12)
                        .padding(.top, kisa ? 4 : 8)
                        .opacity(o.opaklik).offset(y: o.kayma)
                        .id("ornek-\(secili)")
                    }
                    ayrac(m, w: w)
                    etiketler(ilk ? m : nil)
                        .padding(.top, kisa ? 2 : 4)
                    Spacer(minLength: 0)
                    kaydirIpucu(l[secili].count, m, ilk: ilk)
                }
                .frame(minHeight: boy.height)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    /// Kâğıt, başlığın halesi, alt kenar ve köşe çizimleri, kapağın üstündeki kemer çizimi (`illumination`, `.filigree`)
    private func kapakZemini(_ boy: CGSize) -> some View {
        let k = secili
        let b = baslik
        let renk = Self.renk(b.murekkep)
        let z = az ? nil : murekkep?.ms
        let ilk = ilkMurekkep
        let kemerSvg = KonuMotifleri.kemer[k]
        return ZStack(alignment: .top) {
            Color(Self.kagit)
            ZStack {
                Hale(lekeler: Self.hale(b))
                    .opacity(1)
                    .id("hale-\(k)")
                    .transition(.opacity)
            }
            .animation(az ? nil : .easeInOut(duration: 0.68), value: k)
            // Köşe: kemer deseni sağ üstte çok soluk
            MotifCizimi(svg: kemerSvg, renk: Color(renk))
                .frame(width: boy.width)
                .offset(y: -0.10 * boy.width * 190 / 390)
                .opacity(0.08)
                .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .clear, location: 0.52),
                                             .init(color: .black, location: 1)], startPoint: .leading, endPoint: .trailing))
                .id("kose-\(k)")
            // `.front .filigree`: kapakların üstünde, başlığın renginde
            ZStack {
                MotifCizimi(svg: kemerSvg, renk: Color(Self.kemerRenkleri[k]), zaman: z,
                            hareket: KonuMurekkebi.kemer(k, ilk: ilk, grupSayisi: (MotifYollari.cizim(kemerSvg)?.gruplar.count ?? 0)))
                    .frame(width: boy.width)
                    .offset(y: Self.kemerUst[k] * boy.height)
                    .opacity(0.46)
                    .mask(LinearGradient(stops: [.init(color: .black, location: 0.3), .init(color: .clear, location: 0.86)],
                                         startPoint: .top, endPoint: .bottom))
                    .id("kemer-\(k)")
                    .transition(.opacity)
            }
            .animation(az ? nil : .easeInOut(duration: 0.6), value: k)
            .frame(maxHeight: .infinity, alignment: .top)
            // `.illumination .lower`: alt kenar
            MotifCizimi(svg: KonuMotifleri.alt[k], renk: Color(renk), zaman: z, hareket: KonuMurekkebi.alt(k, ilk: ilk))
                .frame(width: boy.width)
                .opacity(0.47)
                .mask(altMaskesi)
                .padding(.bottom, k == 3 ? 10 : 0)
                .frame(maxHeight: .infinity, alignment: .bottom)
                .id("alt-\(k)")
        }
        .ignoresSafeArea(edges: .bottom)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// `.illumination .lower` maskesi: iki yanda koyu, ortada açık; altta yine belirgin
    private var altMaskesi: some View {
        ZStack {
            LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black.opacity(0.73), location: 0.12),
                                   .init(color: .clear, location: 0.21), .init(color: .clear, location: 0.79),
                                   .init(color: .black.opacity(0.73), location: 0.88), .init(color: .black, location: 1)],
                           startPoint: .leading, endPoint: .trailing)
            LinearGradient(stops: [.init(color: .clear, location: 0.69), .init(color: .black.opacity(0.6), location: 0.9)],
                           startPoint: .top, endPoint: .bottom)
        }
    }

    /// `.aura:before`: beş leke (bal ortada, deniz solda ve sağ altta, gül sağda ve sol altta), %51
    static func hale(_ b: KonuAlbumu.Baslik) -> [Hale.Leke] {
        let d = renk(b.deniz), h = renk(b.bal), g = renk(b.gul), o = 0.51
        return [
            .init(renk: h, opaklik: o, rx: 0.61, ry: 0.36, x: 0.52, y: 0.33, son: 0.80),
            .init(renk: d, opaklik: o, rx: 0.76, ry: 0.41, x: 0.01, y: 0.23, son: 0.78),
            .init(renk: g, opaklik: o, rx: 0.68, ry: 0.40, x: 1.02, y: 0.43, son: 0.80),
            .init(renk: g, opaklik: o, rx: 0.61, ry: 0.30, x: -0.07, y: 0.98, son: 0.81),
            .init(renk: d, opaklik: o, rx: 0.62, ry: 0.31, x: 1.02, y: 0.88, son: 0.85),
        ]
    }

    /// `.ribbons`: kemerli kapaklar; yalnız ortadaki ve iki komşusu görünür
    private func kapaklar(_ w: CGFloat, _ boy: CGFloat, _ l: [[GaleriKonusu]]) -> some View {
        let en = w * 0.56
        let surukle = az ? 0 : -CGFloat(surukleme ?? 0) * 10
        return ZStack {
            ForEach(0..<KonuAlbumu.basliklar.count, id: \.self) { i in
                let d = KonuAlbumu.kapak(i, secili: secili)
                let gg = gelis(giris, i == secili ? 0 : 145, 16, 640)
                kemerKapak(i, secili: d.fark == 0)
                    .frame(width: en, height: boy)
                    .scaleEffect(d.olcek)
                    .offset(x: CGFloat(d.kayma) * en, y: gg.kayma)
                    .opacity(d.gorunur ? gg.opaklik : 0)
                    .zIndex(Double(3 - abs(d.fark)))
                    .allowsHitTesting(d.gorunur)
                    .accessibilityHidden(!d.gorunur)
            }
        }
        .frame(width: w, height: boy)
        .offset(x: surukle + kapakKaymasi)
        .animation(az ? nil : .timingCurve(0.2, 0.65, 0.18, 1, duration: 0.64), value: secili)
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(Self.sahneAlani)) } action: { kapakAlani = $0 }
    }

    private func kemerKapak(_ i: Int, secili s: Bool) -> some View {
        let b = KonuAlbumu.basliklar[i]
        let e = konu(b.ornek).flatMap(kapak)
        let n = gruplar[i].count
        return Button { dokun { s ? cevir(true) : sec(i) } } label: {
            ZStack {
                Color(Self.resimZemin)
                if let e {
                    UzakGorsel(url: resim.url(e, 800), yedek: resim.yedek(e), odak: b.kirpim)
                }
                Color.black.opacity(s ? 0 : 0.12)
            }
            .saturation(s ? 1 : 0.7)
            .clipShape(Kemer())
            .overlay(Kemer().inset(by: 4).stroke(Color(RGBA(css: "#ffefca91")!), lineWidth: 1).opacity(s ? 1 : 0))
            .padding(5)
            .background(Color(RGBA(css: "#fdf7e9")!), in: Kemer())
            .overlay(Kemer().stroke(Color(Self.kapakKenar), lineWidth: 1))
            .shadow(color: Color(RGBA(css: "#513109")!, 0.35), radius: 9, y: 10)
            .contentShape(Kemer())
        }
        .buttonStyle(KapakBasma(az: az))
        .accessibilityLabel(s ? "\(ad(i)) başlığındaki \(n) konuyu aç" : ad(i))
        .accessibilityAddTraits(s ? .isSelected : [])
    }

    /// `.captionOpen`: başlığın adı (italik Bodoni); dokununca konular açılır
    private func baslikDugmesi(_ l: [[GaleriKonusu]], kisa: Bool, w: CGFloat) -> some View {
        let g = gelis(donus ?? murekkep, donus != nil ? 135 : (ilkMurekkep ? 265 : 80), donus != nil ? 5 : 8)
        return Button { dokun { cevir(true) } } label: {
            Text(ad(secili))
                .font(Yazi.serif(kisa ? 30 : min(44, max(32, w * 0.1)), italik: true, stil: .title1))
                .tracking(-1.35)
                .foregroundStyle(Color(Self.yazi))
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 10)
                .padding(.top, kisa ? 12 : 18)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .opacity(g.opaklik).offset(y: g.kayma)
        .accessibilityLabel("\(ad(secili)) başlığındaki \(l[secili].count) konuyu aç")
    }

    /// `.line` ve ayraç (`.jewel`): çizgiler ortadan açılır, ayraç dönerek gelir
    private func ayrac(_ m: Saat?, w: CGFloat) -> some View {
        let k = secili
        let z = az ? nil : m?.ms
        let cizgi = z.map { KonuAlbumu.asama($0, gecikme: 170, sure: 620) } ?? 1
        let muhur = z.map { KonuAlbumu.asama($0, gecikme: 250, sure: k == 5 ? 940 : 650) } ?? 1
        let geri = (az ? nil : donus?.ms).map { KonuAlbumu.asama($0, gecikme: 140, sure: 410) } ?? 1
        let olcek = (0.68 + 0.32 * muhur) * (0.6 + 0.4 * geri)
        return AyracCizgisi(renk: Self.cizgi) {
            MotifCizimi(svg: KonuMotifleri.ayrac[k], renk: Color(Self.renk(KonuAlbumu.basliklar[k].murekkep)), kalinlik: 1.6)
                .frame(width: 34, height: 25)
                .opacity(muhur)
                .rotationEffect(.degrees((k == 5 ? 180 : -12) * (1 - muhur)))
                .scaleEffect(olcek)
        }
        .frame(width: w * 0.66, height: 25)
        .mask(Rectangle().scaleEffect(x: max(0.02, cizgi), y: 1))
    }

    /// `.labels`: altı başlık metinle; seçili italik, altı çizili
    private func etiketler(_ ilk: Saat?) -> some View {
        OrtaliAkis(yatay: 19, dikey: 0) {
            ForEach(0..<KonuAlbumu.basliklar.count, id: \.self) { i in
                let s = i == secili
                let g = gelis(ilk, 290 + Double(i) * 50)
                Button { dokun { s ? cevir(true) : sec(i) } } label: {
                    Text(ad(i))
                        .font(Yazi.okuma(18, italik: s))
                        .foregroundStyle(Color(s ? Self.etiketSecili : Self.etiket))
                        .padding(.vertical, 4)
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(Color(Self.etiketCizgi)).frame(height: 1).opacity(s ? 1 : 0)
                        }
                        .frame(height: 37)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .opacity(g.opaklik).offset(y: g.kayma)
                .accessibilityAddTraits(s ? .isSelected : [])
                .accessibilityHint(s ? "Konuları açar" : "Başlığı seçer")
            }
        }
        .frame(maxWidth: 370)
        .padding(.horizontal, 16)
    }

    /// `.swipe`: "← N konuyu görmek için sola kaydır"; ok bir kez sola yoklar
    private func kaydirIpucu(_ n: Int, _ m: Saat?, ilk: Bool) -> some View {
        let g = gelis(ilk ? m : nil, 560)
        let t = (az ? nil : m?.ms).map { KonuAlbumu.asama($0, gecikme: ilk ? 800 : 510, sure: 750) } ?? 1
        let yokla = -9 * (t < 0.5 ? t * 2 : (1 - t) * 2)
        return Button { dokun { cevir(true) } } label: {
            HStack(spacing: 10) {
                AlbumOku().stroke(style: StrokeStyle(lineWidth: 1.15, lineCap: .round, lineJoin: .round))
                    .frame(width: 30, height: 19)
                    .scaleEffect(x: -1)
                    .offset(x: yokla)
                Text(KonuAlbumu.kaydir(n)).font(Yazi.okuma(16, italik: true))
            }
            .foregroundStyle(Color(Self.kaydirRenk))
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .opacity(g.opaklik).offset(y: g.kayma)
    }

    // MARK: İç sayfa (albüm)

    /// Açılışın zamanı (ms): sürüklerken parmağa bağlı, sonra saatle; nil son durum
    private var acilisZamani: Double? {
        guard !az else { return nil }
        if !acik, let s = surukleme { return s * KonuAlbumu.parmakSuresi }
        if let a = acilis { return a.ms < KonuAlbumu.acilisSuresi + 60 ? a.ms : nil }
        return acik ? nil : 0
    }

    private func icSayfa(_ boy: CGSize) -> some View {
        let b = baslik
        let accent = Self.renk(b.murekkep)
        let ids = gruplar[secili].map(\.id)
        let sira = KonuAlbumu.siralama(ids, ornek: b.ornek, aramada: false)
        let konular = sira.compactMap { konu($0) }
        let z = acilisZamani
        return ZStack(alignment: .top) {
            Color(Self.icKagit)
            Hale(lekeler: [
                .init(renk: Self.renk(b.deniz), opaklik: 0.27, rx: 0.70, ry: 0.64, x: 0, y: 0.47),
                .init(renk: Self.renk(b.gul), opaklik: 0.26, rx: 0.78, ry: 0.58, x: 1, y: 0.80),
            ])
            .ignoresSafeArea(edges: .bottom)
            ScrollView {
                VStack(spacing: 0) {
                    albumBasi(b, accent: accent, adet: konular.count, z: z, w: boy.width)
                    izgara(konular, aramada: false, accent: accent, bal: Self.renk(b.bal), z: z)
                        .padding(.top, 1)
                }
                .background(alignment: .top) {
                    // `.footprint`: kemer deseni sayfanın başında çok soluk
                    MotifCizimi(svg: KonuMotifleri.kemer[secili], renk: Color(accent))
                        .frame(width: boy.width)
                        .opacity(0.14)
                        .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black.opacity(0.53), location: 0.33),
                                                     .init(color: .clear, location: 0.83)], startPoint: .top, endPoint: .bottom))
                }
            }
            .scrollIndicators(.hidden)
            .id("album-\(secili)")
        }
        .frame(width: boy.width, height: boy.height)
    }

    private func albumBasi(_ b: KonuAlbumu.Baslik, accent: RGBA, adet: Int, z: Double?, w: CGFloat) -> some View {
        let k = secili
        let a: (Double, Double) -> Double = { g, s in z.map { KonuAlbumu.asama($0, gecikme: g, sure: s) } ?? 1 }
        let boya = a(0, 930)
        let baslikT = a(65, 580)
        let imza = a(170, 620)
        let muhur = a(170, 560)
        let rehber = a(290, 370)
        let navRenk = GaleriRenk.karis(accent, RGBA(css: "#201702")!, 0.78)
        let baslikRenk = GaleriRenk.karis(accent, RGBA(css: "#21170c")!, 0.6)
        return VStack(spacing: 0) {
            HStack {
                Button { dokun { cevir(false) } } label: {
                    Text("‹   Tüm başlıklar")
                        .font(Yazi.okuma(17, italik: true))
                        .padding(.vertical, 10)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Tüm başlıklar")
                Spacer()
                Text("\(adet) konu").font(Yazi.sans(13, stil: .footnote))
            }
            .foregroundStyle(Color(navRenk))
            .padding(.horizontal, 22)
            .padding(.top, 3)
            Text(ad(k))
                .font(Yazi.serif(min(43, max(31, w * 0.094)), italik: true, stil: .title1))
                .tracking(-1.35)
                .foregroundStyle(Color(baslikRenk))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 22)
                .padding(.top, 2)
                .mask(alignment: .top) {
                    GeometryReader { g in Rectangle().frame(height: g.size.height * (0.05 + 0.95 * baslikT)) }
                }
                .opacity(baslikT)
                .offset(y: 10 * (1 - baslikT))
                .accessibilityAddTraits(.isHeader)
            AyracCizgisi(renk: accent) {
                MotifCizimi(svg: KonuMotifleri.ayrac[k], renk: Color(accent), kalinlik: 1.6)
                    .frame(width: 32, height: 25)
                    .opacity(muhur)
                    .rotationEffect(.degrees((k == 5 ? 180 : -14) * (1 - muhur)))
                    .scaleEffect(0.4 + 0.6 * muhur)
            }
            .frame(width: w * 0.51, height: 25)
            .mask(Rectangle().scaleEffect(x: max(0.02, imza), y: 1))
            .padding(.vertical, 3)
            Text(KonuAlbumu.rehber)
                .font(Yazi.okuma(16))
                .foregroundStyle(Color(Self.rehberRenk))
                .multilineTextAlignment(.center)
                .frame(width: w * 0.76)
                .padding(.top, 4)
                .opacity(rehber)
                .offset(y: 5 * (1 - rehber))
        }
        .padding(.bottom, 16)
        .background {
            ZStack(alignment: .bottom) {
                Hale(lekeler: [
                    .init(renk: RGBA(css: "#fff9ee")!, opaklik: 0.79, rx: 0.68, ry: 0.75, x: 0.46, y: 0.43),
                    .init(renk: Self.renk(b.deniz), opaklik: 0.55, rx: 0.60, ry: 0.90, x: 0, y: 0.68),
                    .init(renk: Self.renk(b.gul), opaklik: 0.44, rx: 0.75, ry: 0.95, x: 1, y: 0.64),
                    .init(renk: Self.renk(b.bal), opaklik: 0.29, rx: 0.84, ry: 0.70, x: 0.5, y: 0),
                ])
                .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.34),
                                             .init(color: .black, location: 0.76), .init(color: .clear, location: 1)],
                                     startPoint: .top, endPoint: .bottom))
                .scaleEffect(0.7 + 0.3 * boya)
                .opacity(boya)
                // `.engraving`: başlığın alt kenar çizimi, iki yanda
                MotifCizimi(svg: KonuMotifleri.alt[k], renk: Color(accent), zaman: z, hareket: KonuMurekkebi.oyma(k))
                    .frame(width: w)
                    .offset(y: w * 190 / 390 * 0.12)
                    .opacity(0.53)
                    .mask(LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black.opacity(0.73), location: 0.15),
                                                 .init(color: .clear, location: 0.30), .init(color: .clear, location: 0.70),
                                                 .init(color: .black.opacity(0.73), location: 0.85), .init(color: .black, location: 1)],
                                         startPoint: .leading, endPoint: .trailing))
            }
            .clipped()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    /// `.tiles`: ilk kart tam genişlikte, kalanlar iki sütunda; son satırda tek kalan genişler
    private func izgara(_ konular: [GaleriKonusu], aramada: Bool, accent: RGBA, bal: RGBA, z: Double?) -> some View {
        let satirlar = KonuAlbumu.satirlar(adet: konular.count, aramada: aramada)
        return LazyVStack(spacing: 18) {
            ForEach(satirlar, id: \.self) { satir in
                HStack(alignment: .top, spacing: 14) {
                    ForEach(satir, id: \.self) { i in
                        let genis = satir.count == 1 && KonuAlbumu.genisMi(i, adet: konular.count, aramada: aramada)
                        konuKarti(konular[i], sira: i, genis: genis, accent: accent, bal: bal, z: z, aramada: aramada)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 29)
    }

    private func konuKarti(_ k: GaleriKonusu, sira i: Int, genis: Bool, accent: RGBA, bal: RGBA, z: Double?,
                           aramada: Bool) -> some View {
        let e = kapak(k)
        let parca = KonuAlbumu.adParcalari(k.ad)
        let kucuk = GaleriRenk.karis(accent, RGBA(css: "#201702")!, 0.78)
        let zemin = GaleriRenk.karis(Self.kart, bal, 0.92)
        // `unfold`: ilk kart ortadan iki yana açılır, sonrakiler 65 ms arayla
        let ilkKart = i == 0 && !aramada
        let acilT = z.map { KonuAlbumu.asama($0, gecikme: 190, sure: 680) } ?? 1
        let yaziT = z.map { KonuAlbumu.asama($0, gecikme: 535, sure: 440) } ?? 1
        let kartT = (z != nil && i <= 6 && !ilkKart) ? KonuAlbumu.asama(z!, gecikme: 375 + Double(i) * 65, sure: 450) : 1
        return Button { dokun { eylem.git(.konu(k.id)) } } label: {
            VStack(alignment: .leading, spacing: 0) {
                Color(Self.resimZemin)
                    .aspectRatio(genis ? KonuAlbumu.panoramaOrani(k.id) : 1.03, contentMode: .fit)
                    .overlay {
                        if let e {
                            UzakGorsel(url: resim.url(e, genis ? 800 : 500), yedek: resim.yedek(e),
                                       odak: KonuAlbumu.odak(k.id, genis: genis))
                        }
                    }
                    .clipped()
                    .overlay(Rectangle().strokeBorder(Color(RGBA(css: "#ffebba6b")!), lineWidth: 1).padding(5))
                Group {
                    if genis {
                        HStack(alignment: .center, spacing: 8) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(parca.ad)
                                    .font(Yazi.serif(24, italik: true, stil: .title2))
                                    .tracking(-0.9)
                                    .foregroundStyle(Color(GaleriRenk.karis(accent, RGBA(css: "#21170c")!, 0.6)))
                                if let d = parca.diger { Text(d).font(Yazi.okuma(15, italik: true)).foregroundStyle(Color(Self.digerRenk)) }
                            }
                            Spacer(minLength: 8)
                            esers(k, kucuk)
                        }
                        .padding(.horizontal, 15)
                        .padding(.vertical, 13)
                    } else {
                        VStack(alignment: .leading, spacing: 9) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(parca.ad)
                                    .font(Yazi.okuma(20))
                                    .tracking(-0.4)
                                    .foregroundStyle(Color(Self.yazi))
                                    .fixedSize(horizontal: false, vertical: true)
                                if let d = parca.diger { Text(d).font(Yazi.okuma(15, italik: true)).foregroundStyle(Color(Self.digerRenk)) }
                            }
                            Spacer(minLength: 0)
                            esers(k, kucuk)
                        }
                        .padding(EdgeInsets(top: 12, leading: 12, bottom: 10, trailing: 12))
                        .frame(maxHeight: .infinity, alignment: .top)
                    }
                }
                .opacity(ilkKart ? yaziT : 1)
                .offset(y: ilkKart ? 9 * (1 - yaziT) : 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(Color(zemin))
            .shadow(color: Color(RGBA(css: "#56422a")!, 0.075), radius: 1, y: 1)
            .shadow(color: Color(RGBA(css: "#5d4011")!, 0.075), radius: 8, y: 5)
            .contentShape(Rectangle())
        }
        .buttonStyle(KartBasma(az: az))
        .mask {
            Rectangle().scaleEffect(x: ilkKart ? max(0.02, 0.02 + 0.98 * acilT) : 1, y: 1)
        }
        .opacity(ilkKart ? acilT : kartT)
        .offset(x: CGFloat(i % 2 == 1 ? -5 : 5) * CGFloat(1 - kartT), y: 16 * CGFloat(1 - kartT))
        .modifier(GorununceBelir(etkin: !az && i > 6))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(k.ad), \(k.baglar.count) eser")
        .accessibilityAddTraits(.isButton)
    }

    private func esers(_ k: GaleriKonusu, _ renk: RGBA) -> some View {
        HStack(spacing: 8) {
            Text("\(k.baglar.count) eser").font(Yazi.sans(13, stil: .footnote)).lineLimit(1)
            Spacer(minLength: 0)
            AlbumOku().stroke(style: StrokeStyle(lineWidth: 1.15, lineCap: .round, lineJoin: .round))
                .frame(width: 23, height: 14)
        }
        .foregroundStyle(Color(renk))
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Arama

    private func aramaDegistir() {
        if aramaAcik {
            aramaAcik = false
            sorgu = ""
            aramaOdak = false
        } else {
            aramaAcik = true
            aramaOdak = true
        }
    }

    /// `.tools input`: alt çizgili arama alanı
    private var aramaSatiri: some View {
        let r = tema.renkler
        return HStack(spacing: 8) {
            TextField("Konu ara", text: $sorgu)
                .font(Yazi.sans(16))
                .foregroundStyle(Color(r.murekkep))
                .focused($aramaOdak)
                .submitLabel(.search)
                .autocorrectionDisabled()
            if !sorgu.isEmpty {
                Button { sorgu = "" } label: {
                    GaleriIkon(simge: .kapat, boyut: 16, kalinlik: 1.6).foregroundStyle(Color(r.murekkep2))
                        .frame(width: 36, height: 36).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Aramayı temizle")
            }
        }
        .padding(.vertical, 4)
        .overlay(alignment: .bottom) { Rectangle().fill(Color(r.vurgu, 0.23)).frame(height: 1) }
        .frame(minHeight: 48)
        .padding(.horizontal, 23)
    }

    /// `topicBook(root, query)`: 371 konunun hepsinde; her başlık kendi adı ve sayısıyla, kartlar iki sütunda
    private var aramaSonuclari: some View {
        let l = gruplar
        let sonuc: [(Int, [GaleriKonusu])] = l.indices.compactMap { i in
            let baslikAdi = ad(i)
            let x = l[i].filter { KonuAlbumu.eslesir(baslik: baslikAdi, konu: $0.ad, sorgu) }
            return x.isEmpty ? nil : (i, x)
        }
        let ink = RGBA(css: "#84512e")!
        return ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                if sonuc.isEmpty {
                    Text("Sonuç bulunamadı.")
                        .font(Yazi.okuma(17))
                        .foregroundStyle(Color(Self.neden))
                        .padding(22)
                }
                ForEach(sonuc, id: \.0) { x in
                    HStack(alignment: .firstTextBaseline) {
                        Text(ad(x.0)).font(Yazi.serif(34, italik: true, stil: .title1)).foregroundStyle(Color(Self.yazi))
                            .accessibilityAddTraits(.isHeader)
                        Spacer()
                        Text("\(x.1.count) konu").font(Yazi.sans(13, stil: .footnote)).foregroundStyle(Color(ink))
                    }
                    .padding(EdgeInsets(top: 4, leading: 22, bottom: 19, trailing: 22))
                    izgara(x.1, aramada: true, accent: ink, bal: Self.renk(KonuAlbumu.basliklar[x.0].bal), z: nil)
                }
            }
            .padding(.top, 5)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.immediately)
        .background(Color(Self.icKagit).ignoresSafeArea(edges: .bottom))
    }
}

/// `border-radius: 50% 50% 1px 1px / 41% 41% 1px 1px`: üstü yarım elips kemer
struct Kemer: InsettableShape {
    var iceri: CGFloat = 0

    func path(in r: CGRect) -> Path {
        let r = r.insetBy(dx: iceri, dy: iceri)
        let rx = r.width / 2, ry = r.height * 0.41
        let k: CGFloat = 0.5523
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.minY + ry))
        p.addCurve(to: CGPoint(x: r.midX, y: r.minY),
                   control1: CGPoint(x: r.minX, y: r.minY + ry * (1 - k)),
                   control2: CGPoint(x: r.midX - rx * k, y: r.minY))
        p.addCurve(to: CGPoint(x: r.maxX, y: r.minY + ry),
                   control1: CGPoint(x: r.midX + rx * k, y: r.minY),
                   control2: CGPoint(x: r.maxX, y: r.minY + ry * (1 - k)))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        p.closeSubpath()
        return p
    }

    func inset(by amount: CGFloat) -> Kemer { Kemer(iceri: iceri + amount) }
}

/// `.ribbon:active{translate:0 2px}`
private struct KapakBasma: ButtonStyle {
    let az: Bool
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.offset(y: configuration.isPressed && !az ? 2 : 0)
    }
}

/// `.tiles .print:active{transform:translateY(2px)}`, resim %2,5 büyür
private struct KartBasma: ButtonStyle {
    let az: Bool
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .offset(y: configuration.isPressed && !az ? 2 : 0)
            .animation(az ? nil : .easeOut(duration: 0.25), value: configuration.isPressed)
    }
}

/// `revealCards` gözlemcisi: aşağı kaydırınca yeni görünen kart bir kez süzülerek gelir
private struct GorununceBelir: ViewModifier {
    let etkin: Bool
    @State private var gorundu = false

    func body(content: Content) -> some View {
        content
            .opacity(!etkin || gorundu ? 1 : 0)
            .offset(y: !etkin || gorundu ? 0 : 9)
            .onAppear {
                guard etkin, !gorundu else { return }
                withAnimation(.timingCurve(0.23, 0.66, 0.23, 1, duration: 0.35)) { gorundu = true }
            }
    }
}
