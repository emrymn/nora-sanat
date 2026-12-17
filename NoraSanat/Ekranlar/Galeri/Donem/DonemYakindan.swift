// Z21b: dönem sayfasının "Yakından bak"ı (AtlasDonemler index.html `sampleHTML`, `placeDetail`, `.sample.discovery`).
// Dönemin hikâyesinin sonunda beşinci eser: üzerinde iki iğne, altında iki yuvarlak pencere (noktanın çevresi 2,7 kat
// büyük), seçili noktanın notu ve "Ayrıntıyı büyüt" (Görüntüleyici'nin rehberli incelemesi, o noktada). Kılavuz yalnız
// paketteki görselle aynı kırpım ve en-boy oranındaki görsele uygulanır; değilse iğne ve pencere yok, adlar ve notlar kalır.
import SwiftUI
import UIKit
import NoraCekirdek

struct DonemYakindan: View {
    let o: DonemOrtami
    /// Eseri bütün hâliyle tam ekranda aç (`gallery7(4)`)
    let goster: (DonemEseri?) -> Void
    /// "Ayrıntıyı büyüt" (`gallery7(4, true)`): eser, inceleme kaydı ve açılacak nokta
    let buyut: (Eser, AyrintiKaydi, Int) -> Void
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketi
    @State private var secili = 0

    private static let pencere: CGFloat = 78

