// Z21: dönem sayfasının "Sanatçılar" duvarı (AtlasDonemler index.html `wall`, `face`; `.salon`, `.wings`, `.cast`).
// İlk üç sanatçı dönemin kemerinde (portre, yoksa eseri ◇ ile), öbürleri iki sütunlu listede küçük yüzle.
// Dokununca uygulamanın sanatçı sayfası (`eylem.git(.sanatci(id))`); sayfası olmayan (resim dışı) sanatçı dokunulmaz.
import SwiftUI
import NoraCekirdek

struct DonemDuvari: View {
    let o: DonemOrtami
    let genislik: CGFloat
    let sec: (String) -> Void

    var body: some View {
        let s = o.sayfa
        // `.salon{margin:15px 5.6% 0}`
        let w = genislik * (1 - 2 * 0.056)
        VStack(spacing: 0) {
            baslik
            kemerler(w)
                .padding(.top, 20)
                .padding(.bottom, 12)
            liste(w)
        }
        .padding(.top, 15)
        .padding(.bottom, 12)
        .frame(width: w)
        .background {
            // `.salon:before`: dönemin motifi, çok soluk
            DonemCizgisi(svg: DonemCizimleri.motif(s, o.sekiller), renk: o.altin)
                .frame(width: 235, height: 235)
                .opacity(0.05)
        }
        .frame(maxWidth: .infinity)
    }

    /// `.salon h2`: "Sanatçılar", altın çizgi, sayı
    private var baslik: some View {
        let y = o.sayfa.gorunus.duvarBasligi
        let metin = y?.buyuk == true ? "SANATÇILAR" : "Sanatçılar"
        return HStack(spacing: 12) {
            DonemYazi.ilkHarfli(metin, o.altin)
                .font(DonemYazi.font(y?.yazi ?? "e", CGFloat(y?.boy ?? 29), agirlik: CGFloat(y?.agirlik ?? 400), stil: .title2))
                .tracking(CGFloat(y?.aralik ?? 0))
                .foregroundStyle(y?.renk.flatMap { RGBA(css: $0) }.map { Color($0) } ?? o.murekkep)
                .accessibilityAddTraits(.isHeader)
            Rectangle().fill(Color(o.renk.altin, 0.45)).frame(height: 1)
                .accessibilityHidden(true)
            Text("\(o.sayfa.sanatcilar.count)")
                .font(DonemYazi.font("j", 14))
                .tracking(1)
                .opacity(0.78)
                .accessibilityLabel("\(o.sayfa.sanatcilar.count) sanatçı")
        }
        .foregroundStyle(o.murekkep)
    }

    // MARK: Kemerler

