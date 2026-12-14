// Kaynak: Atlas-Ders-Eser-Claude paketi, 01-Ders (BASLA.txt "Tasarım ve hareket" 2. madde, "Birleştirme kuralı";
// Ders.js `question`, `arch`, `answer`, `advance`; Ders.css `.quiz`, `#bottom`, `.ask`, `.answers`, `.arch`, `.seal`,
// `.winner`, `.incorrect`, `.result`, `.bio`, `.leaving`, `@keyframes canvasIn/canvasOut/engrave/portrait/foil/stamp/no/
// retire/rule/twinkle/arrowIn`; Kemerler.jpg, Soru-Cevap.mp4). Sitede yok; Z9b. Kurallar `DersTasarimi`'nde.
//
// Bölüm turunun soru ve cevap ekranı: krem zemin, taç yapraklı süsün önünde kırpılmamış tablo, ince altın çizgi ve ✧,
// "Bu eser kimin?" · "Bilmiyorum", altın kemerler içinde yan yana dört portre. Seçim bir kez işlenir: yanlış seçilen
// işaretlenir, doğru kemer kazanır, ötekiler söner; doğru portre künyenin yanına taşınır, altında ipucu ve "Sonraki soru".
// Soru üretimi, puanlama ve kayıt modelde (`PekistirmeModeli`, `BolumOyunu`); burada yalnız görünüş ve hareket.
// Tabloya dokununca ortak eser detayı açılır; yanıttan önce gizli kipte (sanatçı, başlık, açıklama, ses, öbür eserler yok).
import NoraCekirdek
import SwiftUI

/// Sanatçı portreleri (`kunye.json` → `portre`): bir kez indirilir; portresi olmayan sanatçıda kemerde baş harf
@MainActor @Observable
final class DersPortreleri {
    static let shared = DersPortreleri()
    private(set) var kunye: JSONDeger?
    private var yukleniyor = false

    func yukle() async {
        guard kunye == nil, !yukleniyor else { return }
        yukleniyor = true
        defer { yukleniyor = false }
        guard let v = await SiteVerisi().veri("kunye.json"), let j = try? JSONDeger.coz(v) else { return }
        kunye = j["kunye"]
    }

    func adres(_ id: String) -> URL? {
        kunye?[id]?["portre"]?.doluMetin != nil ? SiteVerisi.site.appendingPathComponent("gorseller/portre/\(id).jpg") : nil
    }
}

struct DersSorusu: View {
    let model: PekistirmeModeli
    let tur: TurKaydi
    let k: TurKarti
    let kapat: () -> Void
    let disAdreseGit: (String) -> Void
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketi
    @Namespace private var portreAlani
    @State private var portreler = DersPortreleri.shared
    /// 0 soru, 1 işaretler, 2 ötekiler söndü, 3 sonuç
    @State private var asama = 0
    @State private var dogruMuhur = false
    @State private var kilit = false
    @State private var secilen: String?
    @State private var acildi = false
    @State private var ayriliyor = false
    @State private var cizimBas: Date?
    @State private var detay: DersEserAcilisi?
    @State private var tabloYeri: CGRect = .zero
    @State private var ayrintiAcik = false

    private var sakin: Bool { HareketAzaltildi.mi(sistemHareketi, tema) }
    private var sanatci: Sanatci? { model.sanatci(k.resim.id) }
    private var cevaplandi: Bool { k.sonuc != nil }
    private var toplam: Int { tur.oturum.kuyruk.count }
    private var sira: Int { min(tur.gorunenKonum + 1, max(1, toplam)) }
    private var liste: [String] { k.ikinci ? (k.akimlar ?? []) : k.secenekler }
    private var dogruDeger: String { k.ikinci ? (sanatci?.akim ?? "") : k.dogru }
    private var modelSecimi: String? { k.ikinci ? k.akimCevabi : k.sanatciCevabi }
    private var titresimAcik: Bool { Titresim.acik(model.ilerleme) }

