// Z22c · Atölye (Atlas-Claude-Dore 02-Calis: Calis.html `workshop()`, `stageLab()`, `sizeLab()`, `paint()`,
// `resetLab()`, `setLevel()`, `intro()`, `slideLab()`, `enableTilt()`, `tilt()`, `original()`; toolsByEra.json).
// Dönemin eseri üstünde iki deneme: kaydırıcı (ya da resmin üstünde parmak) tekniği canlandırır. Boya çekirdekte
// (`AtolyeBoyasi`); burada resim küçültülüp arka planda boyanır, çizgiler üste çizilir. Kaydırıcı ve Sıfırla her zaman
// görünür; cihaz eğimi yalnız altın varakta ve isteğe bağlı.
import CoreMotion
import NoraCekirdek
import SwiftUI
import UIKit

@MainActor
struct PaketAtolyeAdimi: View {
    let model: PekistirmeModeli
    let b: DersBilgisi
    let donem: CalisDonemi
    let geri: () -> Void
    let bitir: () -> Void

    @Environment(TemaDeposu.self) private var tema
    @State private var sayfa = 0
    @State private var t: Double = 0.46
    @State private var ozgun = false
    @State private var resim: UIImage?
    @State private var yuklendi = false
    @State private var cizici = AtolyeCizici()
    @State private var egim = AtolyeEgimi()
    @State private var giris: Task<Void, Never>?
    @State private var basladi = false
    @State private var altYukseklik: CGFloat = 330

    private var hareketAz: Bool { tema.ayar.hareketAzaltilmis }
    private var deneme: Atolye.Deneme { donem.atolye.denemeler[min(sayfa, donem.atolye.denemeler.count - 1)] }
    private var tur: AtolyeTuru { deneme.turu ?? .close }

