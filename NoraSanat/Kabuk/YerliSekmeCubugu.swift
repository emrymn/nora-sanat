// Kaynak: sanat-atlasi js/ekranlar/ortak.js (sekmeleriCiz, sekmeRozeti, sekmeSurukle), js/ekranlar/hizliAyar.js,
// js/tasarim.js (YOLLAR), css/app.css (.sekmeler, #sekmeler "İş 190", .sekme-isaret, .sekme-rozet, .hizli-dil,
// .hizli-yaprak) @ a866b86 (site 1.90.3)
import NoraCekirdek
import SwiftUI
import UIKit

/// Yerli sekme çubuğu (T4): sitenin yüzen, yuvarlak köşeli cam çubuğunun Swift'te aynısı.
///
/// - Yer ve ölçüler `SekmeCubugu.Yerlesim`'den (sitenin CSS'iyle aynı hesap, kâhinle sınanır). Böylece taşınmış bir
///   sekmeye geçince site gizlenip bu çubuk göründüğünde çubuk aynı yerde kalır.
/// - Simgeler sitenin SVG'leri (`SekmeCubugu.Simge`), çizgi 1.5; seçili sekmede 1.7 ve zıplama.
/// - Seçili sekmenin hapı kayar; parmak çubukta gezinirken hap parmağı izler, bırakınca o sekme açılır (`sekmeSurukle`).
/// - Çalış'ta bugün bekleyen kart sayısı (`KabukDurumu.calisRozeti`).
/// - Ortadaki dişli dil hızlı ayarları açar (`HizliAyarYapragi`).
///
/// `KokGorunum` bunu yalnız en az bir sekme yerliyse kurar ve hep yüklü tutar (site görünürken saydam): hap, site
/// görünürken de seçili sekmeyi izler; yerliye geçince kaldığı yerden kayar.
struct YerliSekmeCubugu: View {
    @Environment(TemaDeposu.self) private var tema
    @Environment(KabukDurumu.self) private var durum
    @Environment(\.accessibilityReduceMotion) private var azHareket

    /// Sürüklerken hapın yeri (sekme cinsinden); nil: sürüklenmiyor
    @State private var surukle: Double?
    @State private var basla: CGPoint?
    @State private var kaydi = false
    /// Parmağın altındaki sekme (simge küçülür: `a:active .ikon { scale(.86) }`)
    @State private var basili: Int?
    @State private var yaprakYuksekligi: CGFloat = 0
    /// Animasyonlar 2 (Atlas-Sekmeler): hapın durduğu son yer (hapın yol uzunluğu ve süresi için)
    @State private var oncekiSira = 0

    var body: some View {
        GeometryReader { g in
            let ic = g.safeAreaInsets
            let gen = g.size.width + ic.leading + ic.trailing
            let yuk = g.size.height + ic.top + ic.bottom
            let y = SekmeCubugu.Yerlesim(ekranGenisligi: gen, ekranYuksekligi: yuk, solGuvenli: ic.leading,
                                         sagGuvenli: ic.trailing, altGuvenli: ic.bottom)
            ZStack(alignment: .topLeading) {
                if durum.hizliAcik {
                    perde
                    HizliAyarYapragi(kapat: hizliKapat)
                        .frame(width: y.cubuk.genislik)
                        .background(GeometryReader { p in
                            Color.clear.onAppear { yaprakYuksekligi = p.size.height }
                                .onChange(of: p.size.height) { _, h in yaprakYuksekligi = h }
                        })
                        .alignmentGuide(.top) { $0.height - (yuk - y.alt - SekmeCubugu.Olcu.yukseklik / 2) }
                        .offset(x: y.cubuk.x)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .zIndex(1)
                }
                cubuk(y)
                    .frame(width: y.cubuk.genislik, height: y.cubuk.yukseklik)
                    .offset(x: y.cubuk.x, y: y.cubuk.y)
                    .zIndex(2)
                dil
                    .frame(width: y.dil.genislik, height: y.dil.yukseklik)
                    .offset(x: y.dil.x, y: y.dil.y - dilKalkisi)
                    .opacity(durum.dilGorunur ? 1 : 0)
                    .allowsHitTesting(durum.dilGorunur)
                    .accessibilityHidden(!durum.dilGorunur)
                    .zIndex(3)
            }
            .frame(width: gen, height: yuk, alignment: .topLeading)
            .offset(x: -ic.leading, y: -ic.top)
        }
        .ignoresSafeArea(.keyboard)
        .onAppear { oncekiSira = durum.cubukSirasi }
        .onChange(of: durum.cubukSirasi) { _, yeni in oncekiSira = yeni }   // değişim karesinde hâlâ eski yer
        .onChange(of: durum.cubukGorunur) { _, gorunur in
            if !gorunur { durum.hizliAcik = false }
            else { durum.rozetiYenile() }
        }
    }

