// Z21b: dönem sayfasının İncele stüdyosu (AtlasDonemler index.html `inspectArt(0)`, `.viewer.studio`). Kapak eseri koyu
// zeminde: "Çizgiler" kılavuzu eserin üzerine çizer, "Mercek" 2,65 kat büyütür (resmin üzerinde gezdirilir ya da alttaki
// noktalardan birine gider). Etkin araca yeniden dokununca kapanır. Prototipteki renk ayırma aracı alınmadı.
// Kılavuz bu görsele uymuyorsa (başka kırpım ya da oran) yalnız mercek; çizgi ve noktalar yok.
import SwiftUI
import UIKit
import NoraCekirdek

struct DonemIncelemeStudyosu: View {
    let o: DonemOrtami
    @Environment(\.dismiss) private var kapat
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketi
    @State private var arac: DonemSayfasi.Inceleme.Arac
    /// Merceğin gittiği nokta; elle gezdirilirken nil
    @State private var nokta: Int? = 0
    /// Merceğin baktığı yer (görselin sol üstünden yüzde)
    @State private var konum: CGPoint
    @State private var cizim = 0.0
    @State private var resim: UIImage?

    private typealias Arac = DonemSayfasi.Inceleme.Arac
    private static let yazi = Color(RGBA(css: "#fff5df") ?? RGBA(1, 0.96, 0.87))

    init(o: DonemOrtami) {
        self.o = o
        let ilk = o.sayfa.inceleme.noktalar.first
        let kilavuz = o.sayfa.kapakEseri.map(o.kilavuzlu) ?? false
        _arac = State(initialValue: kilavuz ? .cizgiler : .yok)
        _konum = State(initialValue: kilavuz && ilk != nil ? CGPoint(x: ilk!.x, y: ilk!.y) : CGPoint(x: 50, y: 50))
    }

    private var sakin: Bool { HareketAzaltildi.mi(sistemHareketi, tema) }
    private var kilavuz: Bool { o.sayfa.kapakEseri.map(o.kilavuzlu) ?? false }
    private var inceleme: DonemSayfasi.Inceleme { o.sayfa.inceleme }

