// Kaynak: ChatGPT animasyon önerisi (Atlas-Galeri.js; 2026-12-12). Ekranların açılış hareketlerinde ortak parçalar.
import SwiftUI
import NoraCekirdek

/// CSS `clip-path: inset(...)` açılışı: her kenar 0 (tam) ile 1 (o kenardan bütünüyle kapalı) arasında. Kırpım kutusu
/// her yandan `tasma` kadar geniştir (harf kuyrukları, gölgeler kesilmesin).
struct AcilanKirpim: Shape {
    var ust: Double = 0
    var sag: Double = 0
    var alt: Double = 0
    var sol: Double = 0
    var tasma: Double = 0
    var kose: Double = 0

    var animatableData: AnimatablePair<AnimatablePair<Double, Double>, AnimatablePair<AnimatablePair<Double, Double>, Double>> {
        get { .init(.init(ust, sag), .init(.init(alt, sol), kose)) }
        set { ust = newValue.first.first; sag = newValue.first.second; alt = newValue.second.first.first
            sol = newValue.second.first.second; kose = newValue.second.second }
    }

    func path(in r: CGRect) -> Path {
        let e = r.insetBy(dx: -tasma, dy: -tasma)
        let kutu = CGRect(x: e.minX + sol * e.width, y: e.minY + ust * e.height,
                          width: max(0, e.width * (1 - sol - sag)), height: max(0, e.height * (1 - ust - alt)))
        if kose <= 0 { return Path(kutu) }
        return Path(roundedRect: kutu, cornerRadius: min(kose, kutu.width / 2, kutu.height / 2), style: .continuous)
    }
}

/// Hareket azaltılmış mı (sistem ya da uygulamanın Hareket ayarı)
struct HareketAzaltildi {
    @MainActor static func mi(_ sistem: Bool, _ tema: TemaDeposu) -> Bool { sistem || tema.ayar.hareketAzaltilmis }
}

/// Bir kez belirme (`gir`): saydamdan, `dy` aşağıdan; gecikme ve süre saniye. Görünüm her göründüğünde değil, bir
/// kez oynar (`oynadi` dışarıda tutulur); hareket azaltılmışsa hemen görünür.
struct BirKezBelir: ViewModifier {
    let gecikme: Double
    var dy: Double = 12
    var sure: Double = 0.38
    /// Yalnız ekranın ilk açılışında (kaydırırken yeniden kurulan hücreler oynamaz)
    var etkin = true
    @Environment(\.accessibilityReduceMotion) private var azHareket
    private var tema: TemaDeposu { TemaDeposu.shared }
    @State private var acik = false

    func body(content: Content) -> some View {
        let durgun = HareketAzaltildi.mi(azHareket, tema) || !etkin
        content
            .opacity(acik || durgun ? 1 : 0)
            .offset(y: acik || durgun ? 0 : dy)
            .onAppear {
                guard !acik, !durgun else { return }
                let e = KubikEgri.galeri
                withAnimation(.timingCurve(e.x1, e.y1, e.x2, e.y2, duration: sure).delay(gecikme)) { acik = true }
            }
    }
}

extension View {
    func birKezBelir(_ gecikme: Double, dy: Double = 12, sure: Double = 0.38, etkin: Bool = true) -> some View {
        modifier(BirKezBelir(gecikme: gecikme, dy: dy, sure: sure, etkin: etkin))
    }
}

/// Bir kez kırpımla açılma: `baslangic` kırpımından tama, saydamlıktan (`opaklik`) ve `dy` aşağıdan. Atlas-Galeri'nin
/// `clip-path` hareketleri (sanatçı adı soldan, eser kartı yukarıdan aşağı, ders eseri ortadan).
struct BirKezAcil: ViewModifier {
    let baslangic: AcilanKirpim
    var opaklik: Double = 0
    var dy: Double = 0
    let sure: Double
    var gecikme: Double = 0
    var egri: KubikEgri = .galeri
    var etkin = true
    @Environment(\.accessibilityReduceMotion) private var azHareket
    private var tema: TemaDeposu { TemaDeposu.shared }
    @State private var acik = false

    func body(content: Content) -> some View {
        let tam = acik || HareketAzaltildi.mi(azHareket, tema) || !etkin
        let k = tam ? AcilanKirpim(tasma: baslangic.tasma) : baslangic
        content
            .clipShape(k)
            .opacity(tam ? 1 : opaklik)
            .offset(y: tam ? 0 : dy)
            .onAppear {
                guard !tam else { return }
                withAnimation(.timingCurve(egri.x1, egri.y1, egri.x2, egri.y2, duration: sure).delay(gecikme)) { acik = true }
            }
    }
}

extension View {
    func birKezAcil(_ baslangic: AcilanKirpim, opaklik: Double = 0, dy: Double = 0, sure: Double, gecikme: Double = 0,
                    egri: KubikEgri = .galeri, etkin: Bool = true) -> some View {
        modifier(BirKezAcil(baslangic: baslangic, opaklik: opaklik, dy: dy, sure: sure, gecikme: gecikme, egri: egri, etkin: etkin))
    }
}

/// Görüntüleyiciye geçiş (Atlas-Galeri 4): dokunulan küçük görselin ekrandaki yeri. Eser kartı dokununca yazar,
/// görüntüleyici açılırken bir kez alır (yarım saniyeden eskiyse yok sayılır).
@MainActor
enum GoruntuleyiciKaynagi {
    private static var cerceve: CGRect?
    private static var zaman = Date.distantPast

    static func kaydet(_ r: CGRect) { cerceve = r; zaman = Date() }
    static var taze: Bool { cerceve != nil && Date().timeIntervalSince(zaman) < 0.5 }
    static func al() -> CGRect? {
        defer { cerceve = nil }
        return taze ? cerceve : nil
    }
}

/// Görüntüleyicinin tablosu: küçük görselin yerinden ve boyundan tam görünüme (590 ms, `cubic-bezier(.3,.02,.13,1)`,
/// köşe 11 → 0). Kaynak yoksa saydamdan 12 pt aşağıdan belirir.
struct GoruntuleyiciGirisi: ViewModifier, Animatable {
    var p: Double
    let kaynak: CGRect?
    let hedef: CGRect
    var animatableData: Double {
        get { p }
        set { p = newValue }
    }

    func body(content: Content) -> some View {
        let k = 1 - p
        if let a = kaynak, hedef.width > 0, hedef.height > 0, a.width > 0 {
            let olcek = Hareket.ara(Double(a.width / hedef.width), 1, p)
            content
                .clipShape(RoundedRectangle(cornerRadius: 11 * k / max(0.05, olcek), style: .continuous))
                .scaleEffect(olcek)
                .offset(x: (a.midX - hedef.midX) * k, y: (a.midY - hedef.midY) * k)
        } else {
            content
                .clipShape(RoundedRectangle(cornerRadius: 0))
                .scaleEffect(1)
                .offset(x: 0, y: 12 * k)
                .opacity(p)
        }
    }
}