    // MARK: Çubuk

    private func cubuk(_ y: SekmeCubugu.Yerlesim) -> some View {
        let sira = durum.cubukSirasi
        let sg = y.sekmeler[0].genislik
        let ic = SekmeCubugu.Olcu.kenar + SekmeCubugu.Olcu.ic
        let sure = hapSuresi(sg)
        return ZStack(alignment: .topLeading) {
            // Hap (Atlas-Sekmeler): yaldızlı cam; yeni yere kayarken önce uzayıp basılır, sonra yerine oturur
            Capsule()
                .fill(hapDolgusu)
                .overlay(Capsule().strokeBorder(hapKenari, lineWidth: 1))
                .frame(width: sg, height: y.sekmeler[0].yukseklik)
                .modifier(HapGerilmesi(sira: sira, kip: tam ? .tam : sade ? .sade : .yok, sure: sure))
                .scaleEffect(surukle == nil ? 1 : 1.04)
                .offset(x: ic + (surukle ?? Double(sira)) * sg, y: ic)
                .animation(surukle == nil ? hapHareketi(sure) : nil, value: sira)
                .animation(surukle == nil ? hapHareketi(sure) : nil, value: surukle)

            HStack(spacing: 0) {
                ForEach(Array(SekmeCubugu.sekmeler.enumerated()), id: \.offset) { i, s in
                    sekme(s, sira: i, secili: i == sira, genislik: sg, gecikme: sure * 0.39)
                        .frame(width: sg, height: y.sekmeler[0].yukseklik)
                }
            }
            .offset(x: ic, y: ic)
        }
        .frame(width: y.cubuk.genislik, height: y.cubuk.yukseklik, alignment: .topLeading)
        // Gölge yalnız camın (yazılar gölgesiz): box-shadow 0 10px 30px
        .background { cam(Capsule()).shadow(color: golge, radius: 15, x: 0, y: 10) }
        .contentShape(Rectangle().inset(by: -10))
        .gesture(dokunus(y))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Ana gezinme")
    }

