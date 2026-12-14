// Z7d: Galeri › Akımlar, Claude-Galeri 02-Akimlar (Claude.txt, Atlas28.js, 28-Akim.pdf, Akis28.mp4, AkimlarGiris.mp4).
// Sitede yok. Önceki ekran (Z3w, Neon'un "Kemerlerin yayı" kart şeridi, GaleriAna.swift) yerini bu kitaba bıraktı.
// Kurallar (sayfa tasarımları, geçiş, dizin araması, kaydırıcı) `NoraCekirdek/Galeri/AkimKitabi`.
import NoraCekirdek
import SwiftUI

struct KapakAdresi {
    let url: URL?
    let yedek: URL?
}

/// Galeri'nin ana ekranı: her akım bir sayfa (28 sayfalık kitap). Dikey kaydırınca iki sayfa aynı alanda durur, parmağın
/// %6'sı kadar kayar, yeni sayfayı alttan yükselen yumuşak kenarlı maske açar. Sayfaya dokununca akımın salonu açılır
/// (kilitliyse "Kilitli"). Altta "01 / 28 — Sonraki akım ↓", sağ kenarda kaydırıcı, başlıkta "Dizin" (arama). İlk girişte
/// açılış: tarih çizgisi uzar, resim soldan açılır, yazılar sırayla gelir.
struct AkimKitabiGorunumu: View {
    let salonlar: [AkimDurumu]
    let galeri: GaleriKatalogu
    let il: Ilerleme
    @Binding var sira: Int
    @Binding var dizinAcik: Bool
    let ust: GaleriUst
    let kapak: (String) -> (url: URL?, yedek: URL?)
    /// Dizindeki küçük kapak (400 px)
    let pul: (String) -> URL?
    let gir: (String) -> Void

    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketAz
    /// Kitabın konumu (sayfa cinsinden, kesirli); sürüklerken her karede değişir, bırakınca en yakın sayfaya oturur
    @State private var konum: Double = 0
    @State private var surukleme: Int?
    /// Akımın yılları ve kapağı (her karede katalog taranmasın diye bir kez)
    @State private var yillar: [String: String] = [:]
    @State private var kapaklar: [String: KapakAdresi] = [:]
    /// Kaydırıcıda parmağın altındaki sayfa
    @State private var secim: Int?
    /// Dizinden ya da kaydırıcıdan gidilen sayfa bir an soluk gelir (300 ms)
    @State private var soluk = false
    @State private var acilis = KitapAcilisi.bekliyor
    @State private var acilisKimligi = 0
    @State private var kuruldu = false

    private var sakin: Bool { HareketAzaltildi.mi(sistemHareketAz, tema) }
    private var adet: Int { salonlar.count }
    private var gecerli: Int { min(max(Int(konum.rounded()), 0), max(adet - 1, 0)) }
    private var kurulumAnahtari: [String] {
        salonlar.map { "\($0.ad)|\($0.acik)" } + [String(il.kotuGorseller.values.reduce(0) { $0 + $1.count })]
    }

    var body: some View {
        GeometryReader { g in
            // Başlık ~70 pt; sayfa alanının yüksekliği sürüklemenin ölçeği
            let sayfaH = max(g.size.height - 70, 1)
            KitapSahnesi(konum: konum, salonlar: salonlar, yillar: yillar, kapaklar: kapaklar, ust: ust, sakin: sakin,
                         koyuTema: tema.renkler.koyu, temaZemini: tema.renkler.zemin, acilis: acilis,
                         acilisKimligi: acilisKimligi, secim: secim, soluk: soluk,
                         gir: { ad in
                             acilisiBitir()
                             gir(ad)
                         },
                         cevir: cevir, adimAt: adimAt,
                         kaydir: { i in
                             acilisiBitir()
                             secim = i
                         },
                         kaydirBitti: { i in
                             secim = nil
                             if let i { git(i) }
                         })
                .contentShape(Rectangle())
                .gesture(surukle(sayfaH))
        }
        .task(id: kurulumAnahtari) { kur() }
        .onAppear {
            guard !kuruldu else { return }
            kuruldu = true
            konum = Double(min(max(sira, 0), max(adet - 1, 0)))
            if sakin || konum > 0 {
                acilis = .bitti
            } else {
                DispatchQueue.main.async { acilis = .oynuyor }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { if acilis == .oynuyor { acilis = .bitti } }
            }
        }
        .onChange(of: dizinAcik) { _, acik in if acik { acilisiBitir() } }
        .sheet(isPresented: $dizinAcik) {
            AkimDizini(adlar: salonlar.map(\.ad), tarihler: salonlar.map { yillar[$0.ad] ?? "" },
                       pullar: salonlar.map { pul($0.ad) }, gecerli: gecerli,
                       sec: { i in
                           dizinAcik = false
                           git(i)
                       },
                       kapat: { dizinAcik = false })
        }
    }

    private func kur() {
        var y: [String: String] = [:]
        var k: [String: KapakAdresi] = [:]
        for s in salonlar {
            y[s.ad] = KemerYayi.yillar(galeri.katalog.sanatcilar.filter { $0.akim == s.ad })
            let a = kapak(s.ad)
            k[s.ad] = KapakAdresi(url: a.url, yedek: a.yedek)
        }
        yillar = y
        kapaklar = k
        if konum > Double(max(adet - 1, 0)) { konum = Double(max(adet - 1, 0)) }
    }

