// Z6: Çalış'ın ders girişinin parçaları (Claude-Calis-28 paketi, Kaynak/index.html): dönemin renkleri, kemerli
// zemin, mühür, kenar süsü, simgeler ve "Dersler ve turlar" yaprağı (`dialog`: Dönemler / Turlar sekmeleri, arama,
// iki sütunlu kemerli katalog, dört tur).
import NoraCekirdek
import SwiftUI

// MARK: Renkler

/// Dönemin `--blue` ve `--gold`'u. Gece temasında başlık ve vurgular okunsun diye açılır; düğme koyu mavide kalır.
struct DonemRengi {
    let mavi: Color
    let altin: Color
    /// `.primary`: linear-gradient(120deg, var(--blue), color-mix(var(--blue) 78%, #101218))
    let dugme: Color
    let dugmeKoyu: Color
    /// Zeminin radyal gölgeleri (altın %12 solda, mavi %13 sağda)
    let zeminAltin: Color
    let zeminMavi: Color

    init(tasarim t: DonemTasarimi, koyu: Bool) {
        let m = Self.rgb(t.mavi), a = Self.rgb(t.altin)
        func ac(_ c: (Double, Double, Double), _ k: Double) -> Color {
            Color(.sRGB, red: c.0 + (1 - c.0) * k, green: c.1 + (1 - c.1) * k, blue: c.2 + (1 - c.2) * k)
        }
        let duz = { (c: (Double, Double, Double)) in Color(.sRGB, red: c.0, green: c.1, blue: c.2) }
        mavi = koyu ? ac(m, 0.55) : duz(m)
        altin = koyu ? ac(a, 0.38) : duz(a)
        dugme = duz(m)
        let k = (16.0 / 255, 18.0 / 255, 24.0 / 255)
        dugmeKoyu = Color(.sRGB, red: m.0 * 0.78 + k.0 * 0.22, green: m.1 * 0.78 + k.1 * 0.22, blue: m.2 * 0.78 + k.2 * 0.22)
        zeminAltin = duz(a).opacity(koyu ? 0.16 : 0.12)
        zeminMavi = (koyu ? ac(m, 0.3) : duz(m)).opacity(koyu ? 0.16 : 0.13)
    }

    static func rgb(_ h: UInt32) -> (Double, Double, Double) {
        (Double((h >> 16) & 255) / 255, Double((h >> 8) & 255) / 255, Double(h & 255) / 255)
    }
}

// MARK: Çizimler

/// SVG kutusunun (viewBox) koordinatlarındaki komutları çerçeveye yayan şekil (`preserveAspectRatio="none"`)
struct KutuSekli: Shape {
    let komutlar: [YolKomutu]
    let kutu: CGSize

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let sx = rect.width / kutu.width, sy = rect.height / kutu.height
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

/// Paketin simge yolları (`paths`, 24×24) ve ok (28×18), kemerler (48×40)
enum DonemCizimi {
    static let saat = "M21 12a9 9 0 1 1-18 0 9 9 0 1 1 18 0M12 6v6l4 2"
    static let kapat = "M5 5l14 14M5 19L19 5"
    static let ok = "M1 9h25m-7-6q2 4 7 6-5 2-7 6"
    static let kemerler = "M3 36H45M6 33H42M6 30V19a6 6 0 0 1 12 0v11M18 30V13a6 6 0 1 1 12 0v17M30 30V19a6 6 0 1 1 12 0v11M21 30V17q3-6 6 0v13M9 30V20q3-6 6 0v10M33 30V20q3-6 6 0v10M24 5V1M20 5L18 3M28 5L30 3"