    private func sekme(_ s: Sekme, sira i: Int, secili: Bool, genislik: Double, gecikme: Double) -> some View {
        let r = tema.renkler
        // Seçili: gecede #ffdfa6, gündüzde #603c12 (Atlas-Sekmeler)
        let renk = secili ? (tema.koyu ? Color(red: 1, green: 223 / 255, blue: 166 / 255) : Color(red: 96 / 255, green: 60 / 255, blue: 18 / 255))
            : Color(r.murekkep2)
        let tetik = secili && tam
        return KeyframeAnimator(initialValue: SimgeHareketi(), trigger: secili) { d in
            VStack(spacing: SekmeCubugu.Olcu.simgeAra) {
                SimgeGorunumu(simge: SekmeCubugu.Simge(s), boyut: SekmeCubugu.Olcu.simge,
                              kalinlik: secili ? SekmeCubugu.Olcu.seciliCizgi : SekmeCubugu.Olcu.simgeCizgi, iz: d.iz)
                    .scaleEffect(x: d.sx, y: d.sy)
                    .rotationEffect(.degrees(d.aci))
                    .offset(x: d.x, y: d.y)
                    .opacity(d.opak)
                    .scaleEffect(basili == i ? 0.86 : 1)
                    .animation(.easeOut(duration: 0.2), value: basili)
                Text(s.baslik)
                    .font(Font(Yazi.uiFont(.sans, SekmeCubugu.Olcu.yazi, agirlik: 600)))
                    .lineLimit(1)
                    .frame(height: SekmeCubugu.Olcu.yazi * 1.2)
                    .opacity(d.yaziOpak)
                    .offset(y: d.yaziY)
            }
        } keyframes: { _ in
            SimgeHareketi.kareler(s, tetik: tetik, gecikme: gecikme)
        }
        .foregroundStyle(renk)
        .animation(.easeOut(duration: 0.3), value: secili)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .topLeading) {
            // `left: calc(50% + 6px)`, `top: 3px`
            if s == .calis, let n = SekmeCubugu.rozet(durum.calisRozeti) {
                rozet(n).offset(x: genislik / 2 + SekmeCubugu.Olcu.rozetSag, y: SekmeCubugu.Olcu.rozetUst)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(s.baslik)
        .accessibilityValue(s == .calis && durum.calisRozeti > 0 ? "\(durum.calisRozeti) kart bekliyor" : "")
        .accessibilityAddTraits(secili ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { durum.sec(s) }
    }

    /// `.sekme-rozet`: pirinç, sekmenin ortasının 6 sağında, üstten 3
    private func rozet(_ n: String) -> some View {
        Text(n)
            .font(Font(Yazi.uiFont(.sans, 11, agirlik: 600)))
            .monospacedDigit()
            .foregroundStyle(Color(tema.renkler.pirincYazi))
            .padding(.horizontal, 5)
            .frame(minWidth: SekmeCubugu.Olcu.rozet, minHeight: SekmeCubugu.Olcu.rozet, maxHeight: SekmeCubugu.Olcu.rozet)
            .background(Capsule().fill(Color(tema.renkler.pirinc)))
            .fixedSize()
            .transition(.scale(scale: 0.3).combined(with: .opacity))
            .accessibilityHidden(true)
    }

    /// Dokunuş ve sürükleme (`sekmeSurukle`): 8 px'ten çok kayınca hap parmağı izler; bırakınca en yakın sekme açılır.
    /// Açık sekmeye yeniden dokunmak `durum.yenidenDokunma`'yı artırır (sitede en başa kaydırır).
    private func dokunus(_ y: SekmeCubugu.Yerlesim) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .global)
            .onChanged { d in
                if basla == nil {
                    basla = d.startLocation
                    kaydi = false
                    basili = y.enYakin(d.startLocation.x)
                }
                if !kaydi && abs(d.location.x - d.startLocation.x) >= SekmeCubugu.suruklemeEsigi { kaydi = true }
                if kaydi {
                    basili = nil
                    surukle = y.surukle(d.location.x)
                }
            }
            .onEnded { d in
                let kaydiMi = kaydi
                basla = nil
                kaydi = false
                basili = nil
                withAnimation(hapHareketi(0.315)) { surukle = nil }
                if !kaydiMi && !y.yakin(d.location.x, d.location.y) { return }
                let s = SekmeCubugu.sekmeler[y.enYakin(d.location.x)]
                if s == durum.secili && kaydiMi { return }
                durum.hizliAcik = false
                durum.sec(s)
            }
    }

    /// Atlas-Sekmeler: `315 + min(110, |dx|·0,43)` ms, `cubic-bezier(.35,0,.18,1)`. Sade kipte hap yerine atlar ve
    /// parlar; kapalı ya da iOS'ta hareket azaltılmışsa anında.
    private func hapHareketi(_ sure: Double) -> Animation? {
        tam ? .timingCurve(0.35, 0, 0.18, 1, duration: sure) : nil
    }

    private func hapSuresi(_ sg: Double) -> Double {
        0.315 + min(0.11, abs(Double(durum.cubukSirasi - oncekiSira)) * sg * 0.43 / 1000)
    }

