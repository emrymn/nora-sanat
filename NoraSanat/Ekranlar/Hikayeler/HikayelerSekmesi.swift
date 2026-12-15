// Z8 · Hikâyeler yeni tasarımı (Atlas-Hikayeler-Claude paketi; Emre onayladı; Kaynak/Hikayeler.css, Hikayeler.js,
// 01-Ana-Sayfa.jpg, 02-Raf.jpg): ekranın %62'si yükseklikte yana kayan tablo kapağı (motifli), altında kâğıt: Devam et,
// "Sanatçı hikâyeleri" kitap rafı, "Hikâye dizileri" afişleri, dönem rafları. Kaydedilenler ve arama üstteki düğmelerde.
// Sekme paketin kâğıt renkleriyle boyanır (`HikayeKagidi`; Gece temasında paketin gece kâğıdı).
// Z4g: Emre'nin isteği: üstte Çalış'taki gibi durum çubuğunun altına uzanan tam ekran öne çıkanlar (yana kaydırılan
// 5 bitirilmemiş en yeni yazı), altta Devam et şeridi ve Bütün hikâyeler iki sütunlu ızgarası.
// Z4f: ana ekran bütün hikâyelerin kapak ızgarası (Emre: "bütün hikâyeler gözüksün"); Z4e'nin öne çıkanları ve arşivi kalktı.
// Z4b · Hikâyeler sekmesi (yeni; sitede yok). Tasarım: Neon "Yön 2 · Substack Minimal" (Emre seçti; dal
// neon/hikayeler-tasarim-3, PR #75, birleştirilmedi): tasarim/hikayeler-3/yon-2.html (`.sub-ust`, `.sub-akis`,
// `.sub-yazi`), ortak.css, goruntuler/yon-2-ana-{gece,gunduz}.png. Emre'nin değişikliği: "Ben" çubukta değil, sağ üstteki
// kişi düğmesinde (Yön 2'nin ayrı yuvarlak Ben kapsülü yok).
import NoraCekirdek
import SwiftUI

/// Hikâyeler sitede yok: hep yerli
enum HikayelerGecisi {
    static var sekmeler: Set<Sekme> { [.hikayeler] }
}

/// Z4h: Hikâyeler gezinti rotaları (sanatçı yazısı, dizi sayfası, dizi bölümü)
enum HikayeRota: Hashable {
    case yazi(String)
    case dizi(String)
    case bolum(String)
    /// Z4m: bir dönem rafının tamamı (`HikayeRafi.rawValue`)
    case raf(String)
    /// Z4m: bütün hikâyeler, dönem başlıklarıyla
    case tumu
    /// Z8: kaydedilenler (ayraçla sonra okunacaklar ve beğenilenler)
    case kaydedilenler
}

struct HikayelerSekmesi: View {
    @Environment(KabukDurumu.self) private var kabuk
    @Environment(TemaDeposu.self) private var tema
    @State private var depo = HikayeDeposu.shared
    /// Açık sayfalar (yazı, dizi ya da dizi bölümü)
    @State private var yol: [HikayeRota] = []
    @State private var aramaAcik = false
    @State private var basaDon = 0

