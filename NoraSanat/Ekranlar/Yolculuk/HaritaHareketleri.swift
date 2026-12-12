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

/// Saklı motif kart dönüşü (Atlas-Motif-Kart): haritadaki motifin kesiti kartın ön yüzü, penceredeki tablo arka yüzü.
/// Harita yerinde kalır. Kesit 360 ms'de tabloya doğru kayıp yan döner (%42'de 12°, sonda 90°); tablo aynı yerden
/// -90°'den 430 ms'de yerine döner; pencere 230 ms sonra 340 ms'de belirir. Sade kipte pencere yalnız 140 ms'de
/// belirir; tablo 320 ms içinde hazır değilse 190 ms solma. Kapalı ya da iOS'ta hareket azaltılmışsa yok.
@MainActor @Observable
final class MotifKarti {
    /// Motifin ve dönem resminin ekrandaki yeri
    let kaynak: CGRect
    let harita: CGRect
    let resim: URL?
    /// `tam` değilse (sade) yalnız pencere belirir
    let tam: Bool
    /// Penceredeki tablonun ekrandaki yeri ve yüklendiği
    var hedef: CGRect = .zero
    var resimHazir = false
    var on = 0.0
    var arka = 0.0
    var panel = 0.0
    var kesitGorunur = false

    init(kaynak: CGRect, harita: CGRect, resim: URL?, tam: Bool) {
        self.kaynak = kaynak; self.harita = harita; self.resim = resim; self.tam = tam
    }

    var dx: CGFloat { hedef.midX - kaynak.midX }
    var dy: CGFloat { hedef.midY - kaynak.midY }
    var yon: CGFloat { dx < 0 ? -1 : 1 }

    func oynat() async {
        guard tam else {
            arka = 1
            withAnimation(.timingCurve(0.22, 0.72, 0.23, 1, duration: 0.14)) { panel = 1 }
            return
        }
        let bas = Date()
        while !(resimHazir && hedef.width > 0) && Date().timeIntervalSince(bas) < 0.32 {
            try? await Task.sleep(for: .milliseconds(16))
            if Task.isCancelled { return }
        }
        guard resimHazir, hedef.width > 0 else {
            arka = 1
            withAnimation(.timingCurve(0.22, 0.72, 0.23, 1, duration: 0.19)) { panel = 1 }
            return
        }
        kesitGorunur = true
        withAnimation(.timingCurve(0.42, 0, 0.65, 1, duration: 0.36)) { on = 1 }
        withAnimation(.timingCurve(0.22, 0.72, 0.23, 1, duration: 0.34).delay(0.23)) { panel = 1 }
        withAnimation(.timingCurve(0.22, 0.72, 0.23, 1, duration: 0.43).delay(0.36)) { arka = 1 }
        try? await Task.sleep(for: .milliseconds(380))
        kesitGorunur = false
    }
}

/// `translate(x, y) perspective(850px) rotateY(d)`
private extension View {
    func kartDonusu(x: CGFloat, y: CGFloat, derece: CGFloat, boy: CGFloat) -> some View {
        rotation3DEffect(.degrees(derece), axis: (x: 0, y: 1, z: 0), perspective: max(1, boy) / 850)
            .offset(x: x, y: y)
    }
}

/// Ön yüz: (0, 0, 0°) → %42'de (dx·.15, dy·.15 − 12, 12°) → (dx·.56, dy·.56 − 19, 90°)
private struct KartOnYuzu: ViewModifier, Animatable {
    var t: Double
    let dx, dy, yon, boy: CGFloat
    var animatableData: Double {
        get { t }
        set { t = newValue }
    }

    func body(content: Content) -> some View {
        let k = CGFloat(t)
        let a = min(1, k / 0.42), u = max(0, (k - 0.42) / 0.58)
        let m = 0.15 * a + 0.41 * u
        content.kartDonusu(x: dx * m, y: dy * m - 12 * a - 7 * u, derece: yon * (12 * a + 78 * u), boy: boy)
    }
}

/// Arka yüz (penceredeki tablo): (−dx·.44, −dy·.44 − 19, −90°) → yerinde
struct KartArkaYuzu: ViewModifier, Animatable {
    var t: Double
    let kart: MotifKarti?
    var animatableData: Double {
        get { t }
        set { t = newValue }
    }

    func body(content: Content) -> some View {
        // Tek görünüm yapısı (tablo yeniden yüklenmesin); kart yoksa ya da bitince etkisiz
        let k = kart.flatMap { $0.hedef.width > 0 ? $0 : nil }
        let u = k == nil ? 0 : 1 - CGFloat(t)
        content.kartDonusu(x: -(k?.dx ?? 0) * 0.44 * u, y: (-(k?.dy ?? 0) * 0.44 - 19) * u, derece: -90 * (k?.yon ?? 1) * u,
                           boy: k.map { max($0.hedef.width, $0.hedef.height) } ?? 1)
    }
}

/// `.atlas-kesit`: dönem resminden motifin kesiti; yaldız çizgi, gölge. Ekran koordinatıyla yerleşir.
struct MotifKesiti: View {
    let kart: MotifKarti

    var body: some View {
        GeometryReader { g in
            let o = g.frame(in: .global).origin
            let k = kart
            UzakGorsel(url: k.resim)
                .frame(width: k.harita.width, height: k.harita.height)
                .offset(x: k.harita.minX - k.kaynak.minX, y: k.harita.minY - k.kaynak.minY)
                .frame(width: k.kaynak.width, height: k.kaynak.height, alignment: .topLeading)
                .clipShape(RoundedRectangle(cornerRadius: 3))
                .overlay(RoundedRectangle(cornerRadius: 3).stroke(Color(red: 237 / 255, green: 207 / 255, blue: 136 / 255), lineWidth: 1))
                .shadow(color: Color(red: 23 / 255, green: 15 / 255, blue: 7 / 255).opacity(0.4), radius: 9, y: 7)
                .modifier(KartOnYuzu(t: k.on, dx: k.dx, dy: k.dy, yon: k.yon, boy: max(k.kaynak.width, k.kaynak.height)))
                .position(x: k.kaynak.midX - o.x, y: k.kaynak.midY - o.y)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
