// Kaynak: sanat-atlasi js/ekranlar/zaman.js (zamanSayfasi, cetvelHtml, guncelle, satirHtml, olaylariBagla),
// js/zaman.js (akimlaraAyir), css/app.css (.zm-panel, .zm-okur, .zm-adim, .zm-yil, .zm-cetvel, .zm-olcek, .zm-cubuklar,
// .zm-centik*, .zm-ibre, .zm-ipucu, .zm-grup, .zm-akim, .zm-nokta, .zm-satir*, .zm-kare, .zm-hayat, .zm-bos) @ a866b86
// Z7b: Claude-Galeri 05-Zaman (zm.png, year.png, Zaman.js `timeline`, Zaman.css `.lives`): yeşil sayfa, büyük yıl,
// yapışmayan panel, akım grupları yerine "Aynı çağda" yaşam çizgileri (aynı ölçek, kırmızı yıl işareti, bilinmeyen "?").
// Sitede Zaman Galeri'nin dördüncü sekmesidir (`gozAtUst('zaman')`); burada da GaleriSekmesi'nin `GaleriYolu.zaman`'ı açar.
import SwiftUI
import NoraCekirdek

struct ZamanEkrani: View {
    let katalog: SiteKatalogu
    let ilerleme: Ilerleme
    let ust: GaleriUst
    let sanatciAc: (String) -> Void
    /// Z7a: seçili yıl Galeri'de tutulur; bölümler arasında gidip gelince korunur
    @Binding var yil: Int
    @State private var suruklemeBasi: Int?
    /// Yıl girişi (Nora-Inceleme 10, sitede yok): yıla dokununca sayı klavyesiyle yıl yazılır
    @State private var yilGirisi = false
    @State private var girilen = ""
    @State private var gecersiz = false
    /// Çizgilerin açılışı her yıl değişiminde yeniden oynar (Zaman.js: `render` → `play(b, clipPath…)`)
    @State private var cizgiTuru = 0
    @Environment(\.accessibilityReduceMotion) private var sistemHareketAz
    private let cubuklar: [ZamanKadrani.Cubuk]
    @Environment(TemaDeposu.self) private var tema

    /// `PX`: cetvelde bir yıl; `CUBUK_EN_YUKSEK`
    private let px: CGFloat = 4
    private let cubukEnYuksek = 30.0

    init(katalog: SiteKatalogu, ilerleme: Ilerleme, ust: GaleriUst, yil: Binding<Int>, sanatciAc: @escaping (String) -> Void) {
        self.katalog = katalog
        self.ilerleme = ilerleme
        self.ust = ust
        self.sanatciAc = sanatciAc
        _yil = yil
        cubuklar = ZamanKadrani.yogunluk(katalog.sanatcilar, islenen: ilerleme.islenenKume)
    }

    private var r: TemaRenkleri { tema.renkler }

    /// Zaman'ın yeşil sayfası (Zaman.css): açık temada kâğıt yeşili, koyu temada temanın zemininden
    private var z: ZamanRenkleri { ZamanRenkleri(r) }
    private var sakin: Bool { HareketAzaltildi.mi(sistemHareketAz, tema) }

