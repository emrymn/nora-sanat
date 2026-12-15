// Z17 · Başyapıtlar detayında kısa ışık animasyonu. Kaynak: Emre'nin yüklediği Atlas-Metinler-ve-Animasyon-Claude.zip
// (05-Animasyon/EserIsigi.swift; web karşılığı Isik.js, referans Atlas-Isik.html ve Atlas-Isik-Tam.mp4). Paketin taslağı
// aynen; uygulamaya göre değişenler: her eser açılışında yalnız bir kez oynar (uygulama arka plana gidip gelince ya da
// ekran dönünce yeniden başlamaz), uygulamanın kendi "Hareketi azalt" ayarı da durdurur. Hangi eserde gösterileceği ve
// süreler NoraCekirdek'te (`EserIsigiKurali`).
import NoraCekirdek
import SwiftUI

/// Kırpılmadan gösterilen resimle aynı ölçüde bir overlay olarak eklenir.
/// Noktalar 0...1 aralığında, sol üst köşeye göre tanımlıdır.
struct EserIsigi: View {
    let anahtar: String
    let noktalar: [CGRect]
    var secim: Int? = nil
    var tekrar = 0
    /// Uygulamanın "Hareketi azalt" ayarı (sistemin ayarı ayrıca okunur)
    var durgun = false
    @Environment(\.accessibilityReduceMotion) private var sistemAzalt
    @Environment(\.scenePhase) private var sahne
    @State private var baslangic: Date?
    /// Bu görünümde oynanmış adımlar ("anahtar-seçim-tekrar"): aynı adım bir daha oynamaz
    @State private var oynanan: Set<String> = []

    private var azalt: Bool { sistemAzalt || durgun }
    private var adim: String { "\(anahtar)-\(secim ?? -1)-\(tekrar)" }

