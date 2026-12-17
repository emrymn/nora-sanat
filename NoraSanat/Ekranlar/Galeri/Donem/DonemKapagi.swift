// Z21: dönem sayfasının kapağı (AtlasDonemler index.html `page`, `awaken`, `filigree`, `.scene`, `.pal`, `.by`).
// Kapak eseri kenardan kenara; açılışta dönemin maskesiyle (elips, perde, köşe) açılır, üstünde kapak süsü çizilir,
// bazı dönemlerde sahne (kıvılcım, sis, dalga, esinti) oynar. Hareketi Azalt'ta hepsi son hâlinde durur.
import SwiftUI
import NoraCekirdek

struct DonemKapagi: View {
    let o: DonemOrtami
    /// Güvenli alanın üstü (kapak durum çubuğunun altına da uzanır)
    let ust: CGFloat
    let genislik: CGFloat
    let geri: () -> Void
    let tamEkran: () -> Void
    /// Kapak eserine dokununca İncele stüdyosu (`#art` › `study()`)
    let incele: () -> Void
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketi
    @State private var acik = false
    @State private var cizim = 0.0

    private var sakin: Bool { HareketAzaltildi.mi(sistemHareketi, tema) }
    private static let yazi = RGBA(css: "#fff4dd") ?? RGBA(1, 0.96, 0.87)

    /// `.aN h1{font-weight}`: Gotik 540, İzlenimcilik 350, Ekspresyonizm 800; öbürleri 400
    static func baslikAgirligi(_ sira: Int) -> CGFloat { [2: 540, 21: 350, 26: 800][sira] ?? 400 }

    var body: some View {
        let s = o.sayfa
        let h = CGFloat(DonemDuzeni.kapakYuksekligi(s))
        ZStack(alignment: .topLeading) {
            Color(RGBA(css: "#15120d") ?? RGBA(0.08, 0.07, 0.05))
            gorsel(h)
            // `header:after`
            LinearGradient(stops: [
                .init(color: Color(RGBA(css: "#110d0926") ?? RGBA(0, 0, 0, 0.15)), location: 0),
                .init(color: .clear, location: 0.22), .init(color: .clear, location: 0.44),
                .init(color: Color(RGBA(css: "#130e0bd9") ?? RGBA(0, 0, 0, 0.85)), location: 1),
            ], startPoint: .top, endPoint: .bottom)
            .allowsHitTesting(false)
            if let tur = DonemSahnesi.tur(s.sira) {
                DonemSahnesi(tur: tur, sakin: sakin).allowsHitTesting(false)
            }
            // `.tracery`: kapak süsü (200 × 200, uzatılmış), çizilerek belirir
            DonemCizgisi(svg: DonemCizimleri.filigran(s, o.sekiller), renk: Color(RGBA(css: "#ffe4a5") ?? Self.yazi),
                         kalinlik: 0.45, uzat: true, ilerleme: sakin ? 1 : cizim)
                .opacity(0.78)
                .shadow(color: Color(RGBA(css: "#171005a0") ?? RGBA(0, 0, 0, 0.6)), radius: 1, y: 1)
            baslik(h)
            ustDugmeler
        }
        .frame(width: genislik, height: h)
        .clipped()
        .overlay(alignment: .bottom) { kapakAlti(s) }
        .onAppear {
            guard !acik else { return }
            if sakin {
                acik = true
                cizim = 1
            } else {
                withAnimation(.easeOut(duration: 0.95)) { acik = true }
                withAnimation(.easeInOut(duration: 2.4).delay(0.35)) { cizim = 1 }
            }
        }
    }

    // MARK: Görsel

    @ViewBuilder private func gorsel(_ h: CGFloat) -> some View {
        let s = o.sayfa
        DonemEserGorseli(o: o, d: s.kapakEseri, boy: 1280, kip: .fill, odak: [50, s.sekil.kapakOdagi])
            .frame(width: genislik, height: h)
            .clipped()
            .mask { DonemKapakMaskesi(tur: s.sekil.maske, p: acik ? 1 : 0) }
            .opacity(acik ? 1 : 0.25)
            .contentShape(Rectangle())
            .onTapGesture(perform: incele)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(s.kapakEseri.map { "Kapak eseri: \($0.kisaAd), \($0.sanatciAdi)" } ?? s.akim)
            .accessibilityHint("Eseri inceleme stüdyosunda açar")
            .accessibilityAddTraits(.isButton)
    }

