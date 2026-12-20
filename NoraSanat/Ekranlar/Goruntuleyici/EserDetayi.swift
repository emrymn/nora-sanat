// Kaynak: Atlas-Sanatci-Guncel paketi, 03-Eser (Claude.txt; Eser.html `#detail`, Eser.css, Eser.js `view`, `toggleZoom`,
// `magnify`, `gestures`, `inspect`, `travel`; Eser.jpg açık ve koyu; Inceleme.jpg ve Inceleme.mp4 son revizyon). Sitede yok;
// Z5d. Sanatçı galerisinde çerçeveye ya da küçük görsele tek dokunuşla açılır: aradaki siyah önizleme ve "Ayrıntılı
// incele" kalktı. Veri görüntüleyicininki (`GoruntuleyiciBaglami`: yüksek çözünürlüklü görsel, eser notu, ayrıntılar,
// hikâye, konu; `DinleEkrani` gerçek ses; koleksiyon ve hatalı görsel bildirimi `IlerlemeKoprusu` üzerinden).
// Prototipteki Piero verisi ve esere özel kadraj ayarları alınmadı. Saf kurallar: NoraCekirdek `EserDetayKurallari`.
import NoraCekirdek
import SwiftUI

/// Eser.css renkleri: Gündüz `main`, Gece `main.dark`
struct EserDetayRenkleri {
    let zemin: Color
    let murekkep: Color
    let altin: Color
    let soluk: Color
    let cizgi: Color
    /// `color-mix(in srgb, var(--ink) 84%, var(--muted))`
    let metin: Color

    init(koyu: Bool) {
        let z = koyu ? "#161413" : "#f8efe0", m = koyu ? "#fcf2df" : "#34221d"
        let a = koyu ? "#e4bc80" : "#895225", s = koyu ? "#c3b6a6" : "#695444"
        zemin = Color(RGBA(css: z)!)
        murekkep = Color(RGBA(css: m)!)
        altin = Color(RGBA(css: a)!)
        soluk = Color(RGBA(css: s)!)
        cizgi = Color(RGBA(css: koyu ? "#ffdcaa35" : "#845a3238")!)
        metin = Color(GaleriRenk.karis(RGBA(css: m)!, RGBA(css: s)!, 0.84))
    }
}

/// Eser detayının görsel adresleri: Galeri'de `GaleriResim`, Yolculuk dersinde turun kataloğu (Z9)
struct EserGorselKaynagi {
    let url: (Eser, Int) -> URL?
    let yedek: (Eser) -> URL?
    let oran: (Eser) -> Double?

    init(_ r: GaleriResim) {
        url = { r.url($0, $1) }
        yedek = { r.yedek($0) }
        oran = { r.oran($0) }
    }

    init(katalog k: SiteKatalogu, kotuler: [String: [String]]) {
        url = { k.gorselAdresi($0, genislik: $1, kotuler: kotuler) }
        yedek = { e in GorselAdresleri.secilen(e, kotuler: kotuler).flatMap { GorselAdresleri.url(k.gorsel.yedek($0)) } }
        oran = { e in Temsil.kucukGorsel(e, kotuler: kotuler).flatMap(k.gorsel.oran) }
    }
}

/// Eser detayı: üstte kaydet, sayaç ve kapat; kırpılmamış tablo (dokunulan noktaya yakınlaşır, sürükleyerek gezilir,
/// yeniden dokununca sıfırlanır, çimdikle yakınlaşır, normal ölçekte yana kaydırınca eser değişir); altında gezinme ve
/// yakınlaştırma, sonra sanatçı, yıl, başlık, açıklama, inceleme ve dinleme, hikâye, konu ve kaynak.
/// "n ayrıntı" numarasız incelemeyi açar: üstte kaydet, "Ayrıntılar" ve esere dönen kapat; metnin doğal yüksekliği ve
/// güvenli alan ayrıldıktan sonra kalan yükseklik odaklanılan görsele; altta oklar arasında ince ilerleme çizgisi.
struct EserDetayi: View {
    /// Sanatçının bütün eserleri (seçkideki eser kalıcı kimliğiyle bulunur: `EserDetayKurallari.sira`)
    let eserler: [Eser]
    let baslangic: Int
    let sanatci: String
    /// Açıklaması olmayan eserde gösterilen dönem
    let akim: String
    let resim: EserGorselKaynagi
    /// Z9: yanıt verilmeden açılan sorudaki eser: yalnız tablo ve yakınlaştırma; sanatçı, başlık, açıklama, bağlantılar,
    /// ses, kaydet ve öbür eserler gizli; erişilebilirlik etiketleri de yanıtı vermez
    var gizli = false
    /// Kapat düğmesinin erişilebilirlik adı (galeride "Galeriye dön", derste "Derse dön" / "Soruya dön")
    var donusAdi = "Galeriye dön"
    /// Dokunulan çerçevenin ekrandaki yeri (global); tablo oradan yerine gelir
    var kaynak: CGRect? = nil
    /// Konunun hikâyesi (Galeri › konu sayfası); nil ise satır çıkmaz
    var konuAc: ((String) -> Void)? = nil
    let kapat: () -> Void

    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketi
    @Environment(\.openURL) private var openURL

