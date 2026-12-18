// Z22a · Sanatçının kitaplığı (Atlas-Claude-Dore 01: Dore.html, Dore-Kaynak.txt, katalog.json)
// Sanatçı sayfasında "Kitaplar" ve "Tablolar ve çizimler" (`KitaplikBolumu`), kitap sayfası (`KitapSayfasi`) ve
// "Eserleri bul" (`KitaplikBaglantilari`). Veri ve kurallar NoraCekirdek `SanatciKitapligi`'nde. Ölçüler prototipin
// 390 × 844'teki tasarım notundan: kenar 23, Gündüz #F6EFDF/#31251F, Gece #1C1A18/#F6EFDF, iki temada 10 pt paspartu,
// Bodoni Moda 46/38, Newsreader 16–22, yazar eğik 15, Outfit 11–12; kapak soldan 400 ms'de açılır; kaydırma, oklar
// ve küçük resimler aynı sırayı izler. Hareketi Azalt açılış ve geçişleri kapatır.
import NoraCekirdek
import SwiftUI
import UIKit

/// Dore-Kaynak.txt `:root` ve `[data-theme=night]`
struct KitaplikStili {
    let koyu: Bool
    static func renk(_ s: String, _ a: Double = 1) -> Color { Color(RGBA(css: s) ?? RGBA(0, 0, 0), a) }
    var zemin: Color { Self.renk(koyu ? "#1c1a18" : "#f6efdf") }
    var murekkep: Color { Self.renk(koyu ? "#f6efdf" : "#31251f") }
    var soluk: Color { Self.renk(koyu ? "#cfbfa9" : "#735e4b") }
    var vurgu: Color { Self.renk(koyu ? "#ecc58a" : "#853d2e") }
    var cizgi: Color { koyu ? Self.renk("#d7b378", 0x50 / 255) : Self.renk("#9c7956", 0x4a / 255) }
    /// Paspartu: iki temada aynı
    static let paspartu = renk("#eee5d4")
    static let yaldiz = renk("#d6b46c")
    static let bezYazisi = renk("#f3e6c8")

    static func bodoni(_ boyut: CGFloat, italik: Bool = false, stil: UIFont.TextStyle = .largeTitle) -> Font {
        Font(UIFontMetrics(forTextStyle: stil).scaledFont(for: Yazi.uiFont(YaziYuzu.bodoni, boyut, italik: italik)))
    }
}

/// Kitaplıktaki bir eserin açılışı: gravür kitap sayfasında, tablo görüntüleyicide
@MainActor
struct KitaplikAcici {
    let kitaplik: SanatciKitapligi
    let eylem: GaleriEylemleri

    func ac(_ e: Eser) {
        if let y = kitaplik.yer(e.anahtar) {
            eylem.git(.kitap(kitaplik.sid, y.kitap.id, e.anahtar))
        } else if let i = kitaplik.tablolar.firstIndex(where: { $0.anahtar == e.anahtar }) {
            eylem.ac(kitaplik.tablolar, i)
        } else {
            eylem.ac([e], 0)
        }
    }
}

// MARK: Sanatçı sayfasının bölümü

/// `.nav` + `.shelf` / `.paintings`: iki sekme, üst yazı, kitap kapakları ya da tablolar
struct KitaplikBolumu: View {
    let kitaplik: SanatciKitapligi
    let resim: GaleriResim
    let eylem: GaleriEylemleri
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketi
    @State private var sekme = 0

    private var stil: KitaplikStili { KitaplikStili(koyu: tema.koyu) }
    private var sakin: Bool { HareketAzaltildi.mi(sistemHareketi, tema) }