    // MARK: Başlık

    @ViewBuilder private func baslik(_ h: CGFloat) -> some View {
        let s = o.sayfa
        if let b = s.gorunus.baslik, b.dikey == true {
            dikeyBaslik(s, b)
        } else {
            yatayBaslik(s, s.gorunus.baslik)
        }
    }

    /// `header > div`: dönem (Jost 11, büyük harf) ve başlık (dönemin yazısı); ölçülen sol ve alt boşlukla
    private func yatayBaslik(_ s: DonemSayfasi, _ b: DonemSayfasi.Gorunus.Baslik?) -> some View {
        let orta = b?.hiza == "orta"
        let boy = CGFloat(DonemDuzeni.baslikBoyu(s, genislik: Double(genislik)))
        let tr = Locale(identifier: "tr_TR")
        let metin = b?.buyuk == true ? s.akim.uppercased(with: tr) : s.akim
        let sol = CGFloat(b?.sol ?? 27.3) * genislik / 390
        let cizgi = b?.cizgi
        // `:is(.a4,.a6,.a13,.a16,.a19) header small:after`: dönemin altında, yazı alanının %35'i genişliğinde ışık
        // çizgisi (11 pt üstte ve altta); açılışta ortadan uzar (`grow` 1.2 s)
        let parilti = [4, 6, 13, 16, 19].contains(s.sira)
        let alan = genislik - sol - genislik * 0.06
        return VStack(alignment: orta ? .center : .leading, spacing: 0) {
            Text(s.donem.uppercased(with: tr))
                .font(DonemYazi.font("j", 11, agirlik: 500, stil: nil))
                .tracking(2.15)
                .foregroundStyle(Color(RGBA(css: "#ffe7aa") ?? Self.yazi))
            if parilti {
                LinearGradient(colors: [.clear, Color(RGBA(css: "#fff2bf") ?? Self.yazi), .clear],
                               startPoint: .leading, endPoint: .trailing)
                    .frame(width: alan * 0.35, height: 1)
                    .scaleEffect(x: acik ? 1 : 0.001, y: 1)
                    .animation(sakin ? nil : .timingCurve(0.25, 0.1, 0.25, 1, duration: 1.2), value: acik)
                    .padding(.vertical, 11)
                    .accessibilityHidden(true)
            }
            Text(metin)
                .padding(.top, parilti ? 0 : 8)
                .font(DonemYazi.font(s.yazi, boy, agirlik: Self.baslikAgirligi(s.sira), stil: nil))
                .lineSpacing(DonemYazi.satirArasi(s.yazi, boy, boy * 1.04))
                .multilineTextAlignment(orta ? .center : .leading)
                .minimumScaleFactor(0.6)
                .foregroundStyle(Color(Self.yazi))
                .shadow(color: Color(RGBA(css: "#20130866") ?? RGBA(0, 0, 0, 0.4)), radius: 6, y: 2)
                .accessibilityAddTraits(.isHeader)
        }
        .frame(maxWidth: .infinity, alignment: orta ? .center : .leading)
        .padding(.leading, CGFloat(cizgi?.ic ?? 0))
        .overlay(alignment: .leading) {
            if let c = cizgi {
                // Art Nouveau: `border-left: 4px double`
                let w = CGFloat(c.kalinlik), ince = max(1, (w / 3).rounded())
                HStack(spacing: w - 2 * ince) {
                    Rectangle().frame(width: ince)
                    Rectangle().frame(width: ince)
                }
                .foregroundStyle(Color(DonemRenkleri.css(c.renk)))
            }
        }
        .padding(.leading, sol)
        .padding(.trailing, genislik * 0.06)
        .padding(.bottom, CGFloat(b?.alt ?? 24))
        .rotationEffect(.degrees(b?.aci ?? 0))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        .allowsHitTesting(false)
        .birKezBelir(0.18, dy: 18, sure: 0.8)
    }