    /// Açılış sürerken dokunulursa ya da kaydırılırsa açılış sonuç durumuna atlar, ilk etkileşim geçerli olur
    private func acilisiBitir() {
        guard acilis != .bitti else { return }
        var t = Transaction()
        t.disablesAnimations = true
        withTransaction(t) {
            acilis = .bitti
            acilisKimligi += 1
        }
    }

    private var gecisEgrisi: Animation {
        sakin ? .easeOut(duration: 0.25) : .timingCurve(0.25, 0.68, 0.22, 1, duration: 0.55)
    }

    private func surukle(_ h: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { v in
                if surukleme == nil {
                    guard abs(v.translation.height) > abs(v.translation.width) else { return }
                    acilisiBitir()
                    surukleme = gecerli
                }
                guard let bas = surukleme else { return }
                var k = Double(bas) - Double(v.translation.height / h)
                k = min(Double(bas + 1), max(Double(bas - 1), k))
                // Uçlarda esneme (üçte bir)
                let son = Double(max(adet - 1, 0))
                if k < 0 { k /= 3 }
                if k > son { k = son + (k - son) / 3 }
                var t = Transaction()
                t.disablesAnimations = true
                withTransaction(t) { konum = k }
            }
            .onEnded { v in
                guard let bas = surukleme else { return }
                surukleme = nil
                let tahmin = Double(bas) - Double(v.predictedEndTranslation.height / h)
                let hedef = AkimKitabi.hedef(baslangic: bas, tahmin: tahmin, adet: adet)
                withAnimation(gecisEgrisi) { konum = Double(hedef) }
                if sira != hedef { sira = hedef }
            }
    }

    /// Sayfanın dibindeki düğme: sonraki akım (yumuşak), sondaysa başa (anında)
    private func cevir(_ i: Int) {
        acilisiBitir()
        guard adet > 0 else { return }
        if i >= adet - 1 {
            git(0, soluk: false)
        } else {
            withAnimation(gecisEgrisi) { konum = Double(i + 1) }
            sira = i + 1
        }
    }

    /// Sesli okuyucunun ayar eylemi: bir sayfa ileri ya da geri
    private func adimAt(_ fark: Int) {
        acilisiBitir()
        let hedef = min(max(gecerli + fark, 0), max(adet - 1, 0))
        withAnimation(gecisEgrisi) { konum = Double(hedef) }
        sira = hedef
    }

    /// Dizinden ya da kaydırıcıdan: doğrudan sayfaya, sayfa bir an soluk gelir
    private func git(_ i: Int, soluk solsun: Bool = true) {
        acilisiBitir()
        let hedef = min(max(i, 0), max(adet - 1, 0))
        var t = Transaction()
        t.disablesAnimations = true
        withTransaction(t) {
            konum = Double(hedef)
            soluk = solsun && !sakin
        }
        sira = hedef
        if soluk {
            DispatchQueue.main.async { withAnimation(.easeOut(duration: 0.3)) { soluk = false } }
        }
    }
}

enum KitapAcilisi { case bekliyor, oynuyor, bitti }

/// Kitabın çizimi: başlık, görünen bir ya da iki sayfa, kaydırıcı. `konum` canlandırılır (her karede yeniden çizilir).
private struct KitapSahnesi: View, Animatable {
    var konum: Double
    let salonlar: [AkimDurumu]
    let yillar: [String: String]
    let kapaklar: [String: KapakAdresi]
    let ust: GaleriUst
    let sakin: Bool
    let koyuTema: Bool
    let temaZemini: RGBA
    let acilis: KitapAcilisi
    let acilisKimligi: Int
    let secim: Int?
    let soluk: Bool
    let gir: (String) -> Void
    let cevir: (Int) -> Void
    let adimAt: (Int) -> Void
    let kaydir: (Int) -> Void
    let kaydirBitti: (Int?) -> Void

    var animatableData: Double {
        get { konum }
        set { konum = newValue }
    }

    private var adet: Int { salonlar.count }

    /// Görünen sayfalar: konumun altındaki ve (arada ise) üstündeki
    private var gorunenler: [Int] {
        guard adet > 0 else { return [] }
        let alt = Int(konum.rounded(.down))
        return [alt, alt + 1].filter { $0 >= 0 && $0 < adet && abs(Double($0) - konum) < 1 }
    }

    var body: some View {
        VStack(spacing: 0) {
            ust.padding(.horizontal, BenOlcu.yan).padding(.top, 12)
            GeometryReader { g in
                // Z7f: sayfa alanı sekme çubuğunun üstünde biter (alt yazılar çubuğun altında kalmasın)
                let tasma = CGFloat(AkimKitabi.cubukTasmasi(sayfaAlti: Double(g.frame(in: .global).maxY),
                                                            ekranYuksekligi: Double(UIScreen.main.bounds.height),
                                                            altGuvenli: Double(Self.altGuvenli)))
                let boy = CGSize(width: g.size.width, height: max(1, g.size.height - tasma))
                ZStack(alignment: .top) {
                    ForEach(gorunenler, id: \.self) { i in
                        sayfa(i, boy)
                    }
                }
                .frame(width: boy.width, height: boy.height, alignment: .top)
                .clipped()
                .frame(width: g.size.width, height: g.size.height, alignment: .top)
                .opacity(soluk ? 0.3 : 1)
                .overlay(alignment: .topTrailing) {
                    if adet > 1 {
                        KitapKaydiricisi(adlar: salonlar.map(\.ad), tarihler: salonlar.map { yillar[$0.ad] ?? "" },
                                         gecerli: min(max(Int(konum.rounded()), 0), adet - 1), secim: secim,
                                         ekranH: boy.height / 0.8, kaydir: kaydir, bitti: kaydirBitti)
                            .opacity(acilis == .bekliyor ? 0 : 1)
                            .animation(acilis == .oynuyor ? .timingCurve(0.25, 0.68, 0.22, 1, duration: 0.55).delay(0.82) : nil,
                                       value: acilis)
                    }
                }
            }
        }
        .background(zemin.ignoresSafeArea())
    }