    var body: some View {
        let s = stil
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("Eserler").font(Yazi.serif(38, stil: .title1)).tracking(-1.5)
                    .foregroundStyle(s.murekkep)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                Button { eylem.git(.kitaplik(kitaplik.sid, false)) } label: {
                    Text("Eser ara · Bağlantılar ↗")
                        .font(HikayeYazi.outfit(12, agirlik: 500, stil: .caption1))
                        .foregroundStyle(s.vurgu)
                        .padding(.horizontal, 12).frame(minHeight: 34)
                        .overlay(Capsule().strokeBorder(s.cizgi, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("kitaplik-baglantilar")
            }
            sekmeler(s).padding(.top, 14)
            Text(sekme == 0 ? KitaplikDuzeni.ustYazi(kitap: kitaplik.kitaplar.count, gravur: kitaplik.gravurSayisi)
                            : KitaplikDuzeni.tabloUstYazisi(kitaplik.tablolar.count))
                .font(HikayeYazi.outfit(11, agirlik: 500, stil: .caption2))
                .tracking(1.6)
                .textCase(.uppercase)
                .foregroundStyle(s.soluk)
                .padding(.top, 18)
            Group {
                if sekme == 0 { raf } else { tablolar(s) }
            }
            .padding(.top, 16)
            .transition(sakin ? .identity : .opacity)
        }
    }

    private func sekmeler(_ s: KitaplikStili) -> some View {
        HStack(spacing: 22) {
            ForEach(Array([("Kitaplar", kitaplik.kitaplar.count), ("Tablolar ve çizimler", kitaplik.tablolar.count)].enumerated()),
                    id: \.offset) { i, t in
                let secili = sekme == i
                Button {
                    Titresim.secim()
                    if sakin { sekme = i } else { withAnimation(.easeOut(duration: 0.24)) { sekme = i } }
                } label: {
                    HStack(alignment: .firstTextBaseline, spacing: 5) {
                        Text(t.0).font(HikayeYazi.news(18, stil: .headline))
                        Text("\(t.1)").font(HikayeYazi.outfit(11, stil: .caption2)).foregroundStyle(s.soluk)
                    }
                    .foregroundStyle(secili ? s.murekkep : s.soluk)
                    .padding(.bottom, 7)
                    .overlay(alignment: .bottom) { if secili { s.vurgu.frame(height: 1.5) } }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(secili ? .isSelected : [])
                .accessibilityIdentifier(i == 0 ? "kitaplik-kitaplar" : "kitaplik-tablolar")
            }
            Spacer(minLength: 0)
        }
        .overlay(alignment: .bottom) { s.cizgi.frame(height: 1) }
    }

    /// `.shelf`: iki sütun, satır arası 26, sütun arası 23
    private var raf: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 23), GridItem(.flexible(), spacing: 23)], spacing: 26) {
            ForEach(kitaplik.kitaplar) { k in
                KitaplikKapagi(kitap: k, resim: resim) { eylem.git(.kitap(kitaplik.sid, k.id, "")) }
            }
        }
    }

    /// `.paintings`: her beşinci eserden ilki iki sütun (en çok 285 pt), ötekiler ikişer
    private func tablolar(_ s: KitaplikStili) -> some View {
        let satirlar = Self.satirlar(kitaplik.tablolar.count)
        return VStack(spacing: 24) {
            ForEach(Array(satirlar.enumerated()), id: \.offset) { _, satir in
                HStack(alignment: .top, spacing: 18) {
                    ForEach(satir, id: \.self) { i in
                        tablo(i, genis: satir.count == 1 && KitaplikDuzeni.genisMi(i), s)
                    }
                    if satir.count == 1 && !KitaplikDuzeni.genisMi(satir[0]) { Color.clear.frame(maxWidth: .infinity) }
                }
            }
        }
    }

    static func satirlar(_ n: Int) -> [[Int]] {
        var l: [[Int]] = []
        var bekleyen: [Int] = []
        for i in 0..<n {
            if KitaplikDuzeni.genisMi(i) {
                if !bekleyen.isEmpty { l.append(bekleyen); bekleyen = [] }
                l.append([i])
            } else {
                bekleyen.append(i)
                if bekleyen.count == 2 { l.append(bekleyen); bekleyen = [] }
            }
        }
        if !bekleyen.isEmpty { l.append(bekleyen) }
        return l
    }

    private func tablo(_ i: Int, genis: Bool, _ s: KitaplikStili) -> some View {
        let e = kitaplik.tablolar[i]
        let oran = resim.oran(e) ?? 0.8
        return Button { eylem.ac(kitaplik.tablolar, i) } label: {
            VStack(alignment: .leading, spacing: 6) {
                resim.gorsel(e, genis ? 800 : 400, kip: .fit)
                    .aspectRatio(CGFloat(oran), contentMode: .fit)
                    .frame(maxWidth: .infinity, maxHeight: genis ? 285 : 210)
                Text(e.gorunenAd).font(HikayeYazi.news(16, italik: true, stil: .callout))
                    .foregroundStyle(s.murekkep)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text([e.tarih, e.muze].filter { !$0.isEmpty }.joined(separator: " · "))
                    .font(HikayeYazi.outfit(11, stil: .caption2))
                    .foregroundStyle(s.soluk)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Tam ekranda aç")
    }
}

/// `.book`: bez kapak (oran 0,72), yaldız çerçeve (iç pay 8 8 8 16), yıl, kemerli gravür (%78 × %50, sepya),
/// başlık (Bodoni 19, 15 harften uzunsa 16), "— ✧ —", yazar (eğik 15), "n gravür". Basınca soldan açılır (−14°).
struct KitaplikKapagi: View {
    let kitap: SanatciKitapligi.Kitap
    let resim: GaleriResim
    let ac: () -> Void
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketi

    var body: some View {
        let sakin = HareketAzaltildi.mi(sistemHareketi, tema)
        Button(action: ac) {
            GeometryReader { g in
                let w = g.size.width, h = g.size.height
                ZStack {
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(KitaplikStili.renk("#" + kitap.renk))
                    LinearGradient(colors: [.black.opacity(0.28), .clear, .white.opacity(0.05)],
                                   startPoint: .leading, endPoint: .trailing)
                        .frame(width: w * 0.12).frame(maxWidth: .infinity, alignment: .leading)
                    Rectangle().strokeBorder(KitaplikStili.yaldiz.opacity(0.72), lineWidth: 1)
                        .padding(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 8))
                    VStack(spacing: 0) {
                        Text(String(kitap.yil)).font(HikayeYazi.news(11, italik: true, stil: .caption2))
                            .foregroundStyle(KitaplikStili.yaldiz)
                            .padding(.top, h * 0.06)
                        if let e = kitap.eserler.first {
                            resim.gorsel(e, 400)
                                .frame(width: w * 0.78 - 8, height: h * 0.5)
                                .saturation(0.7)
                                .colorMultiply(Color(red: 1, green: 0.93, blue: 0.8))
                                .clipShape(KitapKemeri())
                                .overlay(KitapKemeri().stroke(KitaplikStili.yaldiz.opacity(0.6), lineWidth: 0.8))
                                .padding(.top, 6)
                                .accessibilityHidden(true)
                        }
                        Text(kitap.ad)
                            .font(KitaplikStili.bodoni(CGFloat(KitaplikDuzeni.kapakBaslikBoyu(kitap.ad)), stil: .headline))
                            .foregroundStyle(KitaplikStili.bezYazisi)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .minimumScaleFactor(0.7)
                            .padding(.top, 8)
                        Text("— ✧ —").font(HikayeYazi.news(10, stil: .caption2)).foregroundStyle(KitaplikStili.yaldiz)
                            .padding(.top, 2)
                            .accessibilityHidden(true)
                        Text(kitap.yazar).font(HikayeYazi.news(15, italik: true, stil: .footnote))
                            .foregroundStyle(KitaplikStili.bezYazisi.opacity(0.86))
                            .lineLimit(1).minimumScaleFactor(0.7)
                        Spacer(minLength: 2)
                        Text("\(kitap.eserler.count) gravür").font(HikayeYazi.outfit(10, agirlik: 500, stil: .caption2))
                            .tracking(1.2).textCase(.uppercase)
                            .foregroundStyle(KitaplikStili.yaldiz)
                            .padding(.bottom, h * 0.06)
                    }
                    .padding(.leading, 8)
                    .frame(width: w, height: h)
                }
            }
            .aspectRatio(0.72, contentMode: .fit)
            .shadow(color: .black.opacity(0.22), radius: 6, x: 2, y: 5)
        }
        .buttonStyle(KitapBasma(sakin: sakin))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(kitap.ad), \(kitap.yazar), \(kitap.yil), \(kitap.eserler.count) gravür")
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("kitap-\(kitap.id)")
    }
}