    var body: some View {
        let liste = ZamanKadrani.yasayanlar(katalog.sanatcilar, yil: yil)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ust.padding(.horizontal, BenOlcu.yan).padding(.top, 12)
                // `.zm-panel { position: relative }`: panel yapışmaz, sayfayla kayar
                panel(liste.count)
                VStack(alignment: .leading, spacing: 0) {
                    if liste.isEmpty {
                        Text("Bu yıl için kayıtlı sanatçı yok. Cetveli biraz kaydır.")
                            .font(Yazi.sans(15)).foregroundStyle(Color(z.ikincil))
                            .multilineTextAlignment(.center).frame(maxWidth: .infinity)
                            .padding(.vertical, 28).padding(.horizontal, 4)
                    } else {
                        ayniCagda(liste)
                    }
                }
                .padding(.bottom, 24)
                .padding(.horizontal, BenOlcu.yan)
            }
        }
        .scrollIndicators(.hidden)
        .background(Color(z.zemin).ignoresSafeArea())
        .foregroundStyle(Color(z.metin))
        .onChange(of: yil) { _, _ in cizgiTuru += 1 }
        #if DEBUG && targetEnvironment(simulator)
        .task {
            if YolculukProva.ad == "zaman" {
                try? await Task.sleep(for: .seconds(3))
                YolculukProva.hazir("zaman")
            }
        }
        #endif
    }

    // MARK: Aynı çağda

    /// `.lives`: italik başlık (26), açıklama (12/1.45), eksenin iki ucu (12), sonra her sanatçının satırı
    private func ayniCagda(_ liste: [ZamanKadrani.Yasam]) -> some View {
        let eksen = ZamanKadrani.cagEkseni(liste, yil: yil)
        return VStack(alignment: .leading, spacing: 0) {
            Text("Aynı çağda").font(Yazi.serif(28, italik: true, stil: .title2))
                .foregroundStyle(Color(z.metin))
                .padding(.top, 22).padding(.bottom, 14)
                .accessibilityAddTraits(.isHeader)
            Text("Çizgiler yaşam sürelerini, kırmızı işaret seçtiğin yılı gösterir.")
                .font(Yazi.sans(12.5, stil: .footnote)).lineSpacing(3)
                .foregroundStyle(Color(z.ikincil))
                .padding(.bottom, 15)
            HStack {
                Text(String(eksen.lowerBound))
                Spacer()
                Text(String(eksen.upperBound))
            }
            .font(Yazi.sans(12, stil: .caption1)).monospacedDigit()
            .foregroundStyle(Color(z.yesil))
            .padding(.bottom, 6)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Ölçek \(eksen.lowerBound) ile \(eksen.upperBound) arası")
            ForEach(Array(liste.enumerated()), id: \.element.id) { i, x in
                satir(x, ZamanKadrani.cizgi(x.sanatci, yil: yil, eksen: eksen), sira: i)
            }
        }
    }

    // MARK: Panel (Z7b: `.zm-panel` yapışmaz, sayfanın zemininde; alt çizgi)

    private func panel(_ sayi: Int) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                adim(-10)
                // Z7b `.zm-yil b`: yeşil, min(19vw, 9svh) Bodoni yıl (≈ 76); etiket ve sayı yeşil tonlarda
                VStack(spacing: 8) {
                    VurguEtiket(ZamanKadrani.evre(yil), renk: z.yesil)
                    Button {
                        girilen = ""
                        yilGirisi = true
                    } label: {
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text(String(yil)).font(Yazi.serif(76, stil: .largeTitle)).monospacedDigit()
                                .lineLimit(1).minimumScaleFactor(0.6)
                                .foregroundStyle(Color(z.yesil))
                                .contentTransition(.numericText())
                            Image(systemName: "chevron.down").font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(Color(z.ikincil))
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Yıl \(yil)")
                    .accessibilityHint("Yıl yazmak için dokun")
                    (Text("\(sayi)").font(Yazi.sans(13, agirlik: 700)).foregroundColor(Color(z.yesil))
                     + Text(" sanatçı hayatta").font(Yazi.sans(13)).foregroundColor(Color(z.ikincil)))
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .contain)
                adim(10)
            }
            .padding(.horizontal, BenOlcu.yan)
            cetvel.padding(.top, 10)
        }
        .padding(.top, 14).padding(.bottom, 4)
        .alert("Yıl gir", isPresented: $yilGirisi) {
            TextField("Örneğin 1656", text: $girilen).keyboardType(.numberPad)
            Button("Git") { yilaGit() }
            Button("Vazgeç", role: .cancel) {}
        } message: {
            Text("\(ZamanKadrani.aralik.lowerBound) ile \(ZamanKadrani.aralik.upperBound) arası bir yıl.")
        }
        .alert("Bu yıl cetvelde yok", isPresented: $gecersiz) {
            Button("Yeniden yaz") { girilen = ""; yilGirisi = true }
            Button("Tamam", role: .cancel) {}
        } message: {
            Text("Zaman cetveli \(ZamanKadrani.aralik.lowerBound) ile \(ZamanKadrani.aralik.upperBound) arasını kapsar.")
        }
        .overlay(alignment: .bottom) { Rectangle().fill(Color(z.cizgi)).frame(height: 1) }
    }

    /// `.zm-olcek` (64 yükseklik): çubuklar alttan 30'da, çentik çizgisi alttan 30'da (22 + 8), yüzyıl yazıları altında;
    /// `.zm-ibre`: ortada pirinç çizgi (alttan 22, 40 boy) ve ucunda 11 pt elmas. Kenarlar %14'te solar (`mask`).
    private var cetvel: some View {
        GeometryReader { g in
            Canvas { baglam, boyut in
                let orta = boyut.width / 2
                let enCok = Double(max(1, cubuklar.map(\.sayi).max() ?? 1))
                let taban: CGFloat = 34
                for c in cubuklar where c.sayi > 0 {
                    let x = orta + CGFloat(c.id - yil) * px + 1
                    guard x > -50 && x < boyut.width + 10 else { continue }
                    let h = CGFloat(3 + (Double(cubukEnYuksek - 3) * Double(c.sayi) / enCok).rounded())
                    let renk = Color(GaleriRenk.akim(katalog, c.akim ?? ""), c.acik ? 0.85 : 0.25)
                    let yol = Path(roundedRect: CGRect(x: x, y: taban - h, width: 10 * px - 2, height: h),
                                   cornerRadii: .init(topLeading: 2, bottomLeading: 0, bottomTrailing: 0, topTrailing: 2))
                    baglam.fill(yol, with: .color(renk))
                }
                baglam.fill(Path(CGRect(x: 0, y: taban, width: boyut.width, height: 1)), with: .color(Color(r.murekkep3)))
                for y in stride(from: 1250, through: 2000, by: 10) {
                    let x = orta + CGFloat(y - yil) * px
                    guard x > -30 && x < boyut.width + 30 else { continue }
                    let buyuk = y % 100 == 0, ortaCentik = y % 50 == 0
                    let h: CGFloat = buyuk ? 10 : ortaCentik ? 7 : 4
                    let renk = buyuk ? r.murekkep : ortaCentik ? r.murekkep2 : r.murekkep3
                    baglam.fill(Path(CGRect(x: x, y: taban, width: 1, height: h)), with: .color(Color(renk)))
                    if buyuk {
                        baglam.draw(Text(String(y)).font(Yazi.sans(11, agirlik: 500)).monospacedDigit()
                                        .foregroundColor(Color(r.murekkep2)),
                                    at: CGPoint(x: x, y: taban + 12), anchor: .top)
                    }
                }
            }
            .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.14),
                                         .init(color: .black, location: 0.86), .init(color: .clear, location: 1)],
                                 startPoint: .leading, endPoint: .trailing))
            .overlay {
                // ibre: alttan 22, 40 boy; elmas üst ucunda
                let x = g.size.width / 2
                ZStack {
                    // Z7b: işaret kırmızı (zm.png), yaşam çizgilerindeki işaretle aynı renk
                    Rectangle().fill(Color(z.isaret)).frame(width: 1, height: 40).position(x: x + 0.5, y: 64 - 22 - 20)
                    Rectangle().fill(Color(z.isaret)).frame(width: 11, height: 11).rotationEffect(.degrees(45))
                        .position(x: x + 0.5, y: 64 - 22 - 40 + 0.5)
                }
                .allowsHitTesting(false)
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { v in
                let bas = suruklemeBasi ?? yil
                suruklemeBasi = bas
                yil = ZamanKadrani.sinirla(Double(bas) - Double(v.translation.width) / Double(px))
            }.onEnded { v in
                // cetvelde dokunulan yıl ibrenin altına gelir
                if abs(v.translation.width) < 3 {
                    let hedef = ZamanKadrani.sinirla(Double(yil) + Double(v.location.x - g.size.width / 2) / Double(px))
                    withAnimation(tema.ayar.hareketAzaltilmis ? nil : .easeOut(duration: 0.3)) { yil = hedef }
                }
                suruklemeBasi = nil
            })
        }
        .frame(height: 64)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Yıl").accessibilityValue("\(yil)")
        .accessibilityAdjustableAction { yon in yil = ZamanKadrani.sinirla(Double(yil + (yon == .increment ? 1 : -1))) }
    }

    private func yilaGit() {
        guard let y = ZamanKadrani.yilCoz(girilen) else {
            if !girilen.trimmingCharacters(in: .whitespaces).isEmpty { gecersiz = true }
            return
        }
        withAnimation(tema.ayar.hareketAzaltilmis ? nil : .easeOut(duration: 0.3)) { yil = y }
    }

    /// `.zm-adim`: 44, 1 px `--border`, saydam zemin, `--ink`; ikon 22 / 1.6
    private func adim(_ fark: Int) -> some View {
        Button {
            withAnimation(tema.ayar.hareketAzaltilmis ? nil : .easeOut(duration: 0.3)) { yil = ZamanKadrani.sinirla(Double(yil + fark)) }
        } label: {
            // Nora-Inceleme 10: okun adımı yazılı ("−10 yıl" / "+10 yıl")
            VStack(spacing: 4) {
                // Z7b `.zm-adim`: 54 pt daire, yeşilimsi kenar (#274b40 %33)
                GaleriIkon(simge: fark < 0 ? .geri : .ileri, boyut: 22, kalinlik: 1.5)
                    .foregroundStyle(Color(z.yesil))
                    .frame(width: 54, height: 54)
                    .overlay(Circle().strokeBorder(Color(z.yesil, 0.33), lineWidth: 1))
                Text(fark < 0 ? "−\(-fark) yıl" : "+\(fark) yıl")
                    .font(Yazi.sans(11, agirlik: 500)).monospacedDigit().foregroundStyle(Color(z.ikincil))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(fark < 0 ? "10 yıl geri" : "10 yıl ileri")
    }

    // MARK: Satır

    /// `.life`: yuvarlak 34 pt görsel, ad (21 Bodoni), sağda yıllar (11, "?" bilinmeyen); altında 5 pt iz, dolu çizgi
    /// (bilinmeyen uç solarak) ve seçili yılda 2 × 11 kırmızı işaret. Açık sanatçıya dokununca profil; kilitliyse
    /// görsel boş, yıllar yerine "Konu n'de açılır", çizgi soluk.
    private func satir(_ x: ZamanKadrani.Yasam, _ c: ZamanKadrani.Cizgi, sira: Int) -> some View {
        let s = x.sanatci
        let acik = ilerleme.islenenKume.contains(s.konu ?? -1)
        let govde = VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Circle().fill(Color(r.yuzey))
                    .overlay {
                        if acik { UzakGorsel(url: katalog.kucukGorselAdresi(s.id, genislik: 200, kotuler: ilerleme.kotuGorseller), icerik: .fill) }
                    }
                    .frame(width: 40, height: 40).clipShape(Circle())
                    .opacity(acik ? 1 : 0.5)
                    .accessibilityHidden(true)
                Text(katalog.bilinenAd(s.id) ?? s.ad).font(Yazi.serif(21, stil: .title3)).lineLimit(1).minimumScaleFactor(0.8)
                    .foregroundStyle(Color(acik ? z.metin : z.ikincil))
                Spacer(minLength: 8)
                if acik {
                    Text(ZamanKadrani.yillar(s)).font(Yazi.sans(12, stil: .caption1)).monospacedDigit().lineLimit(1)
                        .foregroundStyle(Color(z.ikincil))
                } else {
                    HStack(spacing: 4) {
                        GaleriIkon(simge: .kilit, boyut: 12, kalinlik: 1.8)
                        Text("Konu \(SiteYazisi.bulunmaEki(s.konu ?? 0)) açılır").lineLimit(1)
                    }
                    .font(Yazi.sans(12, stil: .caption1)).foregroundStyle(Color(z.ikincil))
                }
            }
            YasamCizgisi(cizgi: c, renkler: z, soluk: !acik, gecikme: Double(min(sira, 7)) * 0.04,
                         oynat: !sakin && sira < 7, tur: cizgiTuru)
                .frame(height: 11)
        }
        .padding(.top, 12).padding(.bottom, 12)
        .overlay(alignment: .top) { Rectangle().fill(Color(z.cizgi)).frame(height: 1) }
        return Group {
            if acik {
                Button { sanatciAc(s.id) } label: { govde.contentShape(Rectangle()) }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(katalog.bilinenAd(s.id) ?? s.ad)
                    .accessibilityValue(erisimYillari(s) + ", " + x.yas(yil))
                    .accessibilityAddTraits(.isButton)
            } else {
                govde.accessibilityElement(children: .combine)
            }
        }
    }

    /// VoiceOver: "doğumu bilinmiyor – 1416" yerine okunur biçim
    private func erisimYillari(_ s: Sanatci) -> String {
        (s.dogum.map { "\($0)" } ?? "doğum yılı bilinmiyor") + " – " + (s.olum.map { "\($0)" } ?? "ölüm yılı bilinmiyor")
    }
}

