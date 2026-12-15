// Z14a · Galeri › Başyapıtlar yeni tasarımı. Kaynak: Emre'nin yüklediği Basyapitlar-Claude.zip (01-Claude.txt;
// Kaynak.html = Basyapitlar-11.html'in okunur sürümü: `header`, `.tools`, `#filters`, `#read`, `hero`, `move`, `render`,
// `detail`, `apply`, `reset`, `#jump`; Basyapitlar.jpg, Basyapitlar-Secmeler.jpg). HTML gömülmez; yazılar ve görseller
// uygulamanın kataloğundan (`galeri.basyapitlar`, yakın okumalar), düzen ve süzme kuralları NoraCekirdek'te
// (`BasyapitSergisi`). Kaydetme uygulamanın koleksiyonuna yazar (Görüntüleyici'deki kaydetmeyle aynı liste).
// Önceki Başyapıtlar sayfası (Z7c: vitrin, iki sütunlu ızgara, dönem menüsü, büyüyen ayrıntı) bununla değişti; eserden
// yakın okumaya geçiş korunur.
import NoraCekirdek
import SwiftUI

/// Başyapıtlar sayfasının yardımcı verisi: hikâyesi ve rehberli incelemesi olan eserler (yakın okuma da kullanır)
struct BasyapitBaglami {
    var hikayeler: [HikayeKaydi] = []
    var ayrintilar: [AyrintiKaydi] = []

    var hikayeli: Set<String> { Set(hikayeler.map(\.anahtar)) }
    func hikaye(_ e: Eser?) -> HikayeKaydi? { HikayeKurallari.eserinHikayesi(hikayeler, eser: e) }
    func ayrinti(_ e: Eser?) -> AyrintiKaydi? { AyrintiKurallari.eserinAyrintisi(ayrintilar, eser: e) }
}

/// Başyapıtlar: üstte öne çıkanlar (tam genişlik tablo, ‹ ›, kaydırma, ilerleme çizgisi, kaydet), yapışkan araç çubuğu
/// ("Tüm eserler 264 ⌄", ara, kompakt görünüm), altında sergi: altı karşılaşma ve aradaki tekil eserler, 42 tematik bölüm,
/// sonra kalanlar. Arama penceresinde bölüme atlama, arama, akım, sıralama, yalnız kaydedilenler.
struct BasyapitSergiGorunumu: View {
    let galeri: GaleriKatalogu
    let il: Ilerleme
    let baglam: BasyapitBaglami
    let eylem: GaleriEylemleri
    /// Galeri bölüm menüsü ("Başyapıtlar ⌄")
    let menu: () -> Void

    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketAz
    @State private var suzgec = SergiSuzgeci()
    @State private var kompakt = false
    @State private var one = 0
    @State private var pencere = false
    @State private var aramaOdakli = false
    @State private var ayrinti: Basyapit?
    /// Kaydetmenin yerel hâli (koleksiyon köprüden gelene dek): eser anahtarı → kayıtlı mı
    @State private var yerelKayit: [String: Bool] = [:]
    @State private var gorulen = SergiGorulenler()
    /// Başlığın alt kenarı (kaydırma alanında); durum çubuğunun zemini buna göre
    @State private var baslikAlti: CGFloat = 1
    @State private var hedef: String?

    private var sakin: Bool { HareketAzaltildi.mi(sistemHareketAz, tema) }

