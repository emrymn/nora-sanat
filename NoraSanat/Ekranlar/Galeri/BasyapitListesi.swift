// Kaynak: sanat-atlasi js/ekranlar/gozat.js (basyapitListesi, bsyGovdeCiz, bsyGruplari, bsySahne, bsyKart, bsySahneBagla,
// hepsineBak, eserRozetleri), js/basyapit.js (oneCikanlar, gorunenBaslik), css/app.css (.by-haplar, .by-sahne*, .by-noktalar,
// .by-bolum, .by-bas, .by-bas-donem, .by-say, .by-akim, .by-hepsi, .by-duvar, .ritim, .serit, .by-kart, .by-cerceve,
// .by-kilit, .by-yazi, .vitrin-akim, .serit-son, .eser-rozetler, .eser-rozet) @ a866b86
// Ölçüler canlı sitenin hesaplanmış stillerinden (iPhone 15 Pro, 393 pt, Gece).
import NoraCekirdek
import SwiftUI

/// Başyapıtlar sayfasının yardımcı verisi: hikâyesi ve rehberli incelemesi olan eserler (rozetler, öne çıkanlar)
struct BasyapitBaglami {
    var hikayeler: [HikayeKaydi] = []
    var ayrintilar: [AyrintiKaydi] = []

    var hikayeli: Set<String> { Set(hikayeler.map(\.anahtar)) }
    func hikaye(_ e: Eser?) -> HikayeKaydi? { HikayeKurallari.eserinHikayesi(hikayeler, eser: e) }
    func ayrinti(_ e: Eser?) -> AyrintiKaydi? { AyrintiKurallari.eserinAyrintisi(ayrintilar, eser: e) }
}

/// Z7c (Claude-Galeri 03-Basyapitlar, folioTemplate `draw()`): başlık (Başyapıtlar ⌄ · ara · dönem), öne çıkanlar
/// (tam genişlik resim, "ÖNE ÇIKANLAR", italik ad, sanatçı · yıl, ‹ ›, ✦ çizgisi), "Tüm Eserler · n eser" ve iki sütunlu
/// ızgara (dörtlü öbekte 2. ve 3. eser satırında ortada). Esere dokununca aynı görsel ayrıntıya büyür (610 ms; dönüş
/// 480 ms); ayrıntıdan yakın okumaya geçilir. Arama ve dönem filtresi listeyi süzer; liste konumu ve filtre korunur.
/// İlk girişte açılış (opening.js Başyapıtlar): resim ortadan yumuşak kenarlı maskeyle açılır, yazılar sırayla gelir;
/// filtrede ya da geri dönüşte yeniden oynamaz. Eski dönem sekmeleri, dönem şeritleri ve büyük kart kalktı.
struct BasyapitListesi: View {
    let galeri: GaleriKatalogu
    let il: Ilerleme
    let baglam: BasyapitBaglami
    @Binding var donem: String
    let eylem: GaleriEylemleri
    /// Başlık: arama düğmesi yerel aramayı açar; ek düğme dönem menüsü
    let ust: (_ ara: @escaping () -> Void, _ filtre: AnyView) -> GaleriUst
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketAz
    @State private var zeminTablo: URL?
    @State private var aramaAcik = false
    @State private var sorgu = ""
    @FocusState private var aramaOdak: Bool
    /// Öne çıkanlarda görünen eser ve son adımın yönü (geçişin yönü)
    @State private var one = 0
    @State private var yon: CGFloat = 1
    /// Z11b: öne çıkanlarda yana kaydırma: yön, parmağı izleyen kayma, kaydırınca gelen dokunmanın süzgeci
    @State private var vitrinYatay: Bool?
    @State private var vitrinKay: CGFloat = 0
    @State private var dokunma = DokunmaSuzgeci()
    /// Ayrıntı: açık eser ve görselin geldiği yer (eşleşen görsel kimliği)
    @State private var ayrinti: Basyapit?
    @State private var ayrintiKaynak = ""
    @State private var ayrintiYazisi = false
    /// Z11c: ayrıntının yazı bloğunun yüksekliği (tablo kalan yere sığar)
    @State private var ayrintiMetni: CGFloat = 0
    @Namespace private var ns
    /// Açılış: bir kez (bölüm yaşadıkça); `acilisKimligi` dokununca sonucu hemen kurar
    @State private var acilis = false
    @State private var acilisKimligi = 0