    static func adimSimgesi(_ adim: String) -> String {
        switch adim {
        case "gor": return "M2 12Q12-3 22 12Q12 27 2 12M15 12a3 3 0 1 0-6 0 3 3 0 1 0 6 0"
        case "ogren": return "M12 6Q8 3 2 5v14q5-2 10 1 5-3 10-1V5q-5-2-10 1v14"
        case "ayirt": return "M10 4H3v16h7zM14 4h7v16h-7zM6.5 9v6M17.5 9v6"
        default: return "M3 6l6-3 6 3 6-3v15l-6 3-6-3-6 3zM9 3v15M15 6v15"
        }
    }
}

/// `.content` ve `.content:before`: üstü 21 pt'lik kemer olan zemin, solda altın, sağda mavi hafif ışık
struct DonemZemini: View {
    let renk: DonemRengi
    @Environment(TemaDeposu.self) private var tema

    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = max(g.size.height, 600)
            ZStack(alignment: .topLeading) {
                Color(tema.renkler.zemin)
                EllipticalGradient(colors: [renk.zeminAltin, renk.zeminAltin.opacity(0)], center: .center)
                    .frame(width: w * 0.98, height: h * 0.9)
                    .position(x: 0, y: 21 + h * 0.2)
                EllipticalGradient(colors: [renk.zeminMavi, renk.zeminMavi.opacity(0)], center: .center)
                    .frame(width: w * 1.16, height: h * 1.1)
                    .position(x: w, y: 21 + h * 0.33)
            }
            .frame(width: w, height: g.size.height)
            .clipShape(KemerliUst(kemer: 21))
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Üst kenarı yarım elips (`border-radius: 50% 50% 0 0 / 100% 100% 0 0`) olan dikdörtgen
struct KemerliUst: Shape {
    let kemer: CGFloat

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let k: CGFloat = 0.5523
        let w = rect.width, x = rect.minX, y = rect.minY
        p.move(to: CGPoint(x: x, y: y + kemer))
        p.addCurve(to: CGPoint(x: x + w / 2, y: y), control1: CGPoint(x: x, y: y + kemer * (1 - k)),
                   control2: CGPoint(x: x + w / 2 * (1 - k), y: y))
        p.addCurve(to: CGPoint(x: x + w, y: y + kemer), control1: CGPoint(x: x + w / 2 * (1 + k), y: y),
                   control2: CGPoint(x: x + w, y: y + kemer * (1 - k)))
        p.addLine(to: CGPoint(x: x + w, y: rect.maxY))
        p.addLine(to: CGPoint(x: x, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

/// `.seal`: zemin renginde 44'lük daire üstünde dönemin mührü (36 pt, altın, ince çizgi)
struct DonemMuhru: View {
    let tasarim: DonemTasarimi
    let renk: DonemRengi
    @Environment(TemaDeposu.self) private var tema

    var body: some View {
        let m = DonemTasarimlari.muhur(tasarim)
        let kutu = CGSize(width: 40, height: 40)
        ZStack {
            Circle().fill(Color(tema.renkler.zemin))
            ZStack {
                KutuSekli(komutlar: m.dolgu, kutu: kutu)
                    .fill(Color(red: 217 / 255, green: 169 / 255, blue: 89 / 255).opacity(0.26))
                KutuSekli(komutlar: m.cizgi, kutu: kutu)
                    .stroke(renk.altin, style: StrokeStyle(lineWidth: 0.85, lineCap: .round, lineJoin: .round))
            }
            .frame(width: 36, height: 36)
        }
        .frame(width: 44, height: 44)
        .accessibilityHidden(true)
    }
}

/// `.ornament`: 390×160'lık kutuya yayılan kenar süsü; ortası maskeyle silinir, altın %22
struct DonemSusu: View {
    let tasarim: DonemTasarimi
    let renk: DonemRengi

    var body: some View {
        let s = DonemTasarimlari.sus(tasarim)
        let kutu = CGSize(width: 390, height: 160)
        ZStack {
            KutuSekli(komutlar: s.dolgu, kutu: kutu)
                .fill(Color(red: 197 / 255, green: 139 / 255, blue: 47 / 255).opacity(0.7))
            KutuSekli(komutlar: s.cizgi, kutu: kutu)
                .stroke(style: StrokeStyle(lineWidth: tasarim.motif.isEmpty ? 0.85 : 1.1, lineCap: .round, lineJoin: .round))
        }
        .foregroundStyle(renk.altin)
        .opacity(0.22)
        .mask(
            LinearGradient(
                stops: [
                    .init(color: .black, location: 0),
                    .init(color: .clear, location: 0.26),
                    .init(color: .clear, location: 0.74),
                    .init(color: .black, location: 1),
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Kemerli görsel kırpımı (`border-radius: 60% 60% 4px 4px / 50% 50% 4px 4px`; Turlar'da 50%/40%)
struct KemerliGorsel: Shape {
    var yatay: CGFloat = 0.6
    var dikey: CGFloat = 0.5

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width, h = rect.height, x = rect.minX, y = rect.minY
        // Tarayıcı: iki köşenin yatay yarıçapları toplamı genişliği aşarsa orantıyla küçülür
        let rx = min(w * yatay, w / 2), ry = min(h * dikey, h - 4)
        let k: CGFloat = 0.5523
        p.move(to: CGPoint(x: x, y: y + ry))
        p.addCurve(to: CGPoint(x: x + rx, y: y), control1: CGPoint(x: x, y: y + ry * (1 - k)),
                   control2: CGPoint(x: x + rx * (1 - k), y: y))
        p.addLine(to: CGPoint(x: x + w - rx, y: y))
        p.addCurve(to: CGPoint(x: x + w, y: y + ry), control1: CGPoint(x: x + w - rx * (1 - k), y: y),
                   control2: CGPoint(x: x + w, y: y + ry * (1 - k)))
        p.addLine(to: CGPoint(x: x + w, y: y + h - 4))
        p.addQuadCurve(to: CGPoint(x: x + w - 4, y: y + h), control: CGPoint(x: x + w, y: y + h))
        p.addLine(to: CGPoint(x: x + 4, y: y + h))
        p.addQuadCurve(to: CGPoint(x: x, y: y + h - 4), control: CGPoint(x: x, y: y + h))
        p.closeSubpath()
        return p
    }
}

// MARK: Dersler ve turlar yaprağı (`dialog`)

struct DerslerVeTurlarYapragi: View {
    struct Tur: Identifiable {
        let id: String
        let baslik: String
        let alt: String
        /// Küçük resim: bu sıradaki dönemin kapağı (`pics[[12,19,15,1][i]]`); nil ise resimsiz
        let resim: Int?
        var etkin = true
        let eylem: () -> Void
    }

    let model: PekistirmeModeli
    let liste: [CalisAnaGorunumu.DonemDersi]
    let seciliAkim: String?
    let baslangicSekmesi: Int
    let turlar: [Tur]
    let sec: (String) -> Void

    @Environment(TemaDeposu.self) private var tema
    @Environment(\.dismiss) private var kapat
    @Environment(\.accessibilityReduceMotion) private var sistemHareketAz
    @State private var sekme: Int?
    @State private var arama = ""

    private var etkinSekme: Int { sekme ?? baslangicSekmesi }

    var body: some View {
        let r = tema.renkler
        GeometryReader { g in
            let yan = min(29, max(17, g.size.width * 0.06))
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if etkinSekme == 0 {
                        donemler(en: g.size.width - 2 * yan)
                    } else {
                        turListesi(en: g.size.width - 2 * yan)
                    }
                }
                .padding(.horizontal, yan)
                .padding(.top, 5)
                .padding(.bottom, 40)
            }
            .safeAreaInset(edge: .top, spacing: 0) { ustSatir(yan: yan) }
            .scrollDismissesKeyboard(.immediately)
        }
        .background(Color(r.zemin))
        .presentationDetents([.fraction(0.84), .large])
        .presentationCornerRadius(24)
        .presentationBackground(Color(r.zemin))
        .presentationDragIndicator(.hidden)
    }

    /// `.topline`: başlık, kapat ve sekmeler
    private func ustSatir(yan: CGFloat) -> some View {
        let r = tema.renkler
        return VStack(spacing: 0) {
            HStack {
                Text("Dersler ve turlar")
                    .font(Yazi.serif(30, italik: true, stil: .title1))
                    .foregroundStyle(Color(r.murekkep))
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                Button { kapat() } label: {
                    SimgeSekli(komutlar: SVGYolu.komutlar(d: DonemCizimi.kapat))
                        .stroke(style: StrokeStyle(lineWidth: 1.45, lineCap: .round))
                        .frame(width: 21, height: 21)
                        .foregroundStyle(Color(r.murekkep))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Kapat")
            }
            .padding(.top, 19)
            HStack(spacing: 21) {
                sekmeDugmesi("Dönemler", 0)
                sekmeDugmesi("Turlar", 1)
                Spacer(minLength: 0)
            }
            .overlay(alignment: .bottom) { Rectangle().fill(Color(r.kenar)).frame(height: 1) }
            .padding(.top, 9)
        }
        .padding(.horizontal, yan)
        .background(Color(r.zemin))
    }

    private func sekmeDugmesi(_ ad: String, _ i: Int) -> some View {
        let r = tema.renkler
        let secili = etkinSekme == i
        let vurgu = liste.first { $0.akim == seciliAkim }.map { DonemRengi(tasarim: $0.tasarim, koyu: r.koyu).mavi }
            ?? Color(r.murekkep)
        return Button {
            withAnimation(HareketAzaltildi.mi(sistemHareketAz, tema) ? nil : .easeOut(duration: 0.25)) { sekme = i }
        } label: {
            Text(ad)
                .font(Yazi.giris(15))
                .foregroundStyle(secili ? vurgu : Color(r.murekkep2))
                .frame(height: 44)
                .overlay(alignment: .bottom) {
                    if secili { vurgu.frame(height: 2) }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(secili ? .isSelected : [])
        .accessibilityIdentifier("yaprak-\(ad)")
    }

    // MARK: Dönemler

    private func donemler(en: CGFloat) -> some View {
        let r = tema.renkler
        let bulunan = liste.filter { DonemTasarimlari.eslesir(sorgu: arama, akim: $0.akim, sanatcilar: $0.sanatcilar) }
        let resimBoyu = min(132, max(80, en * 0.3))
        let sutunlar = [GridItem(.flexible(), spacing: 14, alignment: .top), GridItem(.flexible(), spacing: 14, alignment: .top)]
        return VStack(alignment: .leading, spacing: 0) {
            TextField("Dönem veya sanatçı ara", text: $arama)
                .font(Yazi.giris(16))
                .foregroundStyle(Color(r.murekkep))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .padding(.horizontal, 15)
                .frame(minHeight: 44)
                .background(Capsule().fill(Color.white.opacity(r.koyu ? 0.06 : 0.4)))
                .overlay(Capsule().strokeBorder(Color(r.kenar), lineWidth: 1))
                .padding(.top, 12)
                .padding(.bottom, 8)
                .accessibilityLabel("Dönem veya sanatçı ara")
            if bulunan.isEmpty {
                Text("Eşleşen ders yok.")
                    .font(Yazi.okuma(16, italik: true))
                    .foregroundStyle(Color(r.murekkep2))
                    .padding(.vertical, 15)
            } else {
                LazyVGrid(columns: sutunlar, spacing: 21) {
                    ForEach(bulunan) { d in
                        donemHucresi(d, boy: resimBoyu)
                    }
                }
                .padding(.top, 12)
            }
        }
    }

    private func donemHucresi(_ d: CalisAnaGorunumu.DonemDersi, boy: CGFloat) -> some View {
        let r = tema.renkler
        let secili = d.akim == seciliAkim
        let renk = DonemRengi(tasarim: d.tasarim, koyu: r.koyu)
        let ozel = DonemTasarimlari.eserOzel(d.tasarim, eserAdi: d.kapak?.gorunenAd)
        let imza = ozel != nil ? d.tasarim.sanatci : (d.kapak.flatMap { model.katalog?.bilinenAd($0.sid) } ?? "")
        return Button {
            Titresim.secim()
            sec(d.akim)
            kapat()
        } label: {
            VStack(spacing: 0) {
                ZStack {
                    renk.dugme.opacity(0.35)
                    if let e = d.kapak {
                        UzakGorsel(url: model.gorsel(e, 320), icerik: .fill, odak: ozel?.odak ?? model.katalog.flatMap {
                            GorselOdaklari.shared.odak(e, adresler: $0.gorsel, kotuler: model.ilerleme?.kotuGorseller ?? [:])
                        })
                    }
                }
                .frame(height: boy)
                .frame(maxWidth: .infinity)
                .clipShape(KemerliGorsel())
                .overlay {
                    if secili {
                        KemerliGorsel().stroke(renk.altin, lineWidth: 1).padding(-3)
                    }
                }
                .overlay(alignment: .topTrailing) {
                    if secili {
                        Text("✓")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 24, height: 24)
                            .background(Circle().fill(renk.dugme))
                            .offset(x: 0, y: 6)
                            .padding(.trailing, 3)
                    }
                }
                .overlay(alignment: .topLeading) {
                    if !d.acik {
                        BenIkon(simge: .kilit, boyut: 11, kalinlik: 2)
                            .foregroundStyle(.white)
                            .frame(width: 24, height: 24)
                            .background(Circle().fill(Color.black.opacity(0.45)))
                            .padding(6)
                    }
                }
                .padding(.bottom, 8)
                Text(d.akim)
                    .font(Yazi.okuma(18))
                    .foregroundStyle(secili ? renk.mavi : Color(r.murekkep))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                Text(d.acik ? imza : "Kilitli · \(imza)")
                    .font(Yazi.giris(13, stil: .footnote))
                    .foregroundStyle(Color(r.murekkep2))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .padding(.top, 3)
            }
            .frame(maxWidth: .infinity)
            .opacity(d.acik ? 1 : 0.6)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(d.akim), \(imza)\(d.acik ? "" : ", kilitli")")
        .accessibilityAddTraits(secili ? .isSelected : [])
    }

    // MARK: Turlar

    private func turListesi(en: CGFloat) -> some View {
        let r = tema.renkler
        return VStack(spacing: 0) {
            ForEach(turlar) { t in
                Button {
                    kapat()
                    // Yaprak kapanınca turu aç (iki sunum üst üste binmesin)
                    Task { @MainActor in
                        try? await Task.sleep(nanoseconds: 350_000_000)
                        t.eylem()
                    }
                } label: {
                    HStack(spacing: 13) {
                        if let k = t.resim, !liste.isEmpty, let e = liste[k % liste.count].kapak {
                            UzakGorsel(url: model.gorsel(e, 240), icerik: .fill)
                                .frame(width: en * 0.24, height: min(98, max(70, en * 0.22)))
                                .clipShape(KemerliGorsel(yatay: 0.5, dikey: 0.4))
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            Text(t.baslik)
                                .font(Yazi.okuma(22))
                                .tracking(-0.55)
                                .foregroundStyle(Color(r.murekkep))
                            Text(t.alt)
                                .font(Yazi.giris(13, stil: .footnote))
                                .foregroundStyle(Color(r.murekkep2))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        KutuSekli(komutlar: SVGYolu.komutlar(d: DonemCizimi.ok), kutu: CGSize(width: 28, height: 18))
                            .stroke(style: StrokeStyle(lineWidth: 1.45, lineCap: .round, lineJoin: .round))
                            .frame(width: 26, height: 18)
                            .foregroundStyle(Color(r.pirinc))
                    }
                    .padding(.vertical, 16)
                    .overlay(alignment: .bottom) { Rectangle().fill(Color(r.kenar)).frame(height: 1) }
                    .contentShape(Rectangle())
                    .opacity(t.etkin ? 1 : 0.5)
                }
                .buttonStyle(.plain)
                .disabled(!t.etkin)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier(t.id)
            }
        }
    }
}