    @State private var i: Int
    @State private var baglam: GoruntuleyiciBaglami?
    @State private var kotuler: [String: [String]] = [:]
    @State private var koleksiyonda = false
    @State private var zorlanan: Gorsel?
    @State private var d = GorselDonusumu.bos
    @State private var surukleBas: GorselDonusumu?
    @State private var cimdikBas: GorselDonusumu?
    /// İncelemedeki ayrıntı (−1: eser detayı)
    @State private var nokta = -1
    /// "Karakterleri resimde gör" (hikâye paneli) ile açılan inceleme
    @State private var ozelInceleme: AyrintiKaydi?
    @State private var dinleAcik = false
    @State private var hikayeAcik = false
    @State private var mesaj = ""
    @State private var haleler: [RGBA]?
    @State private var giris: Double
    @State private var zeminGorunur: Bool
    @State private var icerikGorunur: Bool
    @State private var gorselSoluk = false
    @State private var hedef: CGRect = .zero
    @State private var metinBoyu: CGFloat = 0
    @State private var kapaniyor = false
    /// Z19b: siyah tam ekran görüntüleyici (Emre: "sanatçı sayfasında tam ekran bakamıyorum")
    @State private var tamEkran = false

    init(eserler: [Eser], baslangic: Int, sanatci: String, akim: String, resim: EserGorselKaynagi, kaynak: CGRect? = nil,
         gizli: Bool = false, donusAdi: String = "Galeriye dön",
         konuAc: ((String) -> Void)? = nil, kapat: @escaping () -> Void) {
        // Gizli açılışta yalnız sorulan eser (öbür eserler yanıtı verir)
        self.eserler = gizli ? (eserler.indices.contains(baslangic) ? [eserler[baslangic]] : Array(eserler.prefix(1))) : eserler
        self.gizli = gizli
        self.donusAdi = donusAdi
        let ilk = gizli || eserler.isEmpty ? 0 : min(max(0, baslangic), eserler.count - 1)
        self.baslangic = ilk
        self.sanatci = sanatci
        self.akim = akim
        self.resim = resim
        self.kaynak = kaynak
        self.konuAc = konuAc
        self.kapat = kapat
        _i = State(initialValue: ilk)
        _giris = State(initialValue: kaynak == nil ? 1 : 0)
        _zeminGorunur = State(initialValue: kaynak == nil)
        _icerikGorunur = State(initialValue: kaynak == nil)
    }

    private var sakin: Bool { HareketAzaltildi.mi(sistemHareketi, tema) }
    private var renk: EserDetayRenkleri { EserDetayRenkleri(koyu: tema.renkler.koyu) }
    private var eser: Eser? { eserler.indices.contains(i) ? eserler[i] : nil }
    private var gorsel: Gorsel? {
        guard let e = eser else { return nil }
        return zorlanan ?? baglam?.secilenGorsel(e, kotuler: kotuler) ?? GorselAdresleri.secilen(e, kotuler: kotuler)
    }
    private var oran: CGFloat {
        guard let e = eser else { return 0.75 }
        let o = gorsel.flatMap { baglam?.gorselAdresleri.oran($0) } ?? resim.oran(e) ?? 0.75
        return CGFloat(o > 0 ? o : 0.75)
    }
    private var ayrinti: AyrintiKaydi? { ozelInceleme ?? eser.flatMap { baglam?.ayrinti($0) } }
    private var inceliyor: Bool { nokta >= 0 && (ayrinti?.noktalar.count ?? 0) > nokta }
    /// Yatay iç boşluk: clamp(18px, 6.4vw, 32px)
    private func yan(_ W: CGFloat) -> CGFloat { min(32, max(18, W * 0.064)) }

    /// Dokunulan çerçeve yalnız açılış ve kapanış hareketinde kullanılır
    private var kaynakYeri: CGRect? { giris < 1 || kapaniyor ? kaynak : nil }

    var body: some View {
        GeometryReader { g in
            let W = g.size.width, H = g.size.height + g.safeAreaInsets.top + g.safeAreaInsets.bottom
            ZStack {
                zemin(W, H)
                    .opacity(zeminGorunur ? 1 : 0)
                    .ignoresSafeArea()
                if let e = eser {
                    if inceliyor, let k = ayrinti {
                        incelemeGorunumu(k, e, W: W, H: H)
                            .transition(.opacity)
                    } else {
                        detayGorunumu(e, W: W, H: H)
                            .transition(.opacity)
                    }
                }
                if hikayeAcik, let e = eser, let h = baglam?.hikaye(e) {
                    Color.black.opacity(0.35).ignoresSafeArea()
                        .onTapGesture { withAnimation(.easeOut(duration: 0.22)) { hikayeAcik = false } }
                        .accessibilityHidden(true)
                    HikayePaneliGorunumu(hikaye: h, kapat: {
                        withAnimation(.easeOut(duration: 0.22)) { hikayeAcik = false }
                    }, karakterleriGor: { kayit in
                        hikayeAcik = false
                        ozelInceleme = kayit
                        incelemeyeGec(0)
                    })
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(3)
                }
            }
        }
        .environment(\.colorScheme, tema.renkler.koyu ? .dark : .light)
        .task { await yukle() }
        .task(id: i) {
            guard let e = eser else { return }
            let h = await TabloRengi.hale(resim.url(e, 400))
            if sakin { haleler = h } else { withAnimation(.easeInOut(duration: 0.6)) { haleler = h } }
        }
        .onAppear(perform: ac)
        .fullScreenCover(isPresented: $dinleAcik) {
            if let e = eser, let b = baglam { DinleEkrani(eser: e, baglam: b, gorsel: gorsel) }
        }
        .background {
            Color.clear.fullScreenCover(isPresented: $tamEkran) {
                Goruntuleyici(eserler: eserler, baslangic: i, gizli: gizli, baglam: baglam,
                              kapaninca: { yeni in if !gizli, eserler.indices.contains(yeni), yeni != i { git(yeni) } })
                    .environment(tema)
            }
        }
        .accessibilityAction(.escape) { kapatDugmesi() }
    }