    var body: some View {
        ZStack {
            if let baslangic, !azalt, sahne == .active {
                TimelineView(.animation(minimumInterval: 1.0/30)) { saat in
                    Canvas { c, boyut in
                        let t = CGFloat(saat.date.timeIntervalSince(baslangic))
                        guard t > 0, t < CGFloat(EserIsigiKurali.sure(secim: secim)) else { return }
                        c.blendMode = .plusLighter
                        c.scaleBy(x: boyut.width, y: boyut.height)
                        ciz(c, t)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .blendMode(.screen)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .task(id: "\(adim)-\(azalt)-\(sahne)") {
            baslangic = nil
            // Arka plandan dönünce ya da ayar değişince yarıda kalan adım yeniden başlamaz
            guard !azalt, sahne == .active, !oynanan.contains(adim) else { return }
            oynanan.insert(adim)
            baslangic = Date()
            do { try await Task.sleep(for: .seconds(EserIsigiKurali.sure(secim: secim))) }
            catch { return }
            if !Task.isCancelled { baslangic = nil }
        }
    }

    private func ciz(_ g: GraphicsContext, _ t: CGFloat) {
        let sari = Color(red: 1, green: 0.79, blue: 0.41)
        let mavi = Color(red: 0.62, green: 0.85, blue: 1)
        let krem = Color(red: 1, green: 0.95, blue: 0.76)
        func hale(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ bas: CGFloat,
                  _ sure: CGFloat, _ renk: Color, _ guc: Double, _ oran: CGFloat = 1) {
            let f = (t-bas)/sure
            guard f>0, f<1, r>0 else { return }
            var c = g
            c.translateBy(x:x, y:y)
            c.scaleBy(x:r, y:r*oran)
            let a = sin(Double(f) * Double.pi)
            c.opacity = guc*a*a
            let renkler = Gradient(stops: [
                .init(color:renk, location:0),
                .init(color:renk.opacity(0.53), location:0.29),
                .init(color:renk.opacity(0), location:1)
            ])
            c.fill(Path(ellipseIn:CGRect(x:-1,y:-1,width:2,height:2)),
                   with:.radialGradient(renkler,center:.zero,startRadius:0,endRadius:1))
        }
        func iz(_ p: Path, _ bas: CGFloat, _ sure: CGFloat, _ renk: Color, _ guc: Double = 1) {
            let f = (t-bas)/sure
            guard f>0, f<1 else { return }
            let orta = 1.35*f-0.15
            for i in -14...14 {
                let u = orta + CGFloat(i)*0.011
                guard u>=0, u<1 else { continue }
                let bolum = p.trimmedPath(from:u,to:min(1,u+0.011))
                let a = cos(Double(i)*Double.pi/30)
                var c=g
                c.opacity=guc*a*a
                c.stroke(bolum,with:.color(renk.opacity(0.08)),lineWidth:0.019)
                c.stroke(bolum,with:.color(renk.opacity(0.56)),lineWidth:0.003)
            }
        }
        func vurgu(_ i: Int, _ bas: CGFloat, _ sure: CGFloat, _ guc: Double) {
            guard noktalar.indices.contains(i) else { return }
            let p=noktalar[i]
            guard p.width>0 else { return }
            hale(p.midX,p.midY,p.width*0.65,bas,sure,krem,guc,p.height/p.width)
        }
        if let secim {
            vurgu(secim,0,1.55,0.22)
            return
        }
        var p=Path()
        switch anahtar {
        case "Q45585":
            p.move(to:CGPoint(x:0,y:0.19))
            p.addCurve(to:CGPoint(x:0.29,y:0.25),control1:CGPoint(x:0.06,y:0.37),control2:CGPoint(x:0.16,y:0.33))
            p.addCurve(to:CGPoint(x:0.58,y:0.26),control1:CGPoint(x:0.42,y:0.13),control2:CGPoint(x:0.53,y:0.15))
            p.addCurve(to:CGPoint(x:0.53,y:0.35),control1:CGPoint(x:0.65,y:0.39),control2:CGPoint(x:0.51,y:0.45))
            iz(p,0,2.9,mavi)
            p=Path()
            p.move(to:CGPoint(x:0.50,y:0.38))
            p.addCurve(to:CGPoint(x:0.73,y:0.44),control1:CGPoint(x:0.56,y:0.52),control2:CGPoint(x:0.67,y:0.29))
            p.addCurve(to:CGPoint(x:0.67,y:0.47),control1:CGPoint(x:0.76,y:0.52),control2:CGPoint(x:0.66,y:0.55))
            iz(p,1.7,2,mavi)
            hale(0.105,0.043,0.06,0.05,1.8,sari,0.45)
            hale(0.35,0.53,0.10,0.81,2.2,sari,0.56)
            hale(0.61,0.083,0.075,1.55,1.8,sari,0.38)
            hale(0.902,0.18,0.15,2.33,2.1,sari,0.54)
            hale(0.71,0.91,0.04,3.25,1.55,sari,0.49)
        case "Q220859":
            hale(0.09,0.22,0.12,0,2.4,krem,0.27,2.3)
            hale(0.425,0.06,0.055,0.49,1.92,sari,0.67)
            iz(Path(ellipseIn:CGRect(x:0.446,y:0.258,width:0.11,height:0.08)),1.16,2.35,sari)
            hale(0.49,0.29,0.058,1.55,2.25,krem,0.46)
            hale(0.55,0.415,0.12,2.66,2,krem,0.22,0.45)
        case "Q471379":
            for i in 0..<3 {
                let y:CGFloat=0.24-CGFloat(i)*0.054
                p=Path()
                p.move(to:CGPoint(x:0,y:y))
                p.addCurve(to:CGPoint(x:0.57,y:y+0.01),control1:CGPoint(x:0.22,y:y-0.06),control2:CGPoint(x:0.30,y:y+0.10))
                p.addQuadCurve(to:CGPoint(x:0.93,y:y-0.027),control:CGPoint(x:0.78,y:y-0.08))
                iz(p,CGFloat(i)*0.37,2.55,.orange)
            }
            hale(0.52,0.60,0.16,2.6,2.2,sari,0.25,1.4)
        case "Q12418":
            hale(0.15,0.42,0.29,0,2.62,krem,0.21)
            hale(0.82,0.33,0.32,0.38,2.55,mavi,0.17)
            hale(0.44,0.27,0.23,1.1,2.7,krem,0.13)
            p.move(to:CGPoint(x:0.79,y:0.47))
            p.addCurve(to:CGPoint(x:0.48,y:0.59),control1:CGPoint(x:0.66,y:0.47),control2:CGPoint(x:0.53,y:0.54))
            iz(p,1.9,2.14,sari,0.6)
            hale(0.42,0.81,0.30,2.58,2.18,sari,0.2,0.38)
        default:
            for i in 0..<min(noktalar.count,3) { vurgu(i,CGFloat(i)*1.1,2.45,0.18) }
        }
    }
}
