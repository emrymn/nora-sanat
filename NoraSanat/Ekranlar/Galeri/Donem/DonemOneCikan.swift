// Z21c: dönem sayfasındaki "Öne çıkan eser" (AtlasDonemler index.html `feature7`, `init9`; `.exhibit7`, `.lab9`,
// `.stage9`, `.panel9`, `.slider9`, `.places9`, `.options9`) ve Yüksek Rönesans'ta kopya ile bugünkü duvar resmi
// (`loss8`; `.loss8`, `.slide8`). Hesaplar `DonemSayfasi.Lab` (NoraCekirdek, DonemLaboratuvari.swift) ve testli.
// Sürükleme, sürgü ve üç başlık tek ilerlemeyi paylaşır; "Yalın hâli" bütün katmanları geçici gizler. Işınlar sürüklenirken
// parmağa toplanır, bırakınca kaçış noktasına döner. Kılavuz yalnız paketteki kırpım ve en-boy oranındaki görsele
// uygulanır (`DonemOrtami.kilavuzlu`); değilse yalnız notlar ve başlıklar kalır. Hareketi Azalt'ta geçişler anında.
import SwiftUI
import NoraCekirdek

struct DonemOneCikan: View {
    let o: DonemOrtami
    /// Folyonun iç genişliği
    let alan: CGFloat
    let goster: (DonemEseri?) -> Void
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketi
    @State private var t: Double?
    @State private var yalin = false
    /// Işınların birleştiği nokta (yüzde); nil: kaçış noktası
    @State private var nokta: CGPoint?
    @State private var yatay: Bool?
    @State private var gecis: Task<Void, Never>?

    private var lab: DonemSayfasi.Lab { o.sayfa.oneCikan.lab }

    var body: some View {
        if let d = o.sayfa.oneCikanEser {
            icerik(d)
        }
    }