    var body: some View {
        let kaynak = SergiKaynagi(galeri: galeri, il: il)
        let sirali = BasyapitSergisi.sira(galeri.basyapitlar)
        let kayitli = kayitliKume
        let gorunen = BasyapitSergisi.sec(sirali, suzgec, akim: kaynak.akim, sanatci: kaynak.sanatci,
                                          kayitli: { b in kaynak.eser(b).map { kayitli.contains($0.anahtar) } ?? false })
        let bloklar = BasyapitSergisi.duzen(gorunen, suzulmus: suzgec.suzulmus, oran: kaynak.oran,
                                            ad: { kaynak.kayitlar[$0]?.gorunenBaslik ?? "" })
        let picks = BasyapitSergisi.oneCikanlar(sirali) {
            BasyapitKurallari.oneCikanlar(galeri.basyapitlar, hikayeli: baglam.hikayeli, adet: 5)
        }
        GeometryReader { g in
            let en = g.size.width
            ZStack(alignment: .top) {
                ScrollViewReader { kaydir in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                            if !picks.isEmpty {
                                vitrin(picks, en: en, kaynak: kaynak, kayitli: kayitli).id("bas")
                            }
                            Section {
                                sonuclar(bloklar, gorunen, en: en, kaynak: kaynak, kaydir: kaydir)
                            } header: {
                                aracCubugu(gorunen.count, en: en)
                            }
                        }
                        .background(alignment: .top) { sonucZemini(en).offset(y: BasyapitSergisi.baslikYuksekligi(Double(en)) + 66) }
                    }
                    .scrollIndicators(.hidden)
                    .onChange(of: hedef) { _, h in
                        guard let h else { return }
                        hedef = nil
                        // Araç çubuğunun altında dursun (`offsetTop − tools`)
                        let y = h == "araclar" ? 0 : 66 / max(1, g.size.height)
                        withAnimation(sakin ? nil : .easeInOut(duration: 0.45)) { kaydir.scrollTo(h, anchor: UnitPoint(x: 0.5, y: y)) }
                    }
                }
                .accessibilityHidden(ayrinti != nil)
                // Durum çubuğunun zemini: başlık görünürken koyu, sonra kâğıt
                (baslikAlti > 0 ? SergiBoya.onBaslik : SergiBoya.kagit)
                    .frame(height: g.safeAreaInsets.top)
                    .offset(y: -g.safeAreaInsets.top)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                if let b = ayrinti {
                    SergiAyrintisi(b: b, kaynak: kaynak, kayitli: kaynak.eser(b).map { kayitli.contains($0.anahtar) } ?? false,
                                   kaydet: { kaydet(kaynak.eser(b)) }, kapat: { kapat() },
                                   incele: {
                                       kapat()
                                       eylem.git(.okuma(b.anahtar))
                                   })
                        .transition(sakin ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                        .zIndex(3)
                }
            }
        }
        .background(SergiBoya.kagit.ignoresSafeArea())
        .sheet(isPresented: $pencere) {
            SergiPenceresi(uygulanan: suzgec, akimlar: BasyapitSergisi.akimlar(galeri.basyapitlar, akim: kaynak.akim),
                           kayitSayisi: galeri.basyapitlar.filter { b in kaynak.eser(b).map { kayitli.contains($0.anahtar) } ?? false }.count,
                           say: { s in
                               BasyapitSergisi.sec(sirali, s, akim: kaynak.akim, sanatci: kaynak.sanatci,
                                                   kayitli: { b in kaynak.eser(b).map { kayitli.contains($0.anahtar) } ?? false }).count
                           },
                           aramaOdakli: aramaOdakli,
                           uygula: { s in uygula(s) },
                           atla: { h in atla(h) })
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationBackground(SergiBoya.kagit)
                .environment(tema)
        }
        .onChange(of: picks.map(\.anahtar)) { _, l in if one >= l.count { one = 0 } }
    }

    // MARK: Kaydetme

    /// Koleksiyondaki eserler (ilerleme kaydı) ve bu sayfada değiştirilenler
    private var kayitliKume: Set<String> {
        var s = Set((il[alan: "koleksiyon"]?.dizi ?? []).compactMap { $0["a"]?.metin })
        for (a, v) in yerelKayit {
            if v { s.insert(a) } else { s.remove(a) }
        }
        return s
    }

    private func kaydet(_ e: Eser?) {
        guard let e else { return }
        let yeni = !kayitliKume.contains(e.anahtar)
        yerelKayit[e.anahtar] = yeni
        let bugun = GunTarihi.gun(Date())
        Task {
            _ = try? await IlerlemeKoprusu.shared.degistir { il in
                if KoleksiyonKurallari.koleksiyondaMi(il, eser: e) != yeni { KoleksiyonKurallari.degistir(&il, eser: e, tarih: bugun) }
            }
        }
    }

    // MARK: Öne çıkanlar

    /// `header`: tablo (kırpılarak, odak %50 %32), koyu geçiş, üstte "Başyapıtlar ⌄" ve kaydet; altta "✦ ÖNE ÇIKANLAR",
    /// Bodoni italik ad, "Sanatçı · yıl", "01 / 05", ‹ ›, ilerleme çizgisi. Kaydırınca (45 pt) ya da oklarla değişir.
    private func vitrin(_ l: [Basyapit], en: CGFloat, kaynak: SergiKaynagi, kayitli: Set<String>) -> some View {
        let i = min(one, l.count - 1)
        let b = l[i]
        let e = kaynak.eser(b)
        let boy = CGFloat(BasyapitSergisi.baslikYuksekligi(Double(en)))
        let yan = en * 0.055
        let kayitliMi = e.map { kayitli.contains($0.anahtar) } ?? false
        let acik = SergiBoya.c("#fff6df")
        return ZStack(alignment: .bottomLeading) {
            ZStack {
                SergiBoya.onBaslik
                if let e {
                    UzakGorsel(url: kaynak.resim.url(e, 1200), icerik: .fill, yedek: kaynak.resim.yedek(e), odak: [50, 32])
                        .id(b.anahtar)
                        .transition(.opacity)
                }
                LinearGradient(stops: [.init(color: SergiBoya.c("#061710a8"), location: 0), .init(color: .clear, location: 0.24),
                                       .init(color: .clear, location: 0.48), .init(color: SergiBoya.c("#0d171660"), location: 0.61),
                                       .init(color: SergiBoya.c("#0e1918f5"), location: 0.97)], startPoint: .top, endPoint: .bottom)
            }
            .frame(width: en, height: boy)
            .clipped()
            .contentShape(Rectangle())
            .onTapGesture { ac(b) }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Öne çıkan: \(b.gorunenBaslik), \(kaynak.alt(b))")
            .accessibilityValue(BasyapitSergisi.sayfa(i, l.count))
            .accessibilityHint("Eserin ayrıntısını açar")
            .accessibilityAddTraits(.isButton)
            .accessibilityAdjustableAction { y in adimAt(y == .increment ? 1 : -1, l.count) }
            // Üst satır
            VStack {
                HStack {
                    Button(action: menu) {
                        HStack(spacing: 7) {
                            Text("Başyapıtlar").font(SergiYazi.news(23, stil: .title2)).tracking(-0.7)
                            GaleriIkon(simge: .asagi, boyut: 13, kalinlik: 1.4).offset(y: 1)
                        }
                        .foregroundStyle(acik)
                        .shadow(color: SergiBoya.c("#111111"), radius: 4, y: 1)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Başyapıtlar")
                    .accessibilityHint("Galeri bölümlerini açar")
                    .accessibilityAddTraits(.isHeader)
                    Spacer()
                    Button { kaydet(e) } label: {
                        SergiSimge(yol: SergiSimge.isaret, dolu: kayitliMi)
                            .foregroundStyle(acik)
                            .frame(width: 42, height: 42)
                            .background(Circle().fill(SergiBoya.c("#161c184a")))
                            .background(Circle().fill(.ultraThinMaterial).opacity(0.5))
                            .overlay(Circle().strokeBorder(Color.white.opacity(0.27), lineWidth: 1))
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(kayitliMi ? "Kaydedildi" : "Kaydet")
                    .accessibilityValue(b.gorunenBaslik)
                }
                .padding(.horizontal, yan)
                .padding(.top, 12)
                Spacer()
            }
            // Alt: etiket, sayfa, oklar
            HStack(alignment: .bottom, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 9) {
                        Text("✦").font(.system(size: 15))
                        Text("ÖNE ÇIKANLAR").font(SergiYazi.outfit(10)).tracking(2.2)
                    }
                    .foregroundStyle(SergiBoya.c("#f0d09c"))
                    ZStack(alignment: .topLeading) {
                        VStack(alignment: .leading, spacing: 0) {
                            Text(b.gorunenBaslik)
                                .font(SergiYazi.bodoni(en * CGFloat(BasyapitSergisi.baslikOrani(b.gorunenBaslik))))
                                .tracking(-0.06 * en * CGFloat(BasyapitSergisi.baslikOrani(b.gorunenBaslik)))
                                .lineLimit(3).minimumScaleFactor(0.6)
                                .padding(.top, 6).padding(.bottom, 10)
                            Text(kaynak.alt(b)).font(SergiYazi.news(18)).lineLimit(2)
                        }
                        .id(b.anahtar)
                        .transition(sakin ? .identity : .asymmetric(insertion: .opacity.combined(with: .offset(y: 6)), removal: .opacity))
                    }
                    .foregroundStyle(acik)
                    .shadow(color: SergiBoya.c("#101711"), radius: 5, y: 1)
                }
                .frame(width: en * 0.77 - yan, alignment: .leading)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
                Spacer(minLength: 0)
                if l.count > 1 {
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(BasyapitSergisi.sayfa(i, l.count))
                            .font(.custom("Georgia-Italic", size: 16, relativeTo: .callout))
                            .foregroundStyle(SergiBoya.c("#f8deae"))
                            .padding(.trailing, 6)
                            .accessibilityHidden(true)
                        HStack(spacing: 0) {
                            okDugmesi(-1, l.count, renk: acik)
                            okDugmesi(1, l.count, renk: acik)
                        }
                        .offset(x: 7, y: 5)
                    }
                }
            }
            .padding(.horizontal, yan)
            .padding(.bottom, 24)
            // İlerleme çizgisi
            if l.count > 1 {
                ZStack(alignment: .leading) {
                    SergiBoya.c("#faf2d229")
                    SergiBoya.c("#f3cd8a")
                        .frame(width: en / CGFloat(l.count))
                        .offset(x: en / CGFloat(l.count) * CGFloat(i))
                        .animation(sakin ? nil : .easeInOut(duration: 0.7), value: i)
                }
                .frame(width: en, height: 2)
                .accessibilityHidden(true)
            }
        }
        .frame(width: en, height: boy)
        .clipped()
        .simultaneousGesture(DragGesture(minimumDistance: 20).onEnded { v in
            let n = BasyapitSergisi.kaydirma(dx: Double(v.translation.width), dy: Double(v.translation.height))
            if n != 0 { adimAt(n, l.count) }
        })
        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .scrollView).maxY } action: { baslikAlti = $0 }
    }

    private func okDugmesi(_ fark: Int, _ adet: Int, renk: Color) -> some View {
        Button { adimAt(fark, adet) } label: {
            SergiSimge(yol: fark < 0 ? SergiSimge.onceki : SergiSimge.sonraki, kalinlik: 1.15)
                .frame(width: 28, height: 28)
                .foregroundStyle(renk)
                .frame(width: 42, height: 42)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(fark < 0 ? "Önceki" : "Sonraki")
    }

    private func adimAt(_ fark: Int, _ adet: Int) {
        guard adet > 1 else { return }
        withAnimation(sakin ? nil : .easeOut(duration: 0.55)) {
            one = BasyapitSergisi.adim(one, fark, adet: adet)
        }
    }

    // MARK: Araç çubuğu

    /// `.tools`: yapışkan; "Tüm eserler 264 ⌄" pencereyi açar, ara (pencere, arama alanında), görünüm (kompakt ↔ sergi)
    private func aracCubugu(_ n: Int, en: CGFloat) -> some View {
        HStack(spacing: 0) {
            Button { pencereyiAc(arama: false) } label: {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(suzgec.baslik).font(SergiYazi.news(25, stil: .title2)).tracking(-0.6).foregroundStyle(SergiBoya.murekkep)
                        .lineLimit(1).minimumScaleFactor(0.7)
                    Text("\(n)").font(SergiYazi.outfit(14, stil: .footnote)).foregroundStyle(SergiBoya.say)
                    SergiSimge(yol: SergiSimge.asagi).frame(width: 15, height: 15).foregroundStyle(SergiBoya.murekkep)
                        .alignmentGuide(.firstTextBaseline) { $0[.bottom] - 2 }
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(suzgec.baslik), \(n) eser")
            .accessibilityHint("Arama ve süzme penceresini açar")
            Spacer(minLength: 8)
            Button { pencereyiAc(arama: true) } label: {
                SergiSimge(yol: SergiSimge.ara).frame(width: 21, height: 21).foregroundStyle(SergiBoya.murekkep)
                    .frame(width: 42, height: 42).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Ara")
            Button {
                kompakt.toggle()
                hedef = "araclar"
            } label: {
                SergiSimge(yol: kompakt ? SergiSimge.satirlar : SergiSimge.izgara).frame(width: 21, height: 21)
                    .foregroundStyle(SergiBoya.murekkep)
                    .frame(width: 42, height: 42).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Görünümü değiştir")
            .accessibilityValue(kompakt ? "Kompakt" : "Sergi")
        }
        .padding(.horizontal, en * 0.055)
        .padding(.vertical, 10)
        .background {
            ZStack {
                Rectangle().fill(.ultraThinMaterial)
                SergiBoya.c("#f4eddfed")
            }
        }
        .overlay(alignment: .bottom) { SergiBoya.c("#997e5238").frame(height: 1) }
        .id("araclar")
    }

    private func pencereyiAc(arama: Bool) {
        aramaOdakli = arama
        pencere = true
    }

    private func uygula(_ s: SergiSuzgeci) {
        suzgec = s
        pencere = false
        hedef = "araclar"
    }

    /// `#jump`: kompakt kapanır, süzgeç temizlenir, bölüme gidilir
    private func atla(_ h: String) {
        kompakt = false
        suzgec = SergiSuzgeci()
        pencere = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { hedef = h }
    }

    // MARK: Sonuçlar

    @ViewBuilder private func sonuclar(_ bloklar: [SergiBlogu], _ gorunen: [Basyapit], en: CGFloat, kaynak: SergiKaynagi,
                                       kaydir: ScrollViewProxy) -> some View {
        if gorunen.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Text("Eser bulunamadı").font(SergiYazi.news(32, stil: .title1)).tracking(-1).foregroundStyle(SergiBoya.murekkep)
                Button {
                    suzgec = SergiSuzgeci()
                } label: {
                    Text("Tüm eserleri göster ↗").font(SergiYazi.news(17)).foregroundStyle(SergiBoya.murekkep)
                        .padding(.vertical, 20).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, en * 0.055).padding(.top, 28)
            .frame(width: en, alignment: .leading)
        } else if kompakt {
            // `.compact`: üç sütun, kare, kırpılmış; yazısız
            let ara: CGFloat = 8
            let w = (en - 30 - 2 * ara) / 3
            LazyVGrid(columns: Array(repeating: GridItem(.fixed(w), spacing: ara), count: 3), spacing: ara) {
                ForEach(gorunen) { b in
                    Button { ac(b) } label: {
                        SergiGorseli(b: b, kaynak: kaynak, genislik: w, golge: false, kare: true)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(b.gorunenBaslik + ", " + kaynak.alt(b))
                }
            }
            .padding(15)
            .frame(width: en)
            sonaDon(kaydir, en: en)
        } else {
            ForEach(Array(bloklar.enumerated()), id: \.element.id) { i, blok in
                switch blok {
                case let .satir(_, s):
                    SergiSatirGorunumu(satir: s, en: en, ilk: i == 0 && s.stil == .intro, kaynak: kaynak, gorulen: gorulen,
                                       sakin: sakin, ac: { ac($0) })
                        .id(blok.id)
                case let .bolum(n, satirlar):
                    SergiBolumGorunumu(sira: n, satirlar: satirlar, en: en, kaynak: kaynak, gorulen: gorulen, sakin: sakin,
                                       ac: { ac($0) })
                        .id(blok.id)
                }
            }
            sonaDon(kaydir, en: en)
        }
    }

    /// `#end`: "Başa dön ↑"
    private func sonaDon(_ kaydir: ScrollViewProxy, en: CGFloat) -> some View {
        Button {
            withAnimation(sakin ? nil : .easeInOut(duration: 0.5)) { kaydir.scrollTo("bas", anchor: .top) }
        } label: {
            Text("Başa dön ↑").font(SergiYazi.news(17)).foregroundStyle(SergiBoya.c("#7a5833"))
                .padding(20).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .frame(width: en)
        .padding(.bottom, 38)
    }

    /// `#results` zemini: sağ üstte ve solda iki yumuşak ışık
    private func sonucZemini(_ en: CGFloat) -> some View {
        ZStack {
            RadialGradient(colors: [SergiBoya.c("#c2b18c61"), SergiBoya.c("#c2b18c00")], center: UnitPoint(x: 0.99, y: 175 / 820),
                           startRadius: 0, endRadius: en * 0.75)
            RadialGradient(colors: [SergiBoya.c("#b0bda65c"), SergiBoya.c("#b0bda600")], center: UnitPoint(x: -0.1, y: 30 / 820),
                           startRadius: 0, endRadius: en * 0.8)
        }
        .frame(width: en, height: 820)
        .allowsHitTesting(false)
    }

    // MARK: Ayrıntı

    private func ac(_ b: Basyapit) {
        withAnimation(sakin ? nil : .timingCurve(0.25, 0.1, 0.25, 1, duration: 0.55)) { ayrinti = b }
    }

    private func kapat() {
        withAnimation(sakin ? nil : .easeOut(duration: 0.35)) { ayrinti = nil }
    }
}

// MARK: Simgeler

/// Paketin simgeleri (`paths`, 24 × 24, çizgi 1.45)
struct SergiSimge: View {
    let yol: String
    var dolu = false
    var kalinlik: CGFloat = 1.45

    static let ara = "M16 16l5 5 M18 10.5a7.5 7.5 0 1 1-15 0 7.5 7.5 0 1 1 15 0"
    static let izgara = "M3 3h7v7H3z M14 3h7v7h-7z M3 14h7v7H3z M14 14h7v7h-7z"
    static let isaret = "M6 3h12v18l-6-4-6 4Z"
    static let onceki = "M21 12H3l6-6M3 12l6 6"
    static let sonraki = "M3 12h18l-6-6M21 12l-6 6"
    static let kapat = "M5 5l14 14M19 5L5 19"
    static let asagi = "M5 9l7 7 7-7"
    static let satirlar = "M3 4h18v6H3zM3 14h8v6H3zM15 14h6v6h-6z"

    var body: some View {
        GeometryReader { g in
            let s = g.size.width / 24
            let p = sergiYolu(yol).applying(CGAffineTransform(scaleX: s, y: s))
            ZStack {
                if dolu { p.fill() }
                p.stroke(style: StrokeStyle(lineWidth: kalinlik * s, lineCap: .round, lineJoin: .round))
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

// MARK: Arama penceresi

/// `#filters`: "Koleksiyonda ara"; bölüme atla, eser veya sanatçı, akım, sıralama, yalnız kaydedilenler, Temizle,
/// "n eseri göster". Değerler "göster"e basınca uygulanır; kapatınca eski hâline döner.
struct SergiPenceresi: View {
    let uygulanan: SergiSuzgeci
    let akimlar: [String]
    let kayitSayisi: Int
    let say: (SergiSuzgeci) -> Int
    let aramaOdakli: Bool
    let uygula: (SergiSuzgeci) -> Void
    let atla: (String) -> Void
    @Environment(\.dismiss) private var kapat
    @State private var taslak = SergiSuzgeci()
    @FocusState private var odak: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text("Koleksiyonda ara").font(SergiYazi.news(32, stil: .title1)).tracking(-1)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    Button { kapat() } label: {
                        SergiSimge(yol: SergiSimge.kapat).frame(width: 21, height: 21).frame(width: 42, height: 42).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Kapat")
                }
                Menu {
                    Section("Yeni keşifler") {
                        ForEach(SergiKesfi.atlamalar, id: \.self) { k in
                            Button(k.baslik) { atla(k.eser ?? "") }
                        }
                    }
                    Section("Sergideki bölümler") {
                        ForEach(Array(BasyapitSergisi.kuruluAtlamalar.enumerated()), id: \.offset) { _, a in
                            Button(a.ad) { atla(a.hedef) }
                        }
                    }
                    Section("Karşılaşmalar") {
                        ForEach(Array(BasyapitSergisi.bolumler.enumerated()), id: \.offset) { i, b in
                            Button(b.baslik) { atla("ch\(i)") }
                        }
                    }
                } label: {
                    satir("Sergide bir bölüme git", ok: true)
                }
                .accessibilityLabel("Sergide bir bölüme git")
                TextField("Eser veya sanatçı", text: $taslak.sorgu)
                    .font(SergiYazi.news(17))
                    .focused($odak)
                    .submitLabel(.search)
                    .autocorrectionDisabled()
                    .onSubmit { uygula(taslak) }
                    .padding(.vertical, 15)
                    .overlay(alignment: .bottom) { cizgi }
                    .padding(.top, 10)
                    .accessibilityLabel("Eser veya sanatçı")
                Menu {
                    Picker("Akım", selection: $taslak.akim) {
                        Text("Tüm akımlar").tag("")
                        ForEach(akimlar, id: \.self) { Text($0).tag($0) }
                    }
                } label: {
                    satir(taslak.akim.isEmpty ? "Tüm akımlar" : taslak.akim, ok: true)
                }
                .accessibilityLabel("Akım")
                .accessibilityValue(taslak.akim.isEmpty ? "Tüm akımlar" : taslak.akim)
                Menu {
                    Picker("Sıralama", selection: $taslak.siralama) {
                        ForEach(SergiSiralamasi.allCases, id: \.self) { Text($0.ad).tag($0) }
                    }
                } label: {
                    satir(taslak.siralama.ad, ok: true)
                }
                .accessibilityLabel("Sıralama")
                .accessibilityValue(taslak.siralama.ad)
                Button { taslak.yalnizKayitli.toggle() } label: {
                    satir((taslak.yalnizKayitli ? "✓ " : "") + "Yalnızca kaydettiklerim · \(kayitSayisi)", ok: false)
                }
                .buttonStyle(.plain)
                .accessibilityValue(taslak.yalnizKayitli ? "Açık" : "Kapalı")
                Button { taslak = SergiSuzgeci() } label: {
                    Text("Temizle").font(SergiYazi.news(17)).padding(.top, 20).padding(.bottom, 4).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Button { uygula(taslak) } label: {
                    Text("\(say(taslak)) eseri göster").font(SergiYazi.outfit(16, stil: .body))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity).padding(.vertical, 15)
                        .background(Capsule().fill(SergiBoya.c("#243b34")))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .padding(.top, 22)
            }
            .foregroundStyle(SergiBoya.murekkep)
            .padding(.horizontal, 23).padding(.top, 18).padding(.bottom, 40)
        }
        .scrollDismissesKeyboard(.interactively)
        .onAppear {
            taslak = uygulanan
            if aramaOdakli { DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { odak = true } }
        }
    }

    private var cizgi: some View { SergiBoya.c("#80603455").frame(height: 1) }

    private func satir(_ yazi: String, ok: Bool) -> some View {
        HStack {
            Text(yazi).font(SergiYazi.news(17)).foregroundStyle(SergiBoya.murekkep).lineLimit(1)
            Spacer()
            if ok { SergiSimge(yol: SergiSimge.asagi).frame(width: 14, height: 14).foregroundStyle(SergiBoya.say) }
        }
        .padding(.vertical, 15)
        .overlay(alignment: .bottom) { cizgi }
        .padding(.top, 10)
        .contentShape(Rectangle())
    }
}

// MARK: Ayrıntı

/// `#read`: koyu tam sayfa; üstte kaydet ve kapat, kırpılmamış tablo (en çok ekranın %55'i), akım, ad, "Sanatçı · yıl ·
/// müze", özet, "Yakından bak" maddeleri; altta yakın okumaya geçiş ("Yakından incele")
struct SergiAyrintisi: View {
    let b: Basyapit
    let kaynak: SergiKaynagi
    let kayitli: Bool
    let kaydet: () -> Void
    let kapat: () -> Void
    let incele: () -> Void

    var body: some View {
        let e = kaynak.eser(b)
        let ac = SergiBoya.c("#f6ebd8")
        let altin = SergiBoya.c("#dfbd86")
        GeometryReader { g in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let e {
                        UzakGorsel(url: kaynak.resim.url(e, 1600), icerik: .fit, yedek: kaynak.resim.yedek(e))
                            .frame(maxWidth: .infinity)
                            .frame(height: min(g.size.height * 0.55, g.size.width / max(0.2, CGFloat(kaynak.oran(b.anahtar)))))
                            .accessibilityHidden(true)
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        Text(kaynak.akim(b).uppercased(with: Locale(identifier: "tr_TR")))
                            .font(SergiYazi.outfit(10)).tracking(2.2).foregroundStyle(altin)
                        Text(b.gorunenBaslik).font(SergiYazi.news(32, stil: .title1)).tracking(-1).foregroundStyle(ac)
                            .padding(.vertical, 10)
                            .accessibilityAddTraits(.isHeader)
                        Text([kaynak.sanatci(b), b.tarih, b.muze].filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
                                .joined(separator: " · "))
                            .font(SergiYazi.news(18, italik: true)).foregroundStyle(SergiBoya.c("#c9b595"))
                        // Z11c gibi: yakın okumaya geçiş ilk ekranda görünsün (özet uzun olabilir)
                        Button(action: incele) {
                            HStack(spacing: 10) {
                                Text("Yakından incele").font(SergiYazi.news(18, italik: true))
                                SergiSimge(yol: SergiSimge.sonraki).frame(width: 18, height: 18)
                            }
                            .foregroundStyle(altin)
                            .padding(.vertical, 9)
                            .overlay(alignment: .bottom) { altin.opacity(0.4).frame(height: 1) }
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 10)
                        .accessibilityHint("Eserin yakın okumasını açar")
                        if !b.ozet.isEmpty {
                            Text(b.ozet).font(SergiYazi.news(19)).lineSpacing(8).foregroundStyle(ac).padding(.vertical, 18)
                        }
                        if !b.bak.isEmpty {
                            Text("YAKINDAN BAK").font(SergiYazi.outfit(10)).tracking(2.2).foregroundStyle(altin).padding(.top, 4)
                            VStack(alignment: .leading, spacing: 0) {
                                ForEach(Array(b.bak.enumerated()), id: \.offset) { _, t in
                                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                                        Text("•").font(SergiYazi.news(19))
                                        Text(t).font(SergiYazi.news(19)).lineSpacing(8)
                                    }
                                    .foregroundStyle(ac)
                                    .padding(.vertical, 9)
                                    .accessibilityElement(children: .combine)
                                }
                            }
                            .padding(.top, 9)
                        }
                    }
                    .padding(24)
                }
                .padding(.bottom, 50)
            }
            .scrollIndicators(.hidden)
            .safeAreaInset(edge: .top, spacing: 0) {
                HStack {
                    Button(action: kaydet) {
                        SergiSimge(yol: SergiSimge.isaret, dolu: kayitli).frame(width: 21, height: 21)
                            .frame(width: 42, height: 42).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(kayitli ? "Kaydedildi" : "Kaydet")
                    Spacer()
                    Button(action: kapat) {
                        SergiSimge(yol: SergiSimge.kapat).frame(width: 21, height: 21)
                            .frame(width: 42, height: 42).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Kapat")
                }
                .foregroundStyle(ac)
                .padding(.horizontal, 14).padding(.vertical, 8)
                .background(SergiBoya.c("#171816f5"))
            }
        }
        .background(SergiBoya.c("#171816").ignoresSafeArea())
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape) { kapat() }
    }
}