/// Kapağın gravür penceresi: üstü yarım daire, altı düz
struct KitapKemeri: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let yari = min(r.width / 2, r.height / 2)
        p.move(to: CGPoint(x: r.minX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.minY + yari))
        p.addArc(center: CGPoint(x: r.midX, y: r.minY + yari), radius: r.width / 2, startAngle: .degrees(180),
                 endAngle: .degrees(0), clockwise: false)
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        p.closeSubpath()
        return p
    }
}

/// `.book:active { transform: rotateY(-14deg) }`, sol kenardan; 400 ms
struct KitapBasma: ButtonStyle {
    let sakin: Bool
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .rotation3DEffect(.degrees(configuration.isPressed && !sakin ? -14 : 0), axis: (x: 0, y: 1, z: 0),
                              anchor: .leading, perspective: 0.6)
            .animation(sakin ? nil : .easeOut(duration: 0.4), value: configuration.isPressed)
    }
}

// MARK: Kitap sayfası

/// `.chapter`: yıl · gravür sayısı, başlık, yazar, tanıtım, paspartu, alt satır (‹ başlık / yer · j/n ›), küçük resim
/// şeridi ve bağlar (Paolo ile Francesca tablosu, Araf ve Cennet'e geçiş, Van Gogh karşılaştırması)
struct KitapSayfasi: View {
    let kitaplik: SanatciKitapligi
    let kitap: SanatciKitapligi.Kitap
    let sanatciAdi: String
    let galeri: GaleriKatalogu
    let il: Ilerleme
    let eylem: GaleriEylemleri
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketi
    @State private var sira: Int