    var body: some View {
        let renk = PaketRenkleri(donem.gorunus, koyu: tema.renkler.koyu)
        let koyu = Color(red: 0.09, green: 0.08, blue: 0.07)
        GeometryReader { g in
            ScrollView {
                VStack(spacing: 0) {
                    ustCubuk
                        .background(koyu)
                    tezgah
                        .frame(height: max(200, g.size.height - 62 - 63 - altYukseklik))
                    kunye(renk: renk)
                        .background(koyu)
                        .overlay(alignment: .bottom) { renk.cizgi.frame(height: 1) }
                    araclar(renk: renk)
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { altYukseklik = $0 }
                }
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(renk.zemin.ignoresSafeArea())
        .foregroundStyle(renk.metin)
        .accessibilityIdentifier("ders-atolye")
        .task {
            guard !basladi else { return }
            basladi = true
            sayfa = min(1, CalisDersKurallari.kalinanYer(i: b.kayit.ayirt.i, toplam: AtolyeDuzeni.sayfaSayisi))
            sifirla()
            let adres = PaketEseri.adres(donem.atolye.eser, katalog: model.katalog)
            if let adres, let r = await GorselCozucu.shared.resim(adres, piksel: 1280) {
                resim = r
                cizici.taban = AtolyeGorseli.tuval(r, kenar: AtolyeBoyasi.tabanKenari)
            }
            yuklendi = true
            boya()
            girisOynat()
            #if DEBUG
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            DersKarsilastirma.hazirYaz()
            #endif
        }
        .onDisappear {
            giris?.cancel()
            egim.durdur()
        }
    }

    // MARK: Üst çubuk (`#labbar`)

    private var ustCubuk: some View {
        HStack {
            Button(action: geri) {
                BenIkon(simge: .kapat, boyut: 16, kalinlik: 1.6)
                    .frame(width: 44, height: 44)
                    .overlay(Circle().strokeBorder(.white.opacity(0.2), lineWidth: 1))
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Derse dön")
            Spacer()
            Text("ATÖLYE").font(Yazi.giris(12, agirlik: 500)).tracking(2.8)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Text(AtolyeDuzeni.sayac(sayfa)).font(Yazi.okuma(16)).frame(width: 44, alignment: .trailing)
                .accessibilityLabel("Deneme \(sayfa + 1) / \(AtolyeDuzeni.sayfaSayisi)")
        }
        .foregroundStyle(Color(red: 1, green: 0.95, blue: 0.82))
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .frame(height: 62)
    }

    // MARK: Tezgâh (`#bench`)

    private var tezgah: some View {
        GeometryReader { g in
            let alan = CGSize(width: max(1, g.size.width - 29), height: max(1, g.size.height - 26))
            ZStack {
                Color(red: 0.09, green: 0.08, blue: 0.07)
                if let resim {
                    Image(uiImage: resim).resizable().scaledToFill()
                        .frame(width: g.size.width, height: g.size.height)
                        .blur(radius: 32)
                        .opacity(0.37)
                        .clipped()
                        .accessibilityHidden(true)
                    let o = resim.size.width / max(1, resim.size.height)
                    let olcek = min(alan.width / o, alan.height)
                    let boyut = CGSize(width: olcek * o, height: olcek)
                    tuval(boyut: boyut)
                        .frame(width: boyut.width, height: boyut.height)
                        .overlay(Rectangle().stroke(Color(red: 0.93, green: 0.8, blue: 0.55).opacity(0.54), lineWidth: 1).padding(-4))
                        .shadow(color: .black.opacity(0.4), radius: 13, y: 9)
                } else if yuklendi {
                    PaketGorselYok(ad: donem.atolye.eser.kisaAd, sanatci: donem.atolye.eser.sanatciAdi)
                } else {
                    ProgressView().tint(.white)
                }
            }
            .frame(width: g.size.width, height: g.size.height)
            .clipped()
        }
    }

    /// Boyanmış resim ve çizgiler; parmakla sürünce kaydırıcı değişir (`slideLab`)
    private func tuval(boyut: CGSize) -> some View {
        let katman = ozgun ? AtolyeKatmani() : AtolyeBoyasi.katman(tur, t: t, iz: deneme.iz)
        return ZStack {
            if !ozgun, let c = cizici.resim {
                Image(decorative: c, scale: 1).resizable().interpolation(.high)
            } else if let resim {
                Image(uiImage: resim).resizable()
            }
            Canvas { ctx, s in AtolyeKatmanCizimi.ciz(katman, ctx: ctx, boyut: s) }
                .allowsHitTesting(false)
        }
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { d in
                    let x = Double(d.location.x / max(1, boyut.width)), y = Double(d.location.y / max(1, boyut.height))
                    ayarla(AtolyeBoyasi.dokunusDegeri(tur, x: x, y: y, iz: deneme.iz))
                }
        )
        .accessibilityElement()
        .accessibilityLabel(donem.atolye.eser.kisaAd)
        .accessibilityAddTraits(.isImage)
    }

    // MARK: Künye (`#credit`)

    private func kunye(renk: PaketRenkleri) -> some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                Text(donem.atolye.eser.sanatciAdi).font(Yazi.giris(12))
                    .foregroundStyle(Color(red: 0.93, green: 0.83, blue: 0.64))
                Text(donem.atolye.eser.kisaAd).font(Yazi.okuma(16, italik: true))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            Spacer(minLength: 8)
            Button {
                giris?.cancel()
                ozgun.toggle()
            } label: {
                Text(AtolyeDuzeni.ozgunYazisi(ozgun))
                    .font(Yazi.giris(14))
                    .padding(.horizontal, 14)
                    .frame(minHeight: 44)
                    .foregroundStyle(ozgun ? Color(red: 0.14, green: 0.1, blue: 0.06) : Color(red: 1, green: 0.95, blue: 0.85))
                    .background(Capsule().fill(ozgun ? Color(red: 0.96, green: 0.92, blue: 0.84) : .clear))
                    .overlay(Capsule().strokeBorder(.white.opacity(0.33), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .disabled(resim == nil)
            .accessibilityAddTraits(ozgun ? .isSelected : [])
            .accessibilityIdentifier("atolye-ozgun")
        }
        .foregroundStyle(Color(red: 1, green: 0.95, blue: 0.85))
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .frame(minHeight: 63)
    }

    // MARK: Araçlar (`#instruments`)

    private func araclar(renk: PaketRenkleri) -> some View {
        let bitis = AtolyeDuzeni.bitis(sayfa: sayfa, egimVar: egim.varMi, tur: tur)
        return VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(donem.akim.uppercased(with: Locale(identifier: "tr_TR")))
                    .font(Yazi.giris(11, agirlik: 500)).tracking(1.3)
                    .lineLimit(1).minimumScaleFactor(0.8)
                Spacer()
                Button { sifirla() } label: {
                    HStack(spacing: 7) {
                        Image(systemName: "arrow.counterclockwise").font(.system(size: 13))
                        Text("Sıfırla").font(Yazi.giris(13))
                    }
                    .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("atolye-sifirla")
            }
            Text(deneme.baslik)
                .font(Yazi.okuma(32))
                .padding(.top, 3)
                .padding(.bottom, 9)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(deneme.yonerge)
                .font(Yazi.okuma(18))
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 69, alignment: .topLeading)
            AtolyeKaydiricisi(deger: t, renk: renk, baslik: deneme.baslik, sol: deneme.sol, sag: deneme.sag) { ayarla($0) }
                .padding(.top, 6)
            HStack {
                Text(deneme.sol)
                Spacer()
                Text(deneme.sag)
            }
            .font(Yazi.giris(13))
            .accessibilityHidden(true)
            HStack {
                switch bitis.sol {
                case .yazi(let y):
                    Text(y).font(Yazi.okuma(14, italik: true)).opacity(0.8)
                case .egim:
                    Button { egimDegistir() } label: {
                        Text(AtolyeDuzeni.egimYazisi(acik: egim.acik, izinYok: false)).font(Yazi.giris(14)).frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("atolye-egim")
                case .geri:
                    Button { sayfaya(0) } label: {
                        HStack(spacing: 7) {
                            BenIkon(simge: .geri, boyut: 15, kalinlik: 1.6)
                            Text("Geri").font(Yazi.giris(14))
                        }
                        .frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("atolye-geri")
                }
                Spacer(minLength: 8)
                Button { ileri() } label: {
                    HStack(spacing: 7) {
                        Text(bitis.sag).font(Yazi.giris(14))
                        BenIkon(simge: .ileri, boyut: 16, kalinlik: 1.6)
                    }
                    .padding(.horizontal, 17)
                    .frame(minHeight: 44)
                    .foregroundStyle(renk.zemin)
                    .background(Capsule().fill(renk.metin))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("atolye-ileri")
            }
            .padding(.top, 12)
            .overlay(alignment: .top) { renk.ince.frame(height: 1) }
            .padding(.top, 18)
        }
        .padding(.horizontal, 23)
        .padding(.top, 16)
        .padding(.bottom, 16)
        .background(
            LinearGradient(colors: [renk.cizgi.opacity(0.11), .clear], startPoint: .leading, endPoint: .trailing)
        )
    }

    // MARK: Davranış

    /// `setLevel(t)`: kullanıcı sürünce giriş hareketi ve eğim durur, özgün görünüm kapanır
    private func ayarla(_ yeni: Double, kendiliginden: Bool = false) {
        if !kendiliginden {
            giris?.cancel()
            if egim.acik { egim.durdur() }
        }
        if ozgun { ozgun = false }
        t = AtolyeBoyasi.sinirla(yeni)
        boya()
    }

    private func sifirla() { ayarla(tur.baslangic) }

    private func boya() {
        cizici.ciz(tur: tur, t: t, sira: donem.sira, yakin: deneme.yakin)
    }

    /// `intro()`: 1,55 sn kosinüs; Hareketi Azalt'ta yok
    private func girisOynat() {
        giris?.cancel()
        guard !hareketAz, cizici.taban != nil else { return }
        let tr = tur
        giris = Task { @MainActor in
            let bas = Date()
            while !Task.isCancelled {
                let f = Date().timeIntervalSince(bas) / 1.55
                ayarla(AtolyeBoyasi.girisDegeri(tr, f: f), kendiliginden: true)
                if f >= 1 { break }
                try? await Task.sleep(nanoseconds: 33_000_000)
            }
        }
    }

    private func egimDegistir() {
        giris?.cancel()
        if egim.acik {
            egim.durdur()
            sifirla()
        } else {
            egim.baslat { gamma in ayarla(AtolyeBoyasi.egimDegeri(gamma: gamma), kendiliginden: true) }
        }
    }

    private func sayfaya(_ n: Int) {
        giris?.cancel()
        egim.durdur()
        Titresim.secim()
        if hareketAz { sayfa = n } else { withAnimation(.easeOut(duration: 0.3)) { sayfa = n } }
        ozgun = false
        sifirla()
        girisOynat()
    }

    /// İkinci deneme (ilerleme 1/2) ya da Derse dön (adım biter)
    private func ileri() {
        let toplam = AtolyeDuzeni.sayfaSayisi
        if sayfa == 0 {
            let g = AtolyeDuzeni.gorulen(sayfa: 1, bitti: false)
            if g > DersAdimKurallari.gorulen(i: b.kayit.ayirt.i, toplam: toplam) {
                Task { await model.dersAdimiIsle(akim: b.akim, adim: .ayirt, gorulen: g, toplam: toplam) }
            }
            sayfaya(1)
        } else {
            giris?.cancel()
            egim.durdur()
            Task {
                await model.dersAdimiIsle(akim: b.akim, adim: .ayirt, gorulen: toplam, toplam: toplam)
                bitir()
            }
        }
    }
}

// MARK: - Kaydırıcı (`#instruments input`)

/// 3 pt iz (değere kadar çizgi rengi), 24 pt düğme; VoiceOver'da ayarlanabilir
private struct AtolyeKaydiricisi: View {
    let deger: Double
    let renk: PaketRenkleri
    let baslik: String
    let sol: String
    let sag: String
    let degisti: (Double) -> Void

    var body: some View {
        GeometryReader { g in
            let w = max(1, g.size.width - 24)
            let x = 12 + w * deger
            ZStack(alignment: .leading) {
                renk.ince.frame(height: 3)
                renk.cizgi.frame(width: x, height: 3)
                Circle()
                    .fill(renk.metin)
                    .overlay(Circle().strokeBorder(renk.zemin, lineWidth: 3))
                    .overlay(Circle().stroke(renk.cizgi, lineWidth: 1))
                    .frame(width: 24, height: 24)
                    .shadow(color: .black.opacity(0.22), radius: 4.5, y: 3)
                    .offset(x: x - 12)
            }
            .frame(height: 43)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { d in degisti(Double((d.location.x - 12) / w)) })
        }
        .frame(height: 43)
        .accessibilityElement()
        .accessibilityLabel(baslik)
        .accessibilityValue("%\(Int((deger * 100).rounded())), \(sol) ile \(sag) arası")
        .accessibilityAdjustableAction { yon in
            switch yon {
            case .increment: degisti(deger + 0.1)
            case .decrement: degisti(deger - 0.1)
            @unknown default: break
            }
        }
        .accessibilityIdentifier("atolye-kaydirici")
    }
}

// MARK: - Çizgiler (`line`, `pin`, büyütecin halkası)

enum AtolyeKatmanCizimi {
    static func ciz(_ k: AtolyeKatmani, ctx: GraphicsContext, boyut s: CGSize) {
        let cizgiRengi = Color(red: 1, green: 0.9, blue: 0.66)
        for c in k.cizgiler where c.noktalar.count > 1 {
            var yol = Path()
            for (i, n) in c.noktalar.enumerated() where n.count >= 2 {
                let p = CGPoint(x: n[0] * s.width, y: n[1] * s.height)
                if i == 0 { yol.move(to: p) } else { yol.addLine(to: p) }
            }
            var g = ctx
            g.opacity = c.saydamlik
            g.addFilter(.shadow(color: Color(red: 0.16, green: 0.09, blue: 0.06), radius: 2))
            g.stroke(yol, with: .color(cizgiRengi),
                     style: StrokeStyle(lineWidth: c.kalinlik * s.width / 390, lineCap: .round, lineJoin: .round))
        }
        if let h = k.halka, h.count >= 3 {
            let r = h[2] * s.width
            let daire = Path(ellipseIn: CGRect(x: h[0] * s.width - r, y: h[1] * s.height - r, width: 2 * r, height: 2 * r))
            ctx.stroke(daire, with: .color(Color(red: 0.92, green: 0.77, blue: 0.51)), lineWidth: 5 * s.width / 390)
        }
        if let n = k.igne, n.count >= 2 {
            let r = s.width * 0.018
            let daire = Path(ellipseIn: CGRect(x: n[0] * s.width - r, y: n[1] * s.height - r, width: 2 * r, height: 2 * r))
            ctx.fill(daire, with: .color(Color(red: 1, green: 0.89, blue: 0.63)))
            ctx.stroke(daire, with: .color(Color(red: 0.25, green: 0.16, blue: 0.12)), lineWidth: 2)
        }
    }
}

// MARK: - Boyama (arka planda, son istek kazanır)

@MainActor
@Observable
final class AtolyeCizici {
    var resim: CGImage?
    var taban: AtolyeTuvali?
    @ObservationIgnored private var calisiyor = false
    @ObservationIgnored private var bekleyen: (tur: AtolyeTuru, t: Double, sira: Int, yakin: [Double]?)?

    func ciz(tur: AtolyeTuru, t: Double, sira: Int, yakin: [Double]?) {
        bekleyen = (tur, t, sira, yakin)
        if !calisiyor { sonraki() }
    }

    private func sonraki() {
        guard let b = bekleyen, let taban else {
            calisiyor = false
            return
        }
        bekleyen = nil
        calisiyor = true
        Task.detached(priority: .userInitiated) {
            let c = AtolyeBoyasi.boya(taban, tur: b.tur, t: b.t, sira: b.sira, yakin: b.yakin)
            let g = AtolyeGorseli.cgImage(c)
            await MainActor.run {
                self.resim = g
                self.sonraki()
            }
        }
    }
}

enum AtolyeGorseli {
    static func cgImage(_ t: AtolyeTuvali) -> CGImage? {
        guard t.en > 0, t.boy > 0, t.piksel.count >= t.en * t.boy * 4,
              let saglayici = CGDataProvider(data: Data(t.piksel) as CFData) else { return nil }
        return CGImage(width: t.en, height: t.boy, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: t.en * 4,
                       space: CGColorSpaceCreateDeviceRGB(),
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue),
                       provider: saglayici, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }

    /// Resmi en uzun kenarı `kenar` olacak biçimde küçültüp RGBA tuvale çizer
    static func tuval(_ resim: UIImage, kenar: Int) -> AtolyeTuvali? {
        guard let cg = resim.cgImage else { return nil }
        let w = cg.width, h = cg.height
        guard w > 0, h > 0 else { return nil }
        let s = min(1, Double(kenar) / Double(max(w, h)))
        let en = max(1, Int((Double(w) * s).rounded())), boy = max(1, Int((Double(h) * s).rounded()))
        var piksel = [UInt8](repeating: 255, count: en * boy * 4)
        let tamam = piksel.withUnsafeMutableBytes { p -> Bool in
            guard let ctx = CGContext(data: p.baseAddress, width: en, height: boy, bitsPerComponent: 8, bytesPerRow: en * 4,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return false }
            ctx.interpolationQuality = .high
            ctx.draw(cg, in: CGRect(x: 0, y: 0, width: en, height: boy))
            return true
        }
        return tamam ? AtolyeTuvali(en: en, boy: boy, piksel: piksel) : nil
    }
}

// MARK: - Eğim (`enableTilt`, `tilt`): yana eğim → kaydırıcı

@MainActor
@Observable
final class AtolyeEgimi {
    private(set) var acik = false
    @ObservationIgnored private let yonetici = CMMotionManager()

    /// Cihazda hareket algılayıcısı var mı (simülatörde yok: düğme görünmez, parmakla kaydırılır)
    var varMi: Bool { yonetici.isDeviceMotionAvailable }

    func baslat(_ degisti: @escaping (Double) -> Void) {
        guard yonetici.isDeviceMotionAvailable, !acik else { return }
        acik = true
        yonetici.deviceMotionUpdateInterval = 1.0 / 30
        yonetici.startDeviceMotionUpdates(to: .main) { hareket, _ in
            guard let hareket else { return }
            // DeviceOrientationEvent.gamma: dik tutulan telefonun sağa/sola eğimi (derece)
            let gamma = hareket.attitude.roll * 180 / .pi
            MainActor.assumeIsolated { degisti(max(-90, min(90, gamma))) }
        }
    }

    func durdur() {
        guard acik else { return }
        acik = false
        yonetici.stopDeviceMotionUpdates()
    }
}