    var body: some View {
        let y = o.sayfa.yakindan
        let d = y.eser
        let kilavuz = o.kilavuzlu(d)
        let sakin = HareketAzaltildi.mi(sistemHareketi, tema)
        VStack(spacing: 0) {
            DonemEtiketi(metin: "Yakından bak", o: o)
            Text(y.baslik)
                .font(DonemYazi.font("i", 34, stil: .title1))
                .tracking(-0.6)
                .lineSpacing(DonemYazi.satirArasi("i", 34, 34 * 1.02))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 11)
                .padding(.bottom, 16)
            eser(y, kilavuz)
            (Text(d.ad + " · ") + Text(d.sanatciAdi).font(DonemYazi.font("j", 15, italik: true)))
                .font(DonemYazi.font("j", 15))
                .lineSpacing(DonemYazi.satirArasi("j", 15, 18.3))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 15)
            HStack(alignment: .top, spacing: 0) {
                ForEach(Array(y.noktalar.enumerated()), id: \.offset) { j, n in
                    kesif(j, n, d, kilavuz, sakin)
                }
            }
            .padding(.top, 21)
            not(y, sakin)
                .padding(.top, 18)
                .padding(.bottom, 6)
            if let e = o.eser(d) {
                Button {
                    if kilavuz {
                        buyut(e, y.inceleme(e, gorsel: d.gorsel ?? ""), secili)
                    } else {
                        goster(d)
                    }
                } label: {
                    HStack(spacing: 7) {
                        Text("Ayrıntıyı büyüt")
                        GenisletSimgesi().stroke(style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                            .frame(width: 21, height: 21)
                    }
                    .font(DonemYazi.font("j", 15))
                    .frame(minHeight: 46)
                    .padding(.horizontal, 12)
                    .contentShape(Rectangle())
                }
                .buttonStyle(DonemBasmaStili())
                .accessibilityLabel(kilavuz ? "Ayrıntıyı büyüt: \(y.noktalar.indices.contains(secili) ? y.noktalar[secili].ad : d.kisaAd)"
                                            : "Eseri tam ekranda aç: \(d.kisaAd)")
            }
        }
        .multilineTextAlignment(.center)
        .foregroundStyle(o.murekkep)
        .frame(maxWidth: .infinity)
        // `.sample{padding: 23px 0 13px; border-block: 1px solid var(--line)}`
        .padding(.top, 23)
        .padding(.bottom, 13)
        .background { DonemMotifKarosu(o: o).allowsHitTesting(false) }
        .overlay(alignment: .top) { Rectangle().fill(o.cizgi).frame(height: 1) }
        .overlay(alignment: .bottom) { Rectangle().fill(o.cizgi).frame(height: 1) }
        .id("yakindan")
    }

    // MARK: Eser ve iğneler

    /// `.mount`: genişlik en çok 338 pt yükseklik verecek kadar (`min(100%, 338 × oran)`), ortada, gölgeli
    private func eser(_ y: DonemSayfasi.Yakindan, _ kilavuz: Bool) -> some View {
        let d = y.eser
        let oran = CGFloat(max(d.oran, 0.1))
        return Color.clear
            .aspectRatio(oran, contentMode: .fit)
            .frame(maxWidth: 338 * oran)
            .overlay {
                DonemEserGorseli(o: o, d: d, boy: 960, kip: .fill)
                    .contentShape(Rectangle())
                    .onTapGesture { goster(d) }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(d.kisaAd), \(d.sanatciAdi)")
                    .accessibilityHint("Eseri tam ekranda açar")
                    .accessibilityAddTraits(.isButton)
            }
            .clipped()
            .overlay {
                if kilavuz {
                    GeometryReader { g in
                        ForEach(Array(y.noktalar.enumerated()), id: \.offset) { j, n in
                            igne(j, n)
                                .position(x: g.size.width * CGFloat(n.x) / 100, y: g.size.height * CGFloat(n.y) / 100)
                        }
                    }
                }
            }
            .shadow(color: Color(RGBA(css: "#16090033") ?? RGBA(0.09, 0.04, 0, 0.2)), radius: 9, y: 6)
            .frame(maxWidth: .infinity)
    }

    /// `.pin7`: 44 pt dokunma alanı; nokta (10 pt) ve halka (21 pt); seçiliyken halka 36 pt, dışında ince çizgi
    private func igne(_ j: Int, _ n: DonemSayfasi.Nokta) -> some View {
        let basili = j == secili
        return Button { sec(j) } label: {
            ZStack {
                Circle()
                    .strokeBorder(Color(RGBA(css: "#fff5d4") ?? RGBA(1, 0.96, 0.83)), lineWidth: 1.5)
                    .frame(width: basili ? 36 : 21, height: basili ? 36 : 21)
                    .shadow(color: Color(RGBA(css: "#0008") ?? RGBA(0, 0, 0, 0.53)), radius: 2.5, y: 1)
                if basili {
                    Circle()
                        .strokeBorder(Color(RGBA(css: "#fff9") ?? RGBA(1, 1, 1, 0.6)), lineWidth: 1)
                        .frame(width: 42, height: 42)
                }
                Circle()
                    .fill(Color(RGBA(css: "#ffefc3") ?? RGBA(1, 0.94, 0.76)))
                    .overlay(Circle().strokeBorder(Color(RGBA(css: "#322111a1") ?? RGBA(0.2, 0.13, 0.07, 0.63)), lineWidth: 2))
                    .frame(width: 10, height: 10)
                    .shadow(color: Color(RGBA(css: "#0007") ?? RGBA(0, 0, 0, 0.47)), radius: 3, y: 2)
                    .opacity(basili ? 0 : 1)
            }
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(n.ad)
        .accessibilityAddTraits(basili ? [.isButton, .isSelected] : .isButton)
    }

    // MARK: Keşif düğmeleri

    /// `.discoverRow button`: yuvarlak pencere (noktanın çevresi, 2,7 kat) ve ad; seçili olmayan soluk ve küçük
    private func kesif(_ j: Int, _ n: DonemSayfasi.Nokta, _ d: DonemEseri, _ kilavuz: Bool, _ sakin: Bool) -> some View {
        let basili = j == secili
        let p = Self.pencere
        return Button { sec(j) } label: {
            VStack(spacing: 9) {
                if kilavuz {
                    let oran = CGFloat(max(d.oran, 0.1))
                    // `placeDetail`: k = 2,7 × pencere / kısa kenar
                    let w = 2.7 * p * max(oran, 1), h = 2.7 * p * max(1 / oran, 1)
                    let x = max(p - w, min(0, p / 2 - w * CGFloat(n.x) / 100))
                    let y = max(p - h, min(0, p / 2 - h * CGFloat(n.y) / 100))
                    DonemEserGorseli(o: o, d: d, boy: 960, kip: .fill)
                        .frame(width: w, height: h)
                        .offset(x: x, y: y)
                        .frame(width: p, height: p, alignment: .topLeading)
                        .clipShape(Circle())
                        .overlay {
                            if basili { Circle().strokeBorder(o.altin, lineWidth: 1).padding(-5) }
                        }
                        .shadow(color: basili ? Color(RGBA(css: "#20110138") ?? RGBA(0.13, 0.07, 0, 0.22)) : .clear,
                                radius: 6, y: 5)
                        .scaleEffect(basili ? 1 : 0.84)
                }
                Text(n.ad)
                    .font(DonemYazi.font("i", 21))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .opacity(basili ? 1 : 0.65)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            .animation(sakin ? nil : .easeOut(duration: 0.4), value: basili)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(n.ad)
        .accessibilityHint("Ayrıntının notunu gösterir")
        .accessibilityAddTraits(basili ? [.isButton, .isSelected] : .isButton)
    }

    /// Seçili noktanın notu (`aria-live`): değişince 340 ms'de belirir
    private func not(_ y: DonemSayfasi.Yakindan, _ sakin: Bool) -> some View {
        ZStack(alignment: .topLeading) {
            if y.noktalar.indices.contains(secili) {
                Text(y.noktalar[secili].not)
                    .font(DonemYazi.font("e", 20))
                    .lineSpacing(DonemYazi.satirArasi("e", 20, 20 * 1.32))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .id(secili)
                    .transition(sakin ? .identity : .asymmetric(insertion: .opacity.combined(with: .offset(y: 5)), removal: .identity))
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.updatesFrequently)
    }

    private func sec(_ j: Int) {
        guard j != secili else { return }
        let sakin = HareketAzaltildi.mi(sistemHareketi, tema)
        withAnimation(sakin ? nil : .easeOut(duration: 0.34)) { secili = j }
        if let n = o.sayfa.yakindan.noktalar.indices.contains(j) ? o.sayfa.yakindan.noktalar[j] : nil {
            UIAccessibility.post(notification: .announcement, argument: n.not)
        }
    }
}

/// `.sample` zemini: dönemin motifi altınla, 110 pt karolar, %8; üstte ve altta silinir
/// (`mask: linear-gradient(transparent, black 40%, transparent)`)
struct DonemMotifKarosu: View {
    let o: DonemOrtami

    var body: some View {
        let c = MotifYollari.cizim(DonemCizimleri.motif(o.sayfa, o.sekiller))
        let renk = o.altin
        Canvas(opaque: false, rendersAsynchronously: false) { ctx, boy in
            guard let c, c.kutu.width > 0, c.kutu.height > 0 else { return }
            let k: CGFloat = 110
            let olcek = k / max(c.kutu.width, c.kutu.height)
            var y: CGFloat = 0
            while y < boy.height {
                var x: CGFloat = 0
                while x < boy.width {
                    var t = ctx
                    t.translateBy(x: x, y: y)
                    t.scaleBy(x: olcek, y: olcek)
                    t.translateBy(x: -c.kutu.minX, y: -c.kutu.minY)
                    for p in c.parcalar { t.stroke(p.yol, with: .color(renk), lineWidth: 1) }
                    x += k
                }
                y += k
            }
        }
        .opacity(0.08)
        .mask {
            LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.4),
                                   .init(color: .clear, location: 1)], startPoint: .top, endPoint: .bottom)
        }
        .accessibilityHidden(true)
    }
}