    init(kitaplik: SanatciKitapligi, kitap: SanatciKitapligi.Kitap, baslangic: String, sanatciAdi: String,
         galeri: GaleriKatalogu, il: Ilerleme, eylem: GaleriEylemleri) {
        self.kitaplik = kitaplik
        self.kitap = kitap
        self.sanatciAdi = sanatciAdi
        self.galeri = galeri
        self.il = il
        self.eylem = eylem
        _sira = State(initialValue: kitap.eserler.firstIndex { $0.anahtar == baslangic } ?? 0)
    }

    private var stil: KitaplikStili { KitaplikStili(koyu: tema.koyu) }
    private var sakin: Bool { HareketAzaltildi.mi(sistemHareketi, tema) }
    private var resim: GaleriResim { GaleriResim(galeri: galeri, il: il) }
    private var eser: Eser { kitap.eserler[min(max(sira, 0), kitap.eserler.count - 1)] }

    var body: some View {
        let s = stil
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SanatciUst(etiket: sanatciAdi, geri: eylem.geri)
                Text("\(kitap.yil) · \(kitap.eserler.count) gravür")
                    .font(HikayeYazi.outfit(12, agirlik: 500, stil: .caption1)).tracking(1.4).textCase(.uppercase)
                    .foregroundStyle(s.soluk)
                    .padding(.top, 18)
                Text(kitap.ad).font(KitaplikStili.bodoni(38)).foregroundStyle(s.murekkep)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
                    .accessibilityAddTraits(.isHeader)
                Text(kitap.yazar).font(HikayeYazi.news(15, italik: true, stil: .subheadline)).foregroundStyle(s.vurgu)
                    .padding(.top, 2)
                Text(kitap.tanitim).font(HikayeYazi.news(17)).lineSpacing(4).foregroundStyle(s.murekkep)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 14)
                paspartu(s).padding(.top, 22)
                altSatir(s).padding(.top, 12)
                serit(s).padding(.top, 14)
                baglar(s).padding(.top, 18)
            }
            .padding(.horizontal, 23)
            .padding(.top, 12)
            .padding(.bottom, 40)
        }
        .scrollIndicators(.hidden)
        .background(s.zemin.ignoresSafeArea())
        #if DEBUG
        .task {
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            try? Data().write(to: FileManager.default.temporaryDirectory.appendingPathComponent("galeri-hazir"))
        }
        #endif
    }

    private func git(_ yeni: Int) {
        guard kitap.eserler.indices.contains(yeni), yeni != sira else { return }
        Titresim.secim()
        if sakin { sira = yeni } else { withAnimation(.easeOut(duration: 0.28)) { sira = yeni } }
    }

    /// `.mat`: paspartu (10 pt), en çok ekranın %42'si; dokununca tam ekran, yana kaydırınca komşu gravür
    private func paspartu(_ s: KitaplikStili) -> some View {
        let boy = UIScreen.main.bounds.height * 0.42
        let e = eser
        return Button {
            eylem.acBaglamli(kitap.eserler, sira, kitaplik.kunyeEkleri(kitap)) { son in sira = son }
        } label: {
            resim.gorsel(e, 800, kip: .fit)
                .aspectRatio(CGFloat(resim.oran(e) ?? 0.78), contentMode: .fit)
                .frame(maxWidth: .infinity, maxHeight: boy)
                .padding(10)
                .background(KitaplikStili.paspartu)
                .overlay(alignment: .bottomTrailing) {
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color.black.opacity(0.55))
                        .frame(width: 28, height: 28)
                        .background(Circle().fill(KitaplikStili.paspartu.opacity(0.9)))
                        .padding(14)
                        .accessibilityHidden(true)
                }
                .shadow(color: .black.opacity(0.18), radius: 8, y: 5)
                .id(e.anahtar)
                .transition(sakin ? .identity : .opacity)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 20).onEnded { d in
                let yon = KitaplikDuzeni.kaydirma(dx: d.translation.width, dy: d.translation.height)
                if yon != 0 { git(sira + yon) }
            }
        )
        .accessibilityLabel(e.gorunenAd)
        .accessibilityHint("Tam ekranda aç. Komşu gravür için sola ya da sağa kaydır.")
        .accessibilityAction(named: "Sonraki gravür") { git(sira + 1) }
        .accessibilityAction(named: "Önceki gravür") { git(sira - 1) }
        .accessibilityIdentifier("kitap-paspartu")
    }

    /// `.caption`: ‹ başlık / yer · müze · j/n › (uçlarda ok devre dışı)
    private func altSatir(_ s: KitaplikStili) -> some View {
        let e = eser
        return HStack(alignment: .center, spacing: 6) {
            ok("chevron.left", "Önceki gravür", etkin: sira > 0, s) { git(sira - 1) }
            VStack(spacing: 3) {
                Text(e.gorunenAd).font(HikayeYazi.news(20, italik: true, stil: .title3)).foregroundStyle(s.murekkep)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                Text(KitaplikDuzeni.altSatir(yer: kitap.yerler[sira], muze: e.muze, sira: sira, toplam: kitap.eserler.count))
                    .font(HikayeYazi.outfit(12, stil: .caption1)).foregroundStyle(s.soluk)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
            ok("chevron.right", "Sonraki gravür", etkin: sira < kitap.eserler.count - 1, s) { git(sira + 1) }
        }
    }

    private func ok(_ simge: String, _ etiket: String, etkin: Bool, _ s: KitaplikStili, _ eylem: @escaping () -> Void) -> some View {
        Button(action: eylem) {
            Image(systemName: simge).font(.system(size: 17, weight: .regular))
                .foregroundStyle(s.murekkep)
                .frame(width: 44, height: 44)
                .overlay(Circle().strokeBorder(s.cizgi, lineWidth: 1).padding(4))
        }
        .buttonStyle(.plain)
        .disabled(!etkin)
        .opacity(etkin ? 1 : 0.3)
        .accessibilityLabel(etiket)
    }

    /// `.strip`: 48 × 60 küçük resimler; seçili olanın çevresi çizgili
    private func serit(_ s: KitaplikStili) -> some View {
        ScrollViewReader { kaydir in
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(Array(kitap.eserler.enumerated()), id: \.offset) { j, e in
                        Button { git(j) } label: {
                            resim.gorsel(e, 400)
                                .frame(width: 48, height: 60)
                                .clipped()
                                .overlay(Rectangle().strokeBorder(j == sira ? s.vurgu : .clear, lineWidth: 1.5))
                                .padding(2)
                                .opacity(j == sira ? 1 : 0.72)
                        }
                        .buttonStyle(.plain)
                        .id(j)
                        .accessibilityLabel("\(j + 1). gravür: \(e.gorunenAd)")
                        .accessibilityAddTraits(j == sira ? .isSelected : [])
                    }
                }
                .padding(.vertical, 2)
            }
            .scrollIndicators(.hidden)
            .onChange(of: sira) { _, j in
                if sakin { kaydir.scrollTo(j, anchor: .center) } else { withAnimation { kaydir.scrollTo(j, anchor: .center) } }
            }
            .onAppear { kaydir.scrollTo(sira, anchor: .center) }
        }
    }

    /// `.related`
    @ViewBuilder private func baglar(_ s: KitaplikStili) -> some View {
        let e = eser
        VStack(alignment: .leading, spacing: 10) {
            if let b = kitaplik.ilgili(e) {
                bag(b.yazi, s) {
                    // Tablo görüntüleyicide; kapanınca sayfa aynı gravürde kalır
                    if let i = kitaplik.tablolar.firstIndex(where: { $0.anahtar == b.eser.anahtar }) {
                        eylem.ac(kitaplik.tablolar, i)
                    } else {
                        eylem.ac([b.eser], 0)
                    }
                }
            }
            if sira == kitap.eserler.count - 1, let g = kitaplik.gecis(kitap: kitap.id) {
                bag(g.yazi, s) { eylem.yerineGec(.kitap(kitaplik.sid, g.kitap.id, "")) }
            }
            if let c = kitaplik.karsilastirma, c.kitap == kitap.id {
                bag(c.yazi, s) { eylem.git(.kitaplik(kitaplik.sid, true)) }
            }
        }
    }

    private func bag(_ yazi: String, _ s: KitaplikStili, _ eylem: @escaping () -> Void) -> some View {
        Button(action: eylem) {
            HStack(spacing: 6) {
                Text(yazi)
                Text("→").accessibilityHidden(true)
            }
            .font(HikayeYazi.news(17, italik: true, stil: .body))
            .foregroundStyle(s.vurgu)
            .frame(minHeight: 44, alignment: .leading)
        }
        .buttonStyle(.plain)
    }
}