    /// `.wings`: ilk üç sanatçı, alt kenarları hizalı; ayarları (yükseklik, kayma, eğim, pay) ölçülerden
    private func kemerler(_ w: CGFloat) -> some View {
        let s = o.sayfa
        let kisiler = DonemDuzeni.kemerdekiler(s)
        let ayar = s.gorunus.kemerler ?? []
        let ara = CGFloat(s.gorunus.kemerAraligi ?? 6)
        let paylar = kisiler.indices.map { CGFloat(ayar.indices.contains($0) ? ayar[$0].oran : 1) }
        // Tek sanatçı: `max-width: 72%`, ortada
        let alan = kisiler.count == 1 ? w * 0.72 : w - ara * CGFloat(max(0, kisiler.count - 1))
        let toplam = max(1, paylar.reduce(0, +))
        return HStack(alignment: .bottom, spacing: ara) {
            ForEach(Array(kisiler.enumerated()), id: \.element.id) { i, k in
                let a = ayar.indices.contains(i) ? ayar[i] : nil
                DonemKemeri(o: o, k: k, i: i, boy: CGFloat(a?.boy ?? DonemDuzeni.kemerYuksekligi(s)), sec: sec)
                    .frame(width: alan * paylar[i] / toplam)
                    .modifier(DonemEgim(x: a?.egim ?? 0))
                    .offset(y: CGFloat(a?.kayma ?? 0))
                    .birKezBelir(min(0.055 * Double(i), 0.48), dy: 12, sure: 0.9)
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: Liste

    /// `.cast`: iki sütun; üçüncü satırdan itibaren üstte ince çizgi; tek kalan sonuncu ortada
    @ViewBuilder private func liste(_ w: CGFloat) -> some View {
        let kisiler = DonemDuzeni.digerleri(o.sayfa)
        if !kisiler.isEmpty {
            let sutun = (w - 16) / 2
            let satirlar = stride(from: 0, to: kisiler.count, by: 2).map { Array(kisiler[$0..<min($0 + 2, kisiler.count)]) }
            VStack(spacing: 0) {
                ForEach(Array(satirlar.enumerated()), id: \.offset) { r, satir in
                    HStack(spacing: 16) {
                        ForEach(Array(satir.enumerated()), id: \.element.id) { c, k in
                            DonemListeSatiri(o: o, k: k, tek: satir.count == 1, sec: sec)
                                .frame(width: satir.count == 1 ? w : sutun, alignment: satir.count == 1 ? .center : .leading)
                                .overlay(alignment: .top) {
                                    if r > 0 { Rectangle().fill(Color(o.renk.altin, 0.23)).frame(height: 1) }
                                }
                                .birKezBelir(min(0.055 * Double(3 + 2 * r + c), 0.48), dy: 12, sure: 0.6)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Sanatçı yüzü

/// Sanatçının yüzü: portre, yoksa eseri (`piece`), o da yoksa baş harfleri (dönemin yazısıyla)
struct DonemYuzu: View {
    let o: DonemOrtami
    let k: DonemSanatcisi
    var harf: CGFloat = 31

    var body: some View {
        let p = o.portreler[k.id]
        ZStack {
            Color(DonemRenkleri.karisim(o.renk.altin, 0.18, o.renk.zemin))
            if let u = p?.url {
                UzakGorsel(url: u, icerik: .fill, odak: [50, 24])
            } else {
                Text(DonemDuzeni.basHarfler(k.ad))
                    .font(DonemYazi.font(o.sayfa.yazi, harf, stil: nil))
                    .foregroundStyle(o.murekkep)
            }
        }
    }
}

/// `.wings a`: kemer (dönemin biçimi, kenarı ve dış çizgisi), altta koyulaşan yüz ve imza
struct DonemKemeri: View {
    let o: DonemOrtami
    let k: DonemSanatcisi
    let i: Int
    let boy: CGFloat
    let sec: (String) -> Void

    var body: some View {
        let s = o.sayfa
        let g = s.gorunus
        let bicim = g.kemer?.bicim ?? "kose"
        let sekil = DonemKenarSekli(bicim: bicim)
        let parca = o.portreler[k.id]?.eser == true
        let imza = DonemDuzeni.imza(s, i)
        let y = g.imza
        let icerik = DonemYuzu(o: o, k: k)
            .frame(height: boy)
            .frame(maxWidth: .infinity)
            .overlay {
                LinearGradient(stops: [
                    .init(color: .clear, location: 0.36),
                    .init(color: Color(RGBA(css: "#160f0a45") ?? RGBA(0, 0, 0, 0.27)), location: 0.58),
                    .init(color: Color(RGBA(css: "#100b07ee") ?? RGBA(0, 0, 0, 0.93)), location: 1),
                ], startPoint: .top, endPoint: .bottom)
            }
            .clipShape(sekil)
            .donemKenari(g.kemer?.kenar, bicim)
            .overlay {
                if let c = g.kemerCizgisi {
                    DonemKenarCizgisi(kenar: c, bicim: bicim, disari: bicim.hasPrefix("kemer:37") ? 1 : 2)
                }
            }
            .overlay(alignment: .bottom) {
                Text(imza)
                    .font(DonemYazi.font(y?.yazi ?? "i", CGFloat(y?.boy ?? 19), agirlik: s.sira == 26 ? 600 : 400, stil: .body))
                    .lineSpacing(DonemYazi.satirArasi(y?.yazi ?? "i", CGFloat(y?.boy ?? 19), CGFloat(y?.boy ?? 19) * 1.05))
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.7)
                    .foregroundStyle(Color(RGBA(css: "#fff6dc") ?? RGBA(1, 0.96, 0.86)))
                    .shadow(color: .black, radius: 1.5, y: 1)
                    .padding(.horizontal, 2)
                    .padding(.bottom, Self.imzaAltta(s.sira))
            }
            .overlay(alignment: .topTrailing) { if parca { DonemParcaIsareti(kucuk: false) } }
            .shadow(color: Color(RGBA(css: "#20100825") ?? RGBA(0, 0, 0, 0.15)), radius: 5.5, y: 5)
        DonemSanatciDugmesi(o: o, k: k, sec: sec) { icerik }
    }

    /// `.wings .signed{bottom}`: Venedik, Rokoko, Sembolizm 19; Flaman Barok 24; öbürleri 9
    static func imzaAltta(_ sira: Int) -> CGFloat { [7: 19, 15: 19, 24: 19, 11: 24][sira] ?? 9 }
}

/// `.cast a`: küçük yüz ve ad
struct DonemListeSatiri: View {
    let o: DonemOrtami
    let k: DonemSanatcisi
    let tek: Bool
    let sec: (String) -> Void

    var body: some View {
        let g = o.sayfa.gorunus
        let boy = CGFloat(g.yuz?.boy ?? 47)
        let parca = o.portreler[k.id]?.eser == true
        // `.cast .piece{border-radius:4px}` (dönemin kendi biçimi yoksa)
        var bicim = g.yuz?.bicim ?? "elips"
        if parca && bicim == "elips" && o.sayfa.sira != 17 { bicim = "yuvarlak:4" }
        let sekil = DonemKenarSekli(bicim: bicim)
        return DonemSanatciDugmesi(o: o, k: k, sec: sec) {
            HStack(spacing: 10) {
                DonemYuzu(o: o, k: k, harf: boy * 0.4)
                    .frame(width: boy, height: boy)
                    .clipShape(sekil)
                    .donemKenari(g.yuz?.kenar, bicim)
                    .overlay {
                        DonemKenarCizgisi(kalinlik: 1, renk: Color(o.renk.altin, 0.68), bicim: bicim, disari: 2)
                    }
                    .overlay(alignment: .topTrailing) { if parca { DonemParcaIsareti(kucuk: true) } }
                    .padding(.leading, 2)
                    .padding(3)
                Text(k.ad)
                    .font(DonemYazi.font("e", 17.5))
                    .lineSpacing(DonemYazi.satirArasi("e", 17.5, 17.5 * 1.06))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(o.murekkep)
                if !tek { Spacer(minLength: 0) }
            }
            .padding(.vertical, 7)
            .frame(minHeight: 65)
        }
    }
}

/// `.piece:before`: portre yerine eseri olduğunu gösteren ◇
struct DonemParcaIsareti: View {
    let kucuk: Bool

    var body: some View {
        Text("◇")
            .font(DonemYazi.font("e", kucuk ? 11 : 14, stil: nil))
            .foregroundStyle(Color(RGBA(css: "#ffedb8") ?? RGBA(1, 0.93, 0.72)))
            .frame(width: kucuk ? 12 : 17, height: kucuk ? 12 : 17)
            .background(Circle().fill(Color(RGBA(css: "#21160899") ?? RGBA(0, 0, 0, 0.6))))
            .padding(kucuk ? 0 : 4)
            .accessibilityHidden(true)
    }
}

/// Sanatçı sayfası varsa düğme, yoksa yalnız görünüm; VoiceOver'da tam ad
struct DonemSanatciDugmesi<Icerik: View>: View {
    let o: DonemOrtami
    let k: DonemSanatcisi
    let sec: (String) -> Void
    @ViewBuilder let icerik: () -> Icerik

    var body: some View {
        let portre = o.portreler[k.id]?.eser == true ? "portre yerine eseri" : nil
        if o.sanatciVar(k.id) {
            Button { sec(k.id) } label: { icerik().contentShape(Rectangle()) }
                .buttonStyle(DonemBasmaStili())
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(k.ad)
                .accessibilityValue(portre ?? "")
                .accessibilityHint("Sanatçının sayfasını açar")
                .accessibilityAddTraits(.isButton)
        } else {
            icerik()
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(k.ad)
                .accessibilityValue(portre ?? "")
        }
    }
}

/// `.salon button:active{opacity:.7}`
struct DonemBasmaStili: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.7 : 1)
    }
}