    /// Ukiyo-e: sağda dikey kartuş (`writing-mode: vertical-rl`, açık zemin, çift çizgi)
    private func dikeyBaslik(_ s: DonemSayfasi, _ b: DonemSayfasi.Gorunus.Baslik) -> some View {
        let k = b.kartus
        let tr = Locale(identifier: "tr_TR")
        let dikey = DikeyYazi()
        return dikey {
            VStack(alignment: .leading, spacing: 4) {
                Text(s.donem.uppercased(with: tr))
                    .font(DonemYazi.font("j", 9, agirlik: 500, stil: nil))
                    .tracking(2.15)
                    .foregroundStyle(Color(RGBA(css: "#ac3823") ?? Self.yazi))
                Text(s.akim)
                    .font(DonemYazi.font(s.yazi, CGFloat(b.boy), stil: nil))
                    .foregroundStyle(Color(DonemRenkleri.css(k?.yazi, RGBA(0.1, 0.18, 0.29))))
                    .accessibilityAddTraits(.isHeader)
            }
            .fixedSize()
            .rotationEffect(.degrees(90))
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
        .background(Color(DonemRenkleri.css(k?.zemin, RGBA(0.98, 0.91, 0.78, 0.94))))
        .donemKenari(k?.kenar, "kose")
        .padding(.trailing, genislik * 0.06)
        .padding(.bottom, CGFloat(b.alt))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        .allowsHitTesting(false)
        .birKezBelir(0.18, dy: 18, sure: 0.8)
    }

    // MARK: Düğmeler

    /// `.top`: solda geri (prototipte dönem seçici yalnız önizleme içindi), sağda eseri tam ekranda aç
    private var ustDugmeler: some View {
        HStack {
            yuvarlak("Geri", geri) { GaleriIkon(simge: .geri, boyut: 22, kalinlik: 1.4) }
            Spacer()
            yuvarlak("Eseri tam ekranda aç", tamEkran) {
                GenisletSimgesi().stroke(style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                    .frame(width: 21, height: 21)
            }
        }
        .padding(.horizontal, genislik * 0.05)
        .padding(.top, max(16, ust) + 5)
        .birKezBelir(0.39, dy: 14)
    }

    private func yuvarlak<S: View>(_ etiket: String, _ eylem: @escaping () -> Void, @ViewBuilder simge: () -> S) -> some View {
        Button(action: eylem) {
            simge()
                .foregroundStyle(Color(Self.yazi))
                .frame(width: 43, height: 43)
                .background(Circle().fill(Color(RGBA(css: "#17141196") ?? RGBA(0, 0, 0, 0.6))))
                .overlay(Circle().strokeBorder(Color(RGBA(css: "#ffefcb66") ?? Self.yazi), lineWidth: 1))
                .frame(width: 44, height: 44)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(etiket)
    }

    /// Erken Rönesans: kapağın altında çift çizgi (`border-bottom: 5px double`)
    @ViewBuilder private func kapakAlti(_ s: DonemSayfasi) -> some View {
        if let k = s.gorunus.kapakAlti {
            let w = CGFloat(k.kalinlik), ince = max(1, (w / 3).rounded())
            VStack(spacing: k.tur == "cift" ? w - 2 * ince : 0) {
                Rectangle().frame(height: k.tur == "cift" ? ince : w)
                if k.tur == "cift" { Rectangle().frame(height: ince) }
            }
            .foregroundStyle(Color(DonemRenkleri.css(k.renk)))
            .allowsHitTesting(false)
        }
    }
}

/// Çocuğunu 90° döndürülmüş ölçüsüyle yerleştirir (`writing-mode: vertical-rl`); çocuk `.rotationEffect(90°)` ile döner
struct DikeyYazi: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let s = subviews.first?.sizeThatFits(.unspecified) ?? .zero
        return CGSize(width: s.height, height: s.width)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let v = subviews.first else { return }
        let s = v.sizeThatFits(.unspecified)
        v.place(at: CGPoint(x: bounds.midX, y: bounds.midY), anchor: .center, proposal: ProposedViewSize(s))
    }
}

/// Tam ekran simgesi (`M4 10V4H10M14 4H20V10M20 14V20H14M10 20H4V14`, 24 × 24)
struct GenisletSimgesi: Shape {
    func path(in r: CGRect) -> Path {
        let o = min(r.width, r.height) / 24
        func n(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: r.minX + x * o, y: r.minY + y * o) }
        var p = Path()
        for l in [[(4, 10), (4, 4), (10, 4)], [(14, 4), (20, 4), (20, 10)], [(20, 14), (20, 20), (14, 20)], [(10, 20), (4, 20), (4, 14)]] {
            p.move(to: n(CGFloat(l[0].0), CGFloat(l[0].1)))
            for q in l.dropFirst() { p.addLine(to: n(CGFloat(q.0), CGFloat(q.1))) }
        }
        return p
    }
}