// MARK: Eserleri bul

/// `#links`: arama ("Kitap, eser, konu veya yazar"), yalnız kayıtlılar (☆), Van Gogh'un hikâyesinden, Konular
struct KitaplikBaglantilari: View {
    let kitaplik: SanatciKitapligi
    let sanatciAdi: String
    let karsilastirmayaKay: Bool
    let galeri: GaleriKatalogu
    let il: Ilerleme
    let eylem: GaleriEylemleri
    @Environment(TemaDeposu.self) private var tema
    @State private var sorgu = ""
    @State private var yalnizKayitli = false
    @FocusState private var odak: Bool

    private var stil: KitaplikStili { KitaplikStili(koyu: tema.koyu) }
    private var resim: GaleriResim { GaleriResim(galeri: galeri, il: il) }
    private var acici: KitaplikAcici { KitaplikAcici(kitaplik: kitaplik, eylem: eylem) }

    var body: some View {
        let s = stil
        ScrollViewReader { kaydir in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    GaleriSayfaUst(etiket: sanatciAdi, baslik: "Eserleri bul", geri: eylem.geri)
                    aramaSatiri(s).padding(.top, 6)
                    if sorgu.trimmingCharacters(in: .whitespaces).isEmpty && !yalnizKayitli {
                        if let c = kitaplik.karsilastirma {
                            karsilastirma(c, s).padding(.top, 28).id("karsilastirma")
                        }
                        konular(s).padding(.top, 30)
                    } else {
                        sonuclar(s).padding(.top, 20)
                    }
                }
                .padding(.horizontal, 23)
                .padding(.top, 12)
                .padding(.bottom, 40)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .task {
                guard karsilastirmayaKay else { return }
                try? await Task.sleep(nanoseconds: 300_000_000)
                kaydir.scrollTo("karsilastirma", anchor: .top)
            }
        }
        .background(s.zemin.ignoresSafeArea())
        #if DEBUG
        .task {
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            try? Data().write(to: FileManager.default.temporaryDirectory.appendingPathComponent("galeri-hazir"))
        }
        #endif
    }

    private func aramaSatiri(_ s: KitaplikStili) -> some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(s.soluk).accessibilityHidden(true)
                TextField("Kitap, eser, konu veya yazar", text: $sorgu)
                    .font(HikayeYazi.news(17))
                    .foregroundStyle(s.murekkep)
                    .focused($odak)
                    .submitLabel(.search)
                    .autocorrectionDisabled()
                    .accessibilityIdentifier("kitaplik-ara")
                if !sorgu.isEmpty {
                    Button { sorgu = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(s.soluk) }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Aramayı temizle")
                }
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 46)
            .overlay(RoundedRectangle(cornerRadius: 23, style: .continuous).strokeBorder(s.cizgi, lineWidth: 1))
            Button {
                Titresim.secim()
                yalnizKayitli.toggle()
            } label: {
                Image(systemName: yalnizKayitli ? "star.fill" : "star")
                    .font(.system(size: 17))
                    .foregroundStyle(yalnizKayitli ? s.vurgu : s.soluk)
                    .frame(width: 46, height: 46)
                    .overlay(Circle().strokeBorder(s.cizgi, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Yalnız koleksiyonundakiler")
            .accessibilityAddTraits(yalnizKayitli ? .isSelected : [])
        }
    }

    /// `.duo`: "Van Gogh’un hikâyesinden", iki eser yan yana, "Londra kitabını aç →"
    private func karsilastirma(_ c: SanatciKitapligi.Karsilastirma, _ s: KitaplikStili) -> some View {
        let ikili = [c.dore, c.karsi]
        return VStack(alignment: .leading, spacing: 12) {
            Text(c.baslik).font(HikayeYazi.news(22, stil: .title2)).foregroundStyle(s.murekkep)
                .accessibilityAddTraits(.isHeader)
            Text(c.metin).font(HikayeYazi.news(17)).lineSpacing(3).foregroundStyle(s.murekkep)
                .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .top, spacing: 12) {
                ForEach(Array(ikili.enumerated()), id: \.offset) { i, e in
                    Button { eylem.ac(ikili, i) } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            resim.gorsel(e, 800, kip: .fit)
                                .aspectRatio(CGFloat(resim.oran(e) ?? 0.8), contentMode: .fit)
                                .frame(maxWidth: .infinity, maxHeight: 230)
                                .padding(6)
                                .background(KitaplikStili.paspartu)
                            Text(e.gorunenAd).font(HikayeYazi.news(15, italik: true, stil: .footnote))
                                .foregroundStyle(s.murekkep)
                                .fixedSize(horizontal: false, vertical: true)
                            Text([resim.bilinenAd(e.sid), e.yil.map(String.init) ?? e.tarih].filter { !$0.isEmpty }
                                .joined(separator: " · "))
                                .font(HikayeYazi.outfit(11, stil: .caption2)).foregroundStyle(s.soluk)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .combine)
                    .accessibilityHint("Tam ekranda aç")
                }
            }
            if let k = kitaplik.kitap(c.kitap) {
                Button { eylem.git(.kitap(kitaplik.sid, k.id, "")) } label: {
                    HStack(spacing: 6) { Text("Londra kitabını aç"); Text("→").accessibilityHidden(true) }
                        .font(HikayeYazi.news(17, italik: true)).foregroundStyle(s.vurgu)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// Konular: her bağ bir satır (bir konu birden çok esere gider)
    private func konular(_ s: KitaplikStili) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Konular").font(HikayeYazi.news(22, stil: .title2)).foregroundStyle(s.murekkep)
                .padding(.bottom, 8)
                .accessibilityAddTraits(.isHeader)
            ForEach(kitaplik.konular) { b in
                let kitapAdi = b.kitap.flatMap { kitaplik.kitap($0)?.ad } ?? "Tablolar ve çizimler"
                satir(b.eser, baslik: galeri.konuAdi(b.konu) ?? b.ad, alt: "\(b.eser.gorunenAd) · \(kitapAdi)", s)
            }
        }
    }

    private func sonuclar(_ s: KitaplikStili) -> some View {
        let l = kitaplik.ara(sorgu, konuAdi: galeri.konuAdi)
            .filter { !yalnizKayitli || KoleksiyonKurallari.koleksiyondaMi(il, eser: $0) }
        return VStack(alignment: .leading, spacing: 0) {
            Text(l.isEmpty ? "" : "\(l.count) eser")
                .font(HikayeYazi.outfit(11, agirlik: 500, stil: .caption2)).tracking(1.4).textCase(.uppercase)
                .foregroundStyle(s.soluk)
                .padding(.bottom, 6)
            if l.isEmpty {
                Text(yalnizKayitli && sorgu.isEmpty ? "Henüz kayıtlı eser yok. Bir eseri büyütüp yıldıza dokun."
                                                    : "Sonuç bulunamadı.")
                    .font(HikayeYazi.news(17, italik: true)).foregroundStyle(s.soluk)
                    .padding(.top, 12)
            }
            ForEach(l) { e in
                let alt: String = {
                    if let y = kitaplik.yer(e.anahtar) {
                        return [y.kitap.ad, y.kitap.yerler[y.sira]].filter { !$0.isEmpty }.joined(separator: " · ")
                    }
                    return ["Tablolar ve çizimler", e.tarih].filter { !$0.isEmpty }.joined(separator: " · ")
                }()
                satir(e, baslik: e.gorunenAd, alt: alt, s)
            }
        }
        .accessibilityElement(children: .contain)
    }

    private func satir(_ e: Eser, baslik: String, alt: String, _ s: KitaplikStili) -> some View {
        Button { acici.ac(e) } label: {
            HStack(spacing: 14) {
                resim.gorsel(e, 400).frame(width: 52, height: 64).clipped()
                    .overlay(Rectangle().strokeBorder(s.cizgi, lineWidth: 1))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 3) {
                    Text(baslik).font(HikayeYazi.news(18)).foregroundStyle(s.murekkep)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(alt).font(HikayeYazi.outfit(12, stil: .caption1)).foregroundStyle(s.soluk)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 4)
                if KoleksiyonKurallari.koleksiyondaMi(il, eser: e) {
                    Image(systemName: "star.fill").font(.system(size: 12)).foregroundStyle(s.vurgu)
                        .accessibilityLabel("Koleksiyonunda")
                }
                Text("→").foregroundStyle(s.soluk).accessibilityHidden(true)
            }
            .padding(.vertical, 10)
            .overlay(alignment: .bottom) { s.cizgi.frame(height: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}

extension GaleriKatalogu {
    /// Sanatçının kitaplığı (yalnız sanatçı katalogdaysa). DEBUG'da CI ekran görüntüsü için katalogda olmayan sanatçının
    /// kitaplığı da kurulur (Doré sitenin kataloğuna sanat-atlasi #322 birleşince girer).
    func kitaplikBul(_ sid: String) -> SanatciKitapligi? {
        if let k = kitapliklar[sid] { return k }
        #if DEBUG
        if let v = KitaplikVerisi.paket?.kitapliklar[sid] {
            return SanatciKitapligi.cozumle(v, sid: sid, katalogEserleri: [], adresler: katalog.gorsel) { eserler[$0] ?? [] }
        }
        #endif
        return nil
    }
}
