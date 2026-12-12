// Kaynak: sanat-atlasi js/ekranlar/gozat.js (sanatciSayfasi, tumEserler, basyapitBaglariniDoldur, karsilastirSecici,
// karsilastirmaSutunu, karsilastirSayfasi), js/ekranlar/bugun.js (seritUst, eserSeridi, notBolumleri, donemCizelgesi),
// css/app.css (.sanatci-ust, .isim-blok, .serit-ust, .tumunu-goster, .eserler, .eser, .tumu, .izgara, .bolum,
// .basyapit-bag, .karsilastir-sec, .kars*) @ a866b86
// Ölçüler canlı sitenin hesaplanmış stillerinden (393 pt, Gece).
import NoraCekirdek
import SwiftUI

/// `sanatciSayfasi(id)`: üstte akım etiketi, isim bloğu, eser şeridi (236 px, kırpmasız; sonunda "Tümü (n)"), notlar,
/// "Nasıl tanırım?" ve kırpımlar, yakın okumalar, dönem, Karşılaştır
struct SanatciSayfasi: View {
    let s: Sanatci
    let galeri: GaleriKatalogu
    let il: Ilerleme
    let eylem: GaleriEylemleri
    /// Tanıma kırpımları (GaleriSekmesi.kirpim): kırpım ve eser listesi → görünüm
    let kirpim: (TanimaKirpimi, [Eser]) -> AnyView
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketi
    /// Z5a: sayfaya özel ışık (nil: uygulamanın teması)
    @State private var isik: TemaAdi?

    var body: some View {
        SanatciAkisi(s: s, galeri: galeri, il: il, eylem: eylem, kirpim: kirpim) {
            let simdiki = isik ?? tema.ayar.tema
            let yeni: TemaAdi = simdiki == .gece ? .gunduz : .gece
            Titresim.secim()
            if HareketAzaltildi.mi(sistemHareketi, tema) { isik = yeni } else {
                withAnimation(.easeInOut(duration: SanatciIsigi.sure)) { isik = yeni }
            }
        }
        .modifier(SanatciIsigi(isik: isik))
    }
}

/// Sayfanın akışı (Z5a): tam ekran portre → biyografi → hikâye → eserler → notlar ve öbür bölümler. Üst sekme yok.
private struct SanatciAkisi: View {
    let s: Sanatci
    let galeri: GaleriKatalogu
    let il: Ilerleme
    let eylem: GaleriEylemleri
    let kirpim: (TanimaKirpimi, [Eser]) -> AnyView
    let isikDegistir: () -> Void
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketi
    @State private var karsilastirAcik = false
    @State private var hikayeDeposu = HikayeDeposu.shared

    private var resim: GaleriResim { GaleriResim(galeri: galeri, il: il) }

    /// "1853–1890 · Kursta Konu 36" ve seviye satırı (eski künyeden; ders bilgisi korunur)
    private var dersSatirlari: [String] {
        let k = galeri.katalog
        let acik = s.konu.map(il.islenenKume.contains) == true || il.acikSanatcilar(k.sanatcilar).contains { $0.id == s.id }
        let ilk = "\(s.yillar) · " + (s.kaynak == "ek" ? "Kurs dışı" : "Kursta Konu \(s.konu ?? 0)")
        let ikinci = acik ? "\(s.akim) dönemi: \(Seviye.durum(Seviye.kayit(il.seviyeler, s.akim)))"
                          : "Bu sanatçı Konu \(s.konu ?? 0) işlenince pekiştirmeye girer."
        return [ilk, ikinci]
    }

    /// Madde 2: dokununca 85 ms sonra 1,13 sn'de biyografinin başına; elle kaydırma animasyonu keser (SwiftUI kaydırma
    /// animasyonu parmak değince durur)
    private func hayataIn(_ p: ScrollViewProxy) {
        Titresim.secim()
        if HareketAzaltildi.mi(sistemHareketi, tema) { p.scrollTo("biyografi", anchor: .top); return }
        Task {
            try? await Task.sleep(for: .milliseconds(85))
            withAnimation(.timingCurve(0.23, 0.7, 0.22, 1, duration: 1.13)) { p.scrollTo("biyografi", anchor: .top) }
        }
    }