    private var tam: Bool { tema.ayar.hareket == "tam" && !azHareket }
    private var sade: Bool { tema.ayar.hareket == "sade" && !azHareket }
    private var zipla: Bool { tam }

    /// Gece: `linear-gradient(145deg, #f5d49940, #e5b5691a)`; gündüz: `#a16b2626`
    private var hapDolgusu: AnyShapeStyle {
        tema.koyu
            ? AnyShapeStyle(LinearGradient(colors: [Color(red: 245 / 255, green: 212 / 255, blue: 153 / 255).opacity(0.25),
                                                    Color(red: 229 / 255, green: 181 / 255, blue: 105 / 255).opacity(0.1)],
                                           startPoint: .topLeading, endPoint: .bottomTrailing))
            : AnyShapeStyle(Color(red: 161 / 255, green: 107 / 255, blue: 38 / 255).opacity(0.15))
    }

    /// `inset 0 0 0 1px`: gece #f9d3924d, gündüz #8e5f274d
    private var hapKenari: Color {
        tema.koyu ? Color(red: 249 / 255, green: 211 / 255, blue: 146 / 255).opacity(0.3)
            : Color(red: 142 / 255, green: 95 / 255, blue: 39 / 255).opacity(0.3)
    }

    private var golge: Color {
        tema.koyu ? .black.opacity(0.45) : Color(tema.renkler.murekkep).opacity(0.14)
    }

    /// `#sekmeler`: `--tab-bg` cam (blur 24, doygunluk 1.6), 1 px mürekkep %14 kenar
    private func cam<S: InsettableShape>(_ sekil: S) -> some View {
        ZStack {
            sekil.fill(.ultraThinMaterial)
            sekil.fill(Color(tema.renkler.sekmeZemin))
            sekil.strokeBorder(Color(tema.renkler.murekkep).opacity(0.14), lineWidth: 1)
        }
    }

    // MARK: Hızlı ayarlar

    private var perde: some View {
        Color(red: 8 / 255, green: 7 / 255, blue: 6 / 255).opacity(0.55)
            .onTapGesture { hizliKapat() }
            .transition(.opacity)
            .accessibilityLabel("Hızlı ayarları kapat")
            .accessibilityAddTraits(.isButton)
    }

    /// Dil yaprağın üst kenarına biner: `--hizli-kalk: calc(var(--hizli-h) - var(--sekme-h) / 2 - 6px)`
    private var dilKalkisi: CGFloat {
        durum.hizliAcik ? max(0, yaprakYuksekligi - SekmeCubugu.Olcu.yukseklik / 2 - 6) : 0
    }

    /// `.hizli-dil`: çubuğun üst kenarındaki dişli; dokununca ya da yukarı çekince yaprak açılır
    private var dil: some View {
        Button {
            durum.hizliAcik ? hizliKapat() : hizliAc()
        } label: {
            SimgeGorunumu(simge: .ayarlar, boyut: SekmeCubugu.Olcu.dilSimge, kalinlik: 1.5)
                .rotationEffect(.degrees(durum.hizliAcik ? 120 : 0))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle().inset(by: -10))
        }
        .buttonStyle(DilBicimi(tema: tema, cam: AnyView(cam(Capsule()))))
        .simultaneousGesture(DragGesture(minimumDistance: 6).onEnded { d in
            let dy = d.translation.height
            if !durum.hizliAcik && dy < -18 { hizliAc() } else if durum.hizliAcik && dy > 70 { hizliKapat() }
        })
        .accessibilityLabel(durum.hizliAcik ? "Hızlı ayarları kapat" : "Hızlı ayarlar")
        .animation(.timingCurve(0.2, 0.8, 0.2, 1, duration: zipla ? 0.62 : 0.15), value: durum.hizliAcik)
    }

    private func hizliAc() {
        withAnimation(.timingCurve(0.2, 0.8, 0.2, 1, duration: zipla ? 0.5 : 0.15)) { durum.hizliAcik = true }
    }

    private func hizliKapat() {
        withAnimation(.timingCurve(0.2, 0.8, 0.2, 1, duration: zipla ? 0.4 : 0.15)) { durum.hizliAcik = false }
    }
}