    var body: some View {
        let kagit = HikayeKagidi.depo(gece: tema.renkler.koyu)
        NavigationStack(path: $yol) {
            Group {
                switch depo.durum {
                case .hazir:
                    HikayeAna(ac: ac, diziAc: diziAc, listeAc: listeAc, aramaAcik: $aramaAcik, basaDon: basaDon)
                case .yukleniyor:
                    ProgressView("Hikâyeler hazırlanıyor…")
                        .font(HikayeYazi.outfit(15)).foregroundStyle(Color(kagit.renkler.murekkep2))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color(kagit.renkler.zemin).ignoresSafeArea())
                case .yok:
                    VStack(spacing: 16) {
                        Text("Hikâyeler yüklenemedi.").font(HikayeYazi.outfit(15)).foregroundStyle(Color(kagit.renkler.murekkep2))
                        Button("Yeniden dene") { Task { await depo.yukle(zorla: true) } }.buttonStyle(HapDugme())
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(kagit.renkler.zemin).ignoresSafeArea())
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: HikayeRota.self) { rota in
                Group {
                    switch rota {
                    case .yazi(let id):
                        if let h = depo.yaziVeyaBolum(id) {
                            HikayeOkuma(hikaye: h, ac: ac)
                        } else {
                            Color(kagit.renkler.zemin).ignoresSafeArea()
                        }
                    case .dizi(let id):
                        if let d = depo.dizi(id) {
                            DiziSayfasi(dizi: d, bolumAc: bolumAc)
                        } else {
                            Color(kagit.renkler.zemin).ignoresSafeArea()
                        }
                    case .bolum(let id):
                        if let b = depo.diziBolumu(id) {
                            HikayeOkuma(hikaye: b.hikaye, ac: ac)
                        } else {
                            Color(kagit.renkler.zemin).ignoresSafeArea()
                        }
                    case .raf(let id):
                        if let g = depo.raf(id) {
                            HikayeListeSayfasi(baslik: g.raf.ad, ust: g.raf.alt, gruplar: [(nil, g.hikayeler)], ac: ac)
                        } else {
                            Color(kagit.renkler.zemin).ignoresSafeArea()
                        }
                    case .tumu:
                        HikayeListeSayfasi(baslik: "Sanatçı hikâyeleri", ust: "\(depo.hikayeler.count) sanatçı hikâyesi, dönem sırasıyla",
                                           gruplar: depo.raflar.map { ($0.raf.ad, $0.hikayeler) }, ac: ac)
                    case .kaydedilenler:
                        HikayeKaydedilenler(ac: ac)
                    }
                }
                .toolbar(.hidden, for: .navigationBar)
            }
        }
        .environment(kagit)
        // Okurken ve dizi sayfasında çubuk yok: altta çalar durur
        .sekmeCubuguGizli(!yol.isEmpty, sekme: .hikayeler)
        .task {
            await depo.yukle()
            // Kapakların kırpma odakları (gorsel_odak.json); gelince kapaklar odağa kayar
            await GorselOdaklari.shared.yukle()
            #if DEBUG
            HikayeProva.sekmeAcildi()
            // CI: `-hikayeListe tumu|kaydedilenler|<raf>` liste sayfasını açar; eski `-hikayeSuzgec begendiklerim|sonraOku`
            // (süzgeç hapları Z8'de kalktı) Kaydedilenler'i açar
            if let l = NoraSanatApp.arguman("-hikayeListe") {
                yol = [l == "tumu" ? .tumu : (l == "kaydedilenler" ? .kaydedilenler : .raf(l))]
            } else if NoraSanatApp.arguman("-hikayeSuzgec") != nil {
                yol = [.kaydedilenler]
            }
            #endif
        }
        .onChange(of: kabuk.yerliAdres[.hikayeler], initial: true) { _, adres in
            guard let adres else { return }
            if let id = HikayeAdresi.sanatci(adres) {
                let hedef = HikayeRota.yazi(id)
                if yol.last != hedef { yol = [hedef] }
            } else if let dy = HikayeAdresi.diziYolu(adres) {
                if let bid = dy.bolum {
                    yol = [.dizi(dy.dizi), .bolum(bid)]
                } else {
                    yol = [.dizi(dy.dizi)]
                }
            } else {
                yol = []
            }
            kabuk.adresIslendi(.hikayeler)
        }
        .onChange(of: kabuk.yenidenDokunma[.hikayeler]) { _, _ in
            // Açık sekmeye yeniden dokunma: alt sayfadan ana ekrana, ana ekranda en başa
            if !yol.isEmpty { yol = [] } else { basaDon += 1 }
        }
    }

    private func ac(_ id: String) {
        Titresim.secim()
        if depo.diziBolumu(id) != nil {
            yol.append(.bolum(id))
        } else {
            yol.append(.yazi(id))
        }
    }

    private func diziAc(_ id: String) {
        Titresim.secim()
        yol.append(.dizi(id))
    }

    private func listeAc(_ r: HikayeRota) {
        Titresim.secim()
        yol.append(r)
    }

    private func bolumAc(_ id: String) {
        Titresim.secim()
        yol.append(.bolum(id))
    }
}

// MARK: - Ana ekran

/// Z8 (paket `main`): üstte `#hero` (ekranın %62'si, 430–690 pt): yana kayan öne çıkan hikâyeler, tablo kapağı ve
/// motifi, sanatçı · başlık (son sözcük eğik), "Oku · n dk", ince sayfa çizgileri; altında `#paper` kâğıt: Devam et
/// (`#resume`), "Sanatçı hikâyeleri" kitap rafı (`#books`), "Hikâye dizileri" afişleri (`#series`), dönem rafları.
/// Kapak değişince kapaktaki motif, kâğıdın halesi ve gravürleri birlikte değişir (`ink` 1,25 sn).
struct HikayeAna: View {
    let ac: (String) -> Void
    let diziAc: (String) -> Void
    let listeAc: (HikayeRota) -> Void
    @Binding var aramaAcik: Bool
    let basaDon: Int

    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketAz
    @State private var depo = HikayeDeposu.shared
    @State private var calar = HikayeCalari.shared
    @State private var ustCubukAcik = false
    @State private var oneCikanId: String?
    @State private var otomatikDurdu = false
    /// İlk açılışta kapak yerine oturur, yazılar yükselir (`reveal`, `rise`)
    @State private var acildi = false
    /// Kâğıdın hikâyesi, motifi ve renkleri birlikte değişir (renk tablodan gelince)
    @State private var zemin: KagitSecimi?