    /// Pencerenin alt güvenli alanı (ana tuşlu iPhone'da 0)
    private static var altGuvenli: CGFloat {
        UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first?.safeAreaInsets.bottom ?? 0
    }

    /// Başlığın ve sayfa dışının zemini: iki sayfanın kâğıdının karışımı (`--paper`); koyu temada temanın zemini
    private var zemin: Color {
        if koyuTema { return Color(temaZemini) }
        guard adet > 0 else { return Color(temaZemini) }
        let k = AkimKitabi.kagitKarisimi(konum, adet: adet)
        let a = AkimKitabi.sayfa(salonlar[k.alt].ad, sira: k.alt), b = AkimKitabi.sayfa(salonlar[k.ust].ad, sira: k.ust)
        let ra = RGBA(css: "#" + a.kagit) ?? temaZemini, rb = RGBA(css: "#" + b.kagit) ?? temaZemini
        return Color(GaleriRenk.karis(ra, rb, sakin ? k.oran.rounded() : k.oran))
    }

    @ViewBuilder private func sayfa(_ i: Int, _ boyut: CGSize) -> some View {
        let delta = Double(i) - konum
        if let gc = sakin ? AkimKitabi.sadeGecis(delta) : AkimKitabi.gecis(delta) {
            let s = salonlar[i]
            AkimSayfasi(salon: s, sira: i, adet: adet, tarih: yillar[s.ad] ?? "",
                        kapak: kapaklar[s.ad] ?? KapakAdresi(url: nil, yedek: nil), boyut: boyut,
                        acilis: i == 0 ? acilis : .bitti, gir: { gir(s.ad) }, cevir: { cevir(i) }, adimAt: adimAt)
                .id(i == 0 ? "s0-\(acilisKimligi)" : "s\(i)")
                .frame(width: boyut.width, height: boyut.height)
                .offset(y: CGFloat(gc.kayma) * boyut.height)
                .mask { KitapMaskesi(aralik: gc.maske) }
                .zIndex(Double(i))
                .accessibilityHidden(abs(delta) >= 0.5)
        }
    }
}

/// Gelen sayfanın yumuşak kenarlı maskesi: aralığın üstü saydam, altı görünür (yukarıdan aşağı)
private struct KitapMaskesi: View {
    let aralik: ClosedRange<Double>?

    var body: some View {
        if let r = aralik {
            LinearGradient(stops: Self.duraklar(r), startPoint: .top, endPoint: .bottom)
        } else {
            Rectangle()
        }
    }

    /// Aralığın altında saydam, üstünde görünür (`ters`: tersi); 0…1 dışındaki uçlar kırpılır
    static func duraklar(_ r: ClosedRange<Double>, ters: Bool = false) -> [Gradient.Stop] {
        let en = max(r.upperBound - r.lowerBound, 0.0001)
        func a(_ x: Double) -> Double {
            let v = min(1, max(0, (x - r.lowerBound) / en))
            return ters ? 1 - v : v
        }
        let noktalar = Set([0, 1, r.lowerBound, r.upperBound].filter { $0 >= 0 && $0 <= 1 }).sorted()
        return noktalar.map { Gradient.Stop(color: Color.black.opacity(a($0)), location: CGFloat($0)) }
    }
}

// MARK: Sayfa

/// Bir akımın sayfası (`.entry > .sheet`): türüne ve özel görünüşüne göre görsel, tarih, başlık, açıklama; altta dip
private struct AkimSayfasi: View {
    let salon: AkimDurumu
    let sira: Int
    let adet: Int
    let tarih: String
    let kapak: KapakAdresi
    let boyut: CGSize
    let acilis: KitapAcilisi
    let gir: () -> Void
    let cevir: () -> Void
    let adimAt: (Int) -> Void

    private var w: CGFloat { boyut.width }
    private var h: CGFloat { boyut.height }
    /// Z7f: ölçüler sabit sayılar yerine sayfanın gerçek yüksekliğinden (`AkimKitabi.olcu`); kısa ekranda küçülür
    private var olcu: AkimKitabi.Olcu { AkimKitabi.olcu(sayfaYuksekligi: Double(h)) }
    /// Prototipin birimleri: sayfa genişliğinin yüzdesi (kısa ekranda aynı oranda küçülür) ve `olcu.vh`
    private var vw: CGFloat { w / 100 * CGFloat(olcu.sikis) }
    private var vh: CGFloat { CGFloat(olcu.vh) }
    private var altPay: CGFloat { CGFloat(olcu.altPay) }
    private var sayfa: AkimKitabi.Sayfa { AkimKitabi.sayfa(salon.ad, sira: sira) }
    private var st: KitapStili { KitapStili.kur(sayfa, sira: sira, ad: salon.ad, vw: vw, vh: vh) }
    /// Açılış: yalnız ilk sayfada, ilk girişte
    private var oynar: Bool { acilis != .bitti }
    private var basladi: Bool { acilis != .bekliyor }
    private var egri: Animation { .timingCurve(0.25, 0.68, 0.22, 1, duration: 0.55) }