    var body: some View {
        GeometryReader { g in
            let ust = max(47, g.safeAreaInsets.top), alt = max(34, g.safeAreaInsets.bottom)
            let tamBoy = g.size.height + g.safeAreaInsets.top + g.safeAreaInsets.bottom
            ZStack(alignment: .topTrailing) {
                zemin
                ScrollView {
                    icerik(genislik: g.size.width, ekranBoyu: tamBoy)
                        .frame(maxWidth: .infinity, minHeight: max(0, tamBoy - ust - 55 - alt))
                        .padding(.top, ust + 55)
                        .padding(.bottom, alt)
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollIndicators(.hidden)
                kapatDugmesi.padding(.top, ust).padding(.trailing, 20)
            }
            .ignoresSafeArea()
        }
        .foregroundStyle(Self.yazi)
        .environment(\.colorScheme, .dark)
        .task { await yukle() }
        .onAppear { if arac == .cizgiler { ciz() } }
    }

    // MARK: Parçalar

    /// `radial-gradient(ellipse at 45% 32%, color-mix(--hue2 42%, #161311), #110f0e 76%)`, en uzak köşeye göre
    private var zemin: some View {
        let ic = DonemRenkleri.karisim(o.renk.ton2, 0.42, RGBA(css: "#161311") ?? RGBA(0.09, 0.07, 0.07))
        let dis = Color(RGBA(css: "#110f0e") ?? RGBA(0.07, 0.06, 0.05))
        return Canvas { ctx, boy in
            let m = CGPoint(x: boy.width * 0.45, y: boy.height * 0.32)
            let kok = CGFloat(2).squareRoot()
            let rx = boy.width * 0.55 * kok, ry = boy.height * 0.68 * kok
            ctx.fill(Path(CGRect(origin: .zero, size: boy)), with: .color(dis))
            var t = ctx
            t.translateBy(x: m.x, y: m.y)
            t.scaleBy(x: 1, y: ry / rx)
            t.fill(Path(ellipseIn: CGRect(x: -rx, y: -rx, width: 2 * rx, height: 2 * rx)),
                   with: .radialGradient(Gradient(stops: [.init(color: Color(ic), location: 0), .init(color: dis, location: 0.76),
                                                          .init(color: dis, location: 1)]),
                                         center: .zero, startRadius: 0, endRadius: rx))
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private var kapatDugmesi: some View {
        Button { kapat() } label: {
            Text("×")
                .font(DonemYazi.font("e", 23, stil: nil))
                .foregroundStyle(Color(RGBA(css: "#fff4dd") ?? RGBA(1, 0.96, 0.87)))
                .frame(width: 43, height: 43)
                .background(Circle().fill(Color(RGBA(css: "#17141196") ?? RGBA(0.09, 0.08, 0.07, 0.59))))
                .overlay(Circle().strokeBorder(Color(RGBA(css: "#ffefcb66") ?? RGBA(1, 0.94, 0.8, 0.4)), lineWidth: 1))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Kapat")
    }

    private func icerik(genislik: CGFloat, ekranBoyu: CGFloat) -> some View {
        let d = o.sayfa.kapakEseri
        let k = kilavuz
        let oran = resim.map { $0.size.height > 0 ? $0.size.width / $0.size.height : 1 } ?? CGFloat(max(d?.oran ?? 1, 0.1))
        // `.field`: özgün oranında, genişliği en çok `49dvh × oran`
        let w = min(genislik, 0.49 * ekranBoyu * oran), h = w / oran
        return VStack(spacing: 0) {
            Text((d?.sanatciAdi ?? "").uppercased(with: Locale(identifier: "tr_TR")))
                .font(DonemYazi.font("j", 11, agirlik: 500, stil: .caption1))
                .tracking(2.15)
                .foregroundStyle(Color(RGBA(css: "#edce96") ?? RGBA(0.93, 0.81, 0.59)))
                .padding(.horizontal, genislik * 0.08)
            Text(d?.kisaAd ?? "")
                .font(DonemYazi.font("i", k ? 24 : 28, stil: .title2))
                .lineSpacing(DonemYazi.satirArasi("i", k ? 24 : 28, (k ? 24 : 28) * 1.08))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, k ? 6 : 9)
                .padding(.horizontal, k ? 14 : 24)
                .padding(.bottom, k ? 16 : 25)
            alan(d, w, h)
            araclar
                .padding(.top, k ? 12 : 22)
            if k {
                noktaMenusu.padding(.top, 6)
            }
            Text(inceleme.not(arac, nokta: nokta, kilavuz: k))
                .font(DonemYazi.font("e", 18))
                .lineSpacing(DonemYazi.satirArasi("e", 18, 18 * 1.24))
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 64.8, alignment: .top)
                .padding(.top, k ? 10 : 16)
                .padding(.horizontal, genislik * 0.07)
                .accessibilityAddTraits(.updatesFrequently)
        }
        .multilineTextAlignment(.center)
    }

    // MARK: Alan: görsel, kılavuz, mercek

    private func alan(_ d: DonemEseri?, _ w: CGFloat, _ h: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            gorsel(d, w, h)
            if kilavuz && arac == .cizgiler {
                DonemCizgisi(svg: inceleme.kilavuzSVG, renk: Color(RGBA(css: "#ffe59f") ?? RGBA(1, 0.9, 0.62)),
                             kalinlik: 0.59, uzat: true, ilerleme: sakin ? 1 : cizim)
                    .shadow(color: Color(RGBA(css: "#1a1008") ?? RGBA(0.1, 0.06, 0.03)), radius: 1, y: 1)
                    .frame(width: w, height: h)
            }
            if arac == .mercek {
                mercek(d, w, h)
                    .transition(sakin ? .identity : .scale(scale: 0.48).combined(with: .opacity))
            }
        }
        .frame(width: w, height: h)
        .clipped()
        .contentShape(Rectangle())
        .shadow(color: Color(RGBA(css: "#0006") ?? RGBA(0, 0, 0, 0.4)), radius: 13, y: 13)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { v in
                    // `pointerdown`: mercek açık değilse açılır; elle gezdirilen mercekte nokta seçili değil
                    if arac != .mercek { araciSec(.mercek, gec: true) }
                    nokta = nil
                    konum = CGPoint(x: min(100, max(0, v.location.x / max(w, 1) * 100)),
                                    y: min(100, max(0, v.location.y / max(h, 1) * 100)))
                }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(d.map { "\($0.kisaAd), \($0.sanatciAdi)" } ?? "Eser")
        .accessibilityValue(arac == .mercek ? "Mercek açık" : arac == .cizgiler ? "Çizgiler açık" : "")
        .accessibilityHint("Merceği gezdirmek için yukarı ya da aşağı kaydır")
        .accessibilityAdjustableAction { yon in
            if arac != .mercek { araciSec(.mercek, gec: true) }
            nokta = nil
            let adim: CGFloat = yon == .increment ? 8 : -8
            var x = konum.x + adim, y = konum.y
            if x > 100 { x = 0; y = min(100, y + 8) }
            if x < 0 { x = 100; y = max(0, y - 8) }
            konum = CGPoint(x: x, y: y)
        }
    }

    @ViewBuilder private func gorsel(_ d: DonemEseri?, _ w: CGFloat, _ h: CGFloat) -> some View {
        if let resim {
            Image(uiImage: resim).resizable().frame(width: w, height: h)
        } else {
            DonemEserGorseli(o: o, d: d, boy: 960, kip: .fill).frame(width: w, height: h)
        }
    }

    /// `.glass`: çap `min(w × 0,49, h × 0,85, 152)`, alanın içinde; içinde görsel 2,65 kat
    private func mercek(_ d: DonemEseri?, _ w: CGFloat, _ h: CGFloat) -> some View {
        let m = DonemMercegi(nokta: (Double(konum.x), Double(konum.y)), alan: (Double(w), Double(h)))
        let s = CGFloat(m.boy), b = CGFloat(DonemMercegi.buyutme)
        return ZStack(alignment: .topLeading) {
            Color(RGBA(css: "#16120d") ?? RGBA(0.09, 0.07, 0.05))
            gorsel(d, w * b, h * b)
                .offset(x: CGFloat(m.kayma.x), y: CGFloat(m.kayma.y))
        }
        .frame(width: s, height: s, alignment: .topLeading)
        .clipShape(Circle())
        .overlay(Circle().strokeBorder(Color(RGBA(css: "#f4ce8f") ?? RGBA(0.96, 0.81, 0.56)), lineWidth: 2).padding(-2))
        .overlay(Circle().strokeBorder(Color(RGBA(css: "#200e065c") ?? RGBA(0.13, 0.05, 0.02, 0.36)), lineWidth: 5).padding(-7))
        .shadow(color: Color(RGBA(css: "#0009") ?? RGBA(0, 0, 0, 0.6)), radius: 17, y: 10)
        .position(x: CGFloat(m.merkez.x), y: CGFloat(m.merkez.y))
        .frame(width: w, height: h)
        .allowsHitTesting(false)
    }

    // MARK: Araçlar ve noktalar

    private var araclar: some View {
        let l: [(String, Arac)] = kilavuz ? [("Çizgiler", .cizgiler), ("Mercek", .mercek)] : [("Mercek", .mercek)]
        return HStack(spacing: 6) {
            ForEach(Array(l.enumerated()), id: \.offset) { _, t in
                let ad = t.0, a = t.1
                let basili = arac == a
                Button { araciSec(a) } label: {
                    Text(ad)
                        .font(DonemYazi.font("j", 15))
                        .foregroundStyle(basili ? Color(RGBA(css: "#241708") ?? RGBA(0.14, 0.09, 0.03))
                                                : Color(RGBA(css: "#ebd8bd") ?? RGBA(0.92, 0.85, 0.74)))
                        .padding(.horizontal, 15)
                        .padding(.vertical, 8)
                        .frame(minHeight: 44)
                        .background(Capsule().fill(basili ? Color(RGBA(css: "#ebcf97") ?? RGBA(0.92, 0.81, 0.59)) : .clear))
                        .overlay(Capsule().strokeBorder(Color(RGBA(css: "#ffffff35") ?? RGBA(1, 1, 1, 0.2)), lineWidth: 1))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(basili ? [.isButton, .isSelected] : .isButton)
            }
        }
    }

    private var noktaMenusu: some View {
        HStack(spacing: 14) {
            ForEach(Array(inceleme.noktalar.enumerated()), id: \.offset) { k, n in
                let basili = arac == .mercek && nokta == k
                Button {
                    nokta = k
                    let hareket: Animation? = sakin ? nil : .easeOut(duration: 0.3)
                    withAnimation(hareket) { konum = CGPoint(x: n.x, y: n.y) }
                    if arac != .mercek { araciSec(.mercek, gec: true) }
                } label: {
                    Text(n.ad)
                        .font(DonemYazi.font("e", 17))
                        .foregroundStyle(basili ? Color(RGBA(css: "#ffd48f") ?? RGBA(1, 0.83, 0.56))
                                                : Color(RGBA(css: "#e9dcbd") ?? RGBA(0.91, 0.86, 0.74)))
                        .padding(.bottom, 1)
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(basili ? Color(RGBA(css: "#e4bf7d") ?? RGBA(0.89, 0.75, 0.49)) : .clear)
                                .frame(height: 1)
                        }
                        .frame(minHeight: 40)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint("Merceği bu ayrıntıya götürür")
                .accessibilityAddTraits(basili ? [.isButton, .isSelected] : .isButton)
            }
        }
    }

    /// `set(k)`: etkin araca yeniden dokununca kapanır (`gec` ile hep açılır)
    private func araciSec(_ a: Arac, gec: Bool = false) {
        let yeni: Arac = !gec && arac == a ? .yok : a
        withAnimation(sakin ? nil : .easeOut(duration: 0.32)) { arac = yeni }
        if yeni == .cizgiler { ciz() }
    }

    /// `etch`: kılavuz 1,85 saniyede çizilir
    private func ciz() {
        guard !sakin else { cizim = 1; return }
        cizim = 0
        DispatchQueue.main.async {
            withAnimation(.timingCurve(0.25, 0.1, 0.25, 1, duration: 1.85)) { cizim = 1 }
        }
    }

    private func yukle() async {
        guard let d = o.sayfa.kapakEseri else { return }
        var r = await GorselCozucu.shared.resim(o.adres(d, 1920), piksel: 1920)
        if r == nil { r = await GorselCozucu.shared.resim(o.yedek(d), piksel: 1280) }
        if !Task.isCancelled, let r { resim = r }
    }
}
