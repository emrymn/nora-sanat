// Z8 · Hikâyeler yeni tasarımı (Atlas-Hikayeler-Claude paketi; Emre onayladı; Kaynak/Hikayeler.css `article`,
// `#text`, `.plate`, `.rule`; 03-Okuma.jpg): kâğıt (açık #f6efe2, gece #231e1a; ay/güneş düğmesi), Newsreader metin
// (Aa: 18–24), Outfit arayüz, yapışkan üst çubukta "n dk okuma" ve 2 pt ilerleme çizgisi. Kapakta ilk eser bir kez,
// öbür eserler ilgili paragrafın ardından kırpılmadan künyesi, tarihi, müzesi ve bağ notuyla; dokununca tam ekran.
// Dinleme (paragraf vurgusu, kelime kelime renk), kalınan yer, kaynaklar ve bağlantılı içerikler Z4b–Z4i'deki gibi.
// Z4b · Hikâye okuma ve okuma içinde dinleme (yeni; sitede yok). Tasarım: Neon "Yön 2 · Substack Minimal"
// (dal neon/hikayeler-tasarim-3, PR #75): yon-2.html `makaleCiz`, `.sub-makale`, `.sub-m-baslik`, `.sub-yazar-satir`,
// `.sub-ara-baslik`; ortak.css `.okuma-ust`, `.p-blok` (dinlerken `.okunan`), `.eser-fig`, `.ic-calar`, `.son-bolum`,
// `.bag-kart`, `.kaynak-liste`; goruntuler/yon-2-{okuma-basi,okuma-eser,dinleme,son}-*.png.
import NoraCekirdek
import SwiftUI
import UIKit

/// Okumanın ilerlemesi: yalnız çizgi bunu okur (kaydırırken bütün sayfa yeniden kurulmasın)
@MainActor
@Observable
final class OkumaOlcusu {
    var oran: Double = 0
    @ObservationIgnored private var enUst: CGFloat = -.greatestFiniteMagnitude
    @ObservationIgnored var gorunen: CGFloat = 0

    func guncelle(_ f: CGRect) {
        enUst = max(enUst, f.minY)
        let o = HikayeTasarimi.ilerleme(kayma: Double(enUst - f.minY), icerik: Double(f.height + enUst),
                                        gorunen: Double(gorunen))
        if abs(o - oran) > 0.001 { oran = o }
    }
}

/// `#progress`: üst çubuğun altında 2 pt (#aa7049)
private struct OkumaIlerlemeCizgisi: View {
    let olcu: OkumaOlcusu