    var body: some View {
        let st = self.st
        let s = self.sayfa
        ZStack(alignment: .bottom) {
            KitapZemini(stil: st)
            Group {
                if s.yon == .storm {
                    firtina(st)
                } else if s.tur == .kapak {
                    kapakDuzeni(st)
                } else {
                    genelDuzen(st, s)
                }
            }
            .frame(width: w, height: h, alignment: .top)
            .contentShape(Rectangle())
            .onTapGesture { if salon.acik { gir() } }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(erisimEtiketi)
            .accessibilityAddTraits(salon.acik ? .isButton : [])
            .accessibilityHint(salon.acik ? "Akımın salonunu açar" : "")
            .accessibilityAction { if salon.acik { gir() } }
            .accessibilityAdjustableAction { y in adimAt(y == .increment ? 1 : -1) }
            if st.baslikDikey { dikeyBaslik(st, s) }
            dip(st)
        }
        .frame(width: w, height: h)
        .clipped()
        // Z7f: sayfa basılı bir düzen; büyük yazı ayarında yazılar sayfadan taşmasın (dizin ve VoiceOver etkilenmez)
        .dynamicTypeSize(...DynamicTypeSize.large)
    }

    private var erisimEtiketi: String {
        var l = [salon.ad]
        if !tarih.isEmpty { l.append(tarih.replacingOccurrences(of: "–", with: " ile ")) }
        l.append(sayfa.not ?? KemerYayi.durum(salon))
        if !salon.acik { l.append("Kilitli. \(KemerYayi.durum(salon))") }
        l.append("Sayfa \(sira + 1) / \(adet)")
        return l.joined(separator: ". ")
    }

    // MARK: Düzenler