    struct KagitSecimi: Equatable {
        let id: String
        let tur: MotifTuru
        let renk: MotifRenkleri
    }

    /// Öne çıkanlar: en yeni, bitirilmemiş en çok 5 yazı (hepsi bitmişse en yeni 5'e düşer)
    private var oneCikanListe: [SanatciHikayesi] {
        let l = depo.oneCikanlar
        return l.isEmpty ? Array(depo.enYeni.prefix(5)) : l
    }

    private var aktif: SanatciHikayesi? {
        let l = oneCikanListe
        if let id = oneCikanId, let h = l.first(where: { $0.id == id }) { return h }
        return l.first
    }

    private var hareketKapali: Bool { HareketAzaltildi.mi(sistemHareketAz, tema) }
    private var otomatikAcik: Bool { !otomatikDurdu && !hareketKapali }

    var body: some View {
        let r = tema.renkler
        GeometryReader { geo in
            let ust = geo.safeAreaInsets.top
            let genislik = geo.size.width
            let ekran = geo.size.height + geo.safeAreaInsets.top + geo.safeAreaInsets.bottom
            let kapakYuksekligi = CGFloat(HikayeTasarimi.kapakYuksekligi(ekran: Double(ekran)))
            let kenar = CGFloat(HikayeTasarimi.kenarPayi(ekran: Double(genislik)))
            ZStack(alignment: .top) {
                ScrollViewReader { kaydir in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {
                            Color.clear.frame(height: 0).id("ust")
                            kapak(ust: ust, genislik: genislik, yukseklik: kapakYuksekligi, kenar: kenar)
                            VStack(alignment: .leading, spacing: 0) {
                                devamEt(kenar: kenar).id("devam")
                                sanatciRafi(kenar: kenar, ekran: genislik)
                                diziler(kenar: kenar).id("diziler")
                                donemler(kenar: kenar, ekran: genislik)
                                Color.clear.frame(height: calar.acik ? 120 : 44)
                            }
                            .frame(width: genislik, alignment: .leading)
                            .background(alignment: .top) {
                                if let z = zemin {
                                    HikayeKagitZemini(anahtar: z.id, tur: z.tur, renk: z.renk)
                                } else {
                                    Color(r.zemin)
                                }
                            }
                        }
                    }
                    .ignoresSafeArea(.container, edges: .top)
                    .scrollIndicators(.hidden)
                    .onChange(of: basaDon) { _, _ in
                        withAnimation(hareketKapali ? nil : .easeOut(duration: 0.35)) {
                            kaydir.scrollTo("ust", anchor: .top)
                        }
                    }
                    #if DEBUG
                    .task {
                        // CI: `-hikayeRaflar` dönem raflarına, `-hikayeDevam` Devam et'e, `-hikayeAsagi` rafa ve dizilere kayar
                        let args = CommandLine.arguments
                        let hedef: (String, UnitPoint)?
                        if args.contains("-hikayeRaflar") {
                            hedef = ("butun-hikayeler", UnitPoint(x: 0.5, y: 0.12))
                        } else if args.contains("-hikayeDevam") {
                            hedef = ("devam", UnitPoint(x: 0.5, y: 0.3))
                        } else if args.contains("-hikayeAsagi") {
                            // Afişler ekrandan uzun: önce bölüme, çizilince başlığına (yapışkan çubuğun altında)
                            hedef = ("diziler-basi", UnitPoint(x: 0.5, y: 0.16))
                        } else {
                            hedef = nil
                        }
                        guard let hedef else { return }
                        try? await Task.sleep(for: .milliseconds(900))
                        if hedef.0 == "diziler-basi" {
                            kaydir.scrollTo("diziler", anchor: .top)
                            try? await Task.sleep(for: .milliseconds(500))
                        }
                        withAnimation(.easeOut(duration: 0.25)) { kaydir.scrollTo(hedef.0, anchor: hedef.1) }
                    }
                    #endif
                }

                if ustCubukAcik {
                    ustCubuk(kenar: kenar)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .coordinateSpace(name: "hikaye-kaydir")
        }
        .background(Color(r.zemin).ignoresSafeArea())
        .overlay {
            if aramaAcik {
                HikayeArama(kapat: { withAnimation(.easeOut(duration: 0.2)) { aramaAcik = false } }) { id in
                    aramaAcik = false
                    ac(id)
                }
                .transition(.opacity.combined(with: .offset(y: 16)))
            }
        }
        .onAppear {
            guard !acildi else { return }
            if hareketKapali { acildi = true } else { withAnimation(.kapakAcilisi) { acildi = true } }
        }
        // Kâğıdın halesi: paketin üç sanatçısında paketteki renkler, öbürlerinde kapak tablosunun baskın rengi
        .task(id: aktif?.id ?? "") {
            guard let h = aktif ?? depo.enYeni.first else { return }
            let tur = depo.motif(h)
            var renk = HikayeMotifi.renkler(tur)
            if !HikayeMotifi.paketRengiVar(h.id), let c = await TabloRengi.cift(depo.kapakAdresi(h, genislik: 400)) {
                renk = HikayeMotifi.renkler(tablo: c.birinci)
            }
            guard !Task.isCancelled else { return }
            zemin = KagitSecimi(id: h.id, tur: tur, renk: renk)
        }
        .task(id: "\(otomatikAcik)|\(oneCikanListe.map(\.id).joined(separator: ","))") {
            let l = oneCikanListe
            if oneCikanId == nil || !l.contains(where: { $0.id == oneCikanId }) {
                oneCikanId = l.first?.id
            }
            guard otomatikAcik, l.count > 1 else { return }
            while !Task.isCancelled && !otomatikDurdu {
                try? await Task.sleep(for: .seconds(8))
                guard !Task.isCancelled, !otomatikDurdu else { break }
                let guncel = oneCikanListe
                guard guncel.count > 1 else { break }
                let simdiki = oneCikanId ?? guncel[0].id
                let sira = guncel.firstIndex { $0.id == simdiki } ?? 0
                withAnimation(.easeInOut(duration: 0.45)) {
                    oneCikanId = guncel[(sira + 1) % guncel.count].id
                }
            }
        }
    }

    // MARK: Kapak

    @ViewBuilder
    private func kapak(ust: CGFloat, genislik: CGFloat, yukseklik: CGFloat, kenar: CGFloat) -> some View {
        let liste = oneCikanListe
        if liste.isEmpty {
            HStack(spacing: 6) {
                Text("Hikâyeler")
                    .font(HikayeYazi.news(28, stil: .largeTitle))
                    .foregroundStyle(Color(tema.renkler.murekkep))
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                kaydetDugmesi(kapakUstu: false)
                aramaDugmesi(kapakUstu: false)
                BenDugmesi()
            }
            .padding(.leading, kenar)
            .padding(.trailing, kenar - 4)
            .padding(.top, ust + 8)
            .padding(.bottom, 10)
        } else {
            ZStack(alignment: .topLeading) {
                HikayeBoya.kapakKoyu

                ScrollView(.horizontal) {
                    HStack(spacing: 0) {
                        ForEach(liste) { h in
                            kapakSayfasi(h, genislik: genislik, yukseklik: yukseklik, kenar: kenar)
                                .id(h.id)
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.paging)
                .scrollPosition(id: $oneCikanId)
                .scrollIndicators(.hidden)
                .simultaneousGesture(
                    DragGesture(minimumDistance: 6).onChanged { v in
                        if abs(v.translation.width) > 4 { otomatikDurdu = true }
                    }
                )

                // `#hero > .engraving`: genişlik %49, sağda -%8, altta %11; solu silik (`mask-image`), %48 saydam
                if let h = aktif {
                    MotifCizim(tur: depo.motif(h), renk: HikayeBoya.kapakMotif)
                        .frame(width: genislik * 0.49)
                        .mask {
                            LinearGradient(stops: [.init(color: .clear, location: 0.03), .init(color: .black, location: 0.62)],
                                           startPoint: .leading, endPoint: .trailing)
                        }
                        .opacity(0.48)
                        .modifier(IlkMurekkep(etkin: !hareketKapali))
                        .id("kapak-motif-\(h.id)")
                        .frame(width: genislik, height: yukseklik * 0.89, alignment: .bottomTrailing)
                        .offset(x: genislik * 0.08)
                        .allowsHitTesting(false)
                }

                // `main header`: "Hikâyeler", kaydedilenler, arama ve Ben (koyu buzlu cam)
                HStack(spacing: 4) {
                    Text("Hikâyeler")
                        .font(HikayeYazi.news(28, stil: .largeTitle))
                        .foregroundStyle(HikayeBoya.kapakYazi)
                        .shadow(color: .black.opacity(0.53), radius: 4.5, y: 1)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 8)
                    kaydetDugmesi(kapakUstu: true)
                    aramaDugmesi(kapakUstu: true)
                    BenDugmesi(kapakUstu: true)
                }
                .padding(.leading, kenar)
                .padding(.trailing, kenar - 4)
                .padding(.top, ust + 6)
                .frame(width: genislik, alignment: .leading)
                .opacity(ustCubukAcik ? 0 : 1)
                .allowsHitTesting(!ustCubukAcik)
                .accessibilityHidden(ustCubukAcik)

                // `footer`: Oku · n dk (ve dinle), sağda sayfa çizgileri; altta 25
                kapakAltligi(liste)
                    .padding(.horizontal, kenar)
                    .padding(.bottom, 25)
                    .frame(width: genislik, height: yukseklik, alignment: .bottom)

                // `#hero:after`: altta 1 pt'lik altın çizgi
                LinearGradient(colors: [.clear, Color(red: 0.835, green: 0.671, blue: 0.412), .clear],
                               startPoint: .leading, endPoint: .trailing)
                    .frame(width: genislik, height: 1)
                    .frame(width: genislik, height: yukseklik, alignment: .bottom)
                    .allowsHitTesting(false)

                // Kapak tamamen kayınca kâğıt renkli ince üst çubuk açılır
                Color.clear
                    .frame(width: genislik, height: yukseklik)
                    .allowsHitTesting(false)
                    .onGeometryChange(for: Bool.self) { proxy in
                        proxy.frame(in: .named("hikaye-kaydir")).maxY < ust + 56
                    } action: { acik in
                        guard acik != ustCubukAcik else { return }
                        withAnimation(hareketKapali ? nil : .easeOut(duration: 0.2)) { ustCubukAcik = acik }
                    }
            }
            .frame(width: genislik, height: yukseklik)
            .clipped()
        }
    }

    /// Bir kapak sayfası: tablo (odak %50 %35, açılışta 1,055'ten yerine), karartma, sanatçı ve başlık
    private func kapakSayfasi(_ h: SanatciHikayesi, genislik: CGFloat, yukseklik: CGFloat, kenar: CGFloat) -> some View {
        let s = depo.satir(h)
        let oynar = !hareketKapali
        let yerlesti = !oynar || (acildi && h.id == aktif?.id)
        let boy = CGFloat(HikayeTasarimi.olcekli(Double(genislik), enAz: 34, vw: 10.5, enCok: 51))
        return ZStack(alignment: .bottomLeading) {
            Button {
                otomatikDurdu = true
                ac(h.id)
            } label: {
                ZStack {
                    HikayeBoya.kapakKoyu
                    // Tam ekran kapak en büyük kopyadan (1280 px büyütülünce bulanıklaşıyordu); açılmazsa 1280 px
                    UzakGorsel(url: s.kapakBuyuk ?? s.kapak, icerik: .fill, yedek: s.kapakBuyuk == nil ? s.kapakYedek : s.kapak,
                               odak: depo.kapakOdagi(s, varsayilan: [50, 35]))
                        .frame(width: genislik, height: yukseklik)
                        .scaleEffect(yerlesti ? 1 : 1.055)
                        .animation(oynar ? .kapakAcilisi : nil, value: yerlesti)
                    // `.cover:after`
                    LinearGradient(stops: [
                        .init(color: Color(red: 0.063, green: 0.051, blue: 0.039).opacity(0.4), location: 0),
                        .init(color: .clear, location: 0.32),
                        .init(color: Color(red: 0.067, green: 0.055, blue: 0.035).opacity(0.063), location: 0.43),
                        .init(color: Color(red: 0.086, green: 0.059, blue: 0.035).opacity(0.85), location: 0.79),
                        .init(color: Color(red: 0.098, green: 0.075, blue: 0.055).opacity(0.99), location: 1),
                    ], startPoint: .top, endPoint: .bottom)
                }
                .frame(width: genislik, height: yukseklik)
                .clipped()
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(s.sanatci): \(h.baslik)")
            .accessibilityHint("Hikâyeyi açar")
            .accessibilityIdentifier("one-cikan-\(h.id)")

            // `.copy`: çizgili sanatçı adı (altın), başlık (Newsreader, son sözcük eğik), en çok %82 genişlik
            Button {
                otomatikDurdu = true
                ac(h.id)
            } label: {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 11) {
                        Rectangle().fill(HikayeBoya.altin).frame(width: 28, height: 1)
                        HikayeKucukYazi(metin: s.sanatci, renk: HikayeBoya.altin)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .shadow(color: .black.opacity(0.9), radius: 2, y: 1)
                    HikayeYazi.egikSonlu(h.baslik, boy, stil: .largeTitle)
                        .tracking(-1.35)
                        .hikayeSatir(HikayeYazi.uiNews(boy, stil: .largeTitle), 1.02)
                        .foregroundStyle(Color(red: 1, green: 0.976, blue: 0.925))
                        .multilineTextAlignment(.leading)
                        .lineLimit(4)
                        .minimumScaleFactor(0.7)
                        .shadow(color: .black.opacity(0.3), radius: 6, y: 1)
                        .padding(.top, 14)
                }
                .frame(maxWidth: (genislik - 2 * kenar) * 0.82, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHidden(true)
            .padding(.leading, kenar)
            .padding(.bottom, 76)
            .offset(y: yerlesti ? 0 : 16)
            .opacity(yerlesti ? 1 : 0)
            .animation(oynar ? .easeOut(duration: 0.72).delay(0.12) : nil, value: yerlesti)
        }
        .frame(width: genislik, height: yukseklik)
    }

    private func kapakAltligi(_ liste: [SanatciHikayesi]) -> some View {
        HStack(alignment: .center, spacing: 8) {
            if let h = aktif {
                let s = depo.satir(h)
                let yarim = depo.yer(h.id)?.yarim == true
                Button {
                    otomatikDurdu = true
                    ac(h.id)
                } label: {
                    HStack(spacing: 9) {
                        HikayeIkon(simge: .kitap, boyut: 18, kalinlik: 1.55)
                        Text("\(yarim ? "Devam et" : "Oku") · \(s.okumaDk) dk")
                            .font(HikayeYazi.outfit(15))
                            .lineLimit(1)
                    }
                    .foregroundStyle(HikayeBoya.okuYazi)
                    .padding(.horizontal, 19)
                    .frame(height: 44)
                    .background(Capsule().fill(HikayeBoya.okuZemin))
                    .contentShape(Capsule())
                }
                .buttonStyle(HikayeBasma())
                .accessibilityLabel("\(h.baslik): \(yarim ? "devam et" : "oku"), \(s.okumaDk) dakika")
                .accessibilityIdentifier("one-cikan-oku-\(h.id)")

                if depo.dinlenebilir(h) {
                    Button {
                        otomatikDurdu = true
                        Titresim.secim()
                        calar.baslat(h)
                        calar.tamEkran = true
                    } label: {
                        HikayeIkon(simge: .kulaklik, boyut: 19, kalinlik: 1.6)
                    }
                    .buttonStyle(HikayeKapakDugmesi())
                    .accessibilityLabel("\(h.baslik) hikâyesini dinle")
                    .accessibilityIdentifier("one-cikan-dinle-\(h.id)")
                }
            }
            Spacer(minLength: 8)
            if liste.count > 1 { sayfaCizgileri(liste) }
        }
    }

    /// `#dots`: 19 pt'lik ince çizgiler (seçili altın); dokununca o kapak
    private func sayfaCizgileri(_ liste: [SanatciHikayesi]) -> some View {
        let sira = liste.firstIndex { $0.id == aktif?.id } ?? 0
        return HStack(spacing: 5) {
            ForEach(Array(liste.enumerated()), id: \.element.id) { i, h in
                Button { sec(h.id) } label: {
                    Rectangle()
                        .fill(i == sira ? HikayeBoya.altin : Color.white.opacity(0.33))
                        .frame(width: 19, height: 2)
                        .frame(width: 19, height: 40)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .animation(hareketKapali ? nil : .easeOut(duration: 0.2), value: sira)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Öne çıkan hikâyeler, \(sira + 1) / \(liste.count)")
        .accessibilityAdjustableAction { yon in
            switch yon {
            case .increment: sec(liste[(sira + 1) % liste.count].id)
            case .decrement: sec(liste[(sira - 1 + liste.count) % liste.count].id)
            @unknown default: break
            }
        }
        .accessibilityIdentifier("one-cikan-noktalar")
    }

    private func sec(_ id: String) {
        otomatikDurdu = true
        Titresim.secim()
        withAnimation(hareketKapali ? nil : .easeInOut(duration: 0.35)) { oneCikanId = id }
    }

    /// Kapak kayınca: kâğıt renkli buzlu ince çubuk
    private func ustCubuk(kenar: CGFloat) -> some View {
        let r = tema.renkler
        return HStack(spacing: 4) {
            Text("Hikâyeler")
                .font(HikayeYazi.news(22, stil: .title2))
                .foregroundStyle(Color(r.murekkep))
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            kaydetDugmesi(kapakUstu: false)
            aramaDugmesi(kapakUstu: false)
            BenDugmesi()
        }
        .padding(.leading, kenar)
        .padding(.trailing, kenar - 4)
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity)
        .background {
            ZStack(alignment: .bottom) {
                Rectangle().fill(.ultraThinMaterial)
                Rectangle().fill(Color(r.sekmeZemin))
                Rectangle().fill(Color(r.notrKenar)).frame(height: 1)
            }
            .ignoresSafeArea(edges: .top)
        }
    }

    @ViewBuilder
    private func kaydetDugmesi(kapakUstu: Bool) -> some View {
        let d = Button { listeAc(.kaydedilenler) } label: { HikayeIkon(simge: .kaydet, boyut: 21, kalinlik: 1.55) }
            .accessibilityLabel("Kaydedilenler")
            .accessibilityIdentifier("hikaye-kaydedilenler")
        if kapakUstu { d.buttonStyle(HikayeKapakDugmesi()) } else { d.buttonStyle(HikayeCamDugme()) }
    }

    @ViewBuilder
    private func aramaDugmesi(kapakUstu: Bool) -> some View {
        let d = Button {
            withAnimation(.easeOut(duration: 0.25)) { aramaAcik = true }
        } label: { HikayeIkon(simge: .ara, boyut: 21, kalinlik: 1.55) }
            .accessibilityLabel("Ara")
            .accessibilityIdentifier("hikaye-ara")
        if kapakUstu { d.buttonStyle(HikayeKapakDugmesi()) } else { d.buttonStyle(HikayeCamDugme()) }
    }

    // MARK: Kâğıt

    /// `#resume`: kalınan hikâyeler (okuma ya da dinleme), `.item` satırı "Devam et · %34"
    @ViewBuilder
    private func devamEt(kenar: CGFloat) -> some View {
        let l = depo.devamEt
        if !l.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(l, id: \.hikaye.id) { d0 in
                    // Z15b: dinleme kapalıyken dinlemede kalınan yazı okumaya açılır
                    let d = Self.sessizse(d0)
                    let s = depo.satir(d.hikaye)
                    let oran = d.dinleme ? dinlemeOrani(d) : d.yer.oran
                    let yuzde = Int((min(1, max(0, oran)) * 100).rounded())
                    HikayeSatirOgesi(kapak: s.kapak, yedek: s.kapakYedek, odak: HikayeDeposu.shared.kapakOdagi(s, varsayilan: [50, 28]),
                                     ust: "\(d.dinleme ? "Dinlemeye devam" : "Devam et") · %\(yuzde)",
                                     baslik: d.hikaye.baslik, ilerleme: oran, kimlik: "devam-\(d.hikaye.id)") {
                        Titresim.secim()
                        if d.dinleme {
                            calar.baslat(d.hikaye)
                            calar.tamEkran = true
                        } else {
                            ac(d.hikaye.id)
                        }
                    }
                    .accessibilityHint(d.dinleme ? "Kaldığın yerden dinle, \(depo.kalanDakika(d)) dakika kaldı"
                                                 : "Kaldığın yerden oku, \(depo.kalanDakika(d)) dakika kaldı")
                }
            }
            .padding(.horizontal, kenar)
            .padding(.top, 14)
        }
    }

    /// Z15b: dinleme kapalıyken dinlemede kalınan yazı okumaya açılır
    private static func sessizse(_ d: HikayeVitrini.Devam) -> HikayeVitrini.Devam {
        var x = d
        if !SesOzelligi.acik { x.dinleme = false }
        return x
    }

    private func dinlemeOrani(_ d: HikayeVitrini.Devam) -> Double {
        let s = depo.sureler(d.hikaye)
        let t = s.reduce(0, +)
        guard t > 0 else { return d.yer.oran }
        return HikayeSesi.gecen(s, sira: d.yer.parca ?? 0, an: d.yer.an ?? 0) / t
    }

    /// `#books`: bütün sanatçı hikâyeleri (yarım kalanlar önde); "Tümü" dönem başlıklı listeyi açar
    private func sanatciRafi(kenar: CGFloat, ekran: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HikayeBolumBasi(baslik: "Sanatçı hikâyeleri") {
                HikayeTumuDugmesi { listeAc(.tumu) }
                    .accessibilityLabel("Bütün sanatçı hikâyeleri")
                    .accessibilityIdentifier("hikaye-tumunu-gor")
            }
            .padding(.horizontal, kenar)
            HikayeKitapRafi(hikayeler: depo.sirali, kenar: kenar, ekran: ekran, ac: ac)
        }
        .padding(.top, 26)
    }

    /// `#series`: hikâye dizileri (`data/diziler.json`), her biri bir afiş
    @ViewBuilder
    private func diziler(kenar: CGFloat) -> some View {
        let l = depo.diziler
        if !l.isEmpty {
            VStack(alignment: .leading, spacing: 14) {
                HikayeBolumBasi(baslik: "Hikâye dizileri") {
                    HikayeKucukYazi(metin: l.count == 1 ? "\(depo.diziIlerleme(l[0]).toplam) bölüm" : "\(l.count) dizi")
                        .padding(.bottom, 6)
                }
                .id("diziler-basi")
                ForEach(l) { d in
                    HikayeDiziAfisi(dizi: d, ac: diziAc)
                }
            }
            .padding(.horizontal, kenar)
            .padding(.top, 10)
        }
    }

    /// Dönem rafları (akım sırasıyla): her dönem bir kitap rafı, altında o dönemin dizi bölümü
    @ViewBuilder
    private func donemler(kenar: CGFloat, ekran: CGFloat) -> some View {
        let gruplar = depo.raflar
        if !gruplar.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                HikayeBolumBasi(baslik: "Dönemler") {
                    HikayeTumuDugmesi(yazi: "Tümünü gör") { listeAc(.tumu) }
                }
                .padding(.horizontal, kenar)
                .id("butun-hikayeler")
                ForEach(gruplar, id: \.raf) { g in
                    DonemRafi(grup: g, kenar: kenar, ekran: ekran, ac: ac, tumunuAc: { listeAc(.raf(g.raf.rawValue)) })
                        .id("raf-\(g.raf.rawValue)")
                }
            }
            .padding(.top, 38)
        }
    }
}

// MARK: - Arama

/// `aside` (Hikâye ara): üstte geri ve başlık, altında çizgili arama alanı, sonuçlar `.item` satırları (önce dizi
/// bölümleri, sonra sanatçı hikâyeleri)
struct HikayeArama: View {
    let kapat: () -> Void
    let sec: (String) -> Void