/// Büyüteç simgesi (`.look`: `circle cx10 cy10 r7`, `M15 15L22 22M6 10Q10 6 14 10`)
struct BuyutecSimgesi: Shape {
    func path(in r: CGRect) -> Path {
        let o = min(r.width, r.height) / 24
        func n(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: r.minX + x * o, y: r.minY + y * o) }
        var p = Path(ellipseIn: CGRect(x: r.minX + 3 * o, y: r.minY + 3 * o, width: 14 * o, height: 14 * o))
        p.move(to: n(15, 15))
        p.addLine(to: n(22, 22))
        p.move(to: n(6, 10))
        p.addQuadCurve(to: n(14, 10), control: n(10, 6))
        return p
    }
}

/// `@keyframes open`: `clip-path` dönemin maskesinden (`--mask`) tama (`--end`)
struct DonemKapakMaskesi: Shape {
    let tur: String
    var p: CGFloat
    var animatableData: CGFloat {
        get { p }
        set { p = newValue }
    }

    func path(in r: CGRect) -> Path {
        switch tur {
        case "elips":
            // ellipse(2% 2% at 50% 45%) → ellipse(85% 90% at 50% 45%)
            let rx = r.width * (0.02 + 0.83 * p), ry = r.height * (0.02 + 0.88 * p)
            let m = CGPoint(x: r.midX, y: r.minY + r.height * 0.45)
            return Path(ellipseIn: CGRect(x: m.x - rx, y: m.y - ry, width: 2 * rx, height: 2 * ry))
        case "perde":
            // inset(0 50%) → inset(0 0)
            let w = r.width * p
            return Path(CGRect(x: r.midX - w / 2, y: r.minY, width: w, height: r.height))
        default:
            // polygon(0 0, 0 0, 0 0, 0 100%) → polygon(0 0, 100% 0, 100% 100%, 0 100%)
            var y = Path()
            y.move(to: CGPoint(x: r.minX, y: r.minY))
            y.addLine(to: CGPoint(x: r.minX + r.width * p, y: r.minY))
            y.addLine(to: CGPoint(x: r.minX + r.width * p, y: r.minY + r.height * p))
            y.addLine(to: CGPoint(x: r.minX, y: r.maxY))
            y.closeSubpath()
            return y
        }
    }
}

// MARK: - Sahne

/// `.scene`: kapağın üstünde dokuz parça (`--p: i·37 % 98`, `--q: i·19 % 86`, gecikme −0.75·i s), `screen`, %76.
/// Kıvılcım (Gotik, Kuzey Rönesansı, Neoklasisizm, Art Nouveau), sis (Romantizm, Sembolizm), dalga (Hollanda, Empresyonizm,
/// Ukiyo-e), esinti (Post-Empresyonizm, Ekspresyonizm). Hareketi Azalt'ta parçalar hareketsiz (animasyonsuz CSS hâli).
struct DonemSahnesi: View {
    enum Tur { case kivilcim, sis, dalga, esinti }
    let tur: Tur
    let sakin: Bool

    static func tur(_ sira: Int) -> Tur? {
        switch sira {
        case 2, 5, 16, 25: return .kivilcim
        case 17, 24: return .sis
        case 12, 21, 22: return .dalga
        case 23, 26: return .esinti
        default: return nil
        }
    }

    var body: some View {
        if sakin {
            Canvas { ctx, boy in ciz(&ctx, boy, nil) }
                .blendMode(.screen).opacity(0.76).accessibilityHidden(true)
        } else {
            TimelineView(.animation(minimumInterval: 1 / 30)) { z in
                Canvas { ctx, boy in ciz(&ctx, boy, z.date.timeIntervalSinceReferenceDate) }
            }
            .blendMode(.screen).opacity(0.76).accessibilityHidden(true)
        }
    }