    /// `layouts` türlerinin ve `artDirection` sıralarının ortak düzeni: öğeler alt alta, görsel kalan yeri alır
    private func genelDuzen(_ st: KitapStili, _ s: AkimKitabi.Sayfa) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(AkimKitabi.parcalar(s), id: \.self) { p in
                switch p {
                case .gorsel: levha(st, s).frame(maxHeight: .infinity)
                case .tarih: yatayTarih(st).padding(.vertical, 1.4 * vh)
                case .baslik:
                    if st.baslikDikey { EmptyView() } else { baslik(st).padding(.vertical, 1.5 * vh) }
                case .not: notMetni(st).padding(.top, 0.8 * vh).padding(.bottom, 1 * vh)
                }
            }
        }
        .padding(.top, 2.5 * vh)
        .padding(.bottom, altPay)
    }

    /// `cover`: görsel sayfayı kaplar; tarih, başlık ve açıklama altta koyu geçişin üstünde
    private func kapakDuzeni(_ st: KitapStili) -> some View {
        let s = sayfa
        return ZStack(alignment: .bottom) {
            levha(st, s)
                .padding(.bottom, altPay + 1 * vh)
                .frame(width: w, height: h)
            VStack(alignment: s.yon == .surreal ? .center : .leading, spacing: 0) {
                yatayTarih(st).padding(.bottom, 1.5 * vh)
                baslik(st)
                notMetni(st).padding(.top, 1.2 * vh)
            }
            .padding(.horizontal, s.yon == .canvas ? 0.06 * w : 0.08 * w)
            .padding(.top, s.yon == .canvas ? 2 * vh : s.yon == .chiaroscuro ? 9 * vh : 12 * vh)
            .padding(.bottom, 2 * vh)
            .frame(width: s.yon == .canvas ? w * 0.92 : w, alignment: s.yon == .surreal ? .center : .leading)
            .background(kapakYaziZemini(s.yon))
            .frame(width: w, alignment: .trailing)
            .padding(.bottom, altPay)
        }
    }

    @ViewBuilder private func kapakYaziZemini(_ yon: AkimKitabi.Yon?) -> some View {
        switch yon {
        case .canvas:
            KitapStili.renk("27372e")
        case .chiaroscuro:
            LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: KitapStili.renk("170f0b").opacity(0.93), location: 0.42),
                                   .init(color: KitapStili.renk("12100b"), location: 1)], startPoint: .top, endPoint: .bottom)
        case .surreal:
            LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: KitapStili.renk("102d2b"), location: 0.55),
                                   .init(color: KitapStili.renk("12100b"), location: 1)], startPoint: .top, endPoint: .bottom)
        default:
            LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: KitapStili.renk("12100b").opacity(0.91), location: 0.62),
                                   .init(color: KitapStili.renk("12100b"), location: 1)], startPoint: .top, endPoint: .bottom)
        }
    }

    /// `storm` (Romantizm): üç satır; üstte tarih ve başlık, ortada tablo bütünüyle (en boy oranı korunur, kırpılmaz),
    /// altta açıklama. Başlık ve açıklama tabloya taşmaz.
    private func firtina(_ st: KitapStili) -> some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                yatayTarih(st).padding(.bottom, 1.5 * vh)
                baslik(st)
            }
            .frame(maxHeight: .infinity)
            levha(st, sayfa)
                .frame(height: min(80 * vw, 44 * vh))
            notMetni(st)
                .frame(maxHeight: .infinity)
        }
        .padding(.bottom, altPay - 4)
    }

    // MARK: Öğeler

    /// `.plate`: görsel (biçimi, çerçevesi, odağı) ve `margin` türünde yanında dikey tarih
    private func levha(_ st: KitapStili, _ s: AkimKitabi.Sayfa) -> some View {
        GeometryReader { g in
            let b = gorselBoyutu(st, s, g.size)
            ZStack(alignment: Alignment(horizontal: st.gorselHiza, vertical: .center)) {
                Color.clear
                gorsel(st, b)
                    .padding(.leading, st.gorselSolPay * w)
            }
            .frame(width: g.size.width, height: g.size.height)
            .overlay(alignment: AkimKitabi.cift(sira) ? .trailing : .leading) {
                if AkimKitabi.tarihYanda(s) {
                    dikeyTarih(st, g.size.height)
                        .padding(AkimKitabi.cift(sira) ? .trailing : .leading, (AkimKitabi.cift(sira) ? 0.09 : 0.075) * w - 8)
                }
            }
        }
    }

    private func gorselBoyutu(_ st: KitapStili, _ s: AkimKitabi.Sayfa, _ alan: CGSize) -> CGSize {
        if s.tur == .yuvarlak {
            let d = min(st.gorselGenislik * w, 42 * vh, alan.height)
            return CGSize(width: d, height: d)
        }
        let en = st.gorselGenislik * w
        switch st.gorselYukseklik {
        case .dolu: return CGSize(width: en, height: alan.height)
        case .oran(let o): return CGSize(width: en, height: alan.height * o)
        case .sabit(let v): return CGSize(width: en, height: min(v, alan.height))
        }
    }

    private func gorsel(_ st: KitapStili, _ b: CGSize) -> some View {
        UzakGorsel(url: kapak.url, icerik: st.sigdir ? .fit : .fill, yedek: kapak.yedek, odak: st.sigdir ? nil : st.odak)
            .frame(width: b.width, height: b.height)
            .scaleEffect(st.olcek, anchor: st.olcekMerkezi)
            .frame(width: b.width, height: b.height)
            .background(st.sigdir ? Color.clear : KitapStili.renk("322e26").opacity(0.07))
            .clipShape(KitapSekli(sekil: st.sekil))
            .mask { solmaMaskesi(st.sekil) }
            .overlay { cerceve(st) }
            .saturation(oynar && !basladi ? 0.38 : 1)
            .modifier(SoldanAcilis(p: oynar && !basladi ? 0 : 1))
            .animation(oynar ? .timingCurve(0.34, 0.06, 0.17, 1, duration: 1.14).delay(0.13) : nil, value: basladi)
            .rotationEffect(.degrees(st.donme))
            .accessibilityHidden(true)
    }

    @ViewBuilder private func solmaMaskesi(_ s: KitapStili.Sekil) -> some View {
        switch s {
        case .altSolma:
            LinearGradient(stops: [.init(color: .black, location: 0.8), .init(color: .clear, location: 1)], startPoint: .top, endPoint: .bottom)
        case .ortaSolma:
            EllipticalGradient(stops: [.init(color: .black, location: 0.62), .init(color: .clear, location: 1)])
        default:
            Rectangle()
        }
    }

    @ViewBuilder private func cerceve(_ st: KitapStili) -> some View {
        if let c = st.cerceve {
            ZStack {
                KitapSekli(sekil: st.sekil).stroke(c.renk, lineWidth: c.kalinlik).padding(-c.pay)
                if c.cift {
                    KitapSekli(sekil: st.sekil).stroke(c.renk, lineWidth: c.kalinlik).padding(-c.pay - 2)
                }
            }
        }
    }

    /// `.edge` (yatay): nokta, yıllar, solan çizgi; `round`'da iki yanda kısa çizgi, ortada
    private func yatayTarih(_ st: KitapStili) -> some View {
        let renk = st.koyu || sayfa.tur == .kapak ? st.yazi : st.murekkep
        return HStack(spacing: 12) {
            if st.tarihOrtali {
                Rectangle().fill(renk.opacity(0.4)).frame(width: 36, height: 1)
            } else {
                Circle().fill(renk).frame(width: 6, height: 6)
            }
            Text(tarih).font(Yazi.sans(11, stil: .caption2)).tracking(11 * 0.18).monospacedDigit()
                .lineLimit(1).fixedSize()
            if st.tarihOrtali {
                Rectangle().fill(renk.opacity(0.4)).frame(width: 36, height: 1)
            } else {
                Rectangle().fill(renk.opacity(0.38)).frame(height: 1)
            }
        }
        .foregroundStyle(renk)
        .frame(maxWidth: st.tarihOrtali ? CGFloat.infinity : nil, alignment: .center)
        .padding(.leading, max(st.solPay, st.tarihSolPay) * w)
        .padding(.trailing, st.sagPay * w)
        .modifier(AlttanAcilis(p: oynar && !basladi ? 0 : 1, yukaridan: true))
        .animation(oynar ? .timingCurve(0.37, 0.06, 0.22, 1, duration: 0.82) : nil, value: basladi)
        .accessibilityHidden(true)
    }

    /// `margin` sayfasının dikey tarihi: tekte aşağıdan yukarı okunur (solda), çiftte yukarıdan aşağı (sağda)
    private func dikeyTarih(_ st: KitapStili, _ yukseklik: CGFloat) -> some View {
        let cift = AkimKitabi.cift(sira)
        return DikeyYerlesim {
            HStack(spacing: 15) {
                Circle().fill(st.murekkep).frame(width: 6, height: 6)
                Text(tarih).font(Yazi.sans(12, stil: .caption2)).tracking(12 * 0.15).monospacedDigit().lineLimit(1).fixedSize()
                Rectangle().fill(st.murekkep.opacity(0.38)).frame(height: 1)
            }
            .foregroundStyle(st.murekkep)
            .rotationEffect(.degrees(cift ? 90 : -90))
        }
        .frame(width: 16, height: yukseklik)
        // Tarih çizgisi aşağıdan yukarı uzar (820 ms)
        .modifier(AlttanAcilis(p: oynar && !basladi ? 0 : 1, yukaridan: false))
        .animation(oynar ? .timingCurve(0.37, 0.06, 0.22, 1, duration: 0.82) : nil, value: basladi)
        .accessibilityHidden(true)
    }

    private func baslikYazisi(_ st: KitapStili) -> some View {
        let ad = st.buyukHarf ? salon.ad.uppercased(with: Locale(identifier: "tr_TR")) : salon.ad
        return Text(ad)
            .font(st.font(st.boyut))
            .tracking(st.aralik * st.boyut)
            .foregroundStyle(st.baslikKutusu ? KitapStili.renk("fff6df") : st.baslikRengi)
            .multilineTextAlignment(st.baslikOrtali ? .center : .leading)
            .lineLimit(3)
            .minimumScaleFactor(0.6)
            .frame(maxWidth: st.baslikEnFazla.map { $0 * st.boyut * 0.62 })
            .padding(.horizontal, st.baslikKutusu ? 9 : 0)
            .background(st.baslikKutusu ? KitapStili.renk("191916") : Color.clear)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Sağdaki simge: açık akımda ↗ halkası (36 pt), kilitlide "Kilitli"
    @ViewBuilder private func simge(_ st: KitapStili) -> some View {
        if !salon.acik {
            Text("Kilitli").font(Yazi.sans(11, stil: .caption2)).foregroundStyle(st.koyu || sayfa.tur == .kapak ? st.yazi : st.murekkep)
        } else if !st.simgeGizli {
            Image(systemName: "arrow.up.right")
                .font(.system(size: 13, weight: .light))
                .foregroundStyle(st.koyu || sayfa.tur == .kapak ? st.yazi : st.murekkep)
                .frame(width: 36, height: 36)
                .overlay(Circle().stroke((st.koyu || sayfa.tur == .kapak ? st.yazi : KitapStili.renk("30211d")).opacity(0.31), lineWidth: 1))
                .opacity(oynar && !basladi ? 0 : 1)
                .animation(oynar ? egri.delay(0.69) : nil, value: basladi)
        }
    }

    /// `.heading`: başlık ve simge; ortalı ya da iki uçta
    private func baslik(_ st: KitapStili) -> some View {
        HStack(alignment: .center, spacing: 10) {
            if st.baslikOrtali { Spacer(minLength: 0) }
            baslikYazisi(st)
                .modifier(AlttanAcilis(p: oynar && !basladi ? 0 : 1, yukaridan: true))
                .offset(y: oynar && !basladi ? 12 : 0)
                .opacity(oynar && !basladi ? 0 : 1)
                .animation(oynar ? .timingCurve(0.25, 0.68, 0.22, 1, duration: 0.64).delay(0.435) : nil, value: basladi)
            Spacer(minLength: 0)
            simge(st)
        }
        .rotationEffect(.degrees(st.baslikDonme))
        .padding(.vertical, st.baslikCizgisi == .ustAlt ? 1.5 * vh : 0)
        .overlay(alignment: .top) {
            if st.baslikCizgisi == .ustAlt { Rectangle().fill(KitapStili.renk("3f413b").opacity(0.47)).frame(height: 1) }
        }
        .overlay(alignment: .bottom) {
            if st.baslikCizgisi == .ustAlt { Rectangle().fill(KitapStili.renk("3f413b").opacity(0.47)).frame(height: 1) }
        }
        .padding(.leading, st.baslikCizgisi == .sol ? 21 : 0)
        .overlay(alignment: .leading) {
            if st.baslikCizgisi == .sol { Rectangle().fill(KitapStili.renk("903730")).frame(width: 7) }
        }
        .padding(.leading, st.solPay * w)
        .padding(.trailing, st.sagPay * w)
    }

    /// `elongated` ve `print`: başlık sağda dikey (birincide aşağıdan yukarı, ortada; ikincide yukarıdan aşağı, üstte)
    private func dikeyBaslik(_ st: KitapStili, _ s: AkimKitabi.Sayfa) -> some View {
        let uzun = s.yon == .elongated
        return VStack(spacing: 0) {
            DikeyYerlesim {
                HStack(spacing: 10) {
                    baslikYazisi(st).fixedSize()
                    if uzun { Spacer(minLength: 0) }
                    simge(st)
                }
                .rotationEffect(.degrees(uzun ? -90 : 90))
            }
            .frame(height: h * (uzun ? 0.53 : 0.57), alignment: .top)
            Spacer(minLength: 0)
        }
        .padding(.top, h * (uzun ? 0.12 : 0.04))
        .padding(.trailing, w * (uzun ? 0.09 : 0.08))
        .frame(width: w, height: h, alignment: .topTrailing)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// `.note`: Newsreader, en çok ~31 harf genişliğinde
    private func notMetni(_ st: KitapStili) -> some View {
        let boy = min(max(14, 2.12 * vh), 19)
        return Text(sayfa.not ?? KemerYayi.durum(salon))
            .font(Yazi.okuma(boy, stil: .body))
            .lineSpacing(boy * 0.35)
            .foregroundStyle(st.notRengi)
            .multilineTextAlignment(st.notHiza)
            .frame(maxWidth: boy * 15.5, alignment: st.notCercevesi)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: st.notCercevesi)
            .padding(.leading, (st.solPay + st.notSolPay) * w)
            .padding(.trailing, st.sagPay * w)
            .opacity(oynar && !basladi ? 0 : 1)
            .offset(y: oynar && !basladi ? 8 : 0)
            .animation(oynar ? egri.delay(0.68) : nil, value: basladi)
            .accessibilityHidden(true)
    }

    /// `.turn`: "01 / 28 ———— Sonraki akım ↓" (sonda "Başa dön ↑")
    private func dip(_ st: KitapStili) -> some View {
        let d = AkimKitabi.dip(sira, adet: adet)
        let acikYazi = st.koyu || sayfa.tur == .kapak
        let renk = acikYazi ? KitapStili.renk("fff9ea") : st.murekkep
        return Button(action: cevir) {
            HStack(spacing: 14) {
                Text(d.sayi).font(Yazi.sans(11, stil: .caption2)).tracking(11 * 0.12).monospacedDigit()
                Rectangle().fill(acikYazi ? Color.white.opacity(0.4) : KitapStili.renk("402f23").opacity(0.17)).frame(height: 1)
                Text(d.eylem).font(Yazi.serif(15, italik: true, stil: .footnote))
                Image(systemName: "arrow.down").font(.system(size: 13, weight: .light))
                    .rotationEffect(.degrees(sira == adet - 1 ? 180 : 0))
            }
            .foregroundStyle(renk)
            .frame(height: CGFloat(olcu.dip))
            .padding(.horizontal, 0.08 * w)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(d.eylem)
        .accessibilityValue(d.sayi)
        .opacity(oynar && !basladi ? 0 : 1)
        .offset(y: oynar && !basladi ? 5 : 0)
        .animation(oynar ? egri.delay(0.845) : nil, value: basladi)
    }
}

// MARK: Yardımcılar

/// Döndürülmüş içeriği dikey yerleştirir: içeriğe yüksekliği genişlik olarak önerir, kendisi enine-boyuna yer kaplar.
/// İçerik `.rotationEffect(±90°)` ile döndürülür.
private struct DikeyYerlesim: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let s = subviews.first else { return .zero }
        let b = s.sizeThatFits(ProposedViewSize(width: proposal.height, height: proposal.width))
        return CGSize(width: b.height, height: b.width)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let s = subviews.first else { return }
        let b = s.sizeThatFits(ProposedViewSize(width: proposal.height, height: proposal.width))
        s.place(at: CGPoint(x: bounds.midX, y: bounds.midY), anchor: .center, proposal: ProposedViewSize(b))
    }
}