    private var resim: GaleriResim { GaleriResim(galeri: galeri, il: il) }
    private var k: SiteKatalogu { galeri.katalog }
    private var sakin: Bool { HareketAzaltildi.mi(sistemHareketAz, tema) }
    private func eser(_ b: Basyapit) -> Eser? { BasyapitKurallari.eser(galeri.eserler[b.sanatci] ?? [], b) }
    private func sanatciAdi(_ id: String) -> String { k.bilinenAd(id) ?? k.harita[id]?.ad ?? "" }

    var body: some View {
        let gruplar = BasyapitKurallari.gruplar(galeri.basyapitlar, katalog: k)
        let secili = gruplar.first { $0.bolge.id == donem }
        let kaynak = secili?.eserler ?? galeri.basyapitlar
        let islenen = il.islenenKume
        let picks = BasyapitKurallari.oneCikanlar(kaynak, hikayeli: baglam.hikayeli) { b in
            k.harita[b.sanatci]?.konu.map(islenen.contains) ?? false
        }
        let liste = BasyapitVitrini.ara(BasyapitVitrini.sirala(kaynak) { eser($0)?.sl ?? 0 }, sorgu, sanatciAdi: sanatciAdi)
        let aramada = !sorgu.trimmingCharacters(in: .whitespaces).isEmpty
        let zemin = secili?.bolge.id ?? picks.first.flatMap { k.harita[$0.sanatci] }.map { Donem.akimin(k, $0.akim).id }
        ZStack {
            ScrollViewReader { kaydir in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        ust({ aramaDegistir() }, AnyView(filtre(gruplar, secili)))
                            .padding(.horizontal, BenOlcu.yan).padding(.top, 12).id("bas")
                        if aramaAcik { aramaSatiri }
                        if galeri.basyapitlar.isEmpty {
                            Text("Henüz yakın okuma yok.").font(Yazi.sans(15)).foregroundStyle(Color(tema.renkler.murekkep2))
                                .padding(.top, 16).padding(.horizontal, 23)
                        }
                        if !aramada && !picks.isEmpty {
                            vitrin(picks).id("vitrin-\(donem)-\(acilisKimligi)")
                        }
                        meta(BasyapitVitrini.baslik(sorgu: sorgu, donemAdi: secili?.bolge.ad), liste.count)
                            .id(donem.isEmpty ? "serit" : "donem")
                        izgara(liste)
                    }
                    .padding(.bottom, 32)
                }
                .scrollIndicators(.hidden)
                .scrollDismissesKeyboard(.immediately)
                .onChange(of: donem) { _, _ in
                    one = 0
                    kaydir.scrollTo("bas", anchor: .top)
                }
                #if DEBUG
                .task { for id in ["serit", "donem"] { await GaleriKarsilastirma.kaydir(kaydir, id) } }
                #endif
            }
            .accessibilityHidden(ayrinti != nil)
            if let b = ayrinti {
                ayrintiSayfasi(b).zIndex(2)
            }
        }
        .background(SayfaZemini(donem: zemin, tablo: zeminTablo))
        .onAppear {
            guard !acilis else { return }
            if sakin {
                acilis = true
            } else {
                DispatchQueue.main.async { acilis = true }
            }
        }
        .onChange(of: picks.map(\.anahtar)) { _, l in
            if one >= l.count { one = 0 }
        }
    }

    /// Açılış sürerken bir öğeye dokunulursa açılış sonuç durumuna atlar
    private func acilisiBitir() {
        guard acilis, acilisKimligi == 0, !sakin else { return }
        var t = Transaction()
        t.disablesAnimations = true
        withTransaction(t) { acilisKimligi += 1 }
    }

    /// Bir kez belirme: saydamdan `dy` aşağıdan (opening.js `lift`, 510 ms, .22,.65,.22,1)
    private func kalk<V: View>(_ v: V, _ gecikme: Double, dy: CGFloat = 7, sure: Double = 0.51) -> some View {
        let acik = acilis || acilisKimligi > 0
        return v.opacity(acik ? 1 : 0).offset(y: acik ? 0 : dy)
            .animation(sakin || acilisKimligi > 0 ? nil : .timingCurve(0.22, 0.65, 0.22, 1, duration: sure).delay(gecikme), value: acilis)
    }

    // MARK: Arama ve dönem

    private func aramaDegistir() {
        acilisiBitir()
        if aramaAcik {
            aramaAcik = false
            sorgu = ""
            aramaOdak = false
        } else {
            aramaAcik = true
            aramaOdak = true
        }
    }

    /// `.tools input`: alt çizgili arama alanı (48 yükseklik)
    private var aramaSatiri: some View {
        let r = tema.renkler
        return HStack(spacing: 8) {
            TextField("Eser veya sanatçı ara", text: $sorgu)
                .font(Yazi.sans(16))
                .foregroundStyle(Color(r.murekkep))
                .focused($aramaOdak)
                .submitLabel(.search)
                .autocorrectionDisabled()
            if !sorgu.isEmpty {
                Button { sorgu = "" } label: {
                    GaleriIkon(simge: .kapat, boyut: 16, kalinlik: 1.6).foregroundStyle(Color(r.murekkep2))
                        .frame(width: 36, height: 36).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Aramayı temizle")
            }
        }
        .padding(.vertical, 4)
        .overlay(alignment: .bottom) { Rectangle().fill(Color(r.vurgu, 0.23)).frame(height: 1) }
        .frame(minHeight: 48)
        .padding(.horizontal, 23)
    }

    /// Başlıktaki dönem düğmesi: "Tüm dönemler" ve dokuz dönem (eser sayılarıyla); seçili dönem işaretli
    private func filtre(_ gruplar: [BasyapitGrubu], _ secili: BasyapitGrubu?) -> some View {
        let r = tema.renkler
        return Menu {
            Picker("Dönem", selection: $donem) {
                Text("Tüm dönemler").tag("")
                ForEach(gruplar, id: \.bolge.id) { g in
                    Text("\(g.bolge.ad) · \(g.eserler.count)").tag(g.bolge.id)
                }
            }
        } label: {
            Image(systemName: "slider.horizontal.3")
                .font(.system(size: 18, weight: .light))
                .foregroundStyle(Color(donem.isEmpty ? r.murekkep : r.vurgu))
                .frame(width: 44, height: 46)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Dönem")
        .accessibilityValue(secili?.bolge.ad ?? "Tüm dönemler")
    }

    // MARK: Öne çıkanlar

    /// `.hero`: `.fresco` (genişliğin %65'i, üst ve alt kenar yumuşak), "ÖNE ÇIKANLAR", Bodoni italik ad, "Sanatçı · yıl",
    /// altta iki yanda ‹ ›; sonra ✦ çizgisi. Değişim 620 ms: eski 10 pt kayıp söner, yeni 12 pt'ten gelir.
    private func vitrin(_ l: [Basyapit]) -> some View {
        let r = tema.renkler
        let i = min(one, l.count - 1)
        let b = l[i]
        let gecis = AnyTransition.asymmetric(insertion: .opacity.combined(with: .offset(x: 12 * yon)),
                                             removal: .opacity.combined(with: .offset(x: -10 * yon)))
        return VStack(spacing: 0) {
            ZStack(alignment: .bottom) {
                Button {
                    guard dokunma.gecerli() else { return }
                    acilisiBitir()
                    ac(b, kaynak: "")
                } label: {
                    VStack(spacing: 0) {
                        Color.clear
                            .aspectRatio(1 / 0.65, contentMode: .fit)
                            .frame(maxWidth: .infinity)
                            .overlay {
                                ZStack {
                                    if let e = eser(b) {
                                        resim.odakli(e, 900).id(b.anahtar).transition(gecis)
                                    }
                                }
                                .offset(x: vitrinKay * 0.4)
                            }
                            .clipped()
                            .mask {
                                LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.11),
                                                       .init(color: .black, location: 0.73), .init(color: .clear, location: 1)],
                                               startPoint: .top, endPoint: .bottom)
                            }
                            .modifier(OrtadanAcilis(acik: acilis || acilisKimligi > 0, sakin: sakin || acilisKimligi > 0))
                        kalk(VurguEtiket("Öne çıkanlar", boyut: 10, aralik: 0.215, renk: r.vurgu), 0.23, dy: 3)
                            .padding(.top, -9)
                        kalk(ZStack {
                            Text(b.gorunenBaslik)
                                .font(Yazi.serif(36, italik: true, stil: .largeTitle)).tracking(-1.3)
                                .multilineTextAlignment(.center).lineLimit(3).minimumScaleFactor(0.75)
                                .foregroundStyle(Color(r.murekkep))
                                .id(b.anahtar).transition(.opacity)
                        }
                        .offset(x: vitrinKay * 0.6), 0.32, dy: 9)
                        .padding(.horizontal, 48).padding(.top, 2).padding(.bottom, 8)
                        kalk(ZStack {
                            sanatciSatiri(b).id(b.anahtar).transition(.opacity)
                        }, 0.415, dy: 5)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Öne çıkan: \(b.gorunenBaslik), \(sanatciAdi(b.sanatci))")
                .accessibilityHint("Ayrıntıyı açar")
                .accessibilityAdjustableAction { y in adimAt(y == .increment ? 1 : -1, l.count) }
                if l.count > 1 {
                    HStack {
                        okDugmesi(-1, l.count)
                        Spacer()
                        okDugmesi(1, l.count)
                    }
                    .padding(.horizontal, 6)
                    .padding(.bottom, 4)
                    .opacity(acilis || acilisKimligi > 0 ? 1 : 0)
                    .animation(sakin || acilisKimligi > 0 ? nil : .easeOut(duration: 0.4).delay(0.555), value: acilis)
                }
            }
            SusCizgisi(acik: acilis || acilisKimligi > 0, sakin: sakin || acilisKimligi > 0)
                .padding(.horizontal, 24).padding(.top, 16)
        }
        // Z11b: yön ilk 8 pt'de belli olur; yatayda resim ve ad parmağı yarı hızla izler, bırakınca 44 pt ya da hızlı itiş
        // bir eser geçer. Önceden kaydırma eşiği 50 pt'ydi, parmak hiçbir şey göstermiyordu ve bırakınca düğme de dokunma
        // sayıp ayrıntıyı açıyordu (vitrin kaymıyor gibi görünüyordu).
        .simultaneousGesture(DragGesture(minimumDistance: 8).onChanged { v in
            let dx = Double(v.translation.width), dy = Double(v.translation.height)
            if vitrinYatay == nil {
                guard let y = YatayKaydirma.yonu(dx: dx, dy: dy) else { return }
                vitrinYatay = y
            }
            guard vitrinYatay == true, l.count > 1 else { return }
            dokunma.kaydiriyor()
            guard !sakin else { return }
            var t = Transaction()
            t.disablesAnimations = true
            withTransaction(t) { vitrinKay = CGFloat(YatayKaydirma.kayma(fark: dx, genislik: Double(UIScreen.main.bounds.width))) }
        }.onEnded { v in
            defer { vitrinYatay = nil }
            guard vitrinYatay == true, l.count > 1 else { return }
            dokunma.bitti()
            let adim = YatayKaydirma.adim(fark: Double(v.translation.width), tahmini: Double(v.predictedEndTranslation.width),
                                          genislik: Double(UIScreen.main.bounds.width))
            withAnimation(sakin ? nil : .easeOut(duration: 0.3)) { vitrinKay = 0 }
            if adim != 0 {
                acilisiBitir()
                adimAt(adim, l.count)
            }
        })
    }

    private func sanatciSatiri(_ b: Basyapit) -> some View {
        let r = tema.renkler
        let tarih = b.tarih.trimmingCharacters(in: .whitespaces)
        return (Text(sanatciAdi(b.sanatci)).font(Yazi.okuma(17))
                + Text(tarih.isEmpty ? "" : "  ·  ").font(Yazi.okuma(17))
                + Text(tarih).font(Yazi.okuma(16, italik: true)))
            .foregroundStyle(Color(r.murekkep2))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 48)
    }

    /// `.step`: 43 × 45, ok 25 pt ince
    private func okDugmesi(_ fark: Int, _ adet: Int) -> some View {
        Button {
            guard dokunma.gecerli() else { return }
            acilisiBitir()
            adimAt(fark, adet)
        } label: {
            Image(systemName: fark < 0 ? "arrow.left" : "arrow.right")
                .font(.system(size: 21, weight: .ultraLight))
                .foregroundStyle(Color(tema.renkler.vurgu))
                .frame(width: 44, height: 46)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(fark < 0 ? "Önceki" : "Sonraki")
    }

    private func adimAt(_ fark: Int, _ adet: Int) {
        guard adet > 1 else { return }
        yon = CGFloat(fark)
        withAnimation(sakin ? nil : .timingCurve(0.33, 0.03, 0.15, 1, duration: 0.62)) {
            one = BasyapitVitrini.adim(one, fark, adet: adet)
        }
    }

    // MARK: Izgara

    /// `.meta`: 25 px Bodoni başlık, sağda "n eser"
    private func meta(_ baslik: String, _ n: Int) -> some View {
        let r = tema.renkler
        return kalk(HStack(alignment: .firstTextBaseline) {
            Text(baslik).font(Yazi.serif(28, stil: .title2)).tracking(-0.9)
                .foregroundStyle(Color(r.murekkep))
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            Text("\(n) eser").font(Yazi.sans(14, stil: .footnote)).foregroundStyle(Color(r.murekkep2))
        }
        .padding(.horizontal, 23).padding(.top, 22).padding(.bottom, 16), 0.52)
    }

    /// `.gallery`: iki sütun (23 / 16 aralık), görseller kırpılmadan; dörtlü öbekte 2. ve 3. eser satırında ortada
    private func izgara(_ l: [Basyapit]) -> some View {
        let satirlar = stride(from: 0, to: l.count, by: 2).map { Array(l[$0..<min($0 + 2, l.count)]) }
        return ForEach(Array(satirlar.enumerated()), id: \.element[0].anahtar) { si, s in
            HStack(alignment: .top, spacing: 16) {
                ForEach(0..<2, id: \.self) { j in
                    let i = si * 2 + j
                    if j < s.count {
                        let orta = BasyapitVitrini.ortalanir(i)
                        kalk(kart(s[j]), 0.6 + Double(min(i, 3)) * 0.07, dy: 12)
                            .frame(maxWidth: .infinity, maxHeight: orta ? CGFloat.infinity : nil, alignment: orta ? .center : .top)
                    } else {
                        Color.clear.frame(maxWidth: .infinity, maxHeight: 1)
                    }
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 23)
            .padding(.bottom, 23)
        }
    }

    /// `.gallery a`: görsel (gölgeli, kursta değilse "Henüz kursta yok", hikâye/inceleme rozetleri), 18 px ad,
    /// italik sanatçı adı
    private func kart(_ b: Basyapit) -> some View {
        let r = tema.renkler
        let s = k.harita[b.sanatci]
        let e = eser(b)
        let acik = s?.konu.map(il.islenenKume.contains) ?? false
        let id = "k-" + b.anahtar
        let oran = e.flatMap(resim.oran) ?? 0.8
        return Button {
            acilisiBitir()
            ac(b, kaynak: id)
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                ZStack {
                    if !(ayrinti?.anahtar == b.anahtar && ayrintiKaynak == id), let e {
                        UzakGorsel(url: resim.url(e, 800), icerik: .fill, yedek: resim.yedek(e))
                            .matchedGeometryEffect(id: id, in: ns)
                    }
                }
                .aspectRatio(oran, contentMode: .fit)
                .frame(maxWidth: .infinity)
                .background(Color(r.yuzey))
                .overlay(alignment: .topLeading) {
                    if !acik {
                        Text("HENÜZ KURSTA YOK").font(Yazi.sans(9.5, agirlik: 600, stil: .caption2)).tracking(0.95)
                            .foregroundStyle(Color(RGBA(css: "#f3eee4")!))
                            .padding(.horizontal, 8).padding(.vertical, 5)
                            .background(Capsule().fill(Color(RGBA(css: "#0c0b0a")!, 0.72)))
                            .padding(6)
                    }
                }
                .overlay(alignment: .bottomLeading) { EserRozetleri(hikaye: baglam.hikaye(e) != nil, ayrinti: baglam.ayrinti(e)).padding(6) }
                .shadow(color: Color(red: 0x44 / 255, green: 0x2e / 255, blue: 0x14 / 255).opacity(0.09), radius: 3.5, y: 3)
                Text(b.gorunenBaslik).font(Yazi.okuma(18, stil: .body))
                    .foregroundStyle(Color(r.murekkep))
                    .multilineTextAlignment(.leading)
                    .lineLimit(3)
                    .padding(.top, 11).padding(.bottom, 4)
                Text(sanatciAdi(b.sanatci)).font(Yazi.okuma(15, italik: true, stil: .subheadline))
                    .foregroundStyle(Color(r.murekkep2))
                    .lineLimit(1)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    // MARK: Ayrıntı

    private func ac(_ b: Basyapit, kaynak: String) {
        zemineAl(b)
        ayrintiYazisi = false
        ayrintiKaynak = kaynak
        withAnimation(sakin ? nil : .timingCurve(0.33, 0.03, 0.15, 1, duration: 0.61)) { ayrinti = b }
        withAnimation(sakin ? nil : .timingCurve(0.33, 0.03, 0.15, 1, duration: 0.41).delay(0.285)) { ayrintiYazisi = true }
    }

    private func kapat() {
        withAnimation(sakin ? nil : .timingCurve(0.33, 0.03, 0.15, 1, duration: 0.48)) {
            ayrinti = nil
            ayrintiYazisi = false
        }
    }

    /// `.sheet` (detail.jpg): "← Başyapıtlar", kırpılmamış eser (en çok ekranın %51'i, gölgeli), akım, italik ad,
    /// "Sanatçı · yıl", ✦ çizgisi, kısa not (yakın okumanın "bak" ipucu), "Yakından incele →" (yakın okuma sayfası)
    private func ayrintiSayfasi(_ b: Basyapit) -> some View {
        let r = tema.renkler
        let e = eser(b)
        let oran = e.flatMap(resim.oran) ?? 0.8
        let id = ayrintiKaynak.isEmpty ? "a-" + b.anahtar : ayrintiKaynak
        let akim = k.harita[b.sanatci]?.akim ?? ""
        return GeometryReader { g in
            ZStack(alignment: .top) {
                RadialGradient(colors: [Color(GaleriRenk.karis(r.murekkep, r.zemin, r.koyu ? 0.1 : 0.06)), Color(r.zemin)],
                               center: .top, startRadius: 0, endRadius: g.size.height * 0.8)
                    .ignoresSafeArea()
                    .transition(.opacity)
                ScrollView {
                    VStack(spacing: 0) {
                        HStack {
                            Button { kapat() } label: {
                                HStack(spacing: 9) {
                                    Image(systemName: "arrow.left").font(.system(size: 17, weight: .light))
                                    Text("Başyapıtlar").font(Yazi.okuma(17, italik: true, stil: .body))
                                }
                                .foregroundStyle(Color(r.vurgu))
                                .frame(minHeight: 60)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Başyapıtlar'a dön")
                            Spacer()
                        }
                        .opacity(ayrintiYazisi ? 1 : 0)
                        ZStack {
                            if let e {
                                UzakGorsel(url: resim.url(e, 800), icerik: .fill, yedek: resim.yedek(e))
                                    .matchedGeometryEffect(id: id, in: ns)
                            }
                        }
                        .aspectRatio(oran, contentMode: .fit)
                        // Z11c: sayfa tek ekrana sığsın ("Yakından incele" sekme çubuğunun altında kalıyordu): tablo
                        // geri satırı (60), yazılar ve alt pay dışında kalan yerde; en az %28, en çok %51
                        .frame(maxHeight: CGFloat(SayfaSigdirma.gorselBoyu(sayfa: Double(g.size.height), metin: Double(ayrintiMetni),
                                                                           sabit: 60 + 24, enAz: 0.28, enCok: 0.51)))
                        .shadow(color: Color(red: 0x3b / 255, green: 0x28 / 255, blue: 0x1b / 255).opacity(0.13), radius: 11, y: 6)
                        .transition(ayrintiKaynak.isEmpty ? .opacity.combined(with: .scale(scale: 0.96)) : .identity)
                        .accessibilityHidden(true)
                        VStack(spacing: 0) {
                            if !akim.isEmpty {
                                VurguEtiket(akim, boyut: 10, aralik: 0.215, renk: r.vurgu).padding(.top, 28)
                            }
                            Text(b.gorunenBaslik).font(Yazi.serif(32, italik: true, stil: .title1)).tracking(-1)
                                .multilineTextAlignment(.center)
                                .foregroundStyle(Color(r.murekkep))
                                .padding(.vertical, 12)
                                .accessibilityAddTraits(.isHeader)
                            Text([sanatciAdi(b.sanatci), b.tarih].filter { !$0.isEmpty }.joined(separator: " · "))
                                .font(Yazi.okuma(18)).foregroundStyle(Color(r.murekkep2))
                            SusCizgisi(acik: true, sakin: true).padding(.horizontal, 30).padding(.top, 14)
                            if let not = BasyapitVitrini.not(b) {
                                Text(not).font(Yazi.okuma(18)).lineSpacing(6)
                                    .foregroundStyle(Color(r.murekkep2))
                                    .multilineTextAlignment(.center)
                                    .frame(maxWidth: 330)
                                    .padding(.top, 18)
                            }
                            Button {
                                kapat()
                                eylem.git(.okuma(b.anahtar))
                            } label: {
                                HStack(spacing: 10) {
                                    Text("Yakından incele").font(Yazi.okuma(17, italik: true))
                                    Image(systemName: "arrow.right").font(.system(size: 17, weight: .light))
                                }
                                .foregroundStyle(Color(r.vurgu))
                                .padding(.vertical, 9)
                                .overlay(alignment: .bottom) { Rectangle().fill(Color(r.vurgu, 0.23)).frame(height: 1) }
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .padding(.top, 18)
                        }
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { ayrintiMetni = $0 }
                        .opacity(ayrintiYazisi ? 1 : 0)
                        .offset(y: ayrintiYazisi ? 0 : 10)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                }
                .scrollIndicators(.hidden)
            }
        }
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape) { kapat() }
    }

    /// Z3c: zeminin iki rengi görünen tablodan
    private func zemineAl(_ b: Basyapit) {
        zeminTablo = eser(b).flatMap { resim.url($0, 400) }
    }
}

/// opening.js: resmin üstünde simetrik yumuşak kenarlı maske ortadan açılır (%5 → %134, 1030 ms, .4,.07,.2,1); kadraj sabit
private struct OrtadanAcilis: ViewModifier {
    let acik: Bool
    let sakin: Bool
    func body(content: Content) -> some View {
        content
            .mask {
                GeometryReader { g in
                    LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.12),
                                           .init(color: .black, location: 0.88), .init(color: .clear, location: 1)],
                                   startPoint: .leading, endPoint: .trailing)
                        .frame(width: g.size.width * (acik ? 1.34 : 0.05))
                        .position(x: g.size.width / 2, y: g.size.height / 2)
                }
            }
            .opacity(acik ? 1 : 0)
            .animation(sakin ? nil : .timingCurve(0.4, 0.07, 0.2, 1, duration: 1.03), value: acik)
    }
}

/// `.line`: iki yanda solan çizgi, ortada ✦; açılışta ortadan iki yana açılır (600 ms, 440 ms gecikme)
struct SusCizgisi: View {
    let acik: Bool
    let sakin: Bool
    @Environment(TemaDeposu.self) private var tema

    var body: some View {
        let renk = Color(tema.renkler.pirinc)
        HStack(spacing: 13) {
            LinearGradient(colors: [renk.opacity(0), renk.opacity(0.66)], startPoint: .leading, endPoint: .trailing).frame(height: 1)
            Image(systemName: "sparkle").font(.system(size: 13, weight: .light)).foregroundStyle(renk)
            LinearGradient(colors: [renk.opacity(0.66), renk.opacity(0)], startPoint: .leading, endPoint: .trailing).frame(height: 1)
        }
        .frame(height: 18)
        .mask {
            GeometryReader { g in
                Rectangle().frame(width: acik ? g.size.width : 0).position(x: g.size.width / 2, y: g.size.height / 2)
            }
        }
        .opacity(acik ? 1 : 0)
        .animation(sakin ? nil : .timingCurve(0.22, 0.65, 0.22, 1, duration: 0.6).delay(0.44), value: acik)
        .accessibilityHidden(true)
    }
}

enum BasyapitSatiri {
    /// `bsySanatci(b)`: "Bilinen ad · tarih"
    static func sanatci(_ b: Basyapit, _ k: SiteKatalogu) -> String {
        [k.bilinenAd(b.sanatci) ?? "", b.tarih].filter { !$0.isEmpty }.joined(separator: " · ")
    }
}

/// `eserRozetleri(e, uzun)`: hikâyesi olana kitap, rehberli incelemesi olana büyüteç. Küçükte yalnız simge (24 px, sol alt),
/// büyük kartta adıyla (28 px, "Hikâye", "n ayrıntı").
struct EserRozetleri: View {
    let hikaye: Bool
    let ayrinti: AyrintiKaydi?
    var uzun = false

    var body: some View {
        if hikaye || ayrinti != nil {
            HStack(spacing: uzun ? 6 : 4) {
                if hikaye { rozet(.kitap, "Hikâye", "Hikâyesi var") }
                if let a = ayrinti { rozet(.ara, a.noktalar.isEmpty ? "İncele" : "\(a.noktalar.count) ayrıntı", "Rehberli incelemesi var") }
            }
            .allowsHitTesting(false)
        }
    }

    private func rozet(_ simge: GaleriSimge, _ ad: String, _ etiket: String) -> some View {
        HStack(spacing: 5) {
            if !uzun { GaleriIkon(simge: simge, boyut: 14, kalinlik: 1.8).foregroundStyle(Color(TemaRenkleri.gece.pirinc)) }
            if uzun { Text(ad).font(Yazi.sans(12, agirlik: 500, stil: .caption1)) }
        }
        .foregroundStyle(Color(RGBA(css: "#ebe5da")!))
        .padding(.horizontal, uzun ? 10 : 5)
        .frame(minWidth: 24, minHeight: uzun ? 28 : 24)
        .background(Capsule().fill(Color(RGBA(css: "#121110")!, 0.74)))
        .accessibilityLabel(etiket)
    }
}