/// Zaman'ın renkleri (Zaman.css): yeşil yazı, çizgi #317364, iz #cddbd4, işaret #8c3f2b. Koyu temada aynı tonların açığı.
struct ZamanRenkleri {
    let zemin, metin, yesil, ikincil, dolgu, iz, isaret, cizgi: RGBA
    init(_ r: TemaRenkleri) {
        if r.koyu {
            zemin = GaleriRenk.karis(RGBA(0x31 / 255.0, 0x73 / 255.0, 0x64 / 255.0), r.zemin, 0.08)
            metin = r.murekkep
            yesil = RGBA(0xa9 / 255.0, 0xd3 / 255.0, 0xc3 / 255.0)
            ikincil = r.murekkep2
            dolgu = RGBA(0x5f / 255.0, 0xa8 / 255.0, 0x92 / 255.0)
            iz = RGBA(1, 1, 1, 0.12)
            isaret = RGBA(0xd9 / 255.0, 0x80 / 255.0, 0x6a / 255.0)
            cizgi = RGBA(1, 1, 1, 0.09)
        } else {
            zemin = RGBA(0xe7 / 255.0, 0xee / 255.0, 0xe9 / 255.0)
            metin = RGBA(0x21 / 255.0, 0x3d / 255.0, 0x35 / 255.0)
            yesil = RGBA(0x23 / 255.0, 0x4a / 255.0, 0x40 / 255.0)
            ikincil = RGBA(0x45 / 255.0, 0x66 / 255.0, 0x5d / 255.0)
            dolgu = RGBA(0x31 / 255.0, 0x73 / 255.0, 0x64 / 255.0)
            iz = RGBA(0xcd / 255.0, 0xdb / 255.0, 0xd4 / 255.0)
            isaret = RGBA(0x8c / 255.0, 0x3f / 255.0, 0x2b / 255.0)
            cizgi = RGBA(0x1f / 255.0, 0x39 / 255.0, 0x30 / 255.0, 0.11)
        }
    }
}