    @Environment(TemaDeposu.self) private var tema
    @State private var depo = HikayeDeposu.shared
    @State private var sorgu = ""
    @FocusState private var odak: Bool

    var body: some View {
        let r = tema.renkler
        let sonuc = HikayeAkisi.ara(depo.sirali, sorgu: sorgu, sanatciAdi: depo.sanatciAdi)
        let bolumSonucu = DiziKurallari.ara(depo.diziKatalogu, sorgu: sorgu, sanatciAdi: depo.sanatciAdi)
        VStack(spacing: 0) {
            HikayeSayfaBasi(baslik: "Hikâye ara", geri: kapat, geriEtiketi: "Aramayı kapat")
            HStack(spacing: 10) {
                HikayeIkon(simge: .ara, boyut: 18, kalinlik: 1.55).foregroundStyle(Color(r.murekkep3))
                TextField("Sanatçı veya hikâye ara", text: $sorgu)
                    .font(HikayeYazi.outfit(16))
                    .foregroundStyle(Color(r.murekkep))
                    .focused($odak)
                    .submitLabel(.search)
                    .autocorrectionDisabled()
                    .accessibilityLabel("Ara")
            }
            .padding(.vertical, 13)
            .overlay(alignment: .bottom) { Rectangle().fill(Color(r.notrKenar)).frame(height: 1) }
            .padding(.horizontal, 22)
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(bolumSonucu) { b in
                        let s = depo.satir(b.hikaye)
                        HikayeSatirOgesi(kapak: s.kapak, yedek: s.kapakYedek, odak: HikayeDeposu.shared.kapakOdagi(s, varsayilan: [50, 28]),
                                         ust: "\(depo.dizi(b.dizi)?.ad ?? "Dizi") · \(b.sira). bölüm",
                                         baslik: b.baslik) { sec(b.id) }
                    }
                    ForEach(sonuc) { h in
                        let s = depo.satir(h)
                        HikayeSatirOgesi(kapak: s.kapak, yedek: s.kapakYedek, odak: HikayeDeposu.shared.kapakOdagi(s, varsayilan: [50, 28]),
                                         ust: "\(s.sanatci) · \(s.okumaDk) dk", baslik: h.baslik) { sec(h.id) }
                    }
                    if sonuc.isEmpty && bolumSonucu.isEmpty {
                        Text("Hikâye bulunamadı.")
                            .font(HikayeYazi.outfit(15))
                            .foregroundStyle(Color(r.murekkep2))
                            .padding(.top, 24)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 6)
                .padding(.bottom, 50)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollIndicators(.hidden)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color(r.zemin).ignoresSafeArea())
        .onAppear { odak = true }
        .accessibilityIdentifier("hikaye-arama")
    }
}
