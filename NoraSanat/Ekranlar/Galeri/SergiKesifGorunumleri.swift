// Z14b · Galeri › Başyapıtlar sergisinin on bir keşfi. Kaynak: Emre'nin yüklediği Basyapitlar-Claude.zip (Kaynak.html
// `addStudy`, `mount`, `.lens`, `.stage`, `.discover`, `.study`, `.math`, `.scope`, `.split`, `.optic`, `.zoomable`,
// `.compareSky`, `.paint button`, `.spark`, `@keyframes draw/glint/foil/gleam`; Kesifler.mp4, Yeni-Kesifler.mp4,
// Yansimalar.mp4). Ölçüler ve kurallar NoraCekirdek'te (`SergiKesfi`, `KesifOlculeri`, `SihirliKare`, `PikselBoyama`);
// koordinatlar görselin kendi alanına oranla ölçeklenir. Hareketi Azalt açıkken hareketler oynamaz, sonuç hemen görünür.
import NoraCekirdek
import SwiftUI
import UIKit

// MARK: Görselin üstündeki keşif

/// Satırdaki görselin keşif hâli: yakınlaşma (aynalar, gökyüzleri, Âdem), çizgiler (dalga, perspektif), altın ışıltısı,
/// palet vurgusu
struct KesifGorseli: ViewModifier {
    let kesif: SergiKesfi?
    let sira: Int
    let acik: Bool
    let ton: Int
    let b: Basyapit
    let kaynak: SergiKaynagi
    let sakin: Bool
    var bitti: () -> Void = {}

    func body(content: Content) -> some View {
        switch kesif {
        case .ayna?:
            content
                .modifier(KesifYakinlasmasi(y: KesifOlculeri.aynalar[min(sira, 1)], acik: acik, sakin: sakin,
                                            egri: .timingCurve(0.23, 0.77, 0.28, 1, duration: 0.95)))
                .brightness(acik ? 0.12 : 0)
                .background(SergiBoya.c("#292520"))
                .shadow(color: SergiBoya.c("#2a29262b"), radius: 7, y: 6)
        case .gokyuzu?:
            content
                .modifier(KesifYakinlasmasi(y: KesifOlculeri.gokyuzleri[min(sira, 1)], acik: acik, sakin: sakin,
                                            egri: .timingCurve(0.3, 0.1, 0.16, 1, duration: 1.05)))
                .shadow(color: SergiBoya.c("#070f1566"), radius: 6, y: 6)
        case .yaratilis? where b.anahtar.hasSuffix(SergiKesfi.yaratilis.eser ?? "-"):
            content.modifier(KesifYakinlasmasi(y: KesifOlculeri.yaratilis, acik: acik, sakin: sakin,
                                               egri: .timingCurve(0.28, 0.73, 0.17, 1, duration: 1.05)))
        case .dalga? where sira == 0:
            content.overlay { KesifIzleri(yollar: KesifOlculeri.dalgaIzleri, kutu: CGSize(width: 400, height: 274), acik: acik, sakin: sakin) }
        case .perspektif? where sira == 0:
            content.overlay {
                KesifIzleri(yollar: KesifOlculeri.perspektifIzleri, kutu: CGSize(width: 600, height: 400), acik: acik, sakin: sakin,
                            nokta: CGPoint(x: KesifOlculeri.kacisNoktasi.x, y: KesifOlculeri.kacisNoktasi.y))
            }
        case .altin? where sira == 0:
            content.overlay { KesifAltini(b: b, kaynak: kaynak, acik: acik, sakin: sakin, bitti: bitti) }
        case .palet? where sira == 0:
            content.overlay { KesifPaletKatmani(b: b, kaynak: kaynak, ton: ton) }
        default:
            content
        }
    }
}

/// `transform: translate(dx, dy) scale(k)`, `transform-origin`; görselin kutusunda kırpılır
struct KesifYakinlasmasi: ViewModifier {
    let y: KesifYakinlik
    let acik: Bool
    let sakin: Bool
    let egri: Animation