/// `.life .bar`: 5 pt iz, çizgi (bilinmeyen uçta `.guess` gibi solarak), seçili yılda kırmızı işaret.
/// Açılışta çizgi soldan açılır (450 ms, sıraya göre 40 ms arayla); hareket azaltılmışsa hemen.
private struct YasamCizgisi: View {
    let cizgi: ZamanKadrani.Cizgi
    let renkler: ZamanRenkleri
    let soluk: Bool
    let gecikme: Double
    let oynat: Bool
    let tur: Int
    @State private var acilma: CGFloat = 1

    var body: some View {
        GeometryReader { g in
            let w = g.size.width
            let x0 = w * cizgi.bas, x1 = w * cizgi.son
            let dolgu = Color(renkler.dolgu)
            ZStack(alignment: .topLeading) {
                Rectangle().fill(Color(renkler.iz)).frame(height: 5).offset(y: 3)
                Rectangle()
                    .fill(LinearGradient(colors: [cizgi.dogumBilinmiyor ? dolgu.opacity(0) : dolgu,
                                                  cizgi.olumBilinmiyor ? dolgu.opacity(0) : dolgu],
                                         startPoint: .leading, endPoint: .trailing))
                    .frame(width: max(cizgi.tahmini ? 18 : 2, x1 - x0), height: 5)
                    // `clip-path: inset(0 100% 0 0)` → 0: çizgi kendi sol ucundan açılır
                    .frame(width: max(cizgi.tahmini ? 18 : 2, x1 - x0) * acilma, alignment: .leading)
                    .clipped()
                    .offset(x: cizgi.olumBilinmiyor ? x0 : max(0, min(x0, x1 - 18)), y: 3)
                    .opacity(soluk ? 0.35 : 1)
                Rectangle().fill(Color(renkler.isaret)).frame(width: 2, height: 11)
                    .offset(x: w * cizgi.yilKonumu - 1)
            }
        }
        .accessibilityHidden(true)
        .onAppear { oyna() }
        .onChange(of: tur) { _, _ in oyna() }
    }

    private func oyna() {
        guard oynat else { acilma = 1; return }
        var t = Transaction()
        t.disablesAnimations = true
        withTransaction(t) { acilma = 0 }
        withAnimation(.timingCurve(0.22, 0.72, 0.18, 1, duration: 0.45).delay(gecikme)) { acilma = 1 }
    }
}