/// `.hizli-dil-ic`: basılıyken mürekkep zemin, zemin rengi simge
private struct DilBicimi: ButtonStyle {
    let tema: TemaDeposu
    let cam: AnyView

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(Color(configuration.isPressed ? tema.renkler.zemin : tema.renkler.murekkep2))
            .background {
                if configuration.isPressed { Capsule().fill(Color(tema.renkler.murekkep)) } else { cam }
            }
            .animation(.easeOut(duration: 0.4), value: configuration.isPressed)
    }
}

/// Hapın yolculuğu (Atlas-Sekmeler): %39'da 1.19 × 0.945, %76'da 1.065 × 0.985, sonra düz. Sade kipte yalnız parlar
/// (saydamlık .32 → 1, 135 ms).
private struct HapGerilmesi: ViewModifier {
    enum Kip { case tam, sade, yok }
    let sira: Int
    let kip: Kip
    let sure: Double

    func body(content: Content) -> some View {
        content.keyframeAnimator(initialValue: HapDegeri(), trigger: sira) { c, d in
            c.scaleEffect(x: d.x, y: d.y).opacity(d.opak)
        } keyframes: { _ in
            KeyframeTrack(\.x) {
                LinearKeyframe(kip == .tam ? 1.19 : 1, duration: sure * 0.39)
                LinearKeyframe(kip == .tam ? 1.065 : 1, duration: sure * 0.37)
                LinearKeyframe(1, duration: sure * 0.24)
            }
            KeyframeTrack(\.y) {
                LinearKeyframe(kip == .tam ? 0.945 : 1, duration: sure * 0.39)
                LinearKeyframe(kip == .tam ? 0.985 : 1, duration: sure * 0.37)
                LinearKeyframe(1, duration: sure * 0.24)
            }
            KeyframeTrack(\.opak) {
                MoveKeyframe(kip == .sade ? 0.32 : 1)
                LinearKeyframe(1, duration: 0.135)
            }
        }
    }
}

private struct HapDegeri {
    var x: CGFloat = 1
    var y: CGFloat = 1
    var opak: Double = 1
}

/// Seçilen sekmenin simgeye özgü küçük hareketi (hap yolunun %39'unda başlar, 360 ms): Bugün küçükten büyür,
/// Hikâyeler sayfa gibi açılır, Yolculuk'un yolu çizilir, Çalış'ın fırçası sallanır, Galeri'nin kareleri belirir;
/// yazı hafifçe yerine oturur. Seçimi kaybeden sekme yerinde kalır.
private struct SimgeHareketi {
    var sx: CGFloat = 1
    var sy: CGFloat = 1
    var x: CGFloat = 0
    var y: CGFloat = 0
    var aci: Double = 0
    var opak: Double = 1
    var iz: CGFloat = 1
    var yaziOpak: Double = 1
    var yaziY: CGFloat = 0

    /// Başlangıç (gecikme boyunca), ara ve son değerler
    private static func uc(_ s: Sekme, _ tetik: Bool) -> (SimgeHareketi, SimgeHareketi) {
        var a = SimgeHareketi(), b = SimgeHareketi()
        guard tetik else { return (a, b) }
        a.yaziOpak = 0.72; a.yaziY = 1
        switch s {
        case .bugun: a.sx = 0.64; a.sy = 0.64; a.y = 2; b.sx = 1.05; b.sy = 1.05; b.y = -0.5
        case .hikayeler: a.sx = 0.64; a.aci = -5; b.sx = 1.07; b.aci = 1
        case .yolculuk: a.iz = 0
        case .calis: a.aci = -28; a.x = -2; b.aci = 8; b.x = 1
        case .galeri: a.opak = 0.35; a.y = 2; a.sx = 0.55; a.sy = 0.55
        case .ben: break
        }
        return (a, b)
    }