    func body(content: Content) -> some View {
        content
            .visualEffect { c, g in
                // CSS `translate(...) scale(...)`: önce ölçek (kendi noktası çevresinde), sonra kayma
                c.scaleEffect(acik ? y.olcek : 1, anchor: UnitPoint(x: y.ox, y: y.oy))
                    .offset(x: acik ? y.dx * g.size.width : 0, y: acik ? y.dy * g.size.height : 0)
            }
            .clipped()
            .animation(sakin ? nil : egri, value: acik)
    }
}

/// `viewBox` birimlerinde yol, kutuya en ve boy ayrı ölçeklenir (`preserveAspectRatio="none"`)
struct KutuYolu: Shape {
    let d: String
    let kutu: CGSize
    func path(in r: CGRect) -> Path {
        sergiYolu(d).applying(CGAffineTransform(scaleX: r.width / kutu.width, y: r.height / kutu.height)
            .concatenating(CGAffineTransform(translationX: r.minX, y: r.minY)))
    }
}

/// `.stage svg`: çizgiler sırayla çizilir (1.65 s, aralarında 0.16 s); kaçış noktası sonra parlar (1.9 s)
struct KesifIzleri: View {
    let yollar: [String]
    let kutu: CGSize
    let acik: Bool
    let sakin: Bool
    var nokta: CGPoint? = nil

    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .topLeading) {
                ForEach(Array(yollar.enumerated()), id: \.offset) { i, d in
                    KutuYolu(d: d, kutu: kutu)
                        .trim(from: 0, to: acik ? 1 : 0)
                        .stroke(SergiBoya.c("#ffedb7"), style: StrokeStyle(lineWidth: 1.55, lineCap: .round, lineJoin: .round))
                        .animation(acik && !sakin ? .easeInOut(duration: 1.65).delay(Double(i) * 0.16) : nil, value: acik)
                }
                if let n = nokta {
                    let sx = g.size.width / kutu.width, sy = g.size.height / kutu.height
                    ZStack {
                        Circle().stroke(SergiBoya.c("#ffedb7"), lineWidth: 1.55).frame(width: 18 * sx, height: 18 * sx)
                        Circle().fill(SergiBoya.c("#fff3bc")).frame(width: 5 * sx, height: 5 * sx)
                    }
                    .position(x: n.x * sx, y: n.y * sy)
                    .opacity(acik ? 1 : 0)
                    .animation(acik && !sakin ? .easeOut(duration: 0.48).delay(1.9) : nil, value: acik)
                }
            }
            .shadow(color: SergiBoya.c("#0d142a"), radius: 1, y: 1)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Görselin piksellerini işleyen yardımcı (700 piksel genişlikte, `surface()`)
enum KesifPikselleri {
    static func oku(_ url: URL?) async -> (veri: [UInt8], en: Int, boy: Int)? {
        guard let r = await GorselCozucu.shared.resim(url, piksel: 960), let cg = r.cgImage else { return nil }
        return await Task.detached(priority: .userInitiated) { () -> ([UInt8], Int, Int)? in
            let en = 700
            let boy = max(1, Int((700 * Double(cg.height) / Double(max(1, cg.width))).rounded()))
            var veri = [UInt8](repeating: 0, count: en * boy * 4)
            let ok = veri.withUnsafeMutableBytes { p -> Bool in
                guard let ctx = CGContext(data: p.baseAddress, width: en, height: boy, bitsPerComponent: 8, bytesPerRow: en * 4,
                                          space: CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
                ctx.draw(cg, in: CGRect(x: 0, y: 0, width: en, height: boy))
                return true
            }
            return ok ? (veri, en, boy) : nil
        }.value.map { (veri: $0.0, en: $0.1, boy: $0.2) }
    }

    /// Önceden çarpılmamış RGBA'dan görsel
    static func resim(_ veri: [UInt8], en: Int, boy: Int) -> UIImage? {
        guard let saglayici = CGDataProvider(data: Data(veri) as CFData),
              let cg = CGImage(width: en, height: boy, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: en * 4,
                               space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.last.rawValue),
                               provider: saglayici, decode: nil, shouldInterpolate: true, intent: .defaultIntent) else { return nil }
        return UIImage(cgImage: cg)
    }
}