    var body: some View {
        GeometryReader { g in
            Rectangle().fill(HikayeBoya.ilerleme)
                .frame(width: g.size.width * olcu.oran, height: 2)
                .frame(maxHeight: .infinity, alignment: .bottom)
        }
        .frame(height: 2)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

struct HikayeOkuma: View {
    let hikaye: SanatciHikayesi
    /// Bağlantılı yazıyı açar
    let ac: (String) -> Void

    @Environment(\.dismiss) private var kapat
    @Environment(\.openURL) private var adresAc
    @Environment(\.accessibilityReduceMotion) private var sistemHareketAz
    /// Z8 · ay/güneş (`theme()`): 0 uygulamanın teması, 1 açık kâğıt, 2 gece kâğıdı
    @AppStorage("hikayeOkumaTemasi") private var okumaTemasi = 0
    /// Z8 · Aa (`resizeText()`): 18, 20, 22, 24
    @AppStorage("hikayeYaziBoyu") private var yaziBoyu = HikayeTasarimi.varsayilanYaziBoyu
    @State private var depo = HikayeDeposu.shared
    @State private var calar = HikayeCalari.shared
    /// Ekranın üstündeki blok (`scrollPosition`)
    @State private var gorunen: String?
    @State private var hazir = false
    /// `article { animation: rise .45s }`
    @State private var acildi = false
    /// Z20 · Atlas-Hikaye-Sade (`atlasHikaye.ac()`): sistem ya da uygulamanın Hareket ayarı (sade/kapalı) azaltılmışsa
    /// açılış oynamaz
    private var acilisYok: Bool { HareketAzaltildi.mi(sistemHareketAz, TemaDeposu.shared) }
    /// Z4e: dokunulan eser tam ekranda (hikâyedeki ya da "Daha fazla eser"deki eserler arasında kaydırılır)
    @State private var goruntu: GoruntuSecimi?
    @State private var olcu = OkumaOlcusu()
    /// Z15 · hikâye kitabı: kısa sürüm (seçki) mi okunuyor? Uzun okuma varsayılan; dinlerken hep uzun (ses ve okuma
    /// yeri uzun sürümün paragraflarıyla). Kısa okurken okuma yeri yazılmaz.
    @State private var kisa = false
    /// Okuma içi çalar açık (bu yazı dinleniyor)
    private var dinleme: Bool { calar.hikaye?.id == hikaye.id }
    /// Z4h: dizi bölümü mü, yoksa tek sanatçı hikâyesi mi?
    private var diziMi: Bool { hikaye.dizi != nil }
    /// Z4h: ses kaydı yoksa (dizi bölümleri ses eklenene dek) dinle düğmesi gizlenir
    private var dinlenebilir: Bool { depo.dinlenebilir(hikaye) }

    /// Z15: kitapta kısa sürümü olan yazı (görseller satırlarında; başta ayrı kapak yok)
    private var kisaSurum: SanatciHikayesi? { depo.kisaSurum(hikaye) }
    private var kitapMi: Bool { depo.kitap.kayitlar[hikaye.id] != nil }
    /// Ekrandaki sürüm
    private var gosterilen: SanatciHikayesi { kisa && !dinleme ? (kisaSurum ?? hikaye) : hikaye }
    private var bloklar: [HikayeBlogu] { gosterilen.bloklar }
    private var kapak: HikayeEseri? { kitapMi ? nil : hikaye.kapakEseri }
    private var kapakBolumu: Int? { kitapMi ? nil : hikaye.bolumler.firstIndex { !$0.eserler.isEmpty } }
    private var gece: Bool { okumaTemasi == 0 ? TemaDeposu.shared.renkler.koyu : okumaTemasi == 2 }
    private var b: CGFloat { CGFloat(yaziBoyu) }

    var body: some View {
        let kagit = HikayeKagidi.depo(gece: gece)
        icerik(kagit)
            .environment(kagit)
    }

    private func icerik(_ kagit: TemaDeposu) -> some View {
        let c = HikayeRenk(r: kagit.renkler)
        let hareketKapali = HareketAzaltildi.mi(sistemHareketAz, kagit)
        let kenar: CGFloat = 25
        return ScrollViewReader { kaydir in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    bas(c).id("ust")
                    ForEach(bloklar.map { (kimlik($0), $0) }, id: \.0) { k, blk in
                        // `.hk-metin`: 350 ms, 490 ms sonra saydamdan
                        blok(blk, c).id(k)
                            .opacity(acildi ? 1 : 0)
                            .animation(acilisYok ? nil : HikayeAcilisi.egri(0.35).delay(0.49), value: acildi)
                    }
                    son(c).id("son")
                        .onAppear { yeriYaz(sonda: true) }
                }
                .scrollTargetLayout()
                .padding(.horizontal, kenar)
                // İçerik ekrandan geniş olamaz (kaydırma hedefi yana kaymasın)
                .containerRelativeFrame(.horizontal)
                .padding(.bottom, dinleme ? 140 : 70)
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .named("okuma")) } action: { olcu.guncelle($0) }
            }
            .coordinateSpace(name: "okuma")
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { olcu.gorunen = $0 }
            .scrollPosition(id: $gorunen, anchor: .top)
            .scrollIndicators(.hidden)
            .safeAreaInset(edge: .top, spacing: 0) { ustCubuk(c, kaydir: kaydir) }
            .onChange(of: gorunen) { _, _ in if hazir { yeriYaz(sonda: false) } }
            // Dinlerken ekran okunan paragrafı izler (paragraf değişince)
            .onChange(of: calar.paragraf) { _, p in
                guard dinleme, let p else { return }
                withAnimation(hareketKapali ? nil : .easeInOut(duration: 0.5)) {
                    kaydir.scrollTo("p\(p)", anchor: UnitPoint(x: 0.5, y: 0.24))
                }
            }
            .task(id: hikaye.id) {
                // Kalınan yer: dinleniyorsa okunan paragraf, değilse en son okunan paragraf
                #if DEBUG
                HikayeProva.okumaAcildi(hikaye)
                #endif
                try? await Task.sleep(for: .milliseconds(120))
                // LazyVStack önce tahmini boylarla kayar; bloklar çizilince aynı hedefe yeniden
                var yer: (String, UnitPoint)?
                if dinleme, let p = calar.paragraf {
                    yer = ("p\(p)", UnitPoint(x: 0.5, y: 0.24))
                } else if let y = depo.yer(hikaye.id), y.yarim, y.paragraf > 0 {
                    yer = ("p\(min(y.paragraf, hikaye.paragraflar.count - 1))", .top)
                }
                if let yer {
                    kaydir.scrollTo(yer.0, anchor: yer.1)
                    try? await Task.sleep(for: .milliseconds(450))
                    kaydir.scrollTo(yer.0, anchor: yer.1)
                }
                #if DEBUG
                if let hedef = HikayeProva.kaydir() {
                    if hedef == "son" || hedef == "galeride" {
                        // LazyVStack: sona ilk kaydırma tahmini boylarla yanılabilir ve iç kimlikler ("galeride")
                        // ancak son blok çizilince bulunur. Önce sona, çizilince yeniden asıl hedefe (başı üstte).
                        kaydir.scrollTo("son", anchor: .top)
                        try? await Task.sleep(for: .milliseconds(700))
                        kaydir.scrollTo("son", anchor: .top)
                        try? await Task.sleep(for: .milliseconds(500))
                        if hedef == "galeride" { kaydir.scrollTo(hedef, anchor: UnitPoint(x: 0.5, y: 0.08)) }
                    } else {
                        kaydir.scrollTo(hedef, anchor: UnitPoint(x: 0.5, y: 0.12))
                        try? await Task.sleep(for: .milliseconds(450))
                        kaydir.scrollTo(hedef, anchor: UnitPoint(x: 0.5, y: 0.12))
                    }
                    gorunen = hedef
                }
                #endif
                try? await Task.sleep(for: .milliseconds(400))
                hazir = true
            }
            // Z20: eski toplu belirme (`rise .45s`) yerine paketteki sıralı açılış (kapak, baş, metin)
            .onAppear {
                guard !acildi else { return }
                acildi = true
            }
        }
        .background(c.zemin.ignoresSafeArea())
        .overlay(alignment: .bottom) {
            if dinleme {
                HikayeIcCalar()
                    .padding(.horizontal, 14)
                    .padding(.bottom, 8)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.36, dampingFraction: 0.88), value: dinleme)
        .onDisappear { yeriYaz(sonda: false) }
        .fullScreenCover(item: $goruntu) { g in
            // Tam ekran görüntüleyici uygulamanın kendi temasıyla; kapanınca aynı okuma yerine dönülür
            Goruntuleyici(eserler: g.eserler, baslangic: g.baslangic).environment(TemaDeposu.shared)
        }
    }

    // MARK: Üst

    /// `article header`: geri, ortada "n dk okuma", sağda Aa, ay/güneş, ayraç (kaydet) ve ses varsa kulaklık; altında
    /// ilerleme çizgisi
    private func ustCubuk(_ c: HikayeRenk, kaydir: ScrollViewProxy) -> some View {
        let s = depo.satir(hikaye)
        let kayitli = depo.sonradaMi(hikaye.id)
        return HStack(spacing: 0) {
            Button { kapat() } label: { HikayeIkon(simge: .geri, boyut: 21, kalinlik: 1.55) }
                .buttonStyle(HikayeKagitDugmesi())
                .accessibilityLabel(diziMi ? "Diziye dön" : "Hikâyelere dön")
            Text("\(kisa && !dinleme ? HikayeAkisi.okumaDakikasi(kelime: gosterilen.kelime) : s.okumaDk) dk okuma")
                .font(HikayeYazi.outfit(14))
                .foregroundStyle(c.yazi)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity)
            Button {
                Titresim.secim()
                let hedef = gorunen
                yaziBoyu = HikayeTasarimi.sonrakiYaziBoyu(yaziBoyu)
                // Okunan yer yerinde kalsın
                if let hedef {
                    Task { @MainActor in
                        try? await Task.sleep(for: .milliseconds(60))
                        kaydir.scrollTo(hedef, anchor: .top)
                    }
                }
            } label: {
                Text("Aa").font(HikayeYazi.outfit(15))
            }
            .buttonStyle(HikayeKagitDugmesi())
            .accessibilityLabel("Yazı boyutu")
            .accessibilityValue("\(Int(yaziBoyu))")
            .accessibilityIdentifier("hikaye-yazi-boyu")
            Button {
                Titresim.secim()
                okumaTemasi = gece ? 1 : 2
            } label: {
                HikayeIkon(simge: gece ? .gunes : .ay, boyut: 21, kalinlik: 1.55)
            }
            .buttonStyle(HikayeKagitDugmesi())
            .accessibilityLabel(gece ? "Açık kâğıt" : "Gece kâğıdı")
            .accessibilityIdentifier("hikaye-tema")
            Button {
                Titresim.secim()
                withAnimation(.easeOut(duration: 0.2)) { depo.sonraOku(hikaye.id) }
            } label: {
                HikayeIkon(simge: .kaydet, boyut: 21, kalinlik: 1.55, dolu: kayitli)
            }
            .buttonStyle(HikayeKagitDugmesi())
            .accessibilityLabel(kayitli ? "Kaydedildi" : "Kaydet")
            .accessibilityHint("Kaydedilenler'e ekler ya da çıkarır")
            .accessibilityAddTraits(kayitli ? .isSelected : [])
            .accessibilityIdentifier("hikaye-kaydet")
            if dinlenebilir {
                Button {
                    if dinleme { calar.kapat() } else { dinleDugmesi() }
                } label: { HikayeIkon(simge: .kulaklik, boyut: 20, kalinlik: 1.6) }
                    .buttonStyle(HikayeKagitDugmesi())
                    .accessibilityLabel(dinleme ? "Dinlemeyi kapat" : "Dinle")
            }
        }
        .padding(.horizontal, 10)
        .padding(.top, 2)
        .padding(.bottom, 6)
        .background { c.zemin.ignoresSafeArea(edges: .top) }
        .overlay(alignment: .bottom) { Rectangle().fill(c.kenar).frame(height: 1) }
        .overlay(alignment: .bottom) { OkumaIlerlemeCizgisi(olcu: olcu) }
    }

    // MARK: Baş

    /// `#text > small` (sanatçı ya da dizi · bölüm), `h1` (1,85 em, son sözcük eğik), `.intro` (eğik, %78), dinle,
    /// kapak eseri (`plate(seq[0])`) ve `.rule`
    private func bas(_ c: HikayeRenk) -> some View {
        let s = depo.satir(hikaye)
        let ust: String = {
            if diziMi, let diziAdi = depo.diziAdi(hikaye) {
                return hikaye.bolumSirasi.map { "\(diziAdi) · \($0). bölüm" } ?? diziAdi
            }
            return s.sanatci
        }()
        let baslikBoyu = b * 1.85
        let girisBoyu = b * 1.04
        return VStack(alignment: .leading, spacing: 0) {
            HikayeKucukYazi(metin: ust)
                .fixedSize(horizontal: false, vertical: true)
                .modifier(basAcilisi(0))
            HikayeYazi.egikSonlu(hikaye.baslik, baslikBoyu, stil: .largeTitle)
                .tracking(-1.35)
                .hikayeSatir(HikayeYazi.uiNews(baslikBoyu, stil: .largeTitle), 1.02)
                .foregroundStyle(c.yazi)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
                .padding(.bottom, 18)
                .accessibilityAddTraits(.isHeader)
                .modifier(basAcilisi(1))
            if !hikaye.altBaslik.isEmpty {
                Text(hikaye.altBaslik)
                    .font(HikayeYazi.news(girisBoyu, italik: true))
                    .hikayeSatir(HikayeYazi.uiNews(girisBoyu, italik: true), 1.35)
                    .foregroundStyle(c.yazi)
                    .opacity(0.78)
                    .fixedSize(horizontal: false, vertical: true)
                    .modifier(basAcilisi(2))
            }
            if dinlenebilir {
                dinleSatiri(c, s)
                    .padding(.top, 10)
                    .modifier(basAcilisi(3))
            }
            if kitapMi { surumSatiri(c).padding(.top, 12).modifier(basAcilisi(4)) }
            if let k = kapak { eser(k, c, kapakMi: true) }
            // İlk blok ara başlıksa onun kuralı yeter (iki kural arasında boşluk kalmasın)
            if gosterilen.basKuraliGerekir || kapak != nil { HikayeKurali() }
        }
        .padding(.top, 30)
    }

    /// `.hk-bas > *`: 410 ms, 135 + sıra·75 ms gecikmeyle 15 pt aşağıdan saydamdan
    private func basAcilisi(_ sira: Int) -> HikayeAcilisi.Bas {
        HikayeAcilisi.Bas(acik: acildi, sira: sira, yok: acilisYok)
    }

    /// Z15 · hikâye kitabı (paketin önizlemesindeki gibi): "Kısa oku" / "Uzun okuma" ve varsa "Dönüm noktası ↓"
    private func surumSatiri(_ c: HikayeRenk) -> some View {
        let donum = HikayeKitabiVerisi.donumBolumu(gosterilen)
        return HStack(spacing: 22) {
            if kisaSurum != nil {
                Button {
                    Titresim.secim()
                    if dinleme { calar.kapat() }
                    kisa.toggle()
                    gorunen = "ust"
                } label: {
                    Text(kisa ? "Uzun okuma" : "Kısa oku").font(HikayeYazi.outfit(15))
                        .frame(minHeight: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(kisa ? "Yazının uzun sürümünü açar" : "Yazının kısa sürümünü (seçkiyi) açar")
                .accessibilityIdentifier("hikaye-surum")
            }
            if let d = donum {
                Button {
                    Titresim.secim()
                    withAnimation(.easeInOut(duration: 0.4)) { gorunen = "h\(d)" }
                } label: {
                    Text("Dönüm noktası ↓").font(HikayeYazi.outfit(15))
                        .frame(minHeight: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("hikaye-donum")
            }
        }
        .foregroundStyle(c.pirinc)
    }

    /// Ses kaydı olan yazıda başta "Dinle · n dk" (dinlerken "Dinleniyor"); dokununca ekrandaki paragraftan
    private func dinleSatiri(_ c: HikayeRenk, _ s: HikayeSatiri) -> some View {
        Button { dinleDugmesi() } label: {
            HStack(spacing: 8) {
                HikayeIkon(simge: .kulaklik, boyut: 17, kalinlik: 1.6)
                Text(dinleme ? (calar.caliyor ? "Dinleniyor" : "Duraklatıldı") : "Dinle · \(s.dinlemeDk) dk")
                    .font(HikayeYazi.outfit(14))
            }
            .foregroundStyle(c.pirinc)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(HikayeBasma())
        .accessibilityIdentifier("hikaye-dinle")
    }

    private func dinleDugmesi() {
        Titresim.dokunus()
        if kisa && !dinleme {
            // Ses uzun sürümün; kısa okurken dinlemek uzun sürüme geçer, baştan
            kisa = false
            calar.baslat(hikaye, paragraf: nil)
            return
        }
        if dinleme {
            calar.degistir()
        } else {
            // Okunan yerden: ekranın üstündeki paragraf (yazının başındaysa baştan ya da dinlemede kalınan yerden)
            let p = ekrandakiParagraf()
            calar.baslat(hikaye, paragraf: p > 0 ? p : nil)
        }
    }

    // MARK: Bloklar

    private func kimlik(_ b: HikayeBlogu) -> String {
        switch b {
        case .paragraf(let no, _): return "p\(no)"
        case .araBaslik(let bolum, _, _): return "h\(bolum)"
        case .eser(let bolum, let sira, _): return "e\(bolum)-\(sira)"
        case .kapanis: return "k"
        }
    }

    @ViewBuilder
    private func blok(_ blk: HikayeBlogu, _ c: HikayeRenk) -> some View {
        switch blk {
        case .paragraf(let no, let metin):
            paragraf(no, metin, c)
        case .araBaslik(_, let baslik, let yillar):
            araBaslik(yillar: yillar, baslik: baslik, c)
        case .eser(let bolum, let sira, let e):
            // Kapak yazının başında künyesiyle gösterildi
            if !(bolum == kapakBolumu && sira == 0) { eser(e, c, kapakMi: false) }
        case .kapanis:
            HikayeKurali()
        }
    }

    /// `#text p`: Newsreader, `--size` (Aa) / 1,55, altta 1 em. Girişin ilk paragrafı büyük ilk harfle
    /// (`.first:first-letter`, 3,4 em, #b27848) ya da rakamla başlıyorsa eğik büyük rakamla. Dinlerken öbür
    /// paragraflar geri çekilir (%44), okunan öne çıkar; dinlerken paragrafa dokunmak sesi oraya atlatır.
    private func paragraf(_ no: Int, _ metin: String, _ c: HikayeRenk) -> some View {
        let okunan = dinleme && calar.paragraf == no
        let ui = HikayeYazi.uiNews(b)
        let basi: HikayeTasarimi.ParagrafBasi = (no == 0 && (!gosterilen.giris.isEmpty || kitapMi) && !okunan)
            ? HikayeTasarimi.paragrafBasi(metin) : .yok
        return Group {
            switch basi {
            case .harf(let harf, let kalan):
                BuyukHarfliParagraf(harf: harf, metin: kalan, font: ui,
                                    harfFont: HikayeYazi.uiNews(b * 3.4),
                                    satir: ceil(b * 1.55),
                                    renk: UIColor(c.r.murekkep),
                                    harfRengi: UIColor(HikayeBoya.buyukHarf))
            case .rakam(let rakam, let kalan):
                (Text(rakam).font(HikayeYazi.news(b * 1.32, italik: true)).foregroundColor(HikayeBoya.rakam)
                    + Text(kalan))
                    .font(HikayeYazi.news(b))
                    .hikayeSatir(ui, 1.55)
            case .yok:
                paragrafYazisi(metin, okunan: okunan, c)
                    .font(HikayeYazi.news(b))
                    .hikayeSatir(ui, 1.55)
            }
        }
        .foregroundStyle(c.yazi)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, okunan ? 13 : 0)
        .padding(.horizontal, okunan ? 15 : 0)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(okunan ? c.okunan : .clear))
        .padding(.horizontal, okunan ? -15 : 0)
        .opacity(dinleme && !okunan ? 0.44 : 1)
        .padding(.bottom, b)
        .animation(.easeOut(duration: 0.35), value: okunan)
        .contentShape(Rectangle())
        .onTapGesture {
            guard dinleme else { return }
            Titresim.secim()
            calar.paragrafaGit(no)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAction(named: "Buradan dinle") {
            guard dinlenebilir else { return }
            let k = kisa
            kisa = false
            calar.baslat(hikaye, paragraf: k ? nil : no)
        }
    }

    /// Z4f (Emre: "okuma kısmında da okunan yeri belli edecek şekilde renkle ilerlesin"): dinlenen paragrafta
    /// söylenmiş kelimeler pirinç, kalanı mürekkep; söylenen kelimeyle birlikte ilerler.
    private func paragrafYazisi(_ metin: String, okunan: Bool, _ c: HikayeRenk) -> Text {
        guard okunan, let a = calar.gecerliAkis else { return Text(metin) }
        let y = a.ayir(kelime: calar.kelime)
        return Text(y.okunan).foregroundColor(c.pirinc) + Text(y.kalan).foregroundColor(c.yazi)
    }

    /// Bölüm başı: `.rule`, `small` (yıllar), `h2` (1,47 em / 1,08)
    private func araBaslik(yillar: String, baslik: String, _ c: HikayeRenk) -> some View {
        let boy = b * 1.47
        return VStack(alignment: .leading, spacing: 0) {
            HikayeKurali()
            if !yillar.isEmpty {
                HikayeKucukYazi(metin: yillar)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(baslik)
                .font(HikayeYazi.news(boy, stil: .title2))
                .tracking(-0.85)
                .hikayeSatir(HikayeYazi.uiNews(boy, stil: .title2), 1.08)
                .foregroundStyle(c.yazi)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
                .padding(.bottom, 18)
                .accessibilityAddTraits(.isHeader)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// `.plate`: kırpılmamış eser (4 köşe, hafif gölge; dokununca tam ekran), ortada eğik ad (Newsreader 21), "yıl ·
    /// müze" (Outfit 12, %73), solda ince çizgili bağ notu (Newsreader 16 / 1,38)
    @ViewBuilder
    private func eser(_ e: HikayeEseri, _ c: HikayeRenk, kapakMi: Bool) -> some View {
        if let bilgi = depo.eser(e, varsayilanSanatci: hikaye.id) {
            let tarih = bilgi.eser.yil.map { SiteYazisi.yilYaz($0) } ?? bilgi.eser.tarih
            let yer: String = {
                if diziMi {
                    let sAdi = depo.sanatciAdi(e.sanatciKimligi(varsayilan: hikaye.id))
                    return [sAdi, bilgi.eser.muze].filter { !$0.isEmpty }.joined(separator: " · ")
                }
                return bilgi.eser.muze
            }()
            let kunye = [tarih, yer].filter { !$0.isEmpty }.joined(separator: " · ")
            VStack(spacing: 0) {
                Button { eseriAc(bilgi.eser) } label: {
                    TamGorsel(url: bilgi.url, yedek: bilgi.yedek, oran: bilgi.oran, kose: 4)
                        .shadow(color: Color(red: 0.192, green: 0.098, blue: 0.02).opacity(0.1), radius: 6.5, y: 5)
                        .modifier(HikayeAcilisi.Kapak(acik: acildi || !kapakMi, yok: acilisYok || !kapakMi))
                }
                .buttonStyle(HikayeBasma())
                .accessibilityLabel(bilgi.eser.gorunenAd)
                .accessibilityHint("Tam ekranda aç")
                Text(bilgi.eser.gorunenAd)
                    .font(HikayeYazi.news(21, italik: true, stil: .title3))
                    .hikayeSatir(HikayeYazi.uiNews(21, italik: true, stil: .title3), 1.1)
                    .foregroundStyle(c.yazi)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 16)
                    .padding(.bottom, 6)
                if !kunye.isEmpty {
                    Text(kunye)
                        .font(HikayeYazi.outfit(12, stil: .caption1))
                        .foregroundStyle(c.yazi)
                        .opacity(0.73)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !e.bag.isEmpty {
                    Text(e.bag)
                        .font(HikayeYazi.news(16))
                        .hikayeSatir(HikayeYazi.uiNews(16), 1.38)
                        .foregroundStyle(c.yazi)
                        .opacity(0.86)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 13)
                        .overlay(alignment: .leading) { Rectangle().fill(HikayeBoya.bagCizgisi).frame(width: 1) }
                        .padding(.top, 13)
                        .accessibilityLabel(diziMi ? "Bu bölümle bağı: \(e.bag)" : "Bu dönemle bağı: \(e.bag)")
                }
                // Z22a: eserin kimliğiyle (paragraf sırasıyla değil) kitaplığın karşılaştırmasına bağ: Van Gogh'un
                // Tutuklular Çemberi → Doré'nin Newgate gravürüyle yan yana. Doré katalogda yoksa gösterilmez.
                if !e.qid.isEmpty, let bag = KitaplikVerisi.paket?.hikayeBagi(sanatci: hikaye.id, qid: e.qid),
                   depo.katalog?.harita[bag.sid] != nil {
                    Button { Gezgin.shared.git("#/sanatci/\(bag.sid)/baglantilar/karsilastirma") } label: {
                        HStack(spacing: 6) { Text(bag.yazi); Text("→").accessibilityHidden(true) }
                            .font(HikayeYazi.news(17, italik: true))
                            .foregroundStyle(c.yazi)
                            .frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 8)
                    .accessibilityIdentifier("hikaye-kitaplik-bagi")
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 26)
            .padding(.bottom, kapakMi ? 0 : 33)
            .accessibilityElement(children: .contain)
        }
    }

    // MARK: Son

    /// `.son-bolum`: bağlantılı yazılar (dizi bölümünde sonraki bölümler + sanatçı hikâyeleri) ve kaynaklar
    private func son(_ c: HikayeRenk) -> some View {
        let baglar = depo.baglantilar(hikaye)
        let sonrakiBolumler = diziMi ? depo.sonrakiBolumler(hikaye) : []
        let sanatciYazilari = diziMi ? depo.ilgiliSanatciHikayeleri(hikaye) : []
        return VStack(alignment: .leading, spacing: 0) {
            HikayeKurali()
            eylemCubugu(c)
                .padding(.bottom, 34)
            dahaFazlaEser(c)
            if !sonrakiBolumler.isEmpty {
                Text("Sıradaki bölüm")
                    .font(HikayeYazi.news(24, stil: .title2))
                    .foregroundStyle(c.yazi)
                    .padding(.bottom, 16)
                    .accessibilityAddTraits(.isHeader)
                VStack(spacing: 12) {
                    ForEach(sonrakiBolumler) { b in
                        bolumBagKarti(b, c)
                    }
                }
                .padding(.bottom, 34)
            }
            if !sanatciYazilari.isEmpty {
                Text("Sanatçı hikâyeleri")
                    .font(HikayeYazi.news(24, stil: .title2))
                    .foregroundStyle(c.yazi)
                    .padding(.bottom, 16)
                    .accessibilityAddTraits(.isHeader)
                VStack(spacing: 12) {
                    ForEach(sanatciYazilari) { h in bagKarti(h, c) }
                }
                .padding(.bottom, 34)
            }
            if !baglar.isEmpty {
                Text("Bağlantılı yazılar")
                    .font(HikayeYazi.news(24, stil: .title2))
                    .foregroundStyle(c.yazi)
                    .padding(.bottom, 16)
                    .accessibilityAddTraits(.isHeader)
                VStack(spacing: 12) {
                    ForEach(baglar, id: \.sanatci) { b in
                        if let id = b.id, let h = depo.hikaye(id) { bagKarti(h, c) }
                    }
                }
                .padding(.bottom, 34)
            }
            // Z4i: sanatçının Galeri sayfası (eserleri, notları, dönemi)
            let galeridekiler = (diziMi ? hikaye.sanatcilar : [hikaye.id]).filter { depo.sanatci($0) != nil }
            if !galeridekiler.isEmpty {
                Text("Galeride")
                    .font(HikayeYazi.news(24, stil: .title2))
                    .foregroundStyle(c.yazi)
                    .padding(.bottom, 8)
                    .accessibilityAddTraits(.isHeader)
                    .id("galeride")
                VStack(spacing: 0) {
                    ForEach(Array(galeridekiler.enumerated()), id: \.element) { i, sid in
                        sanatciSatiri(sid, son: i == galeridekiler.count - 1, c)
                    }
                }
                .padding(.bottom, 34)
            }
            let kaynaklar = HikayeAkisi.kaynaklar(hikaye)
            if !kaynaklar.isEmpty {
                Text("Kaynaklar").font(HikayeYazi.outfit(13, agirlik: 600)).foregroundStyle(c.pirinc)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(kaynaklar.enumerated()), id: \.offset) { i, k in
                        Button {
                            if let u = URL(string: k.adres) { adresAc(u) }
                        } label: {
                            Text(k.baslik)
                                .font(HikayeYazi.outfit(13.5))
                                .foregroundStyle(c.yazi2)
                                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .overlay(alignment: .bottom) {
                            if i < kaynaklar.count - 1 { Rectangle().fill(c.kenar).frame(height: 1) }
                        }
                        .accessibilityHint("Safari'de açılır")
                    }
                }
                .padding(.top, 4)
            }
            // `.rule` ve "Hikâyelere dön" (paketin okumasının sonu)
            HikayeKurali()
            Button { kapat() } label: {
                HStack(spacing: 9) {
                    HikayeIkon(simge: .geri, boyut: 17, kalinlik: 1.55)
                    Text(diziMi ? "Diziye dön" : "Hikâyelere dön").font(HikayeYazi.outfit(13))
                }
                .foregroundStyle(c.pirinc)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(HikayeBasma())
            .accessibilityIdentifier("hikayelere-don")
        }
    }

    // MARK: Z4e · eylem çubuğu, daha fazla eser

    /// Substack'teki gibi yazının sonunda: Beğen · Sonra oku · Paylaş (Neon 4. tur, `yon-*-okuma-eylem-cubugu`)
    private func eylemCubugu(_ c: HikayeRenk) -> some View {
        let begendi = depo.begenildi(hikaye.id)
        let sonra = depo.sonradaMi(hikaye.id)
        return HStack(spacing: 0) {
            Button {
                Titresim.secim()
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { depo.begen(hikaye.id) }
            } label: {
                eylem(begendi ? "heart.fill" : "heart", begendi ? "Beğendin" : "Beğen", etkin: begendi, c)
            }
            .accessibilityAddTraits(begendi ? .isSelected : [])
            .accessibilityIdentifier("hikaye-begen")
            Button {
                Titresim.secim()
                withAnimation(.easeOut(duration: 0.2)) { depo.sonraOku(hikaye.id) }
            } label: {
                eylem(sonra ? "bookmark.fill" : "bookmark", sonra ? "Listede" : "Sonra oku", etkin: sonra, c)
            }
            .accessibilityAddTraits(sonra ? .isSelected : [])
            ShareLink(item: paylasimMetni) {
                eylem("square.and.arrow.up", "Paylaş", etkin: false, c)
            }
        }
        .buttonStyle(.plain)
        .padding(.vertical, 4)
        .overlay(alignment: .top) { Rectangle().fill(c.kenar).frame(height: 1) }
        .overlay(alignment: .bottom) { Rectangle().fill(c.kenar).frame(height: 1) }
    }

    private func eylem(_ simge: String, _ ad: String, etkin: Bool, _ c: HikayeRenk) -> some View {
        HStack(spacing: 7) {
            Image(systemName: simge).font(.system(size: 16))
            Text(ad).font(HikayeYazi.outfit(14, agirlik: 600))
        }
        .foregroundStyle(etkin ? c.pirinc : c.yazi2)
        .frame(maxWidth: .infinity, minHeight: 48)
        .contentShape(Rectangle())
    }

    private var paylasimMetni: String {
        let s = depo.satir(hikaye)
        return [hikaye.baslik, [s.sanatci, s.yillar].filter { !$0.isEmpty }.joined(separator: " · "), hikaye.altBaslik]
            .filter { !$0.isEmpty }.joined(separator: "\n")
    }

    /// Hikâyede anılmayan öbür eserleri (katalogdan): yatay şerit; dokununca tam ekran
    @ViewBuilder
    private func dahaFazlaEser(_ c: HikayeRenk) -> some View {
        let l = depo.digerEserler(hikaye)
        if !l.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Text("Daha fazla eser")
                    .font(HikayeYazi.news(24, stil: .title2))
                    .foregroundStyle(c.yazi)
                    .accessibilityAddTraits(.isHeader)
                Text("\(depo.sanatciAdi(hikaye.id)): yazıda anılmayan \(l.count) eser")
                    .font(HikayeYazi.outfit(12.5)).foregroundStyle(c.yazi3)
                    .padding(.top, 3).padding(.bottom, 14)
                ScrollView(.horizontal) {
                    LazyHStack(alignment: .top, spacing: 12) {
                        ForEach(Array(l.enumerated()), id: \.offset) { i, e in
                            Button {
                                Titresim.secim()
                                goruntu = GoruntuSecimi(eserler: l, baslangic: i)
                            } label: {
                                VStack(alignment: .leading, spacing: 6) {
                                    UzakGorsel(url: depo.gorselAdresi(e, genislik: 400), icerik: .fill)
                                        .frame(width: 132, height: 164)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    Text(e.gorunenAd).font(HikayeYazi.news(15)).foregroundStyle(c.yazi)
                                        .lineLimit(2).multilineTextAlignment(.leading)
                                        .fixedSize(horizontal: false, vertical: true)
                                    if let y = e.yil {
                                        Text(SiteYazisi.yilYaz(y)).font(HikayeYazi.outfit(11.5)).foregroundStyle(c.yazi3)
                                    }
                                }
                                .frame(width: 132, alignment: .leading)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityElement(children: .combine)
                            .accessibilityHint("Tam ekranda aç")
                        }
                    }
                    .padding(.horizontal, 22)
                }
                .scrollIndicators(.hidden)
                .padding(.horizontal, -22)
            }
            .padding(.bottom, 34)
        }
    }

    /// Yazıdaki esere dokununca: hikâyedeki bütün eserler arasında o eserden
    private func eseriAc(_ hedef: Eser) {
        let l = depo.hikayeEserleri(hikaye)
        guard let i = l.firstIndex(where: { $0.anahtar == hedef.anahtar }) else { return }
        Titresim.secim()
        goruntu = GoruntuSecimi(eserler: l, baslangic: i)
    }

    private func bolumBagKarti(_ b: DiziBolumu, _ c: HikayeRenk) -> some View {
        let s = depo.satir(b.hikaye)
        return Button {
            ac(b.id)
        } label: {
            HStack(spacing: 13) {
                UzakGorsel(url: s.kapak, icerik: .fill, yedek: s.kapakYedek, odak: HikayeDeposu.shared.kapakOdagi(s, varsayilan: [50, 30]))
                    .frame(width: 68, height: 68)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 0) {
                    Text("\(b.sira). bölüm · \(s.sanatci)")
                        .font(HikayeYazi.outfit(12, agirlik: 600)).foregroundStyle(c.pirinc).lineLimit(1)
                    Text(b.baslik)
                        .font(HikayeYazi.news(19, stil: .title3))
                        .foregroundStyle(c.yazi)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 2).padding(.bottom, 3)
                    Text("\(s.okumaDk) dk okuma")
                        .font(HikayeYazi.outfit(12)).foregroundStyle(c.yazi3)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(c.yuzey))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(c.kenar, lineWidth: 1))
            .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("bag-bolum-\(b.id)")
    }

    /// `.bag-kart`: 68'lik kare kapak, pirinç sanatçı adı, Bodoni başlık, yıllar · okuma süresi
    /// Z4i: "Galeride" satırı: baş harf halkası, ad, "Sanatçı sayfası"; Galeri sekmesinde açılır
    private func sanatciSatiri(_ sid: String, son: Bool, _ c: HikayeRenk) -> some View {
        let ad = depo.sanatciAdi(sid)
        return Button { HikayeKoprusu.sanatciSayfasi(sid) } label: {
            HStack(spacing: 13) {
                Text(String(ad.prefix(1))).font(HikayeYazi.news(22)).foregroundStyle(c.pirinc)
                    .frame(width: 44, height: 44)
                    .overlay(Circle().strokeBorder(c.pirinc, lineWidth: 1.3))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(ad).font(HikayeYazi.news(19, stil: .title3)).foregroundStyle(c.yazi)
                    Text("Sanatçı sayfası · eserleri, notları").font(HikayeYazi.outfit(12.5)).foregroundStyle(c.yazi3)
                }
                Spacer(minLength: 4)
                HikayeIkon(simge: .ileri, boyut: 15, kalinlik: 1.8).foregroundStyle(c.yazi3)
            }
            .frame(minHeight: 64)
            .overlay(alignment: .bottom) { if !son { Rectangle().fill(c.kenar).frame(height: 1) } }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint("Galeri'de açılır")
        .accessibilityIdentifier("galeride-\(sid)")
    }

    private func bagKarti(_ h: SanatciHikayesi, _ c: HikayeRenk) -> some View {
        let s = depo.satir(h)
        return Button {
            ac(h.id)
        } label: {
            HStack(spacing: 13) {
                UzakGorsel(url: s.kapak, icerik: .fill, yedek: s.kapakYedek, odak: HikayeDeposu.shared.kapakOdagi(s, varsayilan: [50, 30]))
                    .frame(width: 68, height: 68)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 0) {
                    Text(s.sanatci).font(HikayeYazi.outfit(12, agirlik: 600)).foregroundStyle(c.pirinc)
                    Text(h.baslik)
                        .font(HikayeYazi.news(19, stil: .title3))
                        .foregroundStyle(c.yazi)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 2).padding(.bottom, 3)
                    Text([s.yillar, "\(s.okumaDk) dk okuma"].filter { !$0.isEmpty }.joined(separator: " · "))
                        .font(HikayeYazi.outfit(12)).foregroundStyle(c.yazi3)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(c.yuzey))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(c.kenar, lineWidth: 1))
            .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("bag-\(h.id)")
    }

    // MARK: Okuma yeri

    /// Ekranın üstündeki bloğa göre okunan paragraf (o bloğun ya da ondan önceki son paragrafın numarası)
    private func ekrandakiParagraf() -> Int {
        guard let g = gorunen else { return 0 }
        if g == "son" { return max(0, gosterilen.paragraflar.count - 1) }
        var son = 0
        for b in bloklar {
            if case .paragraf(let no, _) = b { son = no }
            if kimlik(b) == g { return son }
        }
        return 0
    }

    private func yeriYaz(sonda: Bool) {
        guard !(kisa && !dinleme) else { return }
        let p = ekrandakiParagraf()
        let onceki = depo.yer(hikaye.id)
        let y = HikayeAkisi.ilerle(onceki, paragraf: p, toplam: hikaye.paragraflar.count, sonda: sonda)
        if sonda && onceki?.bitti != true { Titresim.dogru() }
        depo.yerYaz(hikaye.id, y)
    }
}


/// Z4e: tam ekranda açılacak eserler
struct GoruntuSecimi: Identifiable {
    let id = UUID()
    let eserler: [Eser]
    let baslangic: Int
}


/// `.first:first-letter`: girişin ilk paragrafı 3,4 em büyük ilk harfle (#b27848, solda; metin harfin yanından akar,
/// altından sürer). SwiftUI `Text` harfin çevresinden akamadığı için TextKit dışlama yoluyla.
struct BuyukHarfliParagraf: UIViewRepresentable {
    let harf: String
    let metin: String
    let font: UIFont
    let harfFont: UIFont
    /// Satır yüksekliği (pt)
    let satir: CGFloat
    let renk: UIColor
    let harfRengi: UIColor

    func makeUIView(context: Context) -> Gorunum { Gorunum() }

    func updateUIView(_ v: Gorunum, context: Context) {
        v.kur(self)
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: Gorunum, context: Context) -> CGSize? {
        let w = proposal.width ?? 320
        guard w.isFinite, w > 0 else { return nil }
        return CGSize(width: w, height: uiView.yukseklik(genislik: w))
    }

    /// TextKit ile kendisi çizer: iç içe kaydırma görünümü (`UITextView`) dış kaydırmayı şaşırtmasın
    final class Gorunum: UIView {
        private let depo = NSTextStorage()
        private let yerlesim = NSLayoutManager()
        private let kap = NSTextContainer(size: CGSize(width: 320, height: CGFloat.greatestFiniteMagnitude))
        private let ilk = UILabel()
        private var harfAlani = CGSize.zero

        override init(frame: CGRect) {
            super.init(frame: frame)
            kap.lineFragmentPadding = 0
            yerlesim.addTextContainer(kap)
            depo.addLayoutManager(yerlesim)
            backgroundColor = .clear
            isOpaque = false
            contentMode = .redraw
            isUserInteractionEnabled = false
            addSubview(ilk)
            isAccessibilityElement = true
            accessibilityTraits = .staticText
        }

        required init?(coder: NSCoder) { nil }

        func kur(_ p: BuyukHarfliParagraf) {
            let stil = NSMutableParagraphStyle()
            stil.minimumLineHeight = p.satir
            stil.maximumLineHeight = p.satir
            let kayma = (p.satir - p.font.lineHeight) / 2
            depo.setAttributedString(NSAttributedString(string: p.metin, attributes: [
                .font: p.font, .foregroundColor: p.renk, .paragraphStyle: stil, .baselineOffset: max(0, kayma) / 2,
            ]))
            ilk.attributedText = NSAttributedString(string: p.harf, attributes: [
                .font: p.harfFont, .foregroundColor: p.harfRengi,
            ])
            ilk.sizeToFit()
            // Harf yaklaşık üç satır kaplar; sağında 8 pt boşluk
            let satirSayisi = max(2, ceil((p.harfFont.capHeight + p.font.descender.magnitude) / p.satir))
            harfAlani = CGSize(width: ceil(ilk.bounds.width) + 8, height: satirSayisi * p.satir)
            kap.exclusionPaths = [UIBezierPath(rect: CGRect(origin: .zero, size: harfAlani))]
            accessibilityLabel = p.harf + p.metin
            setNeedsLayout()
            setNeedsDisplay()
        }

        func yukseklik(genislik w: CGFloat) -> CGFloat {
            kap.size = CGSize(width: w, height: .greatestFiniteMagnitude)
            yerlesim.ensureLayout(for: kap)
            let h = yerlesim.usedRect(for: kap).height
            return max(ceil(h), harfAlani.height)
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            kap.size = CGSize(width: bounds.width, height: .greatestFiniteMagnitude)
            // Harfin büyük harf yüksekliği ilk satırın tepesinden başlar
            let f = ilk.font ?? UIFont.systemFont(ofSize: 60)
            let ust = -(f.ascender - f.capHeight) + 4
            ilk.frame = CGRect(x: 0, y: ust, width: ilk.bounds.width, height: ilk.bounds.height)
            setNeedsDisplay()
        }

        override func draw(_ rect: CGRect) {
            let aralik = yerlesim.glyphRange(for: kap)
            yerlesim.drawBackground(forGlyphRange: aralik, at: .zero)
            yerlesim.drawGlyphs(forGlyphRange: aralik, at: .zero)
        }
    }
}

/// Z20 · Atlas-Ek-Calismalar 03 · Atlas-Hikaye-Sade.js: okuma açılırken kapak soldan kitap kapağı gibi açılır, baş
/// satırları sırayla yükselir, metin ardından belirir. Yalnız açılışta, bir kez; hareket azaltılmışsa hiç.
enum HikayeAcilisi {
    /// `cubic-bezier(.22,.68,.18,1)`
    static func egri(_ sure: Double) -> Animation { .timingCurve(0.22, 0.68, 0.18, 1, duration: sure) }

    struct Bas: ViewModifier {
        let acik: Bool
        let sira: Int
        let yok: Bool
        func body(content: Content) -> some View {
            content
                .opacity(acik ? 1 : 0)
                .offset(y: acik ? 0 : 15)
                .animation(yok ? nil : HikayeAcilisi.egri(0.41).delay(0.135 + Double(sira) * 0.075), value: acik)
        }
    }

    /// `.hk-okuma-kapak`: `perspective(1000px) rotateY(-51deg)`, sol kenardan; parlaklık .45, saydamlık .35 → 750 ms
    struct Kapak: ViewModifier {
        let acik: Bool
        let yok: Bool
        func body(content: Content) -> some View {
            content
                .overlay { Color.black.opacity(acik ? 0 : 0.55).allowsHitTesting(false) }
                .opacity(acik ? 1 : 0.35)
                .rotation3DEffect(.degrees(acik ? 0 : -51), axis: (x: 0, y: 1, z: 0), anchor: .leading, perspective: 0.4)
                .animation(yok ? nil : HikayeAcilisi.egri(0.75), value: acik)
        }
    }
}