/// Açılışta resmi soldan sağa açan yumuşak kenarlı maske (`mask-position` 100% → 0%)
private struct SoldanAcilis: ViewModifier, Animatable {
    var p: Double
    var animatableData: Double {
        get { p }
        set { p = newValue }
    }

    func body(content: Content) -> some View {
        if p >= 1 {
            content
        } else {
            // Kenar soldan sağa yürür: solu görünür, sağı saydam (kenar genişliği %16)
            let e = -0.16 + 1.32 * p
            content.mask {
                LinearGradient(stops: KitapMaskesi.duraklar((e - 0.08)...(e + 0.08), ters: true),
                               startPoint: .leading, endPoint: .trailing)
            }
        }
    }
}

/// Açılışta bir öğeyi sert kenarla açar: aşağıdan yukarı (`yukaridan == false`) ya da yukarıdan aşağı
private struct AlttanAcilis: ViewModifier, Animatable {
    var p: Double
    let yukaridan: Bool
    var animatableData: Double {
        get { p }
        set { p = newValue }
    }

    func body(content: Content) -> some View {
        if p >= 1 {
            content
        } else {
            content.mask {
                GeometryReader { g in
                    Rectangle()
                        .frame(height: g.size.height * max(0, p))
                        .frame(width: g.size.width, height: g.size.height, alignment: yukaridan ? .top : .bottom)
                }
            }
        }
    }
}