    var body: some View {
        let r = tema.renkler
        let eserler = galeri.eserler[s.id] ?? []
        let k = galeri.katalog
        let enBilinen = Temsil.bilinirlikSirasi(eserler).first { !$0.gorseller.isEmpty }
        GeometryReader { geo in
        ScrollViewReader { kaydir in
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SanatciKapagi(s: s, galeri: galeri, yukseklik: geo.size.height + geo.safeAreaInsets.top,
                              ustBosluk: geo.safeAreaInsets.top,
                              yedekGorsel: enBilinen.flatMap { resim.url($0, 1280) },
                              geri: eylem.geri, isikDegistir: isikDegistir, hayati: { hayataIn(kaydir) })
                    .padding(.horizontal, -BenOlcu.yan)
                SanatciBiyografisi(s: s, biyografi: galeri.biyografiler[s.id], dersSatirlari: dersSatirlari) {
                    eylem.git(.akim(s.akim))
                }
                .padding(.top, 18)
                .id("biyografi")
                // Madde 3–4: biyografiden hemen sonra hikâye; geçtiği tema bölümleri ("Temalarda") altında
                HikayeKitapKarti(sanatci: s.id).padding(.top, 22)
                if !hikayeDeposu.sanatcininBolumleri(s.id).isEmpty {
                    SanatciDiziBolumleri(sanatci: s.id, renk: .tema(r)).padding(.top, 22)
                }
                if eserler.isEmpty {
                    Text("Bu sanatçı için doğrulanmış görsel bulunamadı.").font(Yazi.sans(13, stil: .footnote))
                        .foregroundStyle(Color(r.murekkep2)).padding(.top, 22)
                } else {
                    // `seritUst`: "Eserleri · n" ve "Tümünü göster ›"
                    HStack {
                        Etiket("Eserleri · \(eserler.count)")
                        Spacer()
                        Button { eylem.git(.eserler(s.id)) } label: {
                            HStack(spacing: 4) {
                                Text("Tümünü göster").font(Yazi.sans(14, agirlik: 500, stil: .subheadline))
                                GaleriIkon(simge: .ileri, boyut: 15, kalinlik: 1.7)
                            }
                            .foregroundStyle(Color(r.murekkep))
                            .frame(height: 44).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 22)
                    .birKezBelir(0.367, dy: 19, sure: 0.44)
                    EserSeridi(eserler: eserler, resim: resim, ac: { eylem.ac(eserler, $0) }) {
                        Button { eylem.git(.eserler(s.id)) } label: {
                            Text("Tümü (\(eserler.count))").font(Yazi.sans(15, agirlik: 600, stil: .subheadline))
                                .foregroundStyle(Color(r.vurguAcik))
                                .frame(width: 120, height: 236)
                                .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(Color(r.yuzey)))
                                .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(Color(r.kenar), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 8)
                    .birKezBelir(0.367, dy: 19, sure: 0.44)
                }
                // `notBolumleri(s)`
                if let not = s.kursNotu ?? s.anlatim {
                    GaleriBolum(etiket: "Notlarımdan", vurgu: true) { OkumaMetni(metin: SiteYazisi.notTemizle(not), italik: true) }
                }
                let tanima = GoruntuleyiciKurallari.taninmaMetni(s, tanimaNotlari: galeri.tanimaNotlari)
                if !tanima.isEmpty {
                    GaleriBolum(etiket: "Nasıl tanırım?") {
                        OkumaMetni(metin: tanima)
                        let kirpimlar = galeri.sanatciKirpimlari[s.id] ?? []
                        if !kirpimlar.isEmpty {
                            ScrollView(.horizontal) {
                                HStack(alignment: .top, spacing: 12) {
                                    ForEach(Array(kirpimlar.enumerated()), id: \.offset) { _, x in
                                        kirpim(x, eserler).frame(width: 168)
                                    }
                                }
                                .padding(.horizontal, BenOlcu.yan)
                            }
                            .scrollIndicators(.hidden)
                            .padding(.horizontal, -BenOlcu.yan)
                            .padding(.top, 14)
                        }
                    }
                }
                // `basyapitBaglariniDoldur`: "Yakın okuma"
                let okumalar = BasyapitKurallari.sanatcinin(galeri.basyapitlar, s.id)
                if !okumalar.isEmpty {
                    GaleriBolum(etiket: "Yakın okuma") {
                        VStack(spacing: 0) {
                            ForEach(okumalar) { b in
                                GaleriSatir(ad: b.baslik, alt: b.ozet, kareVar: false) {
                                    eylem.git(.okuma(b.anahtar))
                                }
                            }
                        }
                    }
                }
                GaleriBolum(etiket: "Dönemi") {
                    DonemCizelgesi(akimlar: k.akimlar, ad: s.akim) { eylem.git(.akim($0)) }
                }
                karsilastirSecici
                // `onemli_eserler`: "Önemli eserler" (tr ya da başlık, yıl)
                let onemli = (s.ham["onemli_eserler"]?.dizi ?? []).compactMap { e -> (String, String)? in
                    guard let ad = e["tr"]?.metin ?? e["baslik"]?.metin else { return nil }
                    return (ad, e["yil"]?.metin ?? e["yil"]?.tamSayi.map(String.init) ?? "")
                }
                if !onemli.isEmpty {
                    GaleriBolum(etiket: "Önemli eserler") {
                        VStack(alignment: .leading, spacing: 4) {
                            ForEach(Array(onemli.enumerated()), id: \.offset) { _, e in
                                (Text("• " + e.0) + Text(e.1.isEmpty ? "" : " (\(e.1))").foregroundColor(Color(r.murekkep2)))
                                    .font(Yazi.okuma(19)).foregroundStyle(Color(r.murekkep))
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, BenOlcu.yan)
            .padding(.bottom, 32)
        }
        .scrollIndicators(.hidden)
        .ignoresSafeArea(edges: .top)
        }
        }
        .task { await hikayeDeposu.yukle() }
        .background(SayfaZemini(donem: nil, ustHale: true, tablo: enBilinen.flatMap { resim.url($0, 400) }))
    }

    /// `karsilastirSecici(s)`: "Karşılaştır" düğmesi (`details`); açılınca aynı / komşu akımdan en çok 8 sanatçı
    @ViewBuilder private var karsilastirSecici: some View {
        let k = galeri.katalog
        let benzer = Array(GoruntuleyiciKurallari.benzerSanatcilar(s, sanatcilar: k.sanatcilar, akimlar: k.akimlar).prefix(8))
        let acikIdler = Set(il.acikSanatcilar(k.sanatcilar).map(\.id))
        if !benzer.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Button {
                    withAnimation(.easeOut(duration: 0.25)) { karsilastirAcik.toggle() }
                } label: {
                    HStack(spacing: 8) {
                        GaleriIkon(simge: .karsilastir, boyut: 18, kalinlik: 1.6)
                        Text("Karşılaştır")
                    }
                }
                .buttonStyle(HapDugme())
                .fixedSize()
                if karsilastirAcik {
                    Text("Benzer bir sanatçıyla yan yana gör:").font(Yazi.sans(13, stil: .footnote))
                        .foregroundStyle(Color(tema.renkler.murekkep2))
                    GaleriListe(ogeler: benzer) { x in
                        GaleriSatir(ad: x.ad, alt: "\(x.yillar) · \(x.akim)",
                                    rozet: acikIdler.contains(x.id) ? nil : "Henüz kursta yok", kareVar: false) {
                            eylem.git(.sanatciKarsilastir(s.id, x.id))
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 26)
            .overlay(alignment: .top) { Ayrac() }
            .padding(.top, 16)
        }
    }
}

/// `eserSeridi`: yatay kayan eserler; 236 px yükseklik, oranına göre genişlik (en çok ekran − 48), kırpma yok
struct EserSeridi<Son: View>: View {
    let eserler: [Eser]
    let resim: GaleriResim
    let ac: (Int) -> Void
    @ViewBuilder var son: Son

    var body: some View {
        ScrollView(.horizontal) {
            LazyHStack(alignment: .top, spacing: 14) {
                ForEach(Array(eserler.enumerated()), id: \.offset) { i, e in
                    let oran = resim.oran(e) ?? 0.75
                    let w = min(345, max(90, 236 * CGFloat(oran)))
                    EserKarti(eser: e, url: resim.url(e, 400), yedek: resim.yedek(e), oran: oran, yukseklik: 236,
                              genislik: w) { ac(i) }
                }
                son
            }
            .padding(.horizontal, BenOlcu.yan)
            .padding(.top, 4).padding(.bottom, 8)
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned)
        .scrollIndicators(.hidden)
        .padding(.horizontal, -BenOlcu.yan)
    }
}

// MARK: Tüm eserler

/// `tumEserler(id)`: üstte "Tüm eserler · n" ve sanatçının bilinen adı; iki sütunlu, kırpmasız duvar
struct TumEserler: View {
    let s: Sanatci
    let galeri: GaleriKatalogu
    let il: Ilerleme
    let eylem: GaleriEylemleri

    var body: some View {
        let eserler = galeri.eserler[s.id] ?? []
        let resim = GaleriResim(galeri: galeri, il: il)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                GaleriSayfaUst(etiket: "Tüm eserler · \(eserler.count)", baslik: resim.bilinenAd(s.id), geri: eylem.geri)
                if eserler.isEmpty {
                    Text("Bu sanatçı için doğrulanmış görsel bulunamadı.").font(Yazi.sans(13, stil: .footnote))
                } else {
                    IkiSutunDuvar(eserler: eserler, resim: resim, acilis: true) { eylem.ac(eserler, $0) }.padding(.top, 8)
                }
            }
            .padding(.horizontal, BenOlcu.yan).padding(.top, 12).padding(.bottom, 32)
        }
        .scrollIndicators(.hidden)
        .background(SayfaZemini(donem: nil, ustHale: true))
    }
}

/// `.izgara`: iki sütun (12 aralık), resim sütun genişliğinde, kırpmasız; her eser kısa olan sütuna (18 px alt boşluk)
struct IkiSutunDuvar: View {
    let eserler: [Eser]
    let resim: GaleriResim
    /// Animasyonlar (Atlas-Galeri 3): ekrandaki kartlar yukarıdan sırayla 65 ms arayla açılır (en çok 8 sıra, 480 ms);
    /// aşağıdakiler kaydırınca hazır durur
    var acilis = false
    let ac: (Int) -> Void

    var body: some View {
        GeometryReader { g in
            let w = (g.size.width - 12) / 2
            let sira = acilis ? gorunenSira(w) : [:]
            HStack(alignment: .top, spacing: 12) {
                ForEach(0..<2, id: \.self) { sutun in
                    VStack(alignment: .leading, spacing: 18) {
                        ForEach(dagit(w)[sutun], id: \.self) { i in
                            let e = eserler[i]
                            let oran = resim.oran(e) ?? 0.75
                            EserKarti(eser: e, url: resim.url(e, 400), yedek: resim.yedek(e), oran: oran,
                                      yukseklik: w / CGFloat(oran), genislik: w) { ac(i) }
                                .birKezAcil(AcilanKirpim(alt: 0.58, kose: 6), dy: 22, sure: 0.48,
                                            gecikme: Double(min(8, sira[i] ?? 0)) * 0.065, etkin: sira[i] != nil)
                        }
                    }
                    .frame(width: w, alignment: .topLeading)
                }
            }
        }
        .frame(height: yukseklik)
    }

    /// Kartın tahmini yüksekliği: resim + ad (iki satır) + tarih
    private func boy(_ i: Int, _ w: CGFloat) -> CGFloat {
        w / CGFloat(resim.oran(eserler[i]) ?? 0.75) + 12 + 41.5 + 21.5
    }

    /// Ekranın ilk boyunda görünen kartların yukarıdan sırası (üstte ~120 pt başlık)
    private func gorunenSira(_ w: CGFloat) -> [Int: Int] {
        var ustler: [(Int, CGFloat)] = [], h: [CGFloat] = [0, 0]
        for i in eserler.indices {
            let s = h[0] <= h[1] ? 0 : 1
            ustler.append((i, h[s]))
            h[s] += boy(i, w) + 18
        }
        let sinir = UIScreen.main.bounds.height - 120
        return Dictionary(uniqueKeysWithValues: ustler.filter { $0.1 < sinir }.sorted { $0.1 < $1.1 }.enumerated().map { ($1.0, $0) })
    }

    private func dagit(_ w: CGFloat) -> [[Int]] {
        var l: [[Int]] = [[], []], h: [CGFloat] = [0, 0]
        for i in eserler.indices {
            let s = h[0] <= h[1] ? 0 : 1
            l[s].append(i)
            h[s] += boy(i, w) + 18
        }
        return l
    }

    private var yukseklik: CGFloat {
        let w = (UIScreen.main.bounds.width - 2 * BenOlcu.yan - 12) / 2
        var h: [CGFloat] = [0, 0]
        for i in eserler.indices { let s = h[0] <= h[1] ? 0 : 1; h[s] += boy(i, w) + 18 }
        return max(h[0], h[1])
    }
}

// MARK: Sanatçı karşılaştırma

/// `karsilastirSayfasi(a, b)`: "Yan yana / Karşılaştır". Nora-Inceleme 08 (sitede yok): önce iki ad, hemen altında iki
/// eser yan yana; sonra iki kısa "Nasıl tanırım?" cümlesi (ilk cümle, "Tam metni oku" ile tamamı), sonra kalan eserler.
/// Büyük yazıda iki sanatçı alt alta, her blokta ad tekrarlanır.
struct SanatciKarsilastir: View {
    let a: String
    let b: String
    let galeri: GaleriKatalogu
    let il: Ilerleme
    let eylem: GaleriEylemleri
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.dynamicTypeSize) private var yaziBoyu
    @State private var tamMetin = false

    var body: some View {
        let k = galeri.katalog
        let ikisi = [k.harita[a], k.harita[b]].compactMap { $0 }
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                GaleriSayfaUst(etiket: "Yan yana", baslik: "Karşılaştır", geri: eylem.geri)
                if yaziBoyu >= .xLarge || ikisi.count < 2 {
                    VStack(alignment: .leading, spacing: 32) {
                        ForEach(ikisi, id: \.id) { s in
                            VStack(alignment: .leading, spacing: 12) {
                                baslik(s)
                                tanima(s, tam: true)
                                eserListesi(s, Array(eserler(s)))
                            }
                        }
                    }
                    .padding(.top, 18)
                } else {
                    let sa = ikisi[0]
                    let sb = ikisi[1]
                    VStack(alignment: .leading, spacing: 14) {
                        satir { baslik(sa) } _: { baslik(sb) }
                        satir { eserListesi(sa, Array(eserler(sa).prefix(1))) } _: { eserListesi(sb, Array(eserler(sb).prefix(1))) }
                        satir { tanima(sa, tam: tamMetin) } _: { tanima(sb, tam: tamMetin) }
                        if tamMetinVar(sa) || tamMetinVar(sb) {
                            Button {
                                withAnimation(tema.ayar.hareketAzaltilmis ? nil : .easeOut(duration: 0.25)) { tamMetin.toggle() }
                            } label: {
                                HStack(spacing: 4) {
                                    Text(tamMetin ? "Kısalt" : "Tam metni oku")
                                    Image(systemName: tamMetin ? "chevron.up" : "chevron.down").font(.system(size: 11, weight: .semibold))
                                }
                                .font(Yazi.sans(14, agirlik: 500)).foregroundStyle(Color(tema.renkler.vurgu))
                                .frame(minHeight: 44).contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                        satir { eserListesi(sa, Array(eserler(sa).dropFirst())) } _: { eserListesi(sb, Array(eserler(sb).dropFirst())) }
                    }
                    .padding(.top, 18)
                }
            }
            .padding(.horizontal, BenOlcu.yan).padding(.top, 12).padding(.bottom, 32)
        }
        .scrollIndicators(.hidden)
        .background(SayfaZemini(donem: nil, ustHale: true))
        .sekmeCubuguGizli(true, sekme: .galeri)   // sitede karşılaştırma sekmesiz sayfa
    }

    private func satir<A: View, B: View>(@ViewBuilder _ sol: () -> A, @ViewBuilder _ sag: () -> B) -> some View {
        HStack(alignment: .top, spacing: 16) {
            sol().frame(maxWidth: .infinity, alignment: .topLeading)
            sag().frame(maxWidth: .infinity, alignment: .topLeading)
        }
    }

    private func eserler(_ s: Sanatci) -> ArraySlice<Eser> {
        Temsil.bilinirlikSirasi(galeri.eserler[s.id] ?? []).filter { !$0.gorseller.isEmpty }.prefix(4)
    }

    private func tanimaMetni(_ s: Sanatci) -> String {
        GoruntuleyiciKurallari.taninmaMetni(s, tanimaNotlari: galeri.tanimaNotlari)
    }

    private func tamMetinVar(_ s: Sanatci) -> Bool {
        let m = tanimaMetni(s)
        return !m.isEmpty && !CevapYazilari.ilkIpucu(m).kalan.isEmpty
    }

    /// Ad (30 px Bodoni, tam ad italik), yıllar, akım, kilitliyse rozet
    private func baslik(_ s: Sanatci) -> some View {
        let r = tema.renkler
        let k = galeri.katalog
        let p = k.adParcalari(s)
        let kilitli = !il.acikSanatcilar(k.sanatcilar).contains { $0.id == s.id }
        return VStack(alignment: .leading, spacing: 10) {
            Button { eylem.git(.sanatci(s.id)) } label: {
                VStack(alignment: .leading, spacing: 0) {
                    if !p.ilk.isEmpty { Text(p.ilk).font(Yazi.okuma(15, italik: true)).foregroundStyle(Color(r.murekkep2)) }
                    Text(p.son).font(Yazi.serif(30, stil: .title1)).cssSatir(.serif, 30, 30.6).foregroundStyle(Color(r.murekkep))
                        .lineLimit(2).minimumScaleFactor(0.6)
                    if let tam = p.tam { Text(tam).font(Yazi.okuma(15, italik: true)).cssSatir(.okuma, 15, 18).foregroundStyle(Color(r.murekkep2)) }
                }
                .multilineTextAlignment(.leading)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(s.ad) — sanatçı sayfası")
            VStack(alignment: .leading, spacing: 0) {
                Text(s.yillar)
                HStack(spacing: 6) {
                    AkimNoktasi(renk: k.akimlar.first { $0.ad == s.akim }?.renk ?? "")
                    Text(s.akim)
                }
            }
            .font(Yazi.sans(12.5, stil: .footnote)).cssSatir(.sans, 12.5, 18.125)
            .foregroundStyle(Color(r.murekkep2))
            if kilitli { Rozet(metin: "Henüz kursta yok") }
        }
    }

    /// "Nasıl tanırım?": kısa hâlde ilk cümle
    @ViewBuilder private func tanima(_ s: Sanatci, tam: Bool) -> some View {
        let r = tema.renkler
        let m = tanimaMetni(s)
        if m.isEmpty {
            Text("Bu sanatçı için “Nasıl tanırım?” notu henüz yok.").font(Yazi.sans(13, stil: .footnote))
                .foregroundStyle(Color(r.murekkep2))
        } else {
            VStack(alignment: .leading, spacing: 6) {
                Etiket("Nasıl tanırım?")
                Text(tam ? m : CevapYazilari.ilkIpucu(m).ilk).font(Yazi.okuma(15, stil: .subheadline)).cssSatir(.okuma, 15, 21.75)
                    .foregroundStyle(Color(r.murekkep)).fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(s.ad), nasıl tanırım: \(tam ? m : CevapYazilari.ilkIpucu(m).ilk)")
        }
    }

    private func eserListesi(_ s: Sanatci, _ liste: [Eser]) -> some View {
        let resim = GaleriResim(galeri: galeri, il: il)
        let hepsi = Array(eserler(s))
        let bas = hepsi.count - liste.count
        return VStack(alignment: .leading, spacing: 14) {
            ForEach(Array(liste.enumerated()), id: \.offset) { j, e in
                GeometryReader { g in
                    EserKarti(eser: e, url: resim.url(e, 400), yedek: resim.yedek(e), oran: resim.oran(e),
                              yukseklik: g.size.width / CGFloat(resim.oran(e) ?? 0.75), genislik: g.size.width) {
                        eylem.ac(hepsi, max(0, bas) + j)
                    }
                }
                .frame(height: 164.5 / CGFloat(resim.oran(e) ?? 0.75) + 12 + 41.5 + 21.5)
            }
        }
    }
}