/// Klimt: altın varak katmanı (ekran kipi, %74) soldan sağa geçen ışıkla görünür (3.4 s), ışıltılar parlar; bitince
/// keşif kapanır. Hareketi Azalt'ta katman %38, ışıltılar duruk.
struct KesifAltini: View {
    let b: Basyapit
    let kaynak: SergiKaynagi
    let acik: Bool
    let sakin: Bool
    let bitti: () -> Void
    @State private var katman: UIImage?
    @State private var gecis = false

    var body: some View {
        GeometryReader { g in
            ZStack {
                if acik, let katman {
                    Image(uiImage: katman).resizable()
                        .blendMode(.screen)
                        .opacity(sakin ? 0.38 : 0.74)
                        .mask {
                            if sakin {
                                Rectangle()
                            } else {
                                LinearGradient(stops: [.init(color: .clear, location: 0.34), .init(color: .black.opacity(0.33), location: 0.44),
                                                       .init(color: .black, location: 0.5), .init(color: .black.opacity(0.33), location: 0.56),
                                                       .init(color: .clear, location: 0.66)],
                                               startPoint: UnitPoint(x: 0, y: 0.3), endPoint: UnitPoint(x: 1, y: 0.7))
                                    .frame(width: g.size.width * 4)
                                    .offset(x: gecis ? 0 : -g.size.width * 3)
                                    .frame(width: g.size.width, alignment: .leading)
                            }
                        }
                }
                if acik {
                    ForEach(Array(KesifOlculeri.isiltilar.enumerated()), id: \.offset) { _, n in
                        KesifIsiltisi(sakin: sakin, gecikme: KesifOlculeri.isiltiGecikmesi(n.0, n.1))
                            .frame(width: g.size.width * 0.07, height: g.size.width * 0.07)
                            .position(x: g.size.width * n.0 / 100 + g.size.width * 0.035, y: g.size.height * n.1 / 100 + g.size.width * 0.035)
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .task(id: acik) {
            guard acik else { gecis = false; return }
            if katman == nil, let e = kaynak.eser(b), let p = await KesifPikselleri.oku(kaynak.resim.url(e, 960)) {
                let isle = await Task.detached { PikselBoyama.altin(p.veri, en: p.en, boy: p.boy) }.value
                katman = KesifPikselleri.resim(isle, en: p.en, boy: p.boy)
            }
            guard !sakin, !Task.isCancelled else { return }
            gecis = false
            withAnimation(.easeInOut(duration: 3.4)) { gecis = true }
            try? await Task.sleep(nanoseconds: 3_400_000_000)
            if !Task.isCancelled { bitti() }
        }
    }
}

/// `.spark`: dört köşeli ışıltı (1.2 s, ortada parlar)
struct KesifIsiltisi: View {
    let sakin: Bool
    let gecikme: Double
    @State private var an = false

    var body: some View {
        KutuYolu(d: "M50 0L56 43L100 50L56 57L50 100L44 57L0 50L44 43Z", kutu: CGSize(width: 100, height: 100))
            .fill(SergiBoya.c("#fff2c6"))
            .opacity(sakin ? 0.8 : (an ? 1 : 0))
            .scaleEffect(sakin ? 1 : (an ? 1 : 0.3))
            .task {
                guard !sakin else { return }
                try? await Task.sleep(nanoseconds: UInt64(gecikme * 1_000_000_000))
                withAnimation(.easeInOut(duration: 0.58)) { an = true }
                try? await Task.sleep(nanoseconds: 620_000_000)
                withAnimation(.easeInOut(duration: 0.62)) { an = false }
            }
    }
}

/// Monet: seçilen tona yakın bölgeler aydınlanır, gerisi kararır (katman 0.4 s'de belirir)
struct KesifPaletKatmani: View {
    let b: Basyapit
    let kaynak: SergiKaynagi
    let ton: Int
    @State private var kaynakPiksel: (veri: [UInt8], en: Int, boy: Int)?
    @State private var katman: UIImage?

    var body: some View {
        ZStack {
            if let katman, ton >= 0 {
                Image(uiImage: katman).resizable().transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.4), value: ton)
        .mask {
            LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.15),
                                   .init(color: .black, location: 0.85), .init(color: .clear, location: 1)],
                           startPoint: .top, endPoint: .bottom)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .task(id: ton) {
            guard ton >= 0 else { return }
            if kaynakPiksel == nil, let e = kaynak.eser(b) { kaynakPiksel = await KesifPikselleri.oku(kaynak.resim.url(e, 960)) }
            guard let p = kaynakPiksel, !Task.isCancelled else { return }
            let t = ton
            let isle = await Task.detached { PikselBoyama.palet(p.veri, ton: t) }.value
            guard !Task.isCancelled, t == ton else { return }
            katman = KesifPikselleri.resim(isle, en: p.en, boy: p.boy)
        }
    }
}

// MARK: Düğmeler

/// `.discover`: büyüteç simgesi ve italik yazı, altı çizili, ortada
struct KesifDugmesi: View {
    let yazi: String
    let renk: Color
    let acik: Bool
    var sola = false
    let eylem: () -> Void

    var body: some View {
        Button(action: eylem) {
            HStack(spacing: 9) {
                SergiSimge(yol: SergiSimge.ara).frame(width: sola ? 17 : 18, height: sola ? 17 : 18)
                Text(yazi).font(SergiYazi.news(18, italik: true)).multilineTextAlignment(.center)
            }
            .foregroundStyle(renk)
            .padding(.horizontal, 4)
            .frame(minHeight: sola ? 45 : 44)
            .overlay(alignment: .bottom) { (sola ? SergiBoya.c("#34493d66") : renk).frame(height: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity, alignment: sola ? .leading : .center)
        .accessibilityAddTraits(acik ? .isSelected : [])
    }
}

/// `.paint button`: Monet'nin paleti, beş ton; seçilen halkalı; altında açıklama
struct KesifPaleti: View {
    @Binding var ton: Int
    let en: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) {
                ForEach(Array(PikselBoyama.tonlar.enumerated()), id: \.offset) { i, t in
                    Button { ton = ton == i ? -1 : i } label: {
                        SergiLeke(renk: SergiBoya.c(t.renk), cift: i % 2 == 1)
                            .frame(width: min(46, max(40, en * 0.114)) * 0.64, height: min(46, max(40, en * 0.114)) * 0.64)
                            .padding(5)
                            .overlay { if ton == i { Circle().stroke(SergiBoya.c("#533d2d"), lineWidth: 1) } }
                            .frame(width: min(46, max(40, en * 0.114)), height: 46)
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(t.ad)
                    .accessibilityAddTraits(ton == i ? .isSelected : [])
                }
                Spacer(minLength: 6)
                Text("MONET’NİN PALETİ").font(SergiYazi.outfit(9)).tracking(1).foregroundStyle(SergiBoya.c("#594430"))
                    .multilineTextAlignment(.trailing).frame(maxWidth: en * 0.27, alignment: .trailing)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, en * 0.05).padding(.top, 10)
            Text(ton >= 0 ? PikselBoyama.tonlar[ton].ad : SergiKesfi.palet.baslik)
                .font(SergiYazi.news(17, italik: true)).foregroundStyle(SergiBoya.c("#403429"))
                .frame(minHeight: 44, alignment: .topLeading)
                .padding(.horizontal, en * 0.06).padding(.top, 7)
                .accessibilityAddTraits(.updatesFrequently)
        }
    }
}

// MARK: Keşif paneli (satırın altında)

/// Satırın altındaki keşif: düğme ve (tematik bölümlerde) açılan çalışma alanı
struct KesifPaneli: View {
    let kesif: SergiKesfi
    @Binding var acik: Bool
    let satir: SergiSatiri
    let en: CGFloat
    let motif: SergiMotifi?
    let kaynak: SergiKaynagi
    let sakin: Bool

    var body: some View {
        let ink = motif.map { SergiBoya.c($0.renkler.murekkep) } ?? SergiBoya.murekkep
        let soft = motif.map { SergiBoya.c($0.renkler.yumusak) } ?? SergiBoya.alt
        switch kesif {
        case .ayna:
            KesifDugmesi(yazi: acik ? kesif.kapat(sakin: sakin) : kesif.baslik, renk: SergiBoya.c("#253e36"), acik: acik, sola: true) { degistir() }
                .padding(.top, 9)
        case .gokyuzu:
            VStack(spacing: 0) {
                if acik {
                    Text("Munch’un ufka paralel renk şeritlerini Van Gogh’un gökyüzündeki dönen fırça izleriyle karşılaştır.")
                        .font(SergiYazi.news(18)).lineSpacing(5).foregroundStyle(SergiBoya.c("#f4e9d4"))
                        .frame(maxWidth: .infinity, alignment: .leading).padding(.top, 20)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }
                KesifDugmesi(yazi: acik ? kesif.kapat(sakin: sakin) : kesif.baslik, renk: SergiBoya.c("#edcf95"), acik: acik) { degistir() }
                    .padding(.top, 14)
            }
            .clipped()
        case .dalga, .perspektif, .altin:
            let renk = kesif == .dalga ? SergiBoya.c("#193954") : kesif == .altin ? SergiBoya.c("#edcf95") : SergiBoya.c("#634325")
            KesifDugmesi(yazi: acik ? kesif.kapat(sakin: sakin) : kesif.baslik, renk: renk, acik: acik) { degistir() }
                .padding(.top, 14)
        case .palet:
            EmptyView()
        default:
            VStack(spacing: 0) {
                KesifDugmesi(yazi: acik ? kesif.kapat(sakin: sakin) : kesif.baslik, renk: soft, acik: acik) { degistir() }
                    .frame(maxWidth: en * 0.95)
                    .padding(.bottom, 12)
                if acik {
                    KesifCalismasi(kesif: kesif, en: en * 0.89, ink: ink, soft: soft, kaynak: kaynak, sakin: sakin)
                        .padding(.horizontal, en * 0.055)
                        .padding(.top, 6).padding(.bottom, 12)
                        .transition(.opacity.combined(with: .offset(y: 16)))
                }
            }
            .frame(width: en)
            .padding(.bottom, 14)
        }
    }

    private func degistir() {
        withAnimation(sakin ? nil : .easeOut(duration: kesif == .gokyuzu ? 0.65 : 0.42)) { acik.toggle() }
    }
}

/// `.study article`: tematik bölüm keşiflerinin içeriği
struct KesifCalismasi: View {
    let kesif: SergiKesfi
    let en: CGFloat
    let ink: Color
    let soft: Color
    let kaynak: SergiKaynagi
    let sakin: Bool

    var body: some View {
        switch kesif {
        case .sihirliKare: SihirliKareGorunumu(en: en, ink: ink, soft: soft, kaynak: kaynak)
        case .mevsimler: MevsimlerGorunumu(en: en, ink: ink, soft: soft, kaynak: kaynak)
        case .buyutec: BuyutecGorunumu(en: en, ink: ink, kaynak: kaynak)
        case .atasozleri: AtasozleriGorunumu(en: en, ink: ink, soft: soft, kaynak: kaynak, sakin: sakin)
        default:
            Text("Âdem’in işaret parmağı aşağı kıvrılıyor. Karşısındaki parmak ona doğru uzanıyor. İkisinin arasında küçücük bir boşluk kalıyor.")
                .font(SergiYazi.news(18)).lineSpacing(5).foregroundStyle(ink).multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
        }
    }
}

/// `.study p`
private func calismaMetni(_ t: String, _ ink: Color) -> some View {
    Text(t).font(SergiYazi.news(18)).lineSpacing(5).foregroundStyle(ink).multilineTextAlignment(.center)
        .frame(maxWidth: .infinity).padding(.top, 14)
}

/// `.tabs`: altı çizili seçili sekme
private struct KesifSekmeleri: View {
    let adlar: [String]
    @Binding var secili: Int
    let ink: Color
    let soft: Color

    var body: some View {
        HStack(spacing: 22) {
            ForEach(Array(adlar.enumerated()), id: \.offset) { i, ad in
                Button { secili = i } label: {
                    Text(ad).font(SergiYazi.news(17, italik: true))
                        .foregroundStyle(secili == i ? ink : soft)
                        .frame(minHeight: 44)
                        .overlay(alignment: .bottom) { (secili == i ? ink : .clear).frame(height: 1).offset(y: -8) }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(secili == i ? .isSelected : [])
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 9)
    }
}

/// Dürer: 4 × 4 kare; bir sayıya dokununca satırı, sütunu ya da köşegeni yanar ve toplamı yazılır
struct SihirliKareGorunumu: View {
    let en: CGFloat
    let ink: Color
    let soft: Color
    let kaynak: SergiKaynagi
    @State private var kip = 0
    @State private var secim = 0

    var body: some View {
        let k = SihirliKare.Kip(rawValue: kip) ?? .satir
        let yanan = Set(SihirliKare.yanan(k, secim))
        let w = min(en * 0.68, 260)
        let b = SergiKesfi.sihirliKare.eser.flatMap { kaynak.kayitlar[$0] ?? kaynak.kayitlar["q:" + $0] }
        VStack(spacing: 0) {
            if let b {
                Text((b.gorunenBaslik + " · " + kaynak.sanatci(b)).uppercased(with: Locale(identifier: "tr_TR")))
                    .font(SergiYazi.outfit(10)).tracking(2.2).foregroundStyle(soft)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.fixed(w / 4), spacing: 0), count: 4), spacing: 0) {
                ForEach(0..<16, id: \.self) { i in
                    Button { secim = i } label: {
                        Text("\(SihirliKare.sayilar[i])").font(SergiYazi.news(23))
                            .foregroundStyle(yanan.contains(i) ? SergiBoya.c("#2c2720") : ink)
                            .frame(width: w / 4, height: w / 4)
                            .background(yanan.contains(i) ? SergiBoya.c("#e9c790") : .clear)
                            .overlay(Rectangle().stroke(SergiBoya.c("#dfc39638"), lineWidth: 1))
                            .animation(.easeOut(duration: 0.26), value: yanan.contains(i))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(SihirliKare.etiket(i))
                    .accessibilityAddTraits(yanan.contains(i) ? .isSelected : [])
                }
            }
            .frame(width: w)
            .overlay(Rectangle().stroke(SergiBoya.c("#dfc39666"), lineWidth: 1))
            .padding(.top, 16).padding(.bottom, 8)
            Text(SihirliKare.toplam(k, secim)).font(SergiYazi.news(23)).foregroundStyle(soft)
                .accessibilityAddTraits(.updatesFrequently)
            KesifSekmeleri(adlar: SihirliKare.Kip.allCases.map(\.ad), secili: $kip, ink: ink, soft: soft)
            calismaMetni("Bir sayıya dokun. Her satır, sütun ve iki ana köşegen de 34 eder. Son sıradaki 15 ve 14, gravürün yılını verir.", ink)
        }
    }
}

/// Bruegel: Karda Avcılar ile Hasat Zamanı arasındaki çizgi parmakla sürüklenir
struct MevsimlerGorunumu: View {
    let en: CGFloat
    let ink: Color
    let soft: Color
    let kaynak: SergiKaynagi
    @State private var yuzde: Double = 48
    @State private var yatay: Bool?

    var body: some View {
        let kis = SergiKesfi.mevsimler.eser.flatMap { kaynak.kayitlar[$0] ?? kaynak.kayitlar["q:" + $0] }
        let yaz = kaynak.kayitlar[SergiKesfi.hasat] ?? kaynak.kayitlar["q:" + SergiKesfi.hasat]
        let boy = en / max(0.2, CGFloat(yaz.map { kaynak.oran($0.anahtar) } ?? 1.38))
        VStack(spacing: 0) {
            HStack {
                Text("KARDA AVCILAR").font(SergiYazi.outfit(10)).tracking(1.4)
                Spacer()
                Text("HASAT ZAMANI").font(SergiYazi.outfit(10)).tracking(1.4)
            }
            .foregroundStyle(soft)
            .padding(.bottom, 10)
            ZStack(alignment: .topLeading) {
                if let yaz, let e = kaynak.eser(yaz) {
                    UzakGorsel(url: kaynak.resim.url(e, 1000), icerik: .fill, yedek: kaynak.resim.yedek(e)).frame(width: en, height: boy)
                }
                if let kis, let e = kaynak.eser(kis) {
                    UzakGorsel(url: kaynak.resim.url(e, 1000), icerik: .fill, yedek: kaynak.resim.yedek(e)).frame(width: en, height: boy)
                        .mask(alignment: .leading) { Rectangle().frame(width: en * yuzde / 100) }
                }
                Rectangle().fill(SergiBoya.c("#fff9ea")).frame(width: 1, height: boy)
                    .shadow(color: SergiBoya.c("#30210e88"), radius: 2)
                    .offset(x: en * yuzde / 100)
                Text("‹  ›").font(.custom("Georgia", size: 20)).foregroundStyle(SergiBoya.c("#433b29"))
                    .frame(width: 35, height: 35)
                    .background(Circle().fill(SergiBoya.c("#f4eddc")).shadow(color: SergiBoya.c("#11111144"), radius: 4, y: 2))
                    .offset(x: en * yuzde / 100 - 17.5, y: boy / 2 - 17.5)
            }
            .frame(width: en, height: boy, alignment: .topLeading)
            .clipped()
            .shadow(color: SergiBoya.c("#140c0426"), radius: 6, y: 4)
            .contentShape(Rectangle())
            .simultaneousGesture(DragGesture(minimumDistance: 6).onChanged { v in
                if yatay == nil { yatay = YatayKaydirma.yonu(dx: Double(v.translation.width), dy: Double(v.translation.height)) }
                guard yatay == true else { return }
                yuzde = min(100, max(0, Double(v.location.x / en * 100)))
            }.onEnded { _ in yatay = nil })
            .onTapGesture(coordinateSpace: .local) { p in yuzde = min(100, max(0, Double(p.x / en * 100))) }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Kış ve yaz arasındaki sınır")
            .accessibilityValue(KesifOlculeri.mevsimDegeri(yuzde))
            .accessibilityAdjustableAction { y in yuzde = min(100, max(0, yuzde + (y == .increment ? 5 : -5))) }
            calismaMetni("Çizgiyi sürükle. Bruegel’in iki manzarasında ön plandaki ağaçların ufku nasıl böldüğüne bak.", ink)
        }
    }
}

/// Seurat: tablonun üstünde 3.6 kat büyüten yuvarlak cam; parmakla sürüklenir
struct BuyutecGorunumu: View {
    let en: CGFloat
    let ink: Color
    let kaynak: SergiKaynagi
    @State private var x = 0.55
    @State private var y = 0.52
    @State private var yatay: Bool?

    var body: some View {
        let b = SergiKesfi.buyutec.eser.flatMap { kaynak.kayitlar[$0] ?? kaynak.kayitlar["q:" + $0] }
        let oran = b.map { kaynak.oran($0.anahtar) } ?? 1.49
        let boy = en / CGFloat(max(0.2, oran))
        let o = KesifOlculeri.buyutec(x: x, y: y, oran: oran)
        let cam = en * 0.39
        VStack(spacing: 0) {
            ZStack(alignment: .topLeading) {
                if let b, let e = kaynak.eser(b) {
                    UzakGorsel(url: kaynak.resim.url(e, 1000), icerik: .fill, yedek: kaynak.resim.yedek(e)).frame(width: en, height: boy)
                    ZStack(alignment: .topLeading) {
                        UzakGorsel(url: kaynak.resim.url(e, 1600), icerik: .fill, yedek: kaynak.resim.yedek(e))
                            .frame(width: cam * o.icEn, height: cam * o.icEn / CGFloat(oran))
                            .offset(x: cam * o.icX, y: cam * o.icY)
                    }
                    .frame(width: cam, height: cam, alignment: .topLeading)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(SergiBoya.c("#f3d896"), lineWidth: 2))
                    .background(Circle().stroke(SergiBoya.c("#211f1f55"), lineWidth: 8))
                    .shadow(color: SergiBoya.c("#19191777"), radius: 6, y: 3)
                    .offset(x: en * o.camX, y: boy * o.camY)
                    .allowsHitTesting(false)
                }
            }
            .frame(width: en, height: boy, alignment: .topLeading)
            .clipped()
            .shadow(color: SergiBoya.c("#140c0426"), radius: 6, y: 4)
            .contentShape(Rectangle())
            .simultaneousGesture(DragGesture(minimumDistance: 6).onChanged { v in
                if yatay == nil { yatay = YatayKaydirma.yonu(dx: Double(v.translation.width), dy: Double(v.translation.height)) }
                guard yatay == true else { return }
                x = min(1, max(0, Double(v.location.x / en)))
                y = min(1, max(0, Double(v.location.y / boy)))
            }.onEnded { _ in yatay = nil })
            .onTapGesture(coordinateSpace: .local) { p in
                x = min(1, max(0, Double(p.x / en)))
                y = min(1, max(0, Double(p.y / boy)))
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Büyütecin konumu")
            .accessibilityValue("Yüzde \(Int((x * 100).rounded()))")
            .accessibilityAdjustableAction { a in x = min(1, max(0, x + (a == .increment ? 0.05 : -0.05))) }
            calismaMetni("Büyüteci sürükle. Seurat’nın yan yana koyduğu renk noktaları uzaktan bakınca birleşiyor.", ink)
        }
    }
}

/// Bruegel: Felemenk Atasözleri'nde üç ayrıntı; sekme seçilince tablo oraya yakınlaşır, altında atasözü
struct AtasozleriGorunumu: View {
    let en: CGFloat
    let ink: Color
    let soft: Color
    let kaynak: SergiKaynagi
    let sakin: Bool
    @State private var secili = 0

    var body: some View {
        let b = SergiKesfi.atasozleri.eser.flatMap { kaynak.kayitlar[$0] ?? kaynak.kayitlar["q:" + $0] }
        let oran = b.map { kaynak.oran($0.anahtar) } ?? 1.39
        let boy = en / CGFloat(max(0.2, oran))
        VStack(spacing: 0) {
            ZStack {
                if let b, let e = kaynak.eser(b) {
                    UzakGorsel(url: kaynak.resim.url(e, 1600), icerik: .fill, yedek: kaynak.resim.yedek(e))
                        .frame(width: en, height: boy)
                        .modifier(KesifYakinlasmasi(y: KesifOlculeri.atasozu(secili), acik: true, sakin: sakin,
                                                    egri: .timingCurve(0.28, 0.73, 0.17, 1, duration: 1.05)))
                        .animation(sakin ? nil : .timingCurve(0.28, 0.73, 0.17, 1, duration: 1.05), value: secili)
                }
            }
            .frame(width: en, height: boy)
            .clipped()
            .shadow(color: SergiBoya.c("#140c0426"), radius: 6, y: 4)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Felemenk Atasözleri, yakın görünüm: " + KesifOlculeri.atasozuAdlari[secili])
            if let t = b?.bak, t.indices.contains(secili) {
                Text(t[secili]).font(SergiYazi.news(18)).lineSpacing(5).foregroundStyle(ink)
                    .multilineTextAlignment(.center).frame(maxWidth: .infinity).padding(.top, 14)
                    .accessibilityAddTraits(.updatesFrequently)
            }
            KesifSekmeleri(adlar: KesifOlculeri.atasozuAdlari, secili: $secili, ink: ink, soft: soft)
        }
    }
}