// MARK: Kaydırıcı

/// Sağ kenar kaydırıcısı (`.scrub`): ince çizgi, koyu tutamak; sürüklerken yanında akımın adı, yılları ve sırası
private struct KitapKaydiricisi: View {
    let adlar: [String]
    let tarihler: [String]
    let gecerli: Int
    let secim: Int?
    /// Ekranın yüksekliği (prototipin svh'si)
    let ekranH: CGFloat
    let kaydir: (Int) -> Void
    let bitti: (Int?) -> Void

    private var adet: Int { adlar.count }

    var body: some View {
        let ust = max(0, ekranH * 0.18 - 70)
        let boy = ekranH * 0.43
        let i = secim ?? gecerli
        let y = boy * CGFloat(i) / CGFloat(max(adet - 1, 1))
        ZStack(alignment: .topTrailing) {
            Rectangle().fill(KitapStili.renk("37251b").opacity(0.27)).frame(width: 1, height: boy)
                .shadow(color: .white, radius: 1).padding(.trailing, 9)
            Capsule().fill(KitapStili.renk("42332b")).frame(width: 4, height: 26)
                .overlay(Capsule().stroke(Color.white.opacity(0.6), lineWidth: 1))
                .offset(y: y - 13).padding(.trailing, 7)
            if let s = secim {
                VStack(alignment: .leading, spacing: 5) {
                    Text(AkimKitabi.ipucu(tarih: tarihler[s], s, adet: adet))
                        .font(Yazi.sans(12, stil: .caption1)).foregroundStyle(KitapStili.renk("e4cfbc"))
                    Text(adlar[s]).font(Yazi.serif(21, stil: .title3)).foregroundStyle(KitapStili.renk("fffaf1"))
                        .lineLimit(2)
                }
                .padding(.vertical, 14).padding(.horizontal, 18)
                .frame(minWidth: 190, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 8).fill(KitapStili.renk("24201d").opacity(0.96)))
                .shadow(color: KitapStili.renk("241a16").opacity(0.2), radius: 15, y: 8)
                .fixedSize()
                .alignmentGuide(.top) { d in d.height / 2 - y }
                .padding(.trailing, 35)
                .allowsHitTesting(false)
            }
        }
        .frame(width: 260, height: boy, alignment: .topTrailing)
        .contentShape(Rectangle().offset(x: 232).size(width: 28, height: boy))
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { v in kaydir(AkimKitabi.kaydirici(Double(v.location.y / boy), adet: adet)) }
                .onEnded { _ in bitti(secim) }
        )
        .padding(.top, ust)
        .accessibilityElement()
        .accessibilityLabel("Akıma git")
        .accessibilityValue(adlar.indices.contains(i) ? "\(adlar[i]), \(i + 1) / \(adet)" : "")
        .accessibilityAdjustableAction { yon in
            let h = min(max(gecerli + (yon == .increment ? 1 : -1), 0), adet - 1)
            bitti(h)
        }
    }
}