    /// Anahtar kare: `t` 0…1 döngü içindeki yer; `zaman` nil ise animasyonsuz hâl
    private func ciz(_ ctx: inout GraphicsContext, _ boy: CGSize, _ zaman: Double?) {
        for i in 0..<9 {
            let p = CGFloat(i * 37 % 98) / 100, q = CGFloat(i * 19 % 86) / 100
            func dongu(_ sure: Double) -> Double? {
                guard let zaman else { return nil }
                let x = (zaman + 0.75 * Double(i)) / sure
                return x - x.rounded(.down)
            }
            var c = ctx
            switch tur {
            case .kivilcim:
                // 2 × 20 pt artı işareti; `spark`: 0–43 % ve 63–100 % görünmez, 54 %'te 1.25 kat
                var o = 1.0, s = 1.0
                if let t = dongu(6) {
                    if t < 0.43 || t > 0.63 { o = 0; s = 0.1 } else if t < 0.54 {
                        let a = (t - 0.43) / 0.11; o = a; s = 0.1 + 1.15 * a
                    } else {
                        let a = (0.63 - t) / 0.09; o = a; s = 0.1 + 1.15 * a
                    }
                }
                guard o > 0 else { continue }
                c.opacity = o
                c.translateBy(x: boy.width * p + 1, y: boy.height * q + 10)
                c.scaleBy(x: s, y: s)
                let renk = Color(RGBA(css: "#fff9d8") ?? RGBA(1, 1, 0.85))
                let g = Gradient(stops: [.init(color: renk.opacity(0), location: 0), .init(color: renk, location: 0.5),
                                         .init(color: renk.opacity(0), location: 1)])
                c.fill(Path(CGRect(x: -1, y: -10, width: 2, height: 20)),
                       with: .linearGradient(g, startPoint: CGPoint(x: 0, y: -10), endPoint: CGPoint(x: 0, y: 10)))
                c.fill(Path(CGRect(x: -10, y: -1, width: 20, height: 2)),
                       with: .linearGradient(g, startPoint: CGPoint(x: -10, y: 0), endPoint: CGPoint(x: 10, y: 0)))
            case .sis:
                // %89 × %21 bulut; `mist` 16 s gidip gelir: −130 % → +50 % yatay
                let w = boy.width * 0.89, h = boy.height * 0.21
                var dx = 0.0, dy = 0.0
                if let t = dongu(32) {
                    let a = t < 0.5 ? t * 2 : (1 - t) * 2
                    dx = -1.3 + 1.8 * a; dy = 0.04 - 0.13 * a
                }
                c.translateBy(x: boy.width * p + w * (0.5 + dx), y: boy.height * (0.42 + 0.04 * CGFloat(i)) + h * (0.5 + dy))
                c.scaleBy(x: w / 2, y: h / 2)
                let renk = Color(RGBA(css: "#e0eafa40") ?? RGBA(0.88, 0.92, 0.98, 0.25))
                c.fill(Path(ellipseIn: CGRect(x: -1, y: -1, width: 2, height: 2)),
                       with: .radialGradient(Gradient(stops: [.init(color: renk, location: 0), .init(color: renk.opacity(0), location: 0.7)]),
                                             center: .zero, startRadius: 0, endRadius: 1))
            case .dalga:
                // %12 × 1.6 pt parıltı; `ripple` 4 s: 55 %'te görünür, yatay 1.4 kat ve 11, −5 kayar
                var o = 1.0, sx = 1.0, a = 0.0
                if let t = dongu(4) {
                    a = t < 0.55 ? t / 0.55 : (1 - t) / 0.45
                    o = 0.85 * a; sx = 0.2 + 1.2 * a
                }
                guard o > 0 else { continue }
                let w = boy.width * 0.12
                c.opacity = o
                c.translateBy(x: boy.width * p + w / 2 + 11 * a, y: boy.height * (0.6 + 0.03 * CGFloat(i)) - 5 * a)
                c.scaleBy(x: sx, y: 1)
                let renk = Color(RGBA(css: "#ffe3b287") ?? RGBA(1, 0.89, 0.7, 0.53))
                c.fill(Path(CGRect(x: -w / 2, y: -0.8, width: w, height: 1.6)),
                       with: .linearGradient(Gradient(colors: [renk.opacity(0), renk, renk.opacity(0)]),
                                             startPoint: CGPoint(x: -w / 2, y: 0), endPoint: CGPoint(x: w / 2, y: 0)))
            case .esinti:
                // %21 × %10 yay (üst kenar); `breeze` 7 s: −20° → 60 %'te 14°, yatay −40 % → 30 %
                let w = boy.width * 0.21, h = boy.height * 0.1
                var o = 1.0, aci = 0.0, dx = 0.0
                if let t = dongu(7) {
                    let a = t < 0.6 ? t / 0.6 : (1 - t) / 0.4
                    o = 0.65 * a; aci = -20 + 34 * a; dx = -0.4 + 0.7 * a
                }
                guard o > 0 else { continue }
                c.opacity = o
                c.translateBy(x: boy.width * p + w / 2, y: boy.height * (0.06 + 0.045 * CGFloat(i)) + h / 2)
                c.rotate(by: .degrees(aci))
                c.translateBy(x: w * dx, y: 0)
                var yay = Path()
                yay.addArc(center: .zero, radius: 1, startAngle: .degrees(200), endAngle: .degrees(340), clockwise: false,
                           transform: CGAffineTransform(scaleX: w / 2, y: h / 2))
                c.stroke(yay, with: .color(Color(RGBA(css: "#ffe6a87a") ?? RGBA(1, 0.9, 0.66, 0.48))), lineWidth: 2)
            }
        }
    }
}