    var body: some View {
        GeometryReader { g in
            let H = g.size.height + g.safeAreaInsets.top + g.safeAreaInsets.bottom
            let kisa = H <= 745
            let p = min(29, max(17, g.size.width * 0.056))
            let tabloH = CGFloat(DersTasarimi.soruTabloYuksekligi(ekran: Double(H),
                                                                  guvenli: Double(g.safeAreaInsets.top + g.safeAreaInsets.bottom)))
            ZStack {
                DersZemini(soru: true)
                ScrollView {
                    VStack(spacing: 0) {
                        ust.padding(.horizontal, p).padding(.top, 9)
                        tablo(g.size.width - 2 * p, tabloH)
                            .padding(.top, 16)
                            .padding(.horizontal, p)
                        alt(g.size.width, kisa: kisa)
                            .padding(.top, 24)
                            .opacity(ayriliyor ? 0 : 1)
                            .offset(y: ayriliyor ? 9 : 0)
                        Spacer(minLength: 0)
                    }
                    .frame(minHeight: g.size.height)
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .foregroundStyle(DersRenk.yazi)
        .environment(\.colorScheme, .light)
        .task { await portreler.yukle() }
        .onAppear(perform: girisi)
        .onChange(of: cevaplandi) { _, simdi in if simdi { cevabiOyna() } }
        .dersEserDetayi($detay, model: model, tema: tema)
    }

    // MARK: Üst

    /// `header`: × · "Soru n / N" ve çizgi · seviye
    private var ust: some View {
        ZStack {
            VStack(spacing: 7) {
                Text("Soru \(sira) / \(toplam)").font(DersYazi.outfit(14)).monospacedDigit()
                DersCizgisi(konum: sira - 1, toplam: toplam, genislik: 124, renk: DersRenk.soruMurekkep)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Soru \(sira) / \(toplam)")
            .accessibilityIdentifier("sayac")
            HStack {
                Button(action: kapat) {
                    DersCarpi().stroke(style: StrokeStyle(lineWidth: 1.55, lineCap: .round))
                        .frame(width: 21, height: 21).frame(width: 44, height: 44).contentShape(Rectangle())
                }
                .buttonStyle(DersBasma())
                .padding(.leading, -10)
                .accessibilityLabel("Turdan çık")
                Spacer()
                if let sv = k.seviye {
                    DersEtiketi(yazi: Seviye.bul(sv).ad, renk: DersRenk.soruMurekkep, boyut: 10)
                        .accessibilityLabel("Seviye: \(Seviye.bul(sv).ad)")
                }
            }
        }
        .foregroundStyle(DersRenk.soruMurekkep)
        .frame(height: 48)
    }

    // MARK: Tablo

    private func tablo(_ w: CGFloat, _ h: CGFloat) -> some View {
        let e = k.resim.eser
        return ZStack {
            DersSusu(soru: true, sakin: sakin)
                .frame(width: w * 1.54)
                .frame(width: w, height: h)
            Button { ac() } label: {
                DersTablosu(url: model.gorsel(e, 900), yedek: yedek(e), kutu: CGSize(width: w, height: h)) {
                    if !cevaplandi { Task { await model.baskaEser() } }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(DersBasma())
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { tabloYeri = $0 }
            // `@keyframes canvasIn`: yukarıdan açılarak belirir; `.leaving`: sağdan kapanarak sola çekilir
            .mask(alignment: .top) {
                Rectangle().frame(height: acildi || sakin ? h * 1.2 : h * 0.01).offset(y: -0.1 * h)
            }
            .mask(alignment: .leading) {
                Rectangle().frame(width: ayriliyor ? w * 0.03 : w * 1.2)
            }
            .opacity(acildi && !ayriliyor ? 1 : 0)
            .offset(x: ayriliyor ? -24 : 0, y: acildi ? 0 : 12)
            .accessibilityLabel(cevaplandi ? CevapYazilari.eserAdi(e) + ", eser detayını aç" : "Sorulan eser. Büyüt")
            .accessibilityIdentifier("soru-resim")
        }
        .frame(width: w, height: h)
    }

    // MARK: Alt (`#bottom`)

    private func alt(_ W: CGFloat, kisa: Bool) -> some View {
        VStack(spacing: 0) {
            ayrac.padding(.horizontal, W * 0.05)
            if asama < 3 {
                soruSatiri(kisa)
                    .opacity(asama >= 2 ? 0 : 1)
                    .offset(y: asama >= 2 ? 9 : 0)
                sikler(W, kisa: kisa)
            } else {
                sonuc(W, kisa: kisa)
            }
        }
        .padding(.horizontal, W * 0.026)
        .padding(.bottom, 15)
        .background(alignment: .top) {
            EllipticalGradient(colors: [DersRenk.c("#fffaf096"), .clear], center: UnitPoint(x: 0.5, y: 0.22),
                               startRadiusFraction: 0, endRadiusFraction: 0.76)
                .allowsHitTesting(false)
        }
    }

    /// `#bottom:before/after`: iki yana solan ince altın çizgi, ortada ✧ (çizgi ortadan açılır, ✧ dönerek gelir)
    private var ayrac: some View {
        ZStack {
            LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: DersRenk.c("#ac8254"), location: 0.45),
                                   .init(color: .clear, location: 0.5), .init(color: DersRenk.c("#ac8254"), location: 0.55),
                                   .init(color: .clear, location: 1)], startPoint: .leading, endPoint: .trailing)
                .frame(height: 1)
                .scaleEffect(x: acildi || sakin ? 1 : 0, anchor: .leading)
                .animation(sakin ? nil : .ders(0.65, gecikme: 0.12), value: acildi)
            Text("✧").font(DersYazi.outfit(17)).foregroundStyle(DersRenk.c("#98682e"))
                .scaleEffect(acildi || sakin ? 1 : 0.1)
                .rotationEffect(.degrees(acildi || sakin ? 0 : -110))
                .opacity(acildi ? 1 : 0)
                .animation(sakin ? nil : .ders(0.78, gecikme: 0.26), value: acildi)
        }
        .accessibilityHidden(true)
    }

    /// `.ask`: "Bu eser kimin?" (karışık kartın ikincisinde "Hangi akım?") · "Bilmiyorum"
    private func soruSatiri(_ kisa: Bool) -> some View {
        HStack(alignment: .center) {
            Text(k.ikinci ? "Hangi akım?" : "Bu eser kimin?")
                .font(DersYazi.news(kisa ? 23 : 27, stil: .title2))
                .lineLimit(1).minimumScaleFactor(0.8)
                .accessibilityAddTraits(.isHeader)
            if k.akimlar != nil {
                Text("\(k.ikinci ? 2 : 1) / 2").font(DersYazi.outfit(12)).foregroundStyle(DersRenk.ikinci)
            }
            Spacer(minLength: 8)
            Button { sec(nil) } label: {
                Text("Bilmiyorum").font(DersYazi.news(kisa ? 15 : 17, italik: true)).foregroundStyle(DersRenk.ikinci)
                    .frame(minHeight: 44).contentShape(Rectangle())
            }
            .buttonStyle(DersBasma())
            .disabled(kilit || cevaplandi)
            .accessibilityIdentifier("bilmiyorum")
        }
        .padding(.top, kisa ? 8 : 14).padding(.bottom, kisa ? 5 : 10)
        .padding(.horizontal, 12)
        .dersBelirme(acildi)
        .animation(sakin ? nil : .ders(0.5, gecikme: 0.18), value: acildi)
    }

    /// `.answers`: dört sütun; kemer çizilir, portre alttan açılır, yıldız parlar, ad süzülür (her biri 85 ms arayla)
    private func sikler(_ W: CGFloat, kisa: Bool) -> some View {
        TimelineView(.animation(paused: cizimBas == nil)) { ctx in
            let ms = cizimBas.map { ctx.date.timeIntervalSince($0) * 1000 }
            HStack(alignment: .top, spacing: 0) {
                ForEach(Array(liste.enumerated()), id: \.element) { i, deger in
                    sik(i, deger, ms: ms, kisa: kisa)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(k.ikinci ? "akim-secenekleri" : "sanatci-secenekleri")
    }

    private func sik(_ i: Int, _ deger: String, ms: Double?, kisa: Bool) -> some View {
        let d = DersTasarimi.sikDurumu(deger, dogru: dogruDeger, secilen: secilen, cevaplandi: asama >= 1)
        let gecikme = DersTasarimi.portreGecikmesi(i) * 1000
        let portreT = ms.map { KonuAlbumu.bezier(KonuAlbumu.asama($0, gecikme: gecikme + 70, sure: 660), 0.2, 0.78, 0.2, 1) } ?? 1
        let adT = ms.map { KonuAlbumu.asama($0, gecikme: gecikme + 210, sure: 500) } ?? 1
        let secili = secilen == deger && asama == 0
        let kazandi = d == .dogru
        let yanlis = d == .yanlis
        let sonuk = (d == .sonuk) || (asama >= 2 && !kazandi)
        return Button { sec(deger) } label: {
            VStack(spacing: kisa ? 7 : 13) {
                kemer(deger, zaman: ms, gecikme: gecikme, portreT: portreT, parlak: secili || kazandi,
                      muhur: yanlis ? .yanlis : (kazandi && (dogruMuhur || sakin) ? .dogru : nil))
                    .frame(width: kemerGenisligi(kisa))
                    .matchedGeometryEffect(id: kazandi && asama >= 2 ? "kazanan" : "sik-\(i)", in: portreAlani)
                adYazisi(deger, kazandi: kazandi, yanlis: yanlis)
                    .opacity(adT)
                    .offset(y: 10 * (1 - adT))
                    .opacity(asama >= 2 && kazandi ? 0 : 1)
            }
            .offset(y: (secili || (kazandi && asama >= 1)) && !sakin ? -8 : 0)
            .modifier(Sallanma(aktif: yanlis && !sakin))
            .opacity(sonuk ? (asama >= 2 ? 0 : 0.38) : (yanlis ? 0.68 : 1))
            .offset(y: asama >= 2 && !kazandi && !sakin ? 12 : 0)
            .contentShape(Rectangle())
        }
        .buttonStyle(DersSikBasma())
        .disabled(kilit || cevaplandi)
        .animation(sakin ? nil : .easeOut(duration: asama >= 2 ? 0.22 : 0.3), value: asama)
        .animation(sakin ? nil : .spring(response: 0.3, dampingFraction: 0.7), value: dogruMuhur)
        .accessibilityLabel("Şık \(i + 1), \(ad(deger))")
        .accessibilityValue(asama >= 1 ? (kazandi ? "Doğru" : yanlis ? "Yanlış" : "") : "")
        .accessibilityIdentifier("sik-\(i)")
    }

    private func kemerGenisligi(_ kisa: Bool) -> CGFloat {
        let sutun = UIScreen.main.bounds.width * 0.948 / 4
        return kisa ? min(sutun * 0.86, UIScreen.main.bounds.height * 0.106) : sutun * 0.89
    }

    enum Muhur { case dogru, yanlis }

    /// `.arch`: portre (ya da baş harf), altın kemer; yanıtta altta ✓ / × mührü
    private func kemer(_ deger: String, zaman: Double?, gecikme: Double, portreT: Double, parlak: Bool, muhur: Muhur?) -> some View {
        let url = k.ikinci ? nil : portreler.adres(deger)
        return ZStack {
            GeometryReader { g in
                let w = g.size.width, h = g.size.height
                ZStack {
                    if let url {
                        UzakGorsel(url: url, icerik: .fill, odak: [50, 30])
                            .saturation(0.77)
                    } else {
                        // Portresi olmayan sanatçı ya da akım: kâğıt zeminde baş harf
                        DersRenk.c("#efe4d1")
                        Text(String(ad(deger).prefix(1))).font(DersYazi.bodoni(w * 0.42)).foregroundStyle(DersRenk.kemer.opacity(0.75))
                    }
                }
                .frame(width: w * 0.86, height: h * 0.78)
                .clipShape(Kemer())
                .mask(alignment: .bottom) { Rectangle().frame(height: h * 0.78 * portreT) }
                .opacity(portreT)
                .offset(y: 7 * (1 - portreT))
                .position(x: w / 2, y: h * 0.17 + h * 0.39)
            }
            MotifCizimi(svg: DersTasarimi.kemer, renk: parlak ? DersRenk.kemerSecili : DersRenk.kemer, kalinlik: 0.75,
                        zaman: zaman, hareket: MotifHareketi(gecikme: gecikme, adim: 0, sinir: 0, sure: 880))
        }
        .aspectRatio(0.683, contentMode: .fit)
        .shadow(color: parlak ? DersRenk.c("#cf8e36a8") : DersRenk.c("#492d153d"), radius: parlak ? 9 : 4, y: parlak ? 0 : 5)
        .overlay(alignment: .bottom) {
            if let muhur {
                Text(muhur == .dogru ? "✓" : "×")
                    .font(DersYazi.outfit(14, agirlik: 500))
                    .foregroundStyle(.white)
                    .frame(width: 23, height: 23)
                    .background(Circle().fill(muhur == .dogru ? DersRenk.muhurDogru : DersRenk.muhurYanlis))
                    .overlay(Circle().stroke(DersRenk.muhurKenar, lineWidth: 2))
                    .offset(y: 5)
                    .transition(sakin ? .identity : .scale(scale: 0.01).combined(with: .opacity))
                    .accessibilityHidden(true)
            }
        }
    }

    /// Ad: ilk sözcük italik (altın kahve), kalan düz; parantezli ek küçük italik ayrı satırda; uzun adlar 3 satıra iner
    private func adYazisi(_ deger: String, kazandi: Bool, yanlis: Bool) -> some View {
        let a = DersTasarimi.ad(ad(deger))
        let boy = min(20, max(14.5, UIScreen.main.bounds.width * 0.0425))
        let renk: Color = kazandi && asama >= 1 ? DersRenk.dogruSik : yanlis ? DersRenk.yanlisSik : DersRenk.yazi
        return VStack(spacing: 3) {
            if !a.ilk.isEmpty {
                Text(a.ilk).font(DersYazi.news(boy * 0.92, italik: true))
                    .foregroundStyle(kazandi && asama >= 1 ? renk : yanlis ? renk : DersRenk.ikinci)
            }
            Text(a.kalan).font(DersYazi.news(boy)).tracking(-0.36).foregroundStyle(renk)
            if let ek = a.ek {
                Text(ek).font(DersYazi.news(boy * 0.81, italik: true)).foregroundStyle(renk)
            }
        }
        .multilineTextAlignment(.center)
        .lineLimit(3)
        .minimumScaleFactor(0.8)
        .padding(.horizontal, 2)
    }

    // MARK: Sonuç

    /// `.result`: doğru portre künyenin yanına taşınır; etiket, ad, eser; ipucu; "Sonraki soru"
    private func sonuc(_ W: CGFloat, kisa: Bool) -> some View {
        let s = sanatci
        let dogru = k.sonuc == true
        let bilmiyorum = k.bilmiyorum
        let baslik = k.ikinci ? (s?.akim ?? "") : (s.map { ad($0.id) } ?? "")
        let alt = k.ikinci ? (s.map { "\($0.ad) (\(CevapYazilari.yillar($0)))" } ?? "") : k.resim.eser.gorunenAd
        let son = !k.akimBekliyor && tur.oturum.simdiki == nil
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 16) {
                kemer(dogruDeger, zaman: nil, gecikme: 0, portreT: 1, parlak: false, muhur: nil)
                    .frame(width: kisa ? 49 : 64)
                    .matchedGeometryEffect(id: "kazanan", in: portreAlani)
                VStack(alignment: .leading, spacing: 0) {
                    DersEtiketi(yazi: DersTasarimi.sonucEtiketi(dogru: dogru, bilmiyorum: bilmiyorum),
                                renk: dogru ? DersRenk.dogru : bilmiyorum ? DersRenk.ikinci : DersRenk.yanlis)
                        .modifier(Gelis(gecikme: 0.13, sakin: sakin))
                        .accessibilityIdentifier("sonuc")
                    Text(baslik).font(DersYazi.news(kisa ? 22 : 25)).foregroundStyle(DersRenk.yazi)
                        .padding(.top, 8).padding(.bottom, 4)
                        .fixedSize(horizontal: false, vertical: true)
                        .modifier(Gelis(gecikme: 0.19, sakin: sakin))
                    Text(alt).font(DersYazi.news(19, italik: true)).foregroundStyle(DersRenk.ikinci)
                        .fixedSize(horizontal: false, vertical: true)
                        .modifier(Gelis(gecikme: 0.24, sakin: sakin))
                }
                .accessibilityElement(children: .combine)
            }
            let not = notMetni
            if !not.isEmpty {
                Text(not).font(DersYazi.news(kisa ? 16 : 17))
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 16)
                    .modifier(Gelis(gecikme: 0.30, sakin: sakin))
                    .accessibilityIdentifier("ipucu")
            }
            DersDugmesi(yazi: DersTasarimi.sonrakiDugmesi(akimBekliyor: k.akimBekliyor, son: son), kisa: true, genis: true,
                        renk: DersRenk.c("#745037")) { ilerle() }
                .padding(.top, 14)
                .modifier(Gelis(gecikme: 0.36, sakin: sakin))
                .accessibilityIdentifier("sonraki")
            ekler
                .padding(.top, 8)
                .modifier(Gelis(gecikme: 0.42, sakin: sakin))
        }
        .padding(.top, kisa ? 13 : 20)
        .padding(.horizontal, W * 0.04)
    }

    /// Cevap sonrası metin: ipucu (karışık kartın birinci sorusunda akımı ele veren cümleler çıkar; akım sorusunda akım notu)
    private var notMetni: String {
        guard let s = sanatci else { return "" }
        if k.ikinci {
            return CevapYazilari.akimNotu(akim: s.akim, akimlar: model.katalog?.akimlar ?? [], ipucu: model.ipucu(s.id))
        }
        let ipucu = model.ipucu(k.resim.id)
        return k.akimlar != nil ? CevapYazilari.akimiGizle(ipucu, akim: s.akim) : ipucu
    }

    // MARK: Ek işlemler (önceki cevap yaprağından korunanlar)

    /// Sanatçı sayfası, yanlışta karşılaştırma (ve karıştırılan ikili şeridi), "Ayrıntılar" (tekrar kutusu, seviye, kaynak)
    @ViewBuilder private var ekler: some View {
        VStack(alignment: .leading, spacing: 4) {
            karsilastirma
            HStack(spacing: 18) {
                Button { disAdreseGit("#/sanatci/\(SiteYazisi.uriBileseni(k.resim.id))") } label: {
                    Text("Sanatçının sayfası ›").font(DersYazi.news(15, italik: true)).frame(minHeight: 44)
                }
                .buttonStyle(DersBasma())
                if ayrintiVar {
                    Button { withAnimation(sakin ? nil : .easeOut(duration: 0.2)) { ayrintiAcik.toggle() } } label: {
                        HStack(spacing: 4) {
                            Text("Ayrıntılar").font(DersYazi.news(15, italik: true))
                            Image(systemName: "chevron.down").font(.system(size: 11, weight: .light))
                                .rotationEffect(.degrees(ayrintiAcik ? 180 : 0))
                        }
                        .frame(minHeight: 44)
                    }
                    .buttonStyle(DersBasma())
                }
            }
            .foregroundStyle(DersRenk.ikinci)
            if ayrintiAcik { ayrintilar }
        }
    }

    @ViewBuilder private var karsilastirma: some View {
        if !k.ikinci, let c = k.sanatciCevabi, c != k.dogru, let secilenS = model.sanatci(c), let s = sanatci {
            if (k.karisan ?? 0) >= Ogrenme.karisanEsigi {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Bu ikisini \(k.karisan ?? 0). kez karıştırdın. Yan yana bak:")
                        .font(DersYazi.outfit(13, agirlik: 500))
                    HStack(alignment: .top, spacing: 12) {
                        karsiSutun(s, etiket: "Doğrusu")
                        karsiSutun(secilenS, etiket: "Senin cevabın")
                    }
                }
                .padding(.vertical, 8)
                .accessibilityIdentifier("karsi-serit")
            }
            Button { disAdreseGit(GoruntuleyiciKurallari.karsilastirmaAdresi(s.id, c)) } label: {
                Text("Karşılaştır: \(kisaAd(s.id)) ↔ \(kisaAd(c)) ›").font(DersYazi.news(15, italik: true))
                    .foregroundStyle(DersRenk.ikinci).frame(minHeight: 44)
            }
            .buttonStyle(DersBasma())
            .accessibilityIdentifier("karsilastir")
        } else if k.ikinci, let a = k.akimCevabi, let s = sanatci, a != s.akim {
            Button {
                disAdreseGit("#/akim-karsilastir/\(SiteYazisi.uriBileseni(s.akim))/\(SiteYazisi.uriBileseni(a))")
            } label: {
                Text("Karşılaştır: \(s.akim) ↔ \(a) ›").font(DersYazi.news(15, italik: true))
                    .foregroundStyle(DersRenk.ikinci).frame(minHeight: 44)
            }
            .buttonStyle(DersBasma())
            .accessibilityIdentifier("akim-karsilastir")
        }
    }

    private func karsiSutun(_ s: Sanatci, etiket: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            (Text("\(etiket) · ").foregroundColor(DersRenk.ikinci) + Text(kisaAd(s.id)).foregroundColor(DersRenk.yazi))
                .font(DersYazi.outfit(12))
                .lineLimit(1)
            HStack(spacing: 6) {
                let iki = model.karsiEserler(s.id, haric: k.resim.eser.anahtar)
                ForEach(0..<2, id: \.self) { i in
                    Group {
                        if i < iki.count { UzakGorsel(url: model.gorsel(iki[i], 400), icerik: .fill) } else { DersRenk.c("#e6ddca") }
                    }
                    .frame(height: 64).frame(maxWidth: .infinity).clipShape(RoundedRectangle(cornerRadius: 3))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var ayrintiVar: Bool {
        kutuBilgisi != nil || seviyeYazisi != nil || !kaynakYazisi.isEmpty
    }

    private var kaynakYazisi: String {
        GoruntuleyiciKurallari.kaynakYazisi(k.resim.eser,
            gorsel: GorselAdresleri.secilen(k.resim.eser, kotuler: model.ilerleme?.kotuGorseller ?? [:]))
    }

    @ViewBuilder private var ayrintilar: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let kutu = kutuBilgisi {
                HStack {
                    HStack(spacing: 7) {
                        ForEach(0..<Leitner.araliklar.count, id: \.self) { i in
                            Circle().fill(i < kutu.kutu ? DersRenk.altin : .clear)
                                .overlay(Circle().stroke(DersRenk.altin.opacity(i < kutu.kutu ? 1 : 0.4), lineWidth: 1))
                                .frame(width: 10, height: 10)
                        }
                    }
                    .accessibilityLabel("Tekrar kutusu: \(Leitner.araliklar.count) kutudan \(kutu.kutu).")
                    Spacer()
                    Text(kutu.yazi).font(DersYazi.outfit(14)).foregroundStyle(DersRenk.ikinci)
                }
            }
            if let seviye = seviyeYazisi {
                HStack(spacing: 6) {
                    if k.seviyeSonucu?.gecti == true { Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)) }
                    Text(seviye)
                }
                .font(DersYazi.outfit(12))
                .foregroundStyle(k.seviyeSonucu?.gecti == true ? DersRenk.dogru : DersRenk.ikinci)
                .accessibilityIdentifier("seviye-satir")
            }
            if !kaynakYazisi.isEmpty {
                Text(kaynakYazisi).font(DersYazi.outfit(11.5)).foregroundStyle(DersRenk.ikinci.opacity(0.8))
            }
        }
        .padding(.bottom, 6)
    }

    private var sanatciDogru: Bool { k.sanatciCevabi == k.dogru }

    /// Bu cevapla tekrar kutusunun yeri (`BolumSoruKarti` ile aynı kural)
    private var kutuBilgisi: (kutu: Int, ilerledi: Bool, yazi: String)? {
        guard case .sanatci = tur.kip, let il = model.ilerleme else { return nil }
        let gun = GunTarihi.gun(Date())
        let sk = il.skorlar[k.resim.id]
        if k.ikinci { return CevapYazilari.kutu(sk?.akim, bugun: gun) }
        if k.akimBekliyor { return CevapYazilari.kutu(Leitner.cevapla(sk?.sanatci, dogru: sanatciDogru, bugun: gun), bugun: gun) }
        return CevapYazilari.kutu(sk?.sanatci, bugun: gun)
    }

    private var seviyeYazisi: String? {
        guard let sonuc = k.seviyeSonucu, let s = sanatci, let il = model.ilerleme else { return nil }
        var kayit = Seviye.kayit(il.seviyeler, s.akim)
        if k.akimBekliyor && !sonuc.isinma {
            kayit = Seviye.cevapla(kayit, k.sanatciCevabi == nil ? .bilmiyorum : sanatciDogru ? .dogru : .yanlis).kayit
        }
        return CevapYazilari.seviyeSatiri(sonuc, akim: s.akim, kartSeviyesi: k.seviye, kayit: kayit)
    }

    // MARK: Eylemler

    private func ad(_ id: String) -> String { k.ikinci ? id : model.sanatci(id)?.ad ?? id }

    private func kisaAd(_ id: String) -> String {
        guard let s = model.sanatci(id) else { return id }
        return model.katalog?.bilinenAd(s.id) ?? s.ad
    }

    private func yedek(_ e: Eser) -> URL? {
        guard let kt = model.katalog, let g = GorselAdresleri.secilen(e, kotuler: model.ilerleme?.kotuGorseller ?? [:]) else { return nil }
        return URL(string: kt.gorsel.yedek(g))
    }

    private func girisi() {
        if cevaplandi {
            // Yarım kalan turda cevaplanmış kart: doğrudan sonuç
            secilen = modelSecimi
            asama = 3
            dogruMuhur = true
            acildi = true
            return
        }
        if sakin { acildi = true; return }
        cizimBas = Date()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { cizimBas = nil }
        withAnimation(.ders(0.87)) { acildi = true }
    }

    /// Seçim bir kez işlenir; puan ve kayıt modelde
    private func sec(_ deger: String?) {
        guard !kilit, !cevaplandi, asama == 0 else { return }
        kilit = true
        Titresim.secim(acik: titresimAcik)
        withAnimation(sakin ? nil : .easeOut(duration: 0.25)) { secilen = deger }
        Task {
            await model.cevapla(deger)
            // Kayıt yazılamadıysa (model hatası) yeniden seçilebilsin
            if model.kayit?.kart?.sonuc == nil {
                try? await Task.sleep(for: .milliseconds(400))
                if model.kayit?.kart?.sonuc == nil && asama == 0 { kilit = false; secilen = nil }
            }
        }
    }

    /// `answer()`: yanlış işareti, 275 ms sonra doğru mührü; 475 ms sonra ötekiler söner; 220 ms sonra sonuç
    private func cevabiOyna() {
        secilen = modelSecimi
        cizimBas = nil
        AccessibilityNotification.Announcement(
            DersTasarimi.sonucEtiketi(dogru: k.sonuc == true, bilmiyorum: k.bilmiyorum) + ". " + ad(dogruDeger)).post()
        if sakin { asama = 3; dogruMuhur = true; return }
        asama = 1
        let yanlisVar = secilen != nil && secilen != dogruDeger
        Task { @MainActor in
            if yanlisVar { try? await Task.sleep(for: .milliseconds(275)) }
            dogruMuhur = true
            try? await Task.sleep(for: .milliseconds(475))
            asama = 2
            try? await Task.sleep(for: .milliseconds(220))
            withAnimation(.timingCurve(0.2, 0.8, 0.18, 1, duration: 0.58)) { asama = 3 }
        }
    }

    /// `advance()`: tablo sağdan kapanarak çekilir, alt kısım söner (0,34 sn), sonra sıradaki soru
    private func ilerle() {
        guard !ayriliyor else { return }
        if k.akimBekliyor { Titresim.dokunus(acik: titresimAcik) }
        if sakin { Task { await model.sonraki() }; return }
        withAnimation(.easeIn(duration: 0.34)) { ayriliyor = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.345) { Task { await model.sonraki() } }
    }

    private func ac() {
        let s = sanatci
        Titresim.secim(acik: titresimAcik)
        animasyonsuz {
            detay = DersEserAcilisi(eserler: [k.resim.eser], sira: 0,
                                    sanatci: s.map { model.katalog?.bilinenAd($0.id) ?? $0.ad } ?? "",
                                    akim: s?.akim ?? "", gizli: !cevaplandi,
                                    kaynak: tabloYeri == .zero ? nil : tabloYeri, donusAdi: "Soruya dön")
        }
    }
}

/// `.answers button:active{scale:.97}`
private struct DersSikBasma: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.scaleEffect(configuration.isPressed ? 0.97 : 1)
    }
}

/// `@keyframes no`: yanlış seçilen bir kez sallanır
private struct Sallanma: ViewModifier {
    let aktif: Bool
    @State private var t: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .offset(x: t)
            .onChange(of: aktif) { _, a in
                guard a else { return }
                withAnimation(.easeInOut(duration: 0.095)) { t = -4 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.095) { withAnimation(.easeInOut(duration: 0.15)) { t = 3 } }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.245) { withAnimation(.easeOut(duration: 0.135)) { t = 0 } }
            }
    }
}

/// `@keyframes lift` (gecikmeli, 0,48 sn): sonuç parçaları sırayla süzülür
private struct Gelis: ViewModifier {
    let gecikme: Double
    let sakin: Bool
    @State private var gorunur = false

    func body(content: Content) -> some View {
        content
            .opacity(gorunur || sakin ? 1 : 0)
            .offset(y: gorunur || sakin ? 0 : 10)
            .onAppear {
                guard !sakin else { return }
                withAnimation(.ders(0.48, gecikme: gecikme)) { gorunur = true }
            }
    }
}