// MARK: Dizin

/// "Akım dizini" (`dialog`): arama ("Akım veya yıl ara"), küçük kapaklı satırlar; geçerli akım kırmızı ve italik
private struct AkimDizini: View {
    let adlar: [String]
    let tarihler: [String]
    let pullar: [URL?]
    let gecerli: Int
    let sec: (Int) -> Void
    let kapat: () -> Void
    @State private var sorgu = ""

    var body: some View {
        let sonuc = AkimKitabi.ara(adlar: adlar, tarihler: tarihler, sorgu)
        let murekkep = KitapStili.renk("231d18")
        VStack(spacing: 0) {
            HStack {
                Text("Akım dizini").font(Yazi.serif(25, stil: .title2)).accessibilityAddTraits(.isHeader)
                Spacer()
                Button(action: kapat) {
                    GaleriIkon(simge: .kapat, boyut: 18, kalinlik: 1.4).frame(width: 42, height: 42).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Kapat")
            }
            TextField("Akım veya yıl ara", text: $sorgu)
                .font(Yazi.sans(16))
                .autocorrectionDisabled()
                .submitLabel(.search)
                .padding(13)
                .background(RoundedRectangle(cornerRadius: 9).fill(KitapStili.renk("eae5db")))
                .padding(.vertical, 12)
            ScrollViewReader { kaydir in
                ScrollView {
                    LazyVStack(spacing: 0) {
                        Color.clear.frame(height: 0).id("dizin")
                        ForEach(sonuc, id: \.self) { i in
                            Button { sec(i) } label: {
                                HStack(spacing: 13) {
                                    UzakGorsel(url: pullar[i], icerik: .fill).frame(width: 35, height: 44).clipped()
                                    Text(adlar[i])
                                        .font(Yazi.serif(19, italik: i == gecerli, stil: .body))
                                        .foregroundStyle(i == gecerli ? KitapStili.renk("8b3625") : murekkep)
                                        .multilineTextAlignment(.leading)
                                    Spacer(minLength: 8)
                                    Text(tarihler[i]).font(Yazi.sans(11, stil: .caption2)).monospacedDigit().lineLimit(1)
                                }
                                .padding(.vertical, 8)
                                .frame(minHeight: 58)
                                .overlay(alignment: .bottom) { Rectangle().fill(KitapStili.renk("322819").opacity(0.13)).frame(height: 1) }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .id(i)
                            .accessibilityAddTraits(i == gecerli ? .isSelected : [])
                        }
                        if sonuc.isEmpty {
                            Text("Eşleşen akım bulunamadı.").font(Yazi.okuma(17)).padding(.top, 16)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(.bottom, 30)
                }
                .scrollIndicators(.hidden)
                .scrollDismissesKeyboard(.immediately)
                .onAppear { kaydir.scrollTo(gecerli, anchor: .center) }
                .onChange(of: sorgu) { _, _ in kaydir.scrollTo("dizin", anchor: .top) }
                #if DEBUG
                .task { await GaleriKarsilastirma.kaydir(kaydir, "dizin") }
                #endif
            }
        }
        .foregroundStyle(murekkep)
        .padding(.horizontal, 22)
        .padding(.top, 20)
        .presentationDetents([.fraction(0.82)])
        .presentationCornerRadius(20)
        .presentationBackground(KitapStili.renk("f8f4ec"))
        .presentationDragIndicator(.hidden)
    }
}