// MARK: - Palet şeridi ve künye

/// `.pal`: dönemin altı rengi; açılışta soldan uzar (`grow`, 0.22 + 0.09·i s)
struct DonemPaletSeridi: View {
    let o: DonemOrtami
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketi
    @State private var acik = false

    var body: some View {
        let p = o.sayfa.gorunus.palet
        let sakin = HareketAzaltildi.mi(sistemHareketi, tema)
        let egik = p?.egim == true
        HStack(spacing: CGFloat(p?.ara ?? 0)) {
            ForEach(Array(o.renk.palet.enumerated()), id: \.offset) { i, c in
                Group {
                    if p?.yuvarlak == true {
                        // İzlenimcilik, Post-Empresyonizm: `border-radius: 100% 25%`, −4°
                        PaletDamlasi().fill(Color(c)).rotationEffect(.degrees(-4))
                    } else {
                        Rectangle().fill(Color(c))
                    }
                }
                .scaleEffect(x: acik || sakin ? 1 : 0.001, y: 1, anchor: .leading)
                .animation(sakin ? nil : .easeOut(duration: 0.65).delay(0.22 + 0.09 * Double(i)), value: acik)
            }
        }
        .frame(height: CGFloat(p?.boy ?? 6))
        // Ekspresyonizm: `skewY(-3deg)`, üstte −12, altta 25
        .modifier(DonemEgim(y: egik ? -3 : 0))
        .padding(.top, egik ? -12 : 0)
        .padding(.bottom, egik ? 25 : 0)
        .accessibilityHidden(true)
        .onAppear { acik = true }
    }
}

struct PaletDamlasi: Shape {
    func path(in r: CGRect) -> Path {
        DonemKenarSekli.yuvarlak(r, [(r.width, r.height), (0.25 * r.width, 0.25 * r.height), (r.width, r.height),
                                     (0.25 * r.width, 0.25 * r.height)])
    }
}

/// `.by`: kapak eserinin sanatçısı, tarihi ve adı (dokununca tam ekran) ve "İncele"
struct DonemKunyesi: View {
    let o: DonemOrtami
    let genislik: CGFloat
    let tamEkran: () -> Void
    let incele: () -> Void

    var body: some View {
        let s = o.sayfa
        HStack(spacing: 12) {
            Button(action: tamEkran) {
                VStack(alignment: .leading, spacing: 4) {
                    Text([s.kapakEseri?.sanatciAdi, s.tarih].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " · "))
                        .font(DonemYazi.font("j", 13))
                    Text(s.kapakEseri?.kisaAd ?? "")
                        .font(DonemYazi.font("i", 15))
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint("Eseri tam ekranda açar")
            Button(action: incele) {
                HStack(spacing: 7) {
                    BuyutecSimgesi().stroke(style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                        .frame(width: 18, height: 18)
                    Text("İncele").font(DonemYazi.font("j", 15))
                }
                .padding(.horizontal, 13)
                .frame(minHeight: 44)
                .overlay(Capsule().strokeBorder(Color(o.renk.altin, 0.68), lineWidth: 1))
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .foregroundStyle(o.murekkep)
        .padding(.vertical, 9)
        .padding(.horizontal, genislik * 0.06)
    }
}
