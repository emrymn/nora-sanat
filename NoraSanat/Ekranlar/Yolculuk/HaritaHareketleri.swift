// Kaynak: ChatGPT animasyon önerisi (Atlas-Cerceve.js; "Harita hareketleri" atmosphere/wash; 2026-12-12).
// Kurallar ve kare değerleri NoraCekirdek/Hareket'te (testli); burada yalnız çizilir.
import SwiftUI
import NoraCekirdek

// MARK: Haritada ışık

/// Dönem resminin üstünde yavaş ışık (`atmosphere`): güneşli yerler (gündüz), su parıltısı ve Orta Çağ göğündeki
/// yıldızlar. Yalnız ekrandaki dilim çizilir (tuval ekran boyunda kalır), 24 kare/sn.
struct HaritaIsigiKatmani: View {
    let bolge: String
    let en: CGFloat
    /// Görünür alanın (kaydırma görünümünün) boyu
    let ekran: CGFloat
    let gece: Bool

    var body: some View {
        GeometryReader { g in
            let ust = g.frame(in: .named("harita")).minY
            let boy = g.size.height
            let dilim = min(max(0, -ust), max(0, boy - ekran))
            if ust < ekran && ust + boy > 0 {
                TimelineView(.animation(minimumInterval: 1 / 24)) { zaman in
                    let t = zaman.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 3600)
                    Canvas { c, _ in
                        let olcek = en / 390
                        c.translateBy(x: 0, y: -dilim)
                        c.scaleBy(x: olcek, y: olcek)
                        c.blendMode = .screen
                        for l in HaritaIsigi.lekeler(bolge, t: t, ust: Double(dilim / olcek), boy: Double(ekran / olcek)) {
                            if gece && (l.renk == .gunes || l.renk == .gunesBarok) { continue }
                            Self.leke(&c, l)
                        }
                    }
                    .frame(width: g.size.width, height: min(ekran, boy))
                    .offset(y: dilim)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// `wash`: radyal leke (ortada miktar, %55'te üçte biri, kenarda 0), elips olarak gerilir
    private static func leke(_ c: inout GraphicsContext, _ l: HaritaIsigi.Leke) {
        guard l.rx > 0, l.ry > 0 else { return }
        let (r, g, b) = l.renk.rgb
        let renk = Color(red: r / 255, green: g / 255, blue: b / 255)
        var k = c
        k.translateBy(x: l.x, y: l.y)
        k.scaleBy(x: l.rx, y: l.ry)
        let gradyan = Gradient(stops: [.init(color: renk.opacity(l.miktar), location: 0),
                                       .init(color: renk.opacity(l.miktar * 0.35), location: 0.55),
                                       .init(color: renk.opacity(0), location: 1)])
        k.fill(Path(ellipseIn: CGRect(x: -1, y: -1, width: 2, height: 2)),
               with: .radialGradient(gradyan, center: .zero, startRadius: 0, endRadius: 1))
    }
}

// MARK: Bölüm açılışı (Atlas-Cerceve)

/// Bölüm penceresinin açılışını yöneten durum: pencere (`YuzenPencere`) kapak yerini ve yüklenişini buradan öğrenir,
/// içerik sırayla belirmek için buraya bakar.
@MainActor @Observable
final class PencereAcilisi {
    enum Asama { case bekliyor, cerceve, solma, bitti }
    var asama: Asama = .bekliyor
    var kapakHazir = false
}

/// Pencere içindeki öğe: çerçeve açılışında gecikmeyle (245 ms, küçük kayma) belirir. Açılış yoksa hemen görünür.
private struct AcilisBelirmesi: ViewModifier {
    let oge: CerceveAcilisi.Oge
    @Environment(PencereAcilisi.self) private var acilis: PencereAcilisi?
    @State private var acik = false

    func body(content: Content) -> some View {
        let gizli: Bool = {
            guard let acilis else { return false }
            switch acilis.asama {
            case .bekliyor: return true
            case .cerceve: return !acik
            case .solma, .bitti: return false
            }
        }()
        content
            .opacity(gizli ? 0 : 1)
            .offset(y: gizli ? oge.kayma : 0)
            .onAppear { if acilis?.asama == .cerceve || acilis?.asama == .bitti { acik = true } }
            .onChange(of: acilis?.asama) { _, a in
                guard a == .cerceve, !acik else { return }
                let e = KubikEgri.belir
                withAnimation(.timingCurve(e.x1, e.y1, e.x2, e.y2, duration: CerceveAcilisi.ogeSuresi).delay(oge.gecikme)) { acik = true }
            }
    }
}

extension View {
    func acilistaBelir(_ oge: CerceveAcilisi.Oge) -> some View { modifier(AcilisBelirmesi(oge: oge)) }
}

/// Kapağın pencere içindeki yeri
struct KapakYeri: PreferenceKey {
    static let defaultValue: CGRect = .zero
    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        let n = nextValue()
        if n != .zero { value = n }
    }
}

extension View {
    /// Bölüm penceresinin kapağı: açılışta çerçeve bunun çevresinden başlar
    func acilisKapagi() -> some View {
        background(GeometryReader { g in Color.clear.preference(key: KapakYeri.self, value: g.frame(in: .named("hp2Pencere"))) })
    }
}

/// Pencerenin kendisi: `t` (0…1) boyunca eğim, kayma, kapaktan bütün pencereye açılan kırpım ve kapağın yaldız halkası
struct CerceveAcilisCizimi: ViewModifier, Animatable {
    var t: Double
    let solma: Bool
    let panel: CGSize
    let kapak: CGRect

    var animatableData: Double {
        get { t }
        set { t = newValue }
    }

    func body(content: Content) -> some View {
        // Görünüm yapısı her karede aynı kalır (açılış bitince içerik yeniden kurulmasın); bitmişse etkisiz değerler
        let cerceveli = !solma && kapak != .zero && panel != .zero
        let k: CerceveAcilisi.Kare = t >= 1 || !cerceveli
            ? .init(opaklik: min(1, t), kayma: 0, egim: 0, kirpim: (0, 0, 0, 0), kose: 30, halka: 0)
            : CerceveAcilisi.kare(t, panel: (Double(panel.width), Double(panel.height)),
                                  kapak: (Double(kapak.minX), Double(kapak.minY), Double(kapak.width), Double(kapak.height)))
        content
            .overlay(alignment: .topLeading) {
                // `box-shadow: 0 0 0 1px #ffedb4, 0 0 0 3px #785327, 0 0 0 4px #edd398`; %45'ten sonra söner
                if k.halka > 0 {
                    ZStack {
                        RoundedRectangle(cornerRadius: 20, style: .continuous).inset(by: 0.5)
                            .stroke(Color(red: 237 / 255, green: 211 / 255, blue: 152 / 255), lineWidth: 1)
                        RoundedRectangle(cornerRadius: 19, style: .continuous).inset(by: 2)
                            .stroke(Color(red: 120 / 255, green: 83 / 255, blue: 39 / 255), lineWidth: 2)
                        RoundedRectangle(cornerRadius: 17, style: .continuous).inset(by: 3.5)
                            .stroke(Color(red: 1, green: 237 / 255, blue: 180 / 255), lineWidth: 1)
                    }
                    .frame(width: kapak.width + 8, height: kapak.height + 8)
                    .offset(x: kapak.minX - 4, y: kapak.minY - 4)
                    .opacity(k.halka)
                    .allowsHitTesting(false)
                }
            }
            .clipShape(IcKirpim(ust: k.kirpim.0, sag: k.kirpim.1, alt: k.kirpim.2, sol: k.kirpim.3, kose: k.kose))
            .rotationEffect(.degrees(k.egim))
            .offset(y: k.kayma)
            .opacity(k.opaklik)
    }
}

/// CSS `inset(üst sağ alt sol round köşe)`
private struct IcKirpim: Shape {
    let ust, sag, alt, sol, kose: Double
    func path(in r: CGRect) -> Path {
        let kutu = CGRect(x: r.minX + sol, y: r.minY + ust, width: max(0, r.width - sol - sag), height: max(0, r.height - ust - alt))
        return Path(roundedRect: kutu, cornerRadius: min(kose, kutu.width / 2, kutu.height / 2), style: .continuous)
    }
}

/// Saklı motif penceresi (Atlas-Motif): `circle(0 at nokta)` → pencerenin en uzak köşesine (+2), saydamlık .35 → 1
struct DaireAcilisi: ViewModifier, Animatable {
    var t: Double
    let merkez: CGPoint?
    let boyut: CGSize
    var animatableData: Double {
        get { t }
        set { t = newValue }
    }

    func body(content: Content) -> some View {
        let m = merkez ?? CGPoint(x: boyut.width / 2, y: boyut.height / 2)
        let uzak = hypot(max(m.x, boyut.width - m.x), max(m.y, boyut.height - m.y)) + 2
        let yaricap = t >= 1 || merkez == nil ? max(uzak, 4000) : uzak * t
        content
            .clipShape(DaireKirpim(merkez: m, yaricap: yaricap))
            .opacity(t >= 1 || merkez == nil ? 1 : 0.35 + 0.65 * t)
    }
}

private struct DaireKirpim: Shape {
    let merkez: CGPoint
    let yaricap: CGFloat
    func path(in r: CGRect) -> Path {
        Path(ellipseIn: CGRect(x: merkez.x - yaricap, y: merkez.y - yaricap, width: 2 * yaricap, height: 2 * yaricap))
    }
}