    // MARK: Zemin ve üst çubuk

    /// `#detail` zemini: iki geniş hale, renkleri tablonun kendisinden (tablonun piksellerine filtre yok)
    private func zemin(_ W: CGFloat, _ H: CGFloat) -> some View {
        ZStack {
            renk.zemin
            if let h = haleler, h.count >= 2 {
                hale(h[0], 0.24, rx: 0.88, ry: 0.37, x: 0.12, y: 0.17, W: W, H: H)
                hale(h[1], 0.26, rx: 0.75, ry: 0.37, x: 0.95, y: 0.2, W: W, H: H)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func hale(_ c: RGBA, _ a: Double, rx: CGFloat, ry: CGFloat, x: CGFloat, y: CGFloat, W: CGFloat, H: CGFloat) -> some View {
        EllipticalGradient(colors: [Color(RGBA(c.r, c.g, c.b, a)), .clear], center: .center,
                           startRadiusFraction: 0, endRadiusFraction: 0.5)
            .frame(width: 2 * rx * W, height: 2 * ry * H)
            .position(x: x * W, y: y * H)
    }

    /// Kaydet · sayaç (incelemede "Ayrıntılar") · kapat; güvenli alanın içinde
    private func ustCubuk(_ e: Eser) -> some View {
        HStack(spacing: 0) {
            if !e.sid.isEmpty && !gizli {
                Button { Task { await koleksiyonDegistir(e) } } label: {
                    KoleksiyonSimgesi(dolu: koleksiyonda, boyut: 19)
                        .foregroundStyle(koleksiyonda ? renk.altin : renk.murekkep)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(KoleksiyonSimgesi.dugmeAdi(koleksiyonda))
            } else {
                Color.clear.frame(width: 44, height: 44)
            }
            Spacer(minLength: 8)
            if inceliyor {
                Text("Ayrıntılar").font(Yazi.okuma(18, italik: true, stil: .headline))
                    .foregroundStyle(renk.soluk)
                    .accessibilityAddTraits(.isHeader)
            } else if eserler.count > 1 {
                let s = EserDetayKurallari.sayac(i, eserler.count)
                HStack(alignment: .firstTextBaseline, spacing: 7) {
                    Text(s.sira).font(Yazi.serif(20, italik: true, stil: .headline)).foregroundStyle(renk.murekkep)
                    Text(s.toplam).font(Yazi.sans(14, stil: .subheadline)).tracking(1.4).monospacedDigit()
                        .foregroundStyle(renk.soluk)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(i + 1). eser, \(eserler.count) eserden")
            }
            Spacer(minLength: 8)
            Button(action: kapatDugmesi) {
                GaleriIkon(simge: .kapat, boyut: 21, kalinlik: 1.45)
                    .foregroundStyle(renk.murekkep)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(inceliyor ? "Esere dön" : donusAdi)
        }
        .padding(.horizontal, 15)
        .padding(.top, 6)
        .padding(.bottom, 4)
        .opacity(icerikGorunur ? 1 : 0)
    }

    // MARK: Eser detayı

    private func detayGorunumu(_ e: Eser, W: CGFloat, H: CGFloat) -> some View {
        let kisa = H <= 740
        let enW = min(W, 490), enH = min(H * (kisa ? 0.39 : 0.48), 510)
        let bw = min(enW, enH * oran), bh = bw / oran
        return VStack(spacing: 0) {
            ustCubuk(e)
            ScrollView {
                VStack(spacing: 0) {
                    sahne(e, bw: bw, bh: bh)
                        .frame(maxWidth: .infinity, minHeight: H * (kisa ? 0.30 : 0.36))
                        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { f in
                            hedef = CGRect(x: f.midX - bw / 2, y: f.midY - bh / 2, width: bw, height: bh)
                        }
                        .padding(.top, kisa ? 2 : 10)
                    Group {
                        ray(W: W, kisa: kisa)
                        // Z19b: görsel derecesi (Görsel denetimiyle aynı kayıt); yanıt gizliyken yok
                        if !gizli, let dg = denetimGorseli(e) {
                            GorselDereceSeridi(gorsel: dg)
                                .padding(.horizontal, yan(W))
                                .padding(.bottom, 6)
                        }
                        if gizli {
                            Text("Yanıtladıktan sonra eserin adı ve açıklaması burada görünür.")
                                .font(Yazi.okuma(17, italik: true, stil: .body))
                                .foregroundStyle(renk.soluk)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, yan(W))
                                .padding(.top, 8)
                        } else {
                            makale(e, W: W, kisa: kisa)
                        }
                    }
                    .opacity(icerikGorunur ? 1 : 0)
                    .offset(y: icerikGorunur ? 0 : 9)
                }
                .padding(.bottom, 25)
            }
            .scrollIndicators(.hidden)
            .scrollDisabled(d.yakin)
        }
    }

    /// `#art`: kırpılmamış tablo; dokunulan noktaya yakınlaşır, sürükleyerek gezilir, çimdikle büyür; normal ölçekte yana
    /// kaydırınca eser değişir
    private func sahne(_ e: Eser, bw: CGFloat, bh: CGFloat) -> some View {
        let kutu = (w: Double(bw), h: Double(bh))
        return tablo(e, w: bw, h: bh, donusum: d)
            .frame(width: bw, height: bh, alignment: .topLeading)
            .clipped()
            .shadow(color: Color(RGBA(css: "#100c0a40")!), radius: 10, y: 6)
            .contentShape(Rectangle())
            // Z23 (Emre: "resme tıklayınca büyütüyor ama tam ekran yapmıyor"): tek dokunuş tam ekranı açar; yakınlaşmışken
            // dokunuş tümüne döner. Yerinde yakınlaşma rayın "Yakınlaştır"ı ve çimdikle sürer.
            .gesture(SpatialTapGesture().onEnded { v in
                Titresim.secim()
                if d.yakin {
                    donustur(EserDetayKurallari.dokun(d, nokta: (Double(v.location.x), Double(v.location.y)), kutu: kutu, resim: kutu))
                } else {
                    tamEkran = true
                }
            })
            .simultaneousGesture(surukleme(kutu))
            .simultaneousGesture(cimdik(kutu))
            .modifier(GoruntuleyiciGirisi(p: giris, kaynak: kaynakYeri, hedef: hedef))
            .opacity(gorselSoluk ? 0 : 1)
            .id(e.anahtar)
            .accessibilityElement()
            .accessibilityLabel(gizli ? "Sorulan eser" : e.gorunenAd)
            .accessibilityAddTraits(.isImage)
            .accessibilityHint(d.yakin ? "Yakınlaştırıldı" : "Tam ekran açar")
            .accessibilityAction(named: d.yakin ? "Tümünü göster" : "Yakınlaştır") { buyutec(kutu) }
            .accessibilityAction(named: "Önceki eser") { git(i - 1) }
            .accessibilityAction(named: "Sonraki eser") { git(i + 1) }
    }

    /// Görsel: kutunun genişliğinde, sol üstten `olcek` kadar büyütülüp kaydırılır
    private func tablo(_ e: Eser, w: CGFloat, h: CGFloat, donusum t: GorselDonusumu) -> some View {
        let a = gorsel.flatMap { g in baglam?.adresler(g) }
        return KeskinGorsel(birincil: (zorlanan == nil ? nil : a?.birincil) ?? resim.url(e, 1280) ?? a?.birincil,
                            yedek: a?.yedek ?? resim.yedek(e), devasa: a?.devasa,
                            yakin: a?.yakin ?? [], yakinlasti: t.yakin)
            .frame(width: w, height: h)
            .scaleEffect(t.olcek, anchor: .topLeading)
            .offset(x: t.x, y: t.y)
    }

    private func donustur(_ yeni: GorselDonusumu) {
        if sakin { d = yeni } else { withAnimation(.timingCurve(0.22, 0.72, 0.2, 1, duration: 0.45)) { d = yeni } }
    }

    private func buyutec(_ kutu: (w: Double, h: Double)) {
        Titresim.secim()
        donustur(EserDetayKurallari.dokun(d, nokta: (kutu.w / 2, kutu.h / 2), kutu: kutu, resim: kutu))
    }

    private func surukleme(_ kutu: (w: Double, h: Double)) -> some Gesture {
        DragGesture(minimumDistance: 10)
            .onChanged { v in
                guard cimdikBas == nil else { return }
                if surukleBas == nil { surukleBas = d }
                guard let b = surukleBas, b.yakin else { return }
                d = EserDetayKurallari.surukle(b, dx: Double(v.translation.width), dy: Double(v.translation.height),
                                               kutu: kutu, resim: kutu)
            }
            .onEnded { v in
                defer { surukleBas = nil }
                guard cimdikBas == nil, let b = surukleBas, !b.yakin else { return }
                if let yon = EserDetayKurallari.kaydirma(dx: Double(v.translation.width), dy: Double(v.translation.height)) {
                    git(i + yon)
                }
            }
    }

    private func cimdik(_ kutu: (w: Double, h: Double)) -> some Gesture {
        MagnifyGesture()
            .onChanged { v in
                if cimdikBas == nil { cimdikBas = d }
                guard let b = cimdikBas else { return }
                d = EserDetayKurallari.cimdik(b, oran: Double(v.magnification),
                                              merkez: (Double(v.startLocation.x), Double(v.startLocation.y)),
                                              kutu: kutu, resim: kutu)
            }
            .onEnded { _ in
                cimdikBas = nil
                if !d.yakin { donustur(.bos) }
            }
    }

    /// Z19b: derece düğmelerinin görseli (detayda gösterilen görsel)
    private func denetimGorseli(_ e: Eser) -> DenetimGorseli? {
        guard let g = gorsel, let b = baglam else { return nil }
        return DenetimGorseli(eser: e, gorsel: g, adresler: b.gorselAdresleri, sanatci: sanatci, akim: akim)
    }

    /// `#rail`: ‹ · Yakınlaştır / Tümünü göster · ⤢ · ›
    private func ray(W: CGFloat, kisa: Bool) -> some View {
        let kutu = (w: Double(hedef.width), h: Double(hedef.height))
        return HStack(spacing: 10) {
            Button { git(i - 1) } label: {
                GaleriIkon(simge: .geri, boyut: 21, kalinlik: 1.45).frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(i <= 0)
            .opacity(i <= 0 ? 0.18 : 1)
            .accessibilityLabel("Önceki eser")
            .padding(.leading, -10)
            Spacer(minLength: 0)
            Button { buyutec(kutu) } label: {
                HStack(spacing: 7) {
                    DetaySimgesi(yol: d.yakin ? DetaySimgesi.eksi : DetaySimgesi.buyutec, boyut: 16)
                    Text(d.yakin ? "Tümünü göster" : "Yakınlaştır").font(Yazi.sans(13, stil: .footnote))
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            // Z19b: tam ekran (çimdikle yakınlaşma, yana kaydırınca eserler)
            Button { tamEkran = true } label: {
                Image(systemName: "arrow.up.left.and.arrow.down.right").font(.system(size: 14, weight: .regular))
                    .frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Tam ekran")
            Spacer(minLength: 0)
            Button { git(i + 1) } label: {
                GaleriIkon(simge: .ileri, boyut: 21, kalinlik: 1.45).frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(i >= eserler.count - 1)
            .opacity(i >= eserler.count - 1 ? 0.18 : 1)
            .accessibilityLabel("Sonraki eser")
            .padding(.trailing, -10)
        }
        .foregroundStyle(renk.soluk)
        .padding(.horizontal, yan(W))
        .frame(minHeight: kisa ? 44 : 51)
    }

    /// `article`: sanatçı · yıl, başlık, açıklama, "n ayrıntı" | Dinle, hikâye, konu, kaynak
    private func makale(_ e: Eser, W: CGFloat, kisa: Bool) -> some View {
        let uzun = EserDetayKurallari.uzunBaslik(e.gorunenAd)
        let bas: CGFloat = uzun ? min(28, max(22, W * 0.06)) : min(37, max(26, W * 0.0785))
        let govde = min(20, max(17, W * 0.046))
        let not = eser.flatMap { baglam?.eserNotu($0) } ?? ""
        let ozgun = SiteYazisi.notTemizle(e.baslik)
        let ozgunVar = (e.ad.map { !$0.isEmpty && $0 != e.baslik } ?? false) && !ozgun.isEmpty && ozgun != e.gorunenAd
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 10) {
                Text(sanatci).font(Yazi.sans(13, stil: .footnote)).tracking(0.2)
                    .frame(minHeight: 35)
                Spacer(minLength: 8)
                if !e.tarih.isEmpty {
                    Text(e.tarih).font(Yazi.okuma(17, italik: true, stil: .subheadline)).lineLimit(1)
                }
            }
            .foregroundStyle(renk.altin)
            .accessibilityElement(children: .combine)
            Text(e.gorunenAd).font(Yazi.serif(bas, stil: .title1)).tracking(-0.045 * bas)
                .lineSpacing(bas * 0.08)
                .foregroundStyle(renk.murekkep)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 3).padding(.bottom, ozgunVar ? 6 : 15)
                .accessibilityAddTraits(.isHeader)
            if ozgunVar {
                Text(ozgun).font(Yazi.sans(13, stil: .footnote)).foregroundStyle(renk.soluk)
                    .padding(.bottom, 13)
            }
            Text(not.isEmpty ? akim : not)
                .font(Yazi.okuma(govde, italik: not.isEmpty, stil: .body))
                .lineSpacing(govde * 0.36)
                .foregroundStyle(not.isEmpty ? renk.soluk : renk.metin)
                .fixedSize(horizontal: false, vertical: true)
            eylemler(e)
                .padding(.top, kisa ? 11 : 18).padding(.bottom, 8)
            if let h = baglam?.hikaye(e), !h.baslik.isEmpty || !h.olay.isEmpty {
                satir("Resmin hikâyesi", alt: nil) { withAnimation(.easeOut(duration: 0.25)) { hikayeAcik = true } }
            }
            if let konuAc, let k = baglam?.konu(e) {
                satir("Konunun hikâyesi", alt: k.ad) { konuAc(k.id) }
            }
            kaynakSatiri(e)
            bildirMenusu(e)
            if !mesaj.isEmpty {
                Text(mesaj).font(Yazi.sans(13, stil: .footnote)).foregroundStyle(renk.soluk)
                    .padding(.top, 4)
                    .accessibilityAddTraits(.updatesFrequently)
            }
        }
        .padding(.horizontal, yan(W))
        .padding(.top, kisa ? 0 : 6)
    }

    /// `.actions`: üst ve alt çizgili satır; "n ayrıntı" (varsa) ve "Dinle" (ses verisi gelince)
    @ViewBuilder
    private func eylemler(_ e: Eser) -> some View {
        let k = baglam?.ayrinti(e)
        if k != nil || baglam != nil {
            HStack(spacing: 8) {
                if let k {
                    eylem(DetaySimgesi.tara, "\(k.noktalar.count) \(k.birim)") { ozelInceleme = nil; incelemeyeGec(0) }
                        .accessibilityHint("Ayrıntıları sırayla gösterir")
                }
                if k != nil && baglam != nil && SesOzelligi.acik {
                    Rectangle().fill(renk.cizgi).frame(width: 1, height: 40)
                }
                if baglam != nil && SesOzelligi.acik {
                    eylem(DetaySimgesi.kulaklik, "Dinle") { dinleAcik = true }
                        .accessibilityHint("Eseri sesli rehberle anlatır")
                }
            }
            .frame(minHeight: 65)
            .overlay(alignment: .top) { Rectangle().fill(renk.cizgi).frame(height: 1) }
            .overlay(alignment: .bottom) { Rectangle().fill(renk.cizgi).frame(height: 1) }
        }
    }

    private func eylem(_ yol: String, _ ad: String, _ islem: @escaping () -> Void) -> some View {
        Button { Titresim.secim(); islem() } label: {
            HStack(spacing: 9) {
                DetaySimgesi(yol: yol, boyut: 21).foregroundStyle(renk.altin)
                Text(ad).font(Yazi.okuma(18, stil: .body)).foregroundStyle(renk.murekkep)
            }
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// `.topic`: italik satır ve ›
    private func satir(_ ad: String, alt: String?, _ islem: @escaping () -> Void) -> some View {
        Button(action: islem) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(ad).font(Yazi.okuma(17, italik: true, stil: .body)).foregroundStyle(renk.murekkep)
                    if let alt { Text(alt).font(Yazi.sans(13, stil: .footnote)).foregroundStyle(renk.soluk) }
                }
                Spacer(minLength: 8)
                GaleriIkon(simge: .ileri, boyut: 17, kalinlik: 1.45).foregroundStyle(renk.altin)
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// `.credit`: "Müze · Kaynak ↗" (kaynak sayfası varsa bağlantı)
    @ViewBuilder
    private func kaynakSatiri(_ e: Eser) -> some View {
        let sayfa = gorsel.flatMap { g in baglam.map { $0.gorselAdresleri.sayfa(g) } }.flatMap(GorselAdresleri.url)
        let yazi = HStack(spacing: 10) {
            Text(EserDetayKurallari.kaynakSatiri(e)).font(Yazi.sans(13, stil: .footnote)).foregroundStyle(renk.soluk)
                .multilineTextAlignment(.leading)
            Spacer(minLength: 8)
            if sayfa != nil { DetaySimgesi(yol: DetaySimgesi.disari, boyut: 17).foregroundStyle(renk.altin) }
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        if let sayfa {
            Button { openURL(sayfa) } label: { yazi.contentShape(Rectangle()) }
                .buttonStyle(.plain)
                .accessibilityHint("Görselin kaynak sayfasını açar")
        } else {
            yazi
        }
    }

    /// Hatalı görsel bildirimi (görüntüleyicinin "⋯" menüsü): yanlış sanatçı, heykel/mimari, kötü görsel, yanlış ad
    private func bildirMenusu(_ e: Eser) -> some View {
        Menu {
            ForEach(BildirimKurallari.nedenler, id: \.self) { n in
                Button(n) { Task { await bildir(n, e) } }
            }
        } label: {
            Text("Bu görsel hatalı mı?").font(Yazi.sans(13, stil: .footnote)).foregroundStyle(renk.soluk)
                .underline(color: renk.cizgi)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
    }

    // MARK: Numarasız inceleme

    private func incelemeGorunumu(_ k: AyrintiKaydi, _ e: Eser, W: CGFloat, H: CGFloat) -> some View {
        let n = k.noktalar[min(nokta, k.noktalar.count - 1)]
        return VStack(spacing: 0) {
            ustCubuk(e)
            GeometryReader { g in
                let sh = max(210, g.size.height - metinBoyu)
                ScrollView {
                    VStack(spacing: 0) {
                        incelemeSahnesi(e, n, w: g.size.width, h: sh)
                            .padding(.top, 4)
                        noktaMetni(k, n, W: W, H: H)
                            .onGeometryChange(for: CGFloat.self) { $0.size.height + 4 } action: { metinBoyu = $0 }
                    }
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize)
            }
        }
    }

    /// Odaklanılan görsel: kutunun genişliğinde, ayrıntının gerçek bölgesine göre kadraj (`EserDetayKurallari`); dokununca
    /// esere, yana kaydırınca öbür ayrıntıya
    private func incelemeSahnesi(_ e: Eser, _ n: AyrintiNoktasi, w: CGFloat, h: CGFloat) -> some View {
        let kadraj = EserDetayKurallari.incelemeKadraji(n, kutu: (Double(w), Double(h)), oran: Double(oran))
        return tablo(e, w: w, h: w / oran, donusum: kadraj)
            .animation(sakin ? nil : .timingCurve(0.22, 0.72, 0.2, 1, duration: 0.45), value: kadraj)
            .frame(width: w, height: h, alignment: .topLeading)
            .clipped()
            .shadow(color: Color(RGBA(css: "#100c0a40")!), radius: 10, y: 6)
            .contentShape(Rectangle())
            .onTapGesture { incelemeBitir() }
            .simultaneousGesture(noktaKaydirma)
            .accessibilityElement()
            .accessibilityLabel("\(e.gorunenAd): \(n.ad)")
            .accessibilityAddTraits(.isImage)
            .accessibilityHint("Dokununca esere döner")
    }

    private func noktaMetni(_ k: AyrintiKaydi, _ n: AyrintiNoktasi, W: CGFloat, H: CGFloat) -> some View {
        let bas = min(34, max(27, H * 0.039))
        let govde = min(20, max(17, H * 0.022))
        let son = nokta >= k.noktalar.count - 1
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 12) {
                Text(n.ad).font(Yazi.serif(bas, italik: true, stil: .title1)).tracking(-0.8)
                    .foregroundStyle(renk.murekkep)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(n.metin).font(Yazi.okuma(govde, stil: .body)).lineSpacing(govde * 0.42 - 4)
                    .foregroundStyle(renk.murekkep)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .id(nokta)
            .transition(sakin ? .identity : .asymmetric(insertion: .opacity.combined(with: .offset(y: 9)), removal: .identity))
            .contentShape(Rectangle())
            .simultaneousGesture(noktaKaydirma)
            HStack(spacing: 15) {
                Button { incelemeyeGec(nokta - 1) } label: {
                    GaleriIkon(simge: .geri, boyut: 21, kalinlik: 1.45).frame(minWidth: 46, minHeight: 46).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(nokta == 0 ? "Esere dön" : "Önceki ayrıntı")
                ilerlemeCizgisi(nokta, k.noktalar.count)
                Button { son ? incelemeBitir() : incelemeyeGec(nokta + 1) } label: {
                    Group {
                        if son { Text("Bitir").font(Yazi.sans(14, agirlik: 500, stil: .subheadline)) }
                        else { GaleriIkon(simge: .ileri, boyut: 21, kalinlik: 1.45) }
                    }
                    .frame(minWidth: 46, minHeight: 46).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(son ? "Bitir" : "Sonraki ayrıntı")
            }
            .foregroundStyle(renk.altin)
            .padding(.top, 12)
            .padding(.horizontal, -11)
        }
        .padding(.horizontal, yan(W))
        .padding(.top, min(30, max(17, H * 0.03)))
        .padding(.bottom, 12)
    }

    /// Oklar arasındaki ince ilerleme çizgisi
    private func ilerlemeCizgisi(_ n: Int, _ toplam: Int) -> some View {
        GeometryReader { g in
            ZStack(alignment: .leading) {
                Rectangle().fill(renk.cizgi)
                Rectangle().fill(renk.altin)
                    .frame(width: g.size.width * EserDetayKurallari.ilerleme(n, toplam))
                    .animation(sakin ? nil : .easeOut(duration: 0.42), value: n)
            }
        }
        .frame(height: 1)
        .frame(maxWidth: .infinity)
        .accessibilityElement()
        .accessibilityLabel("Ayrıntı \(n + 1) / \(toplam)")
    }

    private var noktaKaydirma: some Gesture {
        DragGesture(minimumDistance: 14).onEnded { v in
            if let yon = EserDetayKurallari.kaydirma(dx: Double(v.translation.width), dy: Double(v.translation.height)) {
                incelemeyeGec(nokta + yon)
            }
        }
    }

    // MARK: Geçişler

    private func ac() {
        guard kaynak != nil, !zeminGorunur else { return }
        if sakin { giris = 1; zeminGorunur = true; icerikGorunur = true; return }
        withAnimation(.easeOut(duration: 0.3)) { zeminGorunur = true }
        withAnimation(.easeOut(duration: 0.44).delay(0.12)) { icerikGorunur = true }
        Task { @MainActor in
            // Kutunun yeri bir çizimde belli olur; tablo dokunulan çerçeveden yerine 430 ms'de gelir
            try? await Task.sleep(for: .milliseconds(30))
            withAnimation(.timingCurve(0.22, 0.7, 0.25, 1, duration: 0.43)) { giris = 1 }
        }
    }

    /// İncelemede esere döner; detayda galeriye (aynı eser ve normal ölçekteyse tablo çerçevesine geri uçar)
    private func kapatDugmesi() {
        if inceliyor { incelemeBitir(); return }
        guard !kapaniyor else { return }
        kapaniyor = true
        let geriUc = kaynak != nil && i == baslangic && !d.yakin && !sakin
        if sakin { kapat(); return }
        withAnimation(.easeOut(duration: 0.18)) { icerikGorunur = false }
        withAnimation(.easeIn(duration: 0.38)) { zeminGorunur = false }
        if geriUc {
            withAnimation(.timingCurve(0.22, 0.7, 0.25, 1, duration: 0.43)) { giris = 0 }
        } else {
            withAnimation(.easeOut(duration: 0.24)) { gorselSoluk = true }
        }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(geriUc ? 430 : 260))
            kapat()
        }
    }

    private func incelemeyeGec(_ n: Int) {
        guard let k = ayrinti, !k.noktalar.isEmpty else { return }
        if n < 0 { incelemeBitir(); return }
        guard n < k.noktalar.count else { return }
        Titresim.secim()
        if sakin { nokta = n } else { withAnimation(.easeOut(duration: nokta < 0 ? 0.3 : 0.44)) { nokta = n } }
    }

    private func incelemeBitir() {
        if sakin { nokta = -1; ozelInceleme = nil; d = .bos; return }
        withAnimation(.easeOut(duration: 0.3)) { nokta = -1; ozelInceleme = nil; d = .bos }
    }

    /// Eser değişince yakınlaşma, ses ve inceleme durumu sıfırlanır
    private func git(_ j: Int) {
        guard j >= 0, j < eserler.count, j != i else { return }
        Titresim.secim()
        let islem = {
            i = j
            d = .bos
            nokta = -1
            ozelInceleme = nil
            hikayeAcik = false
            zorlanan = nil
            mesaj = ""
        }
        if sakin { islem() } else { withAnimation(.easeInOut(duration: 0.22), islem) }
        Task { await koleksiyonuOku() }
    }

    // MARK: Veri, koleksiyon, bildirim

    private func yukle() async {
        await koleksiyonuOku()
        if baglam == nil {
            let b = await GoruntuleyiciBaglami.yukle()
            if sakin { baglam = b } else { withAnimation(.easeOut(duration: 0.25)) { baglam = b } }
        }
    }

    private func koleksiyonuOku() async {
        guard let il = try? await IlerlemeKoprusu.shared.oku() else { return }
        kotuler = il.kotuGorseller
        koleksiyonda = KoleksiyonKurallari.koleksiyondaMi(il, eser: eser)
    }

    private func koleksiyonDegistir(_ e: Eser) async {
        Titresim.secim()
        let bugun = GunTarihi.gun(Date())
        var yeni = !koleksiyonda
        do {
            try await IlerlemeKoprusu.shared.degistir { il in yeni = KoleksiyonKurallari.degistir(&il, eser: e, tarih: bugun) }
        } catch {
            yeni = !koleksiyonda
        }
        koleksiyonda = yeni
        mesaj = yeni ? "Koleksiyonuna eklendi." : "Koleksiyonundan çıkarıldı."
    }

    private func bildir(_ neden: String, _ e: Eser) async {
        let bugun = GunTarihi.gun(Date())
        let g = gorsel
        var sonraki: Gorsel?
        do {
            try await IlerlemeKoprusu.shared.degistir { il in
                sonraki = BildirimKurallari.eseriBildir(&il, eser: e, gorsel: g, neden: neden, tarih: bugun)
                kotuler = il.kotuGorseller
            }
        } catch {
            mesaj = "Bildirim kaydedilemedi."
            return
        }
        if neden == "Kötü görsel" {
            if let sonraki { zorlanan = sonraki; d = .bos; mesaj = "Başka bir görsele geçildi." }
            else { mesaj = "Bu eserin başka görseli yok; pekiştirmede gösterilmeyecek." }
        } else {
            mesaj = "Bildirildi: bu eser artık pekiştirmede çıkmayacak."
        }
    }
}

// MARK: Parçalar

/// Önce ekran kopyası, arkada en büyük kopya: keskin kopya inince yerine geçer (görsel arada kaybolmaz)
private struct KeskinGorsel: View {
    let birincil: URL?
    let yedek: URL?
    let devasa: URL?
    /// Z11c: en büyük kopya yoksa yakınlaşınca sırayla denenen büyük kopyalar (1280 px büyütünce bulanıktı)
    var yakin: [URL] = []
    var yakinlasti = false
    @Environment(TemaDeposu.self) private var tema
    @State private var resim: UIImage?
    @State private var keskin = false

    var body: some View {
        ZStack {
            if let resim {
                Image(uiImage: resim).resizable().scaledToFit()
            } else {
                Color(tema.renkler.yuzey).opacity(0.5)
                ProgressView().accessibilityHidden(true)
            }
        }
        .task(id: birincil) {
            for case let url? in [birincil, yedek] {
                if let r = await GorselCozucu.shared.resim(url, piksel: 1280) {
                    if !keskin && !Task.isCancelled { resim = r }
                    return
                }
            }
        }
        .task(id: devasa) {
            guard let devasa, let r = await GorselCozucu.shared.resim(devasa, piksel: 4096), !Task.isCancelled else { return }
            keskin = true
            resim = r
        }
        .task(id: YakinIstegi(adresler: yakin, acik: yakinlasti && devasa == nil)) {
            guard yakinlasti, devasa == nil, !keskin else { return }
            for url in yakin {
                guard !Task.isCancelled else { return }
                if let r = await GorselCozucu.shared.resim(url, piksel: 4096) {
                    guard !Task.isCancelled, !keskin else { return }
                    keskin = true
                    resim = r
                    return
                }
            }
        }
    }
}

/// Eser.js `paths` simgeleri (24 × 24, çizgi)
struct DetaySimgesi: View {
    let yol: String
    var boyut: CGFloat = 21

    static let tara = "M4 9V4h5m6 0h5v5m0 6v5h-5m-6 0H4v-5M9 12a3 3 0 1 1 6 0 3 3 0 1 1-6 0"
    static let buyutec = "M17 10a7 7 0 1 1-14 0 7 7 0 1 1 14 0M15 15l6 6M7 10h6M10 7v6"
    static let eksi = "M17 10a7 7 0 1 1-14 0 7 7 0 1 1 14 0M15 15l6 6M7 10h6"
    static let kulaklik = "M3 15V11a9 9 0 1 1 18 0v4M3 13h4v8H5q-2 0-2-2ZM21 13h-4v8h2q2 0 2-2Z"
    static let disari = "M5 19L19 5M6 5h13v13"

    var body: some View {
        SimgeSekli(komutlar: SVGYolu.komutlar(d: yol))
            .stroke(style: StrokeStyle(lineWidth: 1.45, lineCap: .round, lineJoin: .round))
            .frame(width: boyut, height: boyut)
            .accessibilityHidden(true)
    }
}

// MARK: Açılış

/// Eser detayının açılışı: eser listesi (sanatçının bütün eserleri), başlangıç ve dokunulan görselin yeri
struct EserDetayAcilisi: Identifiable {
    let eserler: [Eser]
    let sira: Int
    let kaynak: CGRect?
    let id = UUID()
}

/// Örtü kendi kayma animasyonu olmadan açılıp kapanır; geçiş `EserDetayi`'nin içinde (aynı anda tek örtü)
@MainActor
func animasyonsuz(_ islem: () -> Void) {
    var t = Transaction()
    t.disablesAnimations = true
    withTransaction(t, islem)
}

extension View {
    /// Sanatçı galerisinden eser detayı (tam ekran örtü, saydam zemin)
    func eserDetayi(_ acilis: Binding<EserDetayAcilisi?>, sanatci: String, akim: String, resim: GaleriResim,
                    tema: TemaDeposu, konuAc: ((String) -> Void)? = nil) -> some View {
        fullScreenCover(item: acilis) { a in
            EserDetayi(eserler: a.eserler, baslangic: a.sira, sanatci: sanatci, akim: akim, resim: EserGorselKaynagi(resim),
                       kaynak: a.kaynak,
                       konuAc: konuAc.map { git in { id in animasyonsuz { acilis.wrappedValue = nil }; git(id) } },
                       kapat: { animasyonsuz { acilis.wrappedValue = nil } })
                .environment(tema)
                .presentationBackground(.clear)
        }
    }
}