    @KeyframesBuilder<SimgeHareketi>
    static func kareler(_ s: Sekme, tetik: Bool, gecikme: Double) -> some Keyframes<SimgeHareketi> {
        let (a, b) = uc(s, tetik)
        // Ölçek/konum/açı 180 + 180 ms; Galeri'nin saydamlığı 235 ms, Yolculuk'un yolu 430 ms
        KeyframeTrack(\.sx) {
            MoveKeyframe(a.sx); LinearKeyframe(a.sx, duration: gecikme)
            CubicKeyframe(b.sx, duration: 0.18); CubicKeyframe(1, duration: 0.18)
        }
        KeyframeTrack(\.sy) {
            MoveKeyframe(a.sy); LinearKeyframe(a.sy, duration: gecikme)
            CubicKeyframe(b.sy, duration: 0.18); CubicKeyframe(1, duration: 0.18)
        }
        KeyframeTrack(\.x) {
            MoveKeyframe(a.x); LinearKeyframe(a.x, duration: gecikme)
            CubicKeyframe(b.x, duration: 0.18); CubicKeyframe(0, duration: 0.18)
        }
        KeyframeTrack(\.y) {
            MoveKeyframe(a.y); LinearKeyframe(a.y, duration: gecikme)
            CubicKeyframe(b.y, duration: 0.18); CubicKeyframe(0, duration: 0.18)
        }
        KeyframeTrack(\.aci) {
            MoveKeyframe(a.aci); LinearKeyframe(a.aci, duration: gecikme)
            CubicKeyframe(b.aci, duration: 0.18); CubicKeyframe(0, duration: 0.18)
        }
        KeyframeTrack(\.opak) {
            MoveKeyframe(a.opak); LinearKeyframe(a.opak, duration: gecikme)
            CubicKeyframe(1, duration: 0.235)
        }
        KeyframeTrack(\.iz) {
            MoveKeyframe(a.iz); LinearKeyframe(a.iz, duration: gecikme)
            CubicKeyframe(1, duration: 0.43)
        }
        KeyframeTrack(\.yaziOpak) {
            MoveKeyframe(a.yaziOpak); LinearKeyframe(a.yaziOpak, duration: gecikme)
            CubicKeyframe(1, duration: 0.205)
        }
        KeyframeTrack(\.yaziY) {
            MoveKeyframe(a.yaziY); LinearKeyframe(a.yaziY, duration: gecikme)
            CubicKeyframe(0, duration: 0.205)
        }
    }
}

// MARK: Simge

/// Sitenin bir simgesi (`ikon(ad, boyut, kalinlik)`): 24'lük viewBox, yuvarlak uçlu çizgi, `currentColor`
struct SimgeGorunumu: View {
    let simge: SekmeCubugu.Simge
    var boyut: CGFloat = 20
    var kalinlik: CGFloat = 1.6
    /// Çizginin çizilmiş kısmı (Yolculuk sekmesinin yolu çizilerek belirir)
    var iz: CGFloat = 1

    var body: some View {
        SimgeSekli(komutlar: simge.komutlar)
            .trim(from: 0, to: iz)
            .stroke(style: StrokeStyle(lineWidth: kalinlik, lineCap: .round, lineJoin: .round))
            .frame(width: boyut, height: boyut)
            .accessibilityHidden(true)
    }
}

/// Çekirdeğin SVG komutlarından SwiftUI yolu (24×24 viewBox, kutuya ölçeklenir)
struct SimgeSekli: Shape {
    let komutlar: [YolKomutu]

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let sx = rect.width / 24, sy = rect.height / 24
        let n = { (k: Nokta) in CGPoint(x: rect.minX + k.x * sx, y: rect.minY + k.y * sy) }
        for k in komutlar {
            switch k {
            case let .git(a): p.move(to: n(a))
            case let .cizgi(a): p.addLine(to: n(a))
            case let .egri(a, b, c): p.addCurve(to: n(c), control1: n(a), control2: n(b))
            case .kapat: p.closeSubpath()
            }
        }
        return p
    }
}