    private func icerik(_ d: DonemEseri) -> some View {
        let l = lab
        let deger = t ?? l.baslangic
        let durak = DonemSayfasi.Lab.durak(deger)
        let sakin = HareketAzaltildi.mi(sistemHareketi, tema)
        return VStack(spacing: 0) {
            DonemEtiketi(metin: "Öne çıkan eser", o: o)
            Text(d.ad.components(separatedBy: " (").first ?? d.ad)
                .font(DonemYazi.font("i", 34, stil: .title1))
                .tracking(-0.6)
                .lineSpacing(DonemYazi.satirArasi("i", 34, 34 * 1.02))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 11)
                .padding(.bottom, 16)
                .accessibilityAddTraits(.isHeader)
            Text(d.sanatciAdi)
                .font(DonemYazi.font("i", 18))
                .lineSpacing(DonemYazi.satirArasi("i", 18, 18 * 1.15))
                .fixedSize(horizontal: false, vertical: true)
            // `.lab9{margin-top:17px}`, `h3{margin:16px auto 7px}`
            Text(l.ad)
                .font(DonemYazi.font("e", 27, stil: .title2))
                .lineSpacing(DonemYazi.satirArasi("e", 27, 27 * 1.03))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 33)
                .padding(.bottom, 7)
                .accessibilityAddTraits(.isHeader)
            Text(l.yonerge)
                .font(DonemYazi.font("j", 15))
                .lineSpacing(DonemYazi.satirArasi("j", 15, 15 * 1.26))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: alan * 0.94)
                .padding(.bottom, 18)
            sahne(d, deger, sakin)
            DonemLabSurgusu(o: o, deger: deger, ad: l.ad, durum: l.basliklar[safe: durak] ?? "") { v in
                durdur()
                yalin = false
                t = v
            }
            .padding(.top, 15)
            basliklar(durak, sakin)
                .padding(.top, -9)
            Text(l.notlar[safe: durak] ?? "")
                .font(DonemYazi.font("e", 20))
                .lineSpacing(DonemYazi.satirArasi("e", 20, 20 * 1.31))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .multilineTextAlignment(.leading)
                .id(durak)
                .transition(sakin ? .identity : .opacity.combined(with: .offset(y: 4)))
                .padding(.top, 12)
                .accessibilityAddTraits(.updatesFrequently)
            secenekler(d)
                .padding(.top, 20)
        }
        .animation(sakin ? nil : .easeOut(duration: 0.26), value: durak)
        .multilineTextAlignment(.center)
        .foregroundStyle(o.murekkep)
        .frame(maxWidth: .infinity)
        // `.exhibit7{margin:44px 0 52px}`
        .padding(.top, 44)
        .padding(.bottom, 52)
        .onDisappear { durdur() }
    }

    // MARK: Sahne

    /// `.stage9`: görsel en çok 304 pt yüksek, sahne kenarlara 8 pt (ışınlarda 16) taşar
    private func sahne(_ d: DonemEseri, _ deger: Double, _ sakin: Bool) -> some View {
        let l = lab
        let tasma: CGFloat = l.katman == .isinlar ? 16 : 8
        let oran = CGFloat(max(d.oran, 0.1))
        let W = min(alan + 2 * tasma, 304 * oran)
        let H = W / oran
        let etkin = !yalin && (!l.kilavuzGerekir || o.kilavuzlu(d))
        return DonemLabPaneli(o: o, d: d, lab: l, t: deger, etkin: etkin, nokta: nokta, W: W, H: H)
            .frame(width: W, height: H)
            .contentShape(Rectangle())
            .modifier(DonemLabDokunusu(isinlar: l.katman == .isinlar, W: W, H: H, yatay: $yatay) { p, bitti in
                dokun(p, bitti, W, H, sakin)
            })
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(l.ad): \(d.kisaAd)")
            .accessibilityValue(l.basliklar[safe: DonemSayfasi.Lab.durak(deger)] ?? "")
            .accessibilityHint("Başlıklar arasında geçmek için yukarı ya da aşağı kaydır")
            .accessibilityAdjustableAction { y in
                let i = DonemSayfasi.Lab.durak(deger)
                git(min(2, max(0, i + (y == .increment ? 1 : -1))), sakin)
            }
            .frame(width: alan + 2 * tasma)
            .background {
                // `background: radial-gradient(#43352930, transparent 72%)`
                EllipticalGradient(stops: [.init(color: Color(DonemRenkleri.css("#43352930")), location: 0),
                                           .init(color: .clear, location: 0.72)],
                                   center: .center, startRadiusFraction: 0, endRadiusFraction: 0.7071)
                    .allowsHitTesting(false)
            }
            .padding(.horizontal, -tasma)
    }

    /// `touch`: yatay sürükleme ilerlemeyi parmağın yerine getirir; ışınlarda ilerleme sona gider ve çizgiler parmağa
    /// toplanır, bırakınca kaçış noktasına döner (`settle`)
    private func dokun(_ p: CGPoint?, _ bitti: Bool, _ W: CGFloat, _ H: CGFloat, _ sakin: Bool) {
        let isinlar = lab.katman == .isinlar
        if let p, !bitti {
            durdur()
            yalin = false
            let x = Double(min(1, max(0, p.x / max(W, 1))))
            if isinlar {
                t = 1
                nokta = CGPoint(x: x * 100, y: Double(min(1, max(0, p.y / max(H, 1)))) * 100)
            } else {
                t = x
            }
        } else if bitti, isinlar, let bas = nokta {
            durdur()
            guard !sakin else { nokta = nil; return }
            gecis = Task { @MainActor in
                let bitis = lab.kacis.map { CGPoint(x: $0.x, y: $0.y) } ?? CGPoint(x: 49.21, y: 46.97)
                let sure = DonemSayfasi.Lab.donusSuresi
                let ilk = Date()
                while !Task.isCancelled {
                    let k = Date().timeIntervalSince(ilk) / sure
                    let u = DonemSayfasi.Lab.donus(k)
                    nokta = CGPoint(x: bas.x + (bitis.x - bas.x) * u, y: bas.y + (bitis.y - bas.y) * u)
                    if k >= 1 { nokta = nil; break }
                    try? await Task.sleep(for: .milliseconds(16))
                }
            }
        }
    }

    // MARK: Başlıklar ve seçenekler

    /// `.places9`: üç başlık; dokununca ilerleme o başlığa yumuşakça gider (`move9`)
    private func basliklar(_ durak: Int, _ sakin: Bool) -> some View {
        HStack(spacing: 0) {
            ForEach(Array(lab.basliklar.enumerated()), id: \.offset) { i, b in
                let secili = i == durak
                Button { git(i, sakin) } label: {
                    Text(b)
                        .font(DonemYazi.font("j", 16))
                        .underline(secili, color: o.altin)
                        .lineSpacing(DonemYazi.satirArasi("j", 16, 16 * 1.12))
                        .multilineTextAlignment(i == 0 ? .leading : i == 2 ? .trailing : .center)
                        .opacity(secili ? 1 : 0.68)
                        .frame(maxWidth: .infinity, minHeight: 44,
                               alignment: i == 0 ? .leading : i == 2 ? .trailing : .center)
                        .contentShape(Rectangle())
                }
                .buttonStyle(DonemBasmaStili())
                .accessibilityAddTraits(secili ? .isSelected : [])
                .accessibilityHint("Görseli bu bölüme getirir")
            }
        }
    }

    /// `.options9`: "Yalın hâli" ve tam ekran
    private func secenekler(_ d: DonemEseri) -> some View {
        HStack(spacing: 0) {
            Button {
                durdur()
                yalin.toggle()
            } label: {
                Text(yalin ? "İncelemeye dön" : "Yalın hâli")
                    .font(DonemYazi.font("j", 16))
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(DonemBasmaStili())
            .accessibilityAddTraits(yalin ? .isSelected : [])
            .accessibilityHint(yalin ? "Çizgileri ve gölgeleri geri getirir" : "Çizgileri ve gölgeleri geçici olarak gizler")
            Rectangle().fill(o.cizgi).frame(width: 1, height: 30)
            if o.eser(d) != nil {
                Button { goster(d) } label: {
                    HStack(spacing: 7) {
                        GenisletSimgesi().stroke(style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                            .frame(width: 21, height: 21)
                        Text("Tam ekran")
                    }
                    .font(DonemYazi.font("j", 16))
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(DonemBasmaStili())
                .accessibilityLabel("Eseri tam ekranda aç: \(d.kisaAd)")
            }
        }
        .padding(.vertical, 5)
        .overlay(alignment: .top) { Rectangle().fill(o.cizgi).frame(height: 1) }
        .overlay(alignment: .bottom) { Rectangle().fill(o.cizgi).frame(height: 1) }
    }

    // MARK: Geçişler

    /// `move9(i*50)`: 770 ms, `u²(3−2u)`; Hareketi Azalt'ta anında
    private func git(_ i: Int, _ sakin: Bool) {
        durdur()
        yalin = false
        nokta = nil
        let hedef = DonemSayfasi.Lab.baslikIlerlemesi(i)
        let bas = t ?? lab.baslangic
        guard !sakin else { t = hedef; return }
        gecis = Task { @MainActor in
            let ilk = Date()
            while !Task.isCancelled {
                let u = Date().timeIntervalSince(ilk) / DonemSayfasi.Lab.gecisSuresi
                t = bas + (hedef - bas) * DonemSayfasi.Lab.yumusak(u)
                if u >= 1 { break }
                try? await Task.sleep(for: .milliseconds(16))
            }
        }
    }

    private func durdur() {
        gecis?.cancel()
        gecis = nil
    }
}

/// Sahnenin dokunuşu: ışınlarda her yöne (sayfa kaymaz, `touch-action: none`), öbürlerinde yalnız yatay sürükleme ve
/// dokunuş (dikey sürükleme sayfayı kaydırır, `touch-action: pan-y`)
struct DonemLabDokunusu: ViewModifier {
    let isinlar: Bool
    let W: CGFloat
    let H: CGFloat
    @Binding var yatay: Bool?
    /// (yer, bitti)
    let degisti: (CGPoint?, Bool) -> Void

    func body(content: Content) -> some View {
        if isinlar {
            content.gesture(DragGesture(minimumDistance: 0)
                .onChanged { v in degisti(v.location, false) }
                .onEnded { _ in degisti(nil, true) })
        } else {
            content
                .simultaneousGesture(DragGesture(minimumDistance: 6)
                    .onChanged { v in
                        if yatay == nil {
                            yatay = YatayKaydirma.yonu(dx: Double(v.translation.width), dy: Double(v.translation.height))
                        }
                        guard yatay == true else { return }
                        degisti(v.location, false)
                    }
                    .onEnded { _ in
                        yatay = nil
                        degisti(nil, true)
                    })
                .onTapGesture(coordinateSpace: .local) { p in
                    degisti(p, false)
                    degisti(nil, true)
                }
        }
    }
}

// MARK: - Panel

/// `.panel9`: görsel ve üstündeki katman (`.fx9`). Katlanan kanatlar panelin dışına taşabilir; öbürleri kırpılır.
struct DonemLabPaneli: View {
    let o: DonemOrtami
    let d: DonemEseri
    let lab: DonemSayfasi.Lab
    let t: Double
    /// Katman gösterilsin mi (yalın hâlde ya da kılavuz bu görsele uymuyorsa hayır)
    let etkin: Bool
    let nokta: CGPoint?
    let W: CGFloat
    let H: CGFloat

    private typealias Lab = DonemSayfasi.Lab
    private static let cizgiRengi = Color(DonemRenkleri.css("#ffe5a3"))
    private static let cizgiGolgesi = Color(DonemRenkleri.css("#1e1008"))

    var body: some View {
        let k = etkin ? lab.katman : .yok
        ZStack {
            gorsel(k)
            if etkin { katman(k) }
        }
        .frame(width: W, height: H)
        .modifier(DonemLabKirpimi(kirp: k != .kanatlar))
        // `box-shadow: 0 7px 18px #1c140526` (kanatlarda ve uzaklıkta yok)
        .shadow(color: k == .kanatlar || k == .uzaklik ? .clear : Color(DonemRenkleri.css("#1c140526")), radius: 9, y: 7)
    }

    private func resim() -> some View {
        DonemEserGorseli(o: o, d: d, boy: 1280, kip: .fill)
            .frame(width: W, height: H)
    }

    @ViewBuilder private func gorsel(_ k: Lab.Katman) -> some View {
        switch k {
        case .kanatlar:
            // `.orig9{clip-path: inset(0 var(--edge))}`
            let e = W * CGFloat(lab.kenar ?? 23) / 100
            resim().mask { Rectangle().padding(.horizontal, e) }
        case .uzaklik:
            let u = Lab.uzaklik(t)
            resim()
                .scaleEffect(CGFloat(u.olcek))
                .offset(x: CGFloat(u.dx) * W, y: CGFloat(u.dy) * H)
        case .karsitlik:
            resim().contrast(Lab.karsitlik(t))
        default:
            resim()
        }
    }

    @ViewBuilder private func katman(_ k: Lab.Katman) -> some View {
        switch k {
        case .kanatlar: kanatlar()
        case .isinlar: isinlar()
        case .alanlar: alanlar()
        case .izler: izler()
        case .serit: serit()
        case .perde: perde()
        case .siluet: siluet()
        default: EmptyView()
        }
    }

    /// `.wing9`: kenarlardaki iki kanat iç kenarlarından menteşeli (`perspective: 680px`)
    private func kanatlar() -> some View {
        let e = W * CGFloat(lab.kenar ?? 23) / 100
        let a = Lab.kanatAcilari(t)
        let derinlik = max(e, H) / 680
        let golge = Color(DonemRenkleri.css("#24150933"))
        return ZStack {
            resim()
                .frame(width: e, alignment: .leading)
                .clipped()
                .shadow(color: golge, radius: 5, y: 8)
                .rotation3DEffect(.degrees(a.sol), axis: (x: 0, y: 1, z: 0), anchor: .trailing, perspective: derinlik)
                .frame(maxWidth: .infinity, alignment: .leading)
            resim()
                .frame(width: e, alignment: .trailing)
                .clipped()
                .shadow(color: golge, radius: 5, y: 8)
                .rotation3DEffect(.degrees(a.sag), axis: (x: 0, y: 1, z: 0), anchor: .leading, perspective: derinlik)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .frame(width: W, height: H)
        .allowsHitTesting(false)
    }

    /// `perspective`: tavandan ve köşelerden birleşme noktasına dokuz çizgi; nokta yalnız sonda görünür
    private func isinlar() -> some View {
        let uclar = lab.isinlar ?? []
        let kacis = lab.kacis.map { CGPoint(x: $0.x, y: $0.y) } ?? CGPoint(x: 49.21, y: 46.97)
        let n = nokta ?? kacis
        let pay = Lab.isinIlerlemesi(t, sayi: uclar.count)
        return ZStack(alignment: .topLeading) {
            Canvas { ctx, boy in
                ctx.scaleBy(x: boy.width / 100, y: boy.height / 100)
                for (i, u) in uclar.enumerated() where pay[i] > 0 {
                    var p = Path()
                    p.move(to: CGPoint(x: u.x, y: u.y))
                    p.addLine(to: n)
                    ctx.stroke(p.trimmedPath(from: 0, to: pay[i]), with: .color(Self.cizgiRengi),
                               style: StrokeStyle(lineWidth: 0.51, lineCap: .round))
                }
            }
            .shadow(color: Self.cizgiGolgesi, radius: 1, y: 1)
            // `.eye9`: 24 pt halka
            Circle()
                .strokeBorder(Color(DonemRenkleri.css("#fff4b7")), lineWidth: 1)
                .background(Circle().stroke(Color(DonemRenkleri.css("#ffcb6d50")), lineWidth: 3).padding(-2))
                .frame(width: 24, height: 24)
                .shadow(color: Color(DonemRenkleri.css("#1c0c07")), radius: 3)
                .position(x: n.x / 100 * W, y: n.y / 100 * H)
                .opacity(Lab.gozOpakligi(t))
        }
        .frame(width: W, height: H)
        .allowsHitTesting(false)
    }

    /// `.veil9`: üç durak arasında kayan aydınlık elips (`radial-gradient(ellipse w% h% at x% y%, transparent 62%,
    /// #100b0599 155%)`) ve varsa çizgi
    private func alanlar() -> some View {
        let a = lab.alan(t)
        return ZStack {
            Canvas { ctx, boy in
                guard let a else { return }
                let rx = max(CGFloat(0.5), CGFloat(a.en) / 100 * boy.width)
                let ry = max(CGFloat(0.5), CGFloat(a.boy) / 100 * boy.height)
                let c = CGPoint(x: CGFloat(a.x) / 100 * boy.width, y: CGFloat(a.y) / 100 * boy.height)
                let koseler = [CGPoint.zero, CGPoint(x: boy.width, y: 0), CGPoint(x: 0, y: boy.height),
                               CGPoint(x: boy.width, y: boy.height)]
                let uzak: CGFloat = koseler.map { hypot(($0.x - c.x) / rx, ($0.y - c.y) / ry) }.max() ?? 1
                let son = max(CGFloat(1.55), uzak)
                let koyu = Color(DonemRenkleri.css("#100b0599"))
                let g = Gradient(stops: [.init(color: koyu.opacity(0), location: 0.62 / son),
                                         .init(color: koyu, location: 1.55 / son), .init(color: koyu, location: 1)])
                var k = ctx
                k.translateBy(x: c.x, y: c.y)
                k.scaleBy(x: rx, y: ry)
                k.fill(Path(CGRect(x: -son, y: -son, width: 2 * son, height: 2 * son)),
                       with: .radialGradient(g, center: .zero, startRadius: 0, endRadius: son))
            }
            if let yol = lab.alanCizgisi {
                cizgi(yol, t)
            }
        }
        .frame(width: W, height: H)
        .allowsHitTesting(false)
    }

    /// `tracks`: üç iz sırayla
    private func izler() -> some View {
        let pay = Lab.izIlerlemesi(t)
        return ZStack {
            ForEach(Array((lab.izler ?? []).enumerated()), id: \.offset) { i, yol in
                cizgi(yol, pay[safe: i] ?? 0)
            }
        }
        .frame(width: W, height: H)
        .allowsHitTesting(false)
    }

    /// `.trace9 path`: 0–100 kutusunda, gerilerek (`preserveAspectRatio="none"`), çizilen payı kadar
    private func cizgi(_ yol: String, _ pay: Double) -> some View {
        DonemCizgisi(svg: "<svg viewBox=\"0 0 100 100\"><path d=\"\(yol)\"/></svg>", renk: Self.cizgiRengi, kalinlik: 0.51,
                     uzat: true, ilerleme: max(0, min(1, pay)))
            .shadow(color: Self.cizgiGolgesi, radius: 1, y: 1)
            .frame(width: W, height: H)
    }

    /// `.shade9` (bands, depth): karanlığın içinde kayan aydınlık şerit
    private func serit() -> some View {
        let koyu = DonemRenkleri.css("#100b05a6")
        let duraklar = Lab.seritDuraklari(lab.seritMerkezi(t)).map {
            Gradient.Stop(color: Color(koyu, $0.koyu), location: CGFloat($0.konum))
        }
        let yatay = lab.tur == "bands"
        return LinearGradient(stops: duraklar, startPoint: yatay ? .leading : .top, endPoint: yatay ? .trailing : .bottom)
            .frame(width: W, height: H)
            .allowsHitTesting(false)
    }

    /// `.curtain9`: zemin renginde perde; veil üstten açılır, frame sağdan
    private func perde() -> some View {
        let p = lab.perde(t)
        return Rectangle()
            .fill(Color(o.renk.zemin))
            .frame(width: W * CGFloat(p.en), height: H * CGFloat(p.boy))
            .shadow(color: Color(DonemRenkleri.css("#29191025")), radius: 3, y: 2)
            .frame(width: W, height: H, alignment: .topTrailing)
            .allowsHitTesting(false)
    }

    /// silhouette: figürün dışı karartılır (`polygon(evenodd, …)`), karartı kenarlara açılır
    private func siluet() -> some View {
        let s = lab.siluetCokgeni(t)
        return Canvas { ctx, boy in
            guard s.count > 2 else { return }
            var p = Path(CGRect(origin: .zero, size: boy))
            let nokta = { (n: DonemSayfasi.Lab.XY) in
                CGPoint(x: CGFloat(n.x) / 100 * boy.width, y: CGFloat(n.y) / 100 * boy.height)
            }
            p.move(to: nokta(s[0]))
            for n in s.dropFirst() { p.addLine(to: nokta(n)) }
            p.closeSubpath()
            ctx.fill(p, with: .color(Color(DonemRenkleri.css("#140f0cbb"))), style: FillStyle(eoFill: true))
        }
        .frame(width: W, height: H)
        .allowsHitTesting(false)
    }
}

/// Kanatlar dışında panel kırpılır (`overflow: hidden`)
struct DonemLabKirpimi: ViewModifier {
    let kirp: Bool

    func body(content: Content) -> some View {
        if kirp { content.clipped() } else { content }
    }
}

// MARK: - Sürgü

/// `.slider9 input`: ince çizgi (dolu kısmı mürekkep rengi) ve altın eşkenar dörtgen tutamaç; 42 pt yüksek
struct DonemLabSurgusu: View {
    let o: DonemOrtami
    let deger: Double
    let ad: String
    let durum: String
    let degisti: (Double) -> Void
    @State private var yatay: Bool?

    var body: some View {
        GeometryReader { g in
            let w = g.size.width
            let x = 8 + CGFloat(deger) * max(0, w - 16)
            ZStack(alignment: .leading) {
                HStack(spacing: 0) {
                    Rectangle().fill(o.murekkep).frame(width: w * CGFloat(deger))
                    Rectangle().fill(o.cizgi)
                }
                .frame(height: 1)
                ZStack {
                    RoundedRectangle(cornerRadius: 2).stroke(o.altin, lineWidth: 1).frame(width: 18, height: 18)
                    RoundedRectangle(cornerRadius: 2).fill(Color(o.renk.zemin)).frame(width: 16, height: 16)
                    RoundedRectangle(cornerRadius: 1).fill(o.altin).frame(width: 10, height: 10)
                }
                .rotationEffect(.degrees(45))
                .position(x: x, y: g.size.height / 2)
            }
            .contentShape(Rectangle())
            .simultaneousGesture(DragGesture(minimumDistance: 4)
                .onChanged { v in
                    if yatay == nil {
                        yatay = YatayKaydirma.yonu(dx: Double(v.translation.width), dy: Double(v.translation.height))
                    }
                    guard yatay == true else { return }
                    degisti(Self.konum(v.location.x, w))
                }
                .onEnded { _ in yatay = nil })
            .onTapGesture(coordinateSpace: .local) { p in degisti(Self.konum(p.x, w)) }
        }
        .frame(height: 42)
        .accessibilityElement()
        .accessibilityLabel(ad)
        .accessibilityValue(durum)
        .accessibilityAdjustableAction { y in
            degisti(min(1, max(0, deger + (y == .increment ? 0.1 : -0.1))))
        }
    }

    static func konum(_ x: CGFloat, _ w: CGFloat) -> Double {
        Double(min(1, max(0, (x - 8) / max(1, w - 16))))
    }
}

// MARK: - Yüksek Rönesans: kopya ile bugünkü duvar resmi

/// `loss8`: Giampietrino'nun yaklaşık 1520 tarihli kopyası bugünkü Son Akşam Yemeği'nin üstünde; çizgi sürüklenir.
/// Görseller yalnız paketteki kırpımlarıyla aynıysa (yoksa bölüm gösterilmez, `DonemOrtami.kopyaKarsilastirmasi`).
struct DonemKopyaKarsilastirmasi: View {
    let o: DonemOrtami
    let bugun: DonemEseri
    let kopya: Eser
    let kopyaOrani: Double
    let tamEkran: (Eser) -> Void
    @State private var kesim = DonemKopyaKutusu.baslangic
    @State private var yatay: Bool?

    var body: some View {
        VStack(spacing: 0) {
            DonemEtiketi(metin: "İki resim, bir ipucu", o: o)
            Text("Kapının ardında")
                .font(DonemYazi.font("i", 32, stil: .title2))
                .padding(.top, 9)
                .padding(.bottom, 20)
                .accessibilityAddTraits(.isHeader)
            HStack {
                Text("Giampietrino · kopya")
                Spacer(minLength: 8)
                Text("Leonardo · bugün")
            }
            .font(DonemYazi.font("j", 13))
            .padding(.vertical, 6)
            .padding(.horizontal, -6)
            kutu
                .padding(.horizontal, -9)
            Text("Çizgiyi sağa sürükle")
                .font(DonemYazi.font("j", 14))
                .padding(.vertical, 13)
                .accessibilityHidden(true)
            Text("Giampietrino’nun yaklaşık 1520’de yaptığı kopyada İsa’nın bir ayağı diğerinin önünde. Masanın altındaki bu küçük ayrıntı, duvar kesildiğinde resmin hangi bölümünün kaybolduğunu gösteriyor.")
                .font(DonemYazi.font("e", 20))
                .lineSpacing(DonemYazi.satirArasi("e", 20, 20 * 1.4))
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 18)
            Button { tamEkran(kopya) } label: {
                HStack(spacing: 7) {
                    Text("Kopyanın tamamı")
                    GenisletSimgesi().stroke(style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                        .frame(width: 21, height: 21)
                }
                .font(DonemYazi.font("j", 15))
                .frame(maxWidth: .infinity, minHeight: 46)
                .contentShape(Rectangle())
            }
            .buttonStyle(DonemBasmaStili())
            .accessibilityLabel("Giampietrino kopyasını tam ekranda aç")
        }
        .multilineTextAlignment(.center)
        .foregroundStyle(o.murekkep)
        .padding(.top, 22)
        .padding(.bottom, 14)
        .overlay(alignment: .top) { Rectangle().fill(o.cizgi).frame(height: 1) }
        .overlay(alignment: .bottom) { Rectangle().fill(o.cizgi).frame(height: 1) }
        .padding(.vertical, 23)
    }

    /// `.slide8`: 2,35 oranında kutu; kopya soldan `kesim` kadar görünür
    private var kutu: some View {
        Color.clear
            .aspectRatio(DonemKopyaKutusu.oran, contentMode: .fit)
            .overlay {
                GeometryReader { g in
                    let w = g.size.width
                    let b = DonemKopyaKutusu.bugun(bugun.oran)
                    let k = DonemKopyaKutusu.kopya(kopyaOrani)
                    let x = min(max(1, w * CGFloat(kesim)), w - 1)
                    ZStack(alignment: .topLeading) {
                        DonemEserGorseli(o: o, d: bugun, boy: 1280, kip: .fill)
                            .frame(width: CGFloat(b.en) * w, height: CGFloat(b.boy) * w)
                            .offset(x: CGFloat(b.x) * w, y: CGFloat(b.y) * w)
                        UzakGorsel(url: o.resim.url(kopya, 1280), icerik: .fill, yedek: o.resim.yedek(kopya))
                            .frame(width: CGFloat(k.en) * w, height: CGFloat(k.boy) * w)
                            .offset(x: CGFloat(k.x) * w, y: CGFloat(k.y) * w)
                            .frame(width: w, height: g.size.height, alignment: .topLeading)
                            .mask(alignment: .leading) { Rectangle().frame(width: w * CGFloat(kesim)) }
                        // `.line8`
                        Rectangle()
                            .fill(Color(DonemRenkleri.css("#fff2cc")))
                            .frame(width: 2, height: g.size.height)
                            .shadow(color: Color(DonemRenkleri.css("#23150b")), radius: 2.5)
                            .offset(x: x - 1)
                        Text("‹\u{3000}›")
                            .font(DonemYazi.font("e", 19))
                            .foregroundStyle(Color(DonemRenkleri.css("#4e361d")))
                            .frame(width: 36, height: 36)
                            .background(Circle().fill(Color(DonemRenkleri.css("#fffae9")))
                                .shadow(color: Color(DonemRenkleri.css("#29190677")), radius: 3, y: 1))
                            .position(x: x, y: g.size.height / 2)
                    }
                    .frame(width: w, height: g.size.height, alignment: .topLeading)
                    .clipped()
                    .contentShape(Rectangle())
                    .simultaneousGesture(DragGesture(minimumDistance: 6)
                        .onChanged { v in
                            if yatay == nil {
                                yatay = YatayKaydirma.yonu(dx: Double(v.translation.width), dy: Double(v.translation.height))
                            }
                            guard yatay == true else { return }
                            kesim = Double(min(1, max(0, v.location.x / max(w, 1))))
                        }
                        .onEnded { _ in yatay = nil })
                    .onTapGesture(coordinateSpace: .local) { p in kesim = Double(min(1, max(0, p.x / max(w, 1)))) }
                }
            }
            .clipped()
            .shadow(color: Color(DonemRenkleri.css("#20160722")), radius: 7.5, y: 6)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Kopyayı bugünkü görüntünün üzerine kaydır")
            .accessibilityValue("Kopya yüzde \(Int((kesim * 100).rounded()))")
            .accessibilityHint("Masanın altında, kopyada İsa’nın ayakları; bugünkü duvarda kapının açıldığı boşluk")
            .accessibilityAdjustableAction { y in
                kesim = min(1, max(0, kesim + (y == .increment ? 0.05 : -0.05)))
            }
    }
}

private extension Array {
    subscript(safe i: Int) -> Element? { indices.contains(i) ? self[i] : nil }
}
