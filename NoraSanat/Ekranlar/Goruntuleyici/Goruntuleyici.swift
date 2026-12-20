// Kaynak: sanat-atlasi js/goruntuleyici.js, js/ayrinti.js, js/hikaye.js, js/keskin.js, js/koleksiyon.js, js/bildirim.js, js/karsilastir.js @ a866b86
// Z3p: İncele kipi İş 180'e göre (f185307a "İş 180: İncele yeniden" ve sonrası, @ cca62eb)
import SwiftUI
import NoraCekirdek

/// Tam ekran eser görüntüleyici (`Goruntuleyici(eserler:baslangic:)`).
///
/// Z23 (Nora ortak tam ekran, Eser.html): koyu zemin ve tablonun bulanık ışığı; üstte kaydet, "‹ 01 / 08 ›" sayaç ve
/// kapat; tablo üst çubuk ile alt panelin arasına sığar (yazı tabloyu örtmez); altta sanatçı, ad, "tarih · akım" ve
/// "Eser hakkında" (ayrıntısı olan eserde ⓘ · "N ayrıntıyı keşfet" · ⋯). Kipler: ana, bilgi (yukarı kaydırınca), ayrıntı
/// (kamera noktaya gider, metin altta; yana kaydırınca sıradaki ayrıntı), sade (tek dokunuş ya da çimdik). "⋯" yaprağı:
/// yalnızca eseri göster, dinle, paylaş, hatalı görsel, geliştiricide odak.
///
/// Sitedeki `js/goruntuleyici.js` davranışlarını SwiftUI ile taşır:
/// - İki parmakla yakınlaştırma (1x…6x), çift dokunuşla 2.5x ↔ 1x yakınlaştırma, kaydırma.
/// - Tek dokunuşla sade görünüm (düğmeler ve alt künye kartı gizlenir, zemin tam siyah olur).
/// - Eserler arası geçiş (yatay kaydırma veya sol/sağ ok düğmeleri; ilk eserde sağa çekince kapanma).
/// - Aşağı çekince tablonun küçülüp zeminin şeffaflaşması ve bırakınca kapanma.
/// - Künye (başlık, tarih, özgün ad, eser notu, konu bağlantısı, ortak atıf, müze, görsel kaynağı, büyük kopya kaynağı, kaynak sayfası, sıra).
/// - Rehberli inceleme (İş 180): yazısız kamera ayrıntıdan ayrıntıya kayar; ayrıntıların yeri görünmez dokunma alanı;
///   açıklama buzlu yazı kartında (ayrıntı alttaysa kart üstte, başlığa dokununca katlanır); altta geri düğmesi, parçalı
///   ilerleme çubuğu ve halkalı ilerle düğmesi; kapat düğmesinin solunda küçült (bitir).
/// - Resmin hikâyesi ("Hikâyesi" paneli ve "Karakterleri resimde gör": aynı inceleme görünümü).
/// - Koleksiyon işareti ve "⋯" hata/kötü görsel bildirim menüsü (`IlerlemeKoprusu` üzerinden ilerlemeye yazar).
/// - Keskin üst kopya: önce 1280/800 px kopya açılır, 4096 px en büyük kopya arkada inip yerine geçer.
/// - Z2c-3b: geliştirici modunda ve Ayarlar → "Sırayla ortala"da (`ortalama`) "Odağı işaretle": tabloya dokunulan nokta
///   bu cihazın elle odağı olur (`ElleOdaklar`); çerçeve Bugün'ün açılışta göstereceği alan (sitenin İş 150/159/161'i).
@MainActor
public struct Goruntuleyici: View {
    public let eserler: [Eser]
    public let baslangic: Int
    public var gizli: Bool
    public var incelemeyeBasla: Bool
    /// İncelemeyi bu ayrıntı noktasında aç (`incelemeNokta`, G3: başyapıt sayfasındaki kırpımlar)
    public var incelemeNokta: Int?
    public var hikayeyeBasla: Bool
    public var baglam: GoruntuleyiciBaglami?
    public var konuSecildi: ((String) -> Void)?
    public var kapaninca: ((Int) -> Void)?
    /// Ayarlar → "Sırayla ortala": her yeni eserde odak kipi kendiliğinden açılır
    public var ortalama: Bool
    /// Z22b (Atlas-Claude-Dore 03): künyeye eklenecek satır, eser anahtarıyla (Doré: "Cehennem · Kanto 5 · 6 / 8")
    public var kunyeEkleri: [String: String]

    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    @State private var sira: Int
    @State private var yuklenenBaglam: GoruntuleyiciBaglami?
    @State private var kotuler: [String: [String]] = [:]
    @State private var koleksiyonda: Bool = false
    @State private var zorlananGorsel: Gorsel? = nil

    // Yakınlaştırma ve kaydırma durumu
    @State private var olcek: CGFloat = 1.0
    @State private var sonOlcek: CGFloat = 1.0
    @State private var kayma: CGSize = .zero
    @State private var sonKayma: CGSize = .zero
    @State private var asagiCekme: CGFloat = 0.0
    @State private var sadeGorunum: Bool = false
    @State private var dogalUzunKenar: Double = 1280.0

    // Alt paneller ve menüler
    @State private var bildirMenuAcik: Bool = false
    /// Odak kipinin yönergesi (panelde kalır)
    @State private var mesaj: String = ""
    /// Z23: kısa bildirim (`#toast`, 1,45 sn)
    @State private var bildirim: String?
    @State private var bildirimIsi: Task<Void, Never>?
    /// Z23: "Eser hakkında" kipi ve "⋯" yaprağı
    @State private var bilgiAcik = false
    @State private var yaprakAcik = false
    /// Z23: eserin vurgu rengi (`--gold`)
    @State private var ton: RGBA = EserTonu.varsayilan
    @State private var panelBoyu: CGFloat = 0
    @State private var etkinInceleme: AyrintiKaydi? = nil
    @State private var incelemeSira: Int = -1
    @State private var hikayeAcik: Bool = false
    @State private var ilkAcilisYapildi: Bool = false
    @State private var bekleyenNokta: Int? = nil
    /// Y1: "Dinleyerek bak"
    @State private var dinleAcik = false

    // Kamera (Z23: ayrıntı kipi; sahne alt panelin üstündeki alan)
    @State private var sonTaban: CGSize = .zero
    @State private var sonSahne: CGSize = .zero
    @State private var kameraGorevi: Task<Void, Never>? = nil
    @Environment(\.accessibilityReduceMotion) private var azHareket
    /// Animasyonlar (Atlas-Galeri 4): Galeri'de dokunulan küçük görselin yeri; tablo oradan büyür, künye 295 ms sonra
    /// yükselir. Yalnız açılışta (sade görünüm ya da eser değişince yeniden oynamaz).
    @State private var girisKaynagi: CGRect?
    @State private var giris: Double
    @State private var girisBitti = false

    // Z2c-3b: elle odak
    @State private var gelistirici = false
    @State private var odakModu = false
    @State private var kendiliginden: Int? = nil
    @State private var odakVerisi = OdakVerisi()
    @State private var elleSurum = 0

    public init(
        eserler: [Eser],
        baslangic: Int = 0,
        gizli: Bool = false,
        incelemeyeBasla: Bool = false,
        incelemeNokta: Int? = nil,
        hikayeyeBasla: Bool = false,
        baglam: GoruntuleyiciBaglami? = nil,
        konuSecildi: ((String) -> Void)? = nil,
        kapaninca: ((Int) -> Void)? = nil,
        ortalama: Bool = false,
        kunyeEkleri: [String: String] = [:]
    ) {
        self.ortalama = ortalama
        self.kunyeEkleri = kunyeEkleri
        self.eserler = eserler
        let guvenliBaslangic = eserler.isEmpty ? 0 : min(max(0, baslangic), eserler.count - 1)
        self.baslangic = guvenliBaslangic
        self.gizli = gizli
        self.incelemeyeBasla = incelemeyeBasla
        self.incelemeNokta = incelemeNokta
        self.hikayeyeBasla = hikayeyeBasla
        self.baglam = baglam
        self.konuSecildi = konuSecildi
        self.kapaninca = kapaninca
        self._sira = State(initialValue: guvenliBaslangic)
        let kaynak = GoruntuleyiciKaynagi.al()
        self._girisKaynagi = State(initialValue: kaynak)
        self._giris = State(initialValue: kaynak == nil ? 1 : 0)
    }

    private var girisOynar: Bool { girisKaynagi != nil && !girisBitti }

    private func girisiBaslat() {
        guard giris < 1 else { return }
        if hareketAz { giris = 1; girisBitti = true; return }
        withAnimation(.timingCurve(0.3, 0.02, 0.13, 1, duration: 0.59)) { giris = 1 }
        Task { try? await Task.sleep(for: .seconds(1.1)); girisBitti = true }
    }

    private var etkinBaglam: GoruntuleyiciBaglami {
        baglam ?? yuklenenBaglam ?? GoruntuleyiciBaglami()
    }

    private var simdikiEser: Eser? {
        guard sira >= 0, sira < eserler.count else { return nil }
        return eserler[sira]
    }

    private var simdikiGorsel: Gorsel? {
        guard let e = simdikiEser else { return nil }
        return zorlananGorsel ?? etkinBaglam.secilenGorsel(e, kotuler: kotuler)
    }

    private var simdikiAyrinti: AyrintiKaydi? {
        guard !gizli, let e = simdikiEser else { return nil }
        return etkinBaglam.ayrinti(e)
    }

    private var simdikiHikaye: HikayeKaydi? {
        guard !gizli, let e = simdikiEser else { return nil }
        return etkinBaglam.hikaye(e)
    }

    private var cekOrani: Double {
        min(1.0, max(0.0, Double(asagiCekme) / 420.0))
    }

    private var arayuzOpakligi: Double {
        if sadeGorunum { return 0.0 }
        return max(0.0, 1.0 - cekOrani * 3.0)
    }

    // MARK: - Z23 kipleri

    private enum Kip { case ana, bilgi, ayrinti, sade, odak }

    private var kip: Kip {
        if sadeGorunum { return .sade }
        if odakModu { return .odak }
        if etkinInceleme != nil && incelemeSira >= 0 { return .ayrinti }
        if bilgiAcik { return .bilgi }
        return .ana
    }

    private var altin: Color { Color(ton) }

    /// Eser.html renkleri
    private enum Renk {
        static let zemin = Color(RGBA(css: "#12100f")!)
        static let sadeZemin = Color(RGBA(css: "#090807")!)
        static let fildisi = Color(RGBA(css: "#fffaef")!)
        static let sayac = Color(RGBA(css: "#f1e4ce")!)
        static let yil = Color(RGBA(css: "#e7dbca")!)
        static let metin = Color(RGBA(css: "#f5ecdf")!)
        static let kucuk = Color(RGBA(css: "#e7dece")!)
        static let bilgi = Color(RGBA(css: "#f3e6d3")!)
        static let yaprak = Color(RGBA(css: "#211e1b")!)
        static let bildirim = Color(RGBA(css: "#17120de6")!)
        static let halka = Color(RGBA(css: "#ffebcc42")!)
        static let halkaZemin = Color(RGBA(css: "#17110c22")!)
    }

    private var sanatciAdi: String {
        guard let e = simdikiEser else { return "" }
        if let k = etkinBaglam.katalog, let ad = k.bilinenAd(e.sid), !ad.isEmpty { return ad }
        return ""
    }

    private var akimAdi: String {
        guard let e = simdikiEser else { return "" }
        return etkinBaglam.katalog?.harita[e.sid]?.akim ?? ""
    }

    private var hareketEgri: Animation { .timingCurve(0.22, 0.7, 0.23, 1, duration: 0.43) }

    public var body: some View {
        GeometryReader { tum in
            let cekme = cekOrani
            ZStack {
                (kip == .sade ? Renk.sadeZemin : Renk.zemin)
                    .opacity(kip == .sade ? 1 : max(0.08, 1.0 - cekme * 0.92))
                    .ignoresSafeArea()

                if let eser = simdikiEser {
                    let gorsel = simdikiGorsel
                    let adresler = gorsel.map { etkinBaglam.adresler($0) } ?? GoruntuleyiciGorselAdresleri()

                    // `#glow` ve `#viewer:before`: tablonun bulanık ışığı, üstte ve altta koyulaşan perde
                    if kip != .sade {
                        TabloIsigiGorunumu(url: adresler.isik, opaklikCarpani: (1.0 - cekme) * 0.98)
                            .ignoresSafeArea()
                        LinearGradient(stops: [
                            .init(color: Color(RGBA(css: "#0d0b09db")!), location: 0),
                            .init(color: .clear, location: 0.37),
                            .init(color: Color(RGBA(css: "#0c0b0acc")!), location: 0.81),
                            .init(color: Color(RGBA(css: "#0b0a09fa")!), location: 1),
                        ], startPoint: .top, endPoint: .bottom)
                        .opacity(1.0 - cekme)
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                    }

                    VStack(spacing: 0) {
                        if kip != .sade {
                            ustCubuk(eser: eser)
                                .padding(.horizontal, tum.size.width * 0.046)
                                .padding(.top, 8)
                                .padding(.bottom, 6)
                                .opacity(arayuzOpakligi)
                                .birKezBelir(0.36, dy: 0, etkin: girisOynar)
                                .transition(.opacity)
                        }

                        sahne(eser: eser, gorsel: gorsel, adresler: adresler, tum: tum)
                            .padding(.vertical, kip == .sade ? 0 : 9)

                        if kip != .sade {
                            altPanel(eser: eser, gorsel: gorsel, adresler: adresler, en: tum.size.height)
                                .opacity(arayuzOpakligi)
                                .allowsHitTesting(asagiCekme == 0)
                                .birKezBelir(0.295, dy: 34, sure: 0.41, etkin: girisOynar)
                                .transition(.opacity.combined(with: .offset(y: 10)))
                        }
                    }

                    if let bildirim {
                        Text(bildirim)
                            .font(TonYazi.outfit(15))
                            .foregroundStyle(Renk.fildisi)
                            .padding(.vertical, 9).padding(.horizontal, 17)
                            .background(Capsule().fill(Renk.bildirim))
                            .frame(maxHeight: .infinity, alignment: .top)
                            .padding(.top, tum.size.height * 0.13)
                            .allowsHitTesting(false)
                            .transition(.opacity)
                            .accessibilityHidden(true)
                    }

                    if yaprakAcik {
                        secenekYapragi(eser: eser, gorsel: gorsel, adresler: adresler)
                            .transition(.opacity)
                            .zIndex(5)
                    }

                    // Hikâye paneli
                    if hikayeAcik, let hikaye = simdikiHikaye {
                        HikayePaneliGorunumu(
                            hikaye: hikaye,
                            kapat: {
                                withAnimation(.easeOut(duration: 0.22)) {
                                    hikayeAcik = false
                                }
                            },
                            karakterleriGor: { karKaydi in
                                hikayeAcik = false
                                incelemeBaslat(karKaydi)
                            }
                        )
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .zIndex(6)
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { girisiBaslat() }
        .task {
            await verileriYukle()
        }
        .task(id: "\(sira)-\(simdikiGorsel.map { etkinBaglam.adresler($0).isik?.absoluteString ?? "" } ?? "")") {
            let url = simdikiGorsel.flatMap { etkinBaglam.adresler($0).isik }
            let h = await TabloRengi.hale(url)
            let yeni = EserTonu.vurgu(h?.first)
            if hareketAz { ton = yeni } else { withAnimation(.easeInOut(duration: 0.45)) { ton = yeni } }
        }
        .onChange(of: sira) { _, _ in
            eserDegisti()
        }
        .fullScreenCover(isPresented: $dinleAcik) {
            if let e = simdikiEser {
                DinleEkrani(eser: e, baglam: etkinBaglam, gorsel: simdikiGorsel)
            }
        }
        .accessibilityAction(.escape) { kapatDugmesi() }
    }

    // MARK: - Sahne (`#stage`)

    @ViewBuilder
    private func sahne(eser: Eser, gorsel: Gorsel?, adresler: GoruntuleyiciGorselAdresleri, tum: GeometryProxy) -> some View {
        GeometryReader { geo in
            let sahneBoyutu = geo.size
            let oran = gorsel.flatMap { etkinBaglam.gorselAdresleri.oran($0) } ?? 1.0
            let tabanBoyutu = sigdirBoyutu(sahne: sahneBoyutu, oran: oran)
            let cerceve = geo.frame(in: .global)

            ZStack {
                GoruntuleyiciGorseli(
                    birincil: adresler.birincil,
                    yedek: adresler.yedek,
                    devasa: adresler.devasa,
                    yakin: adresler.yakin,
                    yakinlasti: olcek > 1.01
                ) { boyut in
                    dogalUzunKenar = max(Double(boyut.width), Double(boyut.height))
                }
                // Z11c: giriş hareketinin kırpımı yakınlaşmadan önce
                .modifier(GoruntuleyiciGirisi(
                    p: giris,
                    kaynak: girisKaynagi.map { $0.offsetBy(dx: -cerceve.minX, dy: -cerceve.minY) },
                    hedef: CGRect(x: (sahneBoyutu.width - tabanBoyutu.width) / 2,
                                  y: (sahneBoyutu.height - tabanBoyutu.height) / 2,
                                  width: tabanBoyutu.width, height: tabanBoyutu.height)))
                .shadow(color: Color(RGBA(css: "#0b070540")!), radius: 12, y: 9)
                .scaleEffect(olcek * CGFloat(1.0 - cekOrani * 0.45))
                .offset(x: kayma.width, y: kayma.height)

                if odakModu, let r = tuvalCercevesi(taban: tabanBoyutu, sahne: sahneBoyutu) {
                    Rectangle()
                        .strokeBorder(Color.white.opacity(0.9), style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                        .frame(width: r.width, height: r.height)
                        .position(x: r.midX, y: r.midY)
                        .allowsHitTesting(false)
                }
            }
            .frame(width: sahneBoyutu.width, height: sahneBoyutu.height)
            .clipped()
            .contentShape(Rectangle())
            .gesture(
                SpatialTapGesture(count: 2).onEnded { v in
                    ciftDokunus(v.location, taban: tabanBoyutu, sahne: sahneBoyutu)
                }
                .exclusively(before: SpatialTapGesture(count: 1).onEnded { v in
                    tekDokunus(v.location, taban: tabanBoyutu, sahne: sahneBoyutu)
                })
            )
            .gesture(yakinlastirmaJesti(taban: tabanBoyutu, sahne: sahneBoyutu))
            .simultaneousGesture(kaydirmaJesti(taban: tabanBoyutu, sahne: sahneBoyutu))
            .onChange(of: tabanBoyutu, initial: true) { _, yeni in sonTaban = yeni }
            .onChange(of: sahneBoyutu, initial: true) { _, yeni in
                sonSahne = yeni
                // Alt panelin boyu değişince (ayrıntıdan ayrıntıya) kamera yeni alana yerleşir
                if incelemeSira >= 0 { kamerayiKur { noktaKamerasi(incelemeSira, gorsel: simdikiGorsel) } }
            }
            .accessibilityElement()
            .accessibilityLabel(gizli ? "Sorulan eser" : "\(eser.gorunenAd), \(sanatciAdi)")
            .accessibilityAddTraits(.isImage)
            .accessibilityHint(kip == .sade ? "Dokununca yazılar geri gelir" : "Dokununca yalnızca eser kalır")
            .accessibilityAction(named: "Önceki eser") { git(-1) }
            .accessibilityAction(named: "Sonraki eser") { git(1) }
        }
    }

    // MARK: - Üst çubuk (`header`)

    private func yuvarlak(_ icerik: some View) -> some View {
        icerik
            .frame(width: 44, height: 44)
            .background(Circle().fill(Renk.halkaZemin))
            .overlay(Circle().strokeBorder(Renk.halka, lineWidth: 1))
            .contentShape(Circle())
    }

    private func ustCubuk(eser: Eser) -> some View {
        HStack(spacing: 0) {
            if !eser.sid.isEmpty && !gizli {
                Button {
                    Task { await koleksiyonDegistir(eser: eser) }
                } label: {
                    yuvarlak(KoleksiyonSimgesi(dolu: koleksiyonda, boyut: 18)
                        .foregroundStyle(koleksiyonda ? altin : Renk.fildisi))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(KoleksiyonSimgesi.dugmeAdi(koleksiyonda))
            } else {
                Color.clear.frame(width: 44, height: 44)
            }

            Spacer(minLength: 4)
            sayac
            Spacer(minLength: 4)

            Button {
                kapatDugmesi()
            } label: {
                yuvarlak(Image(systemName: kip == .ana ? "xmark" : "chevron.down")
                    .font(.system(size: 17, weight: .light))
                    .foregroundStyle(Renk.fildisi))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(kip == .ana ? "Kapat" : "Esere dön")
        }
    }

    /// `#counter`: "‹ 01 / 08 ›"; bilgide "ESER HAKKINDA", ayrıntıda "İNCELE", odakta "ODAK"
    @ViewBuilder private var sayac: some View {
        switch kip {
        case .bilgi: sayacYazisi("ESER HAKKINDA")
        case .ayrinti: sayacYazisi("İNCELE")
        case .odak: sayacYazisi("ODAK")
        default:
            if eserler.count > 1 {
                HStack(spacing: 3) {
                    Button { git(-1) } label: {
                        Image(systemName: "chevron.left").font(.system(size: 13, weight: .light)).frame(width: 40, height: 44)
                    }
                    .buttonStyle(.plain)
                    .opacity(sira > 0 ? 1 : 0.35)
                    .disabled(sira <= 0)
                    .accessibilityLabel("Önceki eser")
                    (Text(String(format: "%02d", sira + 1))
                        + Text("  /  ").font(TonYazi.news(18, italik: true)).foregroundColor(altin)
                        + Text(String(format: "%02d", eserler.count)))
                        .font(TonYazi.outfit(14))
                        .tracking(1.6)
                        .foregroundStyle(Renk.sayac)
                        .monospacedDigit()
                        .accessibilityLabel("\(sira + 1) / \(eserler.count)")
                    Button { git(1) } label: {
                        Image(systemName: "chevron.right").font(.system(size: 13, weight: .light)).frame(width: 40, height: 44)
                    }
                    .buttonStyle(.plain)
                    .opacity(sira < eserler.count - 1 ? 1 : 0.35)
                    .disabled(sira >= eserler.count - 1)
                    .accessibilityLabel("Sonraki eser")
                }
                .foregroundStyle(Renk.sayac)
            }
        }
    }

    private func sayacYazisi(_ t: String) -> some View {
        Text(t).font(TonYazi.outfit(14)).tracking(1.6).foregroundStyle(Renk.sayac)
    }

    private func kapatDugmesi() {
        switch kip {
        case .ana, .sade: kapat()
        case .odak: odakModu = false; mesaj = ""
        default: anaya()
        }
    }

    /// Bilgi ya da ayrıntıdan esere dönüş (`render('home')`)
    private func anaya() {
        withAnimation(hareketAz ? nil : hareketEgri) {
            bilgiAcik = false
            if etkinInceleme != nil { incelemeBitir(geriDon: true) }
        }
    }

    // MARK: - Alt panel (`#bottom`)

    @ViewBuilder
    private func altPanel(eser: Eser, gorsel: Gorsel?, adresler: GoruntuleyiciGorselAdresleri, en: CGFloat) -> some View {
        let enCok = en * (kip == .bilgi ? 0.52 : 0.49)
        ScrollView(.vertical) {
            panelIcerigi(eser: eser, gorsel: gorsel)
                .padding(.horizontal, 24)
                .padding(.top, kip == .ana ? 6 : 4)
                .padding(.bottom, 18)
                .frame(maxWidth: 460)
                .frame(maxWidth: .infinity)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { panelBoyu = $0 }
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .frame(height: min(max(panelBoyu, 1), enCok))
        .id(kip == .ayrinti ? "ayrinti\(incelemeSira)" : "\(kip)")
    }

    @ViewBuilder
    private func panelIcerigi(eser: Eser, gorsel: Gorsel?) -> some View {
        switch kip {
        case .bilgi: bilgiPaneli(eser: eser, gorsel: gorsel)
        case .ayrinti: ayrintiPaneli(eser: eser)
        case .odak: odakPaneli()
        default: anaPanel(eser: eser)
        }
    }

    private var rehberli: Bool { simdikiAyrinti != nil }

    /// Ana kip: sanatçı, ad, "tarih · akım", Doré'de kitap ve kanto; altında araçlar
    @ViewBuilder private func anaPanel(eser: Eser) -> some View {
        VStack(spacing: 0) {
            if !gizli {
                sanatciSatiri(sanatciAdi, susle: rehberli)
                Text(eser.gorunenAd)
                    .font(TonYazi.news(35, italik: true, stil: .title1))
                    .tracking(-0.7)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Renk.fildisi)
                    .lineLimit(4).minimumScaleFactor(0.7)
                    .frame(maxWidth: rehberli ? 320 : .infinity)
                    .padding(.top, rehberli ? 16 : 12)
                    .padding(.bottom, 9)
                    .accessibilityAddTraits(.isHeader)
                let yil = [eser.tarih, akimAdi].filter { !$0.isEmpty }
                if !yil.isEmpty {
                    yil.enumerated().reduce(Text("")) { t, p in
                        t + (p.offset > 0 ? Text("   ·   ").foregroundColor(altin) : Text("")) + Text(p.element)
                    }
                    .font(TonYazi.news(17))
                    .foregroundStyle(Renk.yil)
                    .multilineTextAlignment(.center)
                }
                // Z22b: kitaptaki yeri ve sırası (Doré: kitap · kanto · j / n)
                if let ek = kunyeEkleri[eser.anahtar], !ek.isEmpty {
                    Text(ek)
                        .font(TonYazi.outfit(13))
                        .tracking(0.4)
                        .foregroundStyle(altin.opacity(0.9))
                        .multilineTextAlignment(.center)
                        .padding(.top, 7)
                        .accessibilityIdentifier("goruntuleyici-kunye-eki")
                }
            }
            araclar
                .padding(.top, gizli ? 0 : (rehberli ? 24 : 19))
        }
        .frame(maxWidth: .infinity)
    }

    /// `#artist`: büyük harf, aralıklı; rehberli eserde iki yanında altın çizgi
    private func sanatciSatiri(_ ad: String, susle: Bool) -> some View {
        HStack(spacing: 12) {
            if susle { LinearGradient(colors: [.clear, altin], startPoint: .leading, endPoint: .trailing).frame(width: 29, height: 1) }
            Text(ad.uppercased(with: Locale(identifier: "tr_TR")))
                .font(TonYazi.outfit(susle ? 11 : 12, agirlik: 500))
                .tracking(2.2)
                .foregroundStyle(altin)
                .multilineTextAlignment(.center)
            if susle { LinearGradient(colors: [altin, .clear], startPoint: .leading, endPoint: .trailing).frame(width: 29, height: 1) }
        }
    }

    /// `footer`: rehberli eserde ⓘ · "N ayrıntıyı keşfet" · ⋯ (üstünde altın çizgi ve baklava); öbürlerinde
    /// "— Eser hakkında" · ⋯
    @ViewBuilder private var araclar: some View {
        if gizli {
            HStack { Spacer(); digerDugmesi }
        } else if let ayrinti = simdikiAyrinti {
            HStack(spacing: 10) {
                Button { bilgiyeGec() } label: {
                    Image(systemName: "info.circle").font(.system(size: 20, weight: .light))
                        .foregroundStyle(Renk.bilgi).frame(width: 51, height: 51)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Eser hakkında")
                Spacer(minLength: 0)
                Button { incelemeBaslat(ayrinti) } label: {
                    HStack(spacing: 10) {
                        MercekSimgesi().frame(width: 24, height: 24).offset(y: -2)
                        Text("\(ayrinti.noktalar.count) ayrıntıyı keşfet").font(TonYazi.news(21, italik: true))
                    }
                    .foregroundStyle(altin)
                    .frame(minHeight: 48)
                }
                .buttonStyle(.plain)
                Spacer(minLength: 0)
                digerDugmesi
            }
            .padding(.top, 9)
            .overlay(alignment: .top) {
                ZStack {
                    LinearGradient(stops: [
                        .init(color: .clear, location: 0),
                        .init(color: Color(RGBA(css: "#e4c18755")!), location: 0.25),
                        .init(color: Color(RGBA(css: "#e4c18755")!), location: 0.75),
                        .init(color: .clear, location: 1),
                    ], startPoint: .leading, endPoint: .trailing)
                    .frame(height: 1)
                    Rectangle().fill(altin).frame(width: 6, height: 6).rotationEffect(.degrees(45))
                }
                .accessibilityHidden(true)
            }
        } else {
            HStack(spacing: 10) {
                Button { bilgiyeGec() } label: {
                    HStack(spacing: 13) {
                        Rectangle().fill(altin).frame(width: 20, height: 1)
                        Text("Eser hakkında").font(TonYazi.news(19))
                    }
                    .foregroundStyle(Renk.bilgi)
                    .frame(maxWidth: .infinity, minHeight: 51, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                digerDugmesi
            }
            .padding(.top, 8)
            .overlay(alignment: .top) { Rectangle().fill(Color(RGBA(css: "#e5bc854d")!)).frame(height: 1) }
        }
    }

    private var digerDugmesi: some View {
        Button {
            withAnimation(.easeOut(duration: 0.2)) { yaprakAcik = true }
        } label: {
            Image(systemName: "ellipsis").font(.system(size: 18, weight: .regular))
                .foregroundStyle(Renk.fildisi).frame(width: 51, height: 51)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Diğer seçenekler")
    }

    private func bilgiyeGec() {
        withAnimation(hareketAz ? nil : hareketEgri) {
            sifirla(animasyonlu: false)
            bilgiAcik = true
        }
    }

    /// Bilgi kipi: özgün ad ve tarih, eser notu, hikâye, konu, dinle; çizginin altında müze, akım ve kaynak
    @ViewBuilder private func bilgiPaneli(eser: Eser, gorsel: Gorsel?) -> some View {
        let ozgun = SiteYazisi.notTemizle(eser.baslik)
        let notMetni = etkinBaglam.eserNotu(eser)
        let konu = etkinBaglam.konu(eser)
        let kaynakMetni = GoruntuleyiciKurallari.kaynakYazisi(eser, gorsel: gorsel)
        let devasaKaynagi = gorsel.map { etkinBaglam.gorselAdresleri.devasaKaynagi($0) } ?? ""
        let sayfaUrl = GorselAdresleri.url(gorsel.map { etkinBaglam.gorselAdresleri.sayfa($0) } ?? "")
        VStack(alignment: .leading, spacing: 0) {
            sanatciSatiri(sanatciAdi, susle: false)
            Text(eser.gorunenAd)
                .font(TonYazi.news(27, italik: true, stil: .title1))
                .tracking(-0.5)
                .foregroundStyle(Renk.fildisi)
                .padding(.top, 10).padding(.bottom, 4)
                .accessibilityAddTraits(.isHeader)
            let ust = [ozgun != eser.gorunenAd ? ozgun : "", eser.tarih].filter { !$0.isEmpty }.joined(separator: " · ")
            if !ust.isEmpty {
                Text(ust).font(TonYazi.news(16, italik: true)).foregroundStyle(altin)
                    .padding(.top, 6).padding(.bottom, 15)
            }
            if let ek = kunyeEkleri[eser.anahtar], !ek.isEmpty {
                Text(ek).font(TonYazi.outfit(14)).foregroundStyle(Renk.kucuk).padding(.bottom, 12)
                    .accessibilityIdentifier("goruntuleyici-kunye-eki")
            }
            if !notMetni.isEmpty {
                Text(notMetni).font(TonYazi.news(18)).lineSpacing(18 * 0.3).foregroundStyle(Renk.metin)
            }
            HStack(spacing: 18) {
                if simdikiHikaye != nil {
                    metinBaglantisi("Hikâyesi", simge: "book") {
                        withAnimation(.easeOut(duration: 0.25)) { hikayeAcik = true }
                    }
                }
                if !gizli && SesOzelligi.acik {
                    metinBaglantisi("Dinleyerek bak", simge: "headphones") { dinleAcik = true }
                }
            }
            .padding(.top, notMetni.isEmpty ? 0 : 8)
            if let konu {
                metinBaglantisi("Konu: \(konu.ad)", simge: "arrow.right") {
                    let hedef = "#/konu/\(SiteYazisi.uriBileseni(konu.id))"
                    kapat()
                    if let konuSecildi { konuSecildi(konu.id) } else { Gezgin.shared.git(hedef) }
                }
            }
            Rectangle().fill(Color(RGBA(css: "#dfcba038")!)).frame(height: 1).padding(.top, 19).padding(.bottom, 12)
            let alt = [eser.muze, akimAdi].filter { !$0.isEmpty }.joined(separator: " · ")
            if !alt.isEmpty { Text(alt).font(TonYazi.outfit(14)).foregroundStyle(Renk.kucuk) }
            let kaynak = [kaynakMetni, devasaKaynagi.isEmpty ? "" : "büyük kopya: \(devasaKaynagi) · CC0",
                          eserler.count > 1 ? "\(sira + 1) / \(eserler.count)" : ""].filter { !$0.isEmpty }.joined(separator: " · ")
            if !kaynak.isEmpty {
                Text(kaynak).font(TonYazi.outfit(12.5)).foregroundStyle(Renk.kucuk.opacity(0.75)).padding(.top, 6)
            }
            if let sayfaUrl {
                metinBaglantisi(gorsel?.k == "wikiart" ? "Eser sayfası" : "Kaynak sayfası", simge: "arrow.up.right") {
                    openURL(sayfaUrl)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func metinBaglantisi(_ t: String, simge: String, _ eylem: @escaping () -> Void) -> some View {
        Button(action: eylem) {
            HStack(spacing: 6) {
                Text(t).font(TonYazi.outfit(14))
                Image(systemName: simge).font(.system(size: 12, weight: .light))
            }
            .foregroundStyle(altin)
            .frame(minHeight: 42)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Ayrıntı kipi: "Sanatçı · 2 / 6", ayrıntının adı ve metni; altta geri ve "Sonraki ayrıntı" / "Esere dön"
    @ViewBuilder private func ayrintiPaneli(eser: Eser) -> some View {
        if let k = etkinInceleme, k.noktalar.indices.contains(incelemeSira) {
            let n = k.noktalar[incelemeSira]
            let son = incelemeSira == k.noktalar.count - 1
            VStack(alignment: .leading, spacing: 0) {
                Text("\(sanatciAdi) · \(incelemeSira + 1) / \(k.noktalar.count)".uppercased(with: Locale(identifier: "tr_TR")))
                    .font(TonYazi.outfit(12, agirlik: 500)).tracking(2.2).foregroundStyle(altin)
                Text(n.ad)
                    .font(TonYazi.news(29, italik: true, stil: .title1))
                    .tracking(-0.5)
                    .foregroundStyle(Renk.fildisi)
                    .padding(.top, 12).padding(.bottom, 9)
                    .accessibilityAddTraits(.isHeader)
                Text(n.metin).font(TonYazi.news(18)).lineSpacing(18 * 0.3).foregroundStyle(Renk.metin)
                HStack {
                    Button {
                        if incelemeSira > 0 { noktayaGit(incelemeSira - 1) } else { anaya() }
                    } label: {
                        Image(systemName: "chevron.left").font(.system(size: 18, weight: .light))
                            .foregroundStyle(Renk.fildisi).frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Geri")
                    Spacer()
                    Button {
                        if son { anaya() } else { noktayaGit(incelemeSira + 1) }
                    } label: {
                        HStack(spacing: 8) {
                            Text(son ? "Esere dön" : "Sonraki ayrıntı").font(TonYazi.outfit(15))
                            Image(systemName: "chevron.right").font(.system(size: 15, weight: .light))
                        }
                        .foregroundStyle(altin)
                        .frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 9)
                .overlay(alignment: .top) { Rectangle().fill(Color.white.opacity(0.13)).frame(height: 1) }
                .padding(.top, 17)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// Geliştirici: odak kipi (yönerge, durum, "Otomatiğe dön" ve "Bitti")
    @ViewBuilder private func odakPaneli() -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if !mesaj.isEmpty {
                Text(mesaj).font(TonYazi.news(17)).foregroundStyle(Renk.metin)
            }
            odakSatiri()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - "⋯" yaprağı (`#sheet`)

    @ViewBuilder
    private func secenekYapragi(eser: Eser, gorsel: Gorsel?, adresler: GoruntuleyiciGorselAdresleri) -> some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.4).ignoresSafeArea()
                .onTapGesture { yapragiKapat() }
            VStack(spacing: 0) {
                if bildirMenuAcik {
                    ForEach(BildirimKurallari.nedenler, id: \.self) { neden in
                        yaprakSatiri(neden, simge: "exclamationmark.triangle") {
                            yapragiKapat()
                            Task { await nedenSec(neden: neden, eser: eser, gorsel: gorsel) }
                        }
                    }
                } else {
                    yaprakSatiri("Yalnızca eseri göster", simge: "arrow.up.left.and.arrow.down.right") {
                        yapragiKapat()
                        withAnimation(.easeInOut(duration: 0.25)) { sadeGorunum = true }
                    }
                    if !gizli && SesOzelligi.acik {
                        yaprakSatiri("Dinleyerek bak", simge: "headphones") { yapragiKapat(); dinleAcik = true }
                    }
                    if !gizli, let url = adresler.devasa ?? adresler.birincil {
                        ShareLink(item: url) {
                            yaprakEtiketi("Görseli paylaş", simge: "square.and.arrow.up")
                        }
                        .buttonStyle(.plain)
                    }
                    yaprakSatiri("Bu görsel hatalı mı?", simge: "flag") {
                        withAnimation(.easeOut(duration: 0.18)) { bildirMenuAcik = true }
                    }
                    if odakGorunur {
                        yaprakSatiri("Odağı işaretle · Geliştirici", simge: "scope") { yapragiKapat(); odakBasla() }
                    }
                }
                yaprakSatiri("Vazgeç", simge: "xmark", cizgisiz: true) { yapragiKapat() }
            }
            .padding(.horizontal, 24)
            .padding(.top, 14)
            .padding(.bottom, 24)
            .background(
                UnevenRoundedRectangle(topLeadingRadius: 22, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 22)
                    .fill(Renk.yaprak)
                    .ignoresSafeArea(edges: .bottom)
            )
            .transition(.move(edge: .bottom))
        }
    }

    private func yaprakEtiketi(_ t: String, simge: String, cizgisiz: Bool = false) -> some View {
        HStack(spacing: 15) {
            Image(systemName: simge).font(.system(size: 17, weight: .light)).foregroundStyle(altin).frame(width: 22)
            Text(t).font(TonYazi.outfit(15)).foregroundStyle(Renk.fildisi)
            Spacer(minLength: 0)
        }
        .frame(minHeight: 52)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) {
            if !cizgisiz { Rectangle().fill(Color.white.opacity(0.13)).frame(height: 1) }
        }
    }

    private func yaprakSatiri(_ t: String, simge: String, cizgisiz: Bool = false, _ eylem: @escaping () -> Void) -> some View {
        Button(action: eylem) { yaprakEtiketi(t, simge: simge, cizgisiz: cizgisiz) }
            .buttonStyle(.plain)
    }

    private func yapragiKapat() {
        withAnimation(.easeOut(duration: 0.2)) {
            yaprakAcik = false
            bildirMenuAcik = false
        }
    }

    private func goster(_ metin: String) {
        bildirimIsi?.cancel()
        withAnimation(.easeOut(duration: 0.2)) { bildirim = metin }
        UIAccessibility.post(notification: .announcement, argument: metin)
        bildirimIsi = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(1450))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.25)) { bildirim = nil }
        }
    }

    // MARK: - Etkileşimler ve jestler

    private func sigdirBoyutu(sahne: CGSize, oran: Double) -> CGSize {
        guard sahne.width > 0, sahne.height > 0 else { return CGSize(width: 320, height: 320) }
        let gecerliOran = oran > 0 ? CGFloat(oran) : 1.0
        var w = sahne.width
        var h = w / gecerliOran
        if h > sahne.height {
            h = sahne.height
            w = h * gecerliOran
        }
        return CGSize(width: w, height: h)
    }

    private func kaymaSinirla(_ aday: CGSize, olcek: CGFloat, taban: CGSize, sahne: CGSize) -> CGSize {
        let g = taban.width * olcek
        let y = taban.height * olcek
        let mx = max(0, (g - sahne.width) / 2.0)
        let my = max(0, (y - sahne.height) / 2.0)
        return CGSize(
            width: min(mx, max(-mx, aday.width)),
            height: min(my, max(-my, aday.height))
        )
    }

    /// Çimdik: ana ve sade kipte (ana kipte sade görünüme geçer); bilgi ve ayrıntıda kapalı
    private func yakinlastirmaJesti(taban: CGSize, sahne: CGSize) -> some Gesture {
        MagnificationGesture()
            .onChanged { deger in
                guard kip == .ana || kip == .sade else { return }
                if kip == .ana { withAnimation(.easeInOut(duration: 0.25)) { sadeGorunum = true } }
                let yeni = min(CGFloat(GoruntuleyiciKurallari.enBuyukOlcek), max(1.0, sonOlcek * deger))
                olcek = yeni
                kayma = kaymaSinirla(sonKayma, olcek: yeni, taban: taban, sahne: sahne)
            }
            .onEnded { _ in
                guard kip == .sade else { return }
                if olcek <= 1.02 {
                    sifirla(animasyonlu: true)
                } else {
                    sonOlcek = olcek
                    kayma = kaymaSinirla(kayma, olcek: olcek, taban: taban, sahne: sahne)
                    sonKayma = kayma
                }
            }
    }

    /// Sürükleme: yakınken resmi taşır; küçükken yana kaydırmak sıradaki eseri (ayrıntıda sıradaki ayrıntıyı) açar,
    /// ana kipte yukarı "Eser hakkında", aşağı kapatır (bilgi ve ayrıntıda esere döner)
    private func kaydirmaJesti(taban: CGSize, sahne: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 10)
            .onChanged { deger in
                let dx = deger.translation.width
                let dy = deger.translation.height
                if kip == .ayrinti || kip == .bilgi || kip == .odak { return }
                if olcek > 1.01 {
                    let aday = CGSize(width: sonKayma.width + dx, height: sonKayma.height + dy)
                    kayma = kaymaSinirla(aday, olcek: olcek, taban: taban, sahne: sahne)
                } else if dy > 0 && abs(dy) > abs(dx) {
                    asagiCekme = dy
                    kayma = CGSize(width: dx * 0.7, height: dy)
                } else {
                    asagiCekme = 0
                    kayma = CGSize(width: dx, height: max(0, dy) * 0.6)
                }
            }
            .onEnded { deger in
                let dx = deger.translation.width
                let dy = deger.translation.height
                let yatay = abs(dx) > 50 && abs(dx) > abs(dy) * 1.25
                switch kip {
                case .ayrinti:
                    if yatay, let k = etkinInceleme {
                        let n = incelemeSira + (dx < 0 ? 1 : -1)
                        if k.noktalar.indices.contains(n) { noktayaGit(n) }
                    } else if dy > 58 { anaya() }
                    return
                case .bilgi:
                    if dy > 58 { anaya() }
                    return
                case .odak:
                    return
                default: break
                }
                if olcek > 1.01 {
                    withAnimation(.easeOut(duration: 0.2)) {
                        kayma = kaymaSinirla(kayma, olcek: olcek, taban: taban, sahne: sahne)
                        sonKayma = kayma
                    }
                } else if yatay {
                    if dx > 0 && sira == 0 {
                        kapat()
                    } else {
                        git(dx < 0 ? 1 : -1)
                    }
                } else if dy > 120 && abs(dy) > abs(dx) {
                    kapat()
                } else if dy < -58 && kip == .ana && !gizli {
                    withAnimation(.easeOut(duration: 0.2)) { kayma = .zero; sonKayma = .zero; asagiCekme = 0 }
                    bilgiyeGec()
                } else {
                    withAnimation(.easeOut(duration: 0.2)) {
                        asagiCekme = 0
                        kayma = .zero
                        sonKayma = .zero
                    }
                }
            }
    }

    /// Tek dokunuş: odak kipinde nokta; bilgi ve ayrıntıda esere dönüş; öbür kiplerde sade görünüm aç/kapa
    private func tekDokunus(_ konum: CGPoint, taban: CGSize, sahne: CGSize) {
        if odakModu {
            odakIsaretle(konum, taban: taban, sahne: sahne)
            return
        }
        switch kip {
        case .bilgi, .ayrinti: anaya()
        default:
            withAnimation(.easeInOut(duration: 0.25)) {
                sadeGorunum.toggle()
                if !sadeGorunum { sifirla(animasyonlu: false) }
            }
        }
    }

    /// Çift dokunuş: dokunulan yere 2,5 kat (sade görünümde); yakınken tümüne döner
    private func ciftDokunus(_ konum: CGPoint, taban: CGSize, sahne: CGSize) {
        guard kip == .ana || kip == .sade else { return }
        if olcek > 1.01 {
            sifirla(animasyonlu: true)
            return
        }
        let s: CGFloat = 2.5
        let d = CGSize(width: konum.x - sahne.width / 2, height: konum.y - sahne.height / 2)
        withAnimation(.easeOut(duration: 0.3)) {
            sadeGorunum = true
            olcek = s
            sonOlcek = s
            kayma = kaymaSinirla(CGSize(width: -d.width * s, height: -d.height * s), olcek: s, taban: taban, sahne: sahne)
            sonKayma = kayma
        }
    }

    private func sifirla(animasyonlu: Bool = false) {
        let islem = {
            olcek = 1.0
            sonOlcek = 1.0
            kayma = .zero
            sonKayma = .zero
            asagiCekme = 0.0
        }
        if animasyonlu {
            withAnimation(.easeOut(duration: 0.25), islem)
        } else {
            islem()
        }
    }

    private func git(_ fark: Int) {
        let yeni = sira + fark
        guard yeni >= 0, yeni < eserler.count else {
            withAnimation(.easeOut(duration: 0.2)) {
                kayma = .zero
                sonKayma = .zero
                asagiCekme = 0
            }
            return
        }
        withAnimation(.easeOut(duration: 0.2)) {
            sira = yeni
        }
    }

    private func kapat() {
        kapaninca?(sira)
        dismiss()
    }

    // MARK: - Ayrıntılar (`inspect`)

    private func incelemeBaslat(_ kayit: AyrintiKaydi) {
        bildirMenuAcik = false
        yaprakAcik = false
        bilgiAcik = false
        etkinInceleme = kayit
        noktayaGit(bekleyenNokta ?? 0)
        bekleyenNokta = nil
    }

    private func incelemeBitir(geriDon: Bool) {
        kameraGorevi?.cancel()
        kameraGorevi = nil
        etkinInceleme = nil
        incelemeSira = -1
        if geriDon && (olcek > 1.01 || kayma != .zero) {
            sifirla(animasyonlu: !hareketAz)
        }
    }

    private func noktayaGit(_ hedefSira: Int) {
        guard let inceleme = etkinInceleme, inceleme.noktalar.indices.contains(hedefSira) else { return }
        withAnimation(hareketAz ? nil : hareketEgri) { incelemeSira = hedefSira }
        // Panelin yeni boyu yerleşsin diye kamera bir kare sonra kurulur (sahne boyu değişince yeniden kurulur)
        kamerayiKur { noktaKamerasi(hedefSira, gorsel: simdikiGorsel) }
    }

    /// Kamera ayrıntıyı alt panelin üstündeki sahneye sığdırır (yazı tabloyu örtmez); 0,95 sn
    private func noktaKamerasi(_ hedefSira: Int, gorsel: Gorsel?) {
        guard let inceleme = etkinInceleme, hedefSira == incelemeSira,
              inceleme.noktalar.indices.contains(hedefSira) else { return }
        let taban = sonTaban, sahne = sonSahne
        let nokta = inceleme.noktalar[hedefSira]
        let devasaVar = !(gorsel.map { etkinBaglam.gorselAdresleri.devasaUrl($0) } ?? "").isEmpty
        let kaynakBoyut = devasaVar ? max(dogalUzunKenar, 4096.0) : dogalUzunKenar
        let enCok = AyrintiKurallari.yakinlasmaSiniri(
            kaynak: kaynakBoyut,
            taban: Double(max(taban.width, taban.height)),
            dpr: Double(UIScreen.main.scale),
            enCok: GoruntuleyiciKurallari.enBuyukOlcek
        )
        if let odak = AyrintiKurallari.noktaOdagi(
            nokta,
            taban: (Double(taban.width), Double(taban.height)),
            sahne: (Double(sahne.width), Double(sahne.height)),
            enCok: enCok,
            alan: IncelemeAlani(ust: 6, alt: 6)
        ) {
            withAnimation(hareketAz ? nil : .timingCurve(0.22, 0.7, 0.23, 1, duration: 0.95)) {
                olcek = CGFloat(odak.olcek)
                sonOlcek = CGFloat(odak.olcek)
                kayma = CGSize(width: odak.tx, height: odak.ty)
                sonKayma = kayma
                asagiCekme = 0
            }
        }
    }

    /// Ölçüler bir sonraki çizimde belli olur; kamera ondan sonra kurulur. Yeni istek eskisini iptal eder.
    private func kamerayiKur(_ islem: @escaping @MainActor () -> Void) {
        kameraGorevi?.cancel()
        kameraGorevi = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 60_000_000)
            guard !Task.isCancelled else { return }
            islem()
        }
    }

    /// Site `hareketAz()`: sistemin "Hareketi azalt"ı ya da sitenin hareket ayarı
    private var hareketAz: Bool { azHareket || TemaDeposu.shared.ayar.hareketAzaltilmis }


/// Eser.html `lens`: büyüteç, sapı ve camın içinde dört köşeli parıltı (28 × 28 görünüm kutusu)
private struct MercekSimgesi: View {
    var body: some View {
        Canvas { c, boy in
            let k = boy.width / 28
            var halka = Path(ellipseIn: CGRect(x: (11 - 8.4) * k, y: (11 - 8.4) * k, width: 16.8 * k, height: 16.8 * k))
            halka.move(to: CGPoint(x: 17 * k, y: 17 * k)); halka.addLine(to: CGPoint(x: 25 * k, y: 25 * k))
            halka.move(to: CGPoint(x: 18 * k, y: 19 * k)); halka.addLine(to: CGPoint(x: 23 * k, y: 24 * k))
            c.stroke(halka, with: .foreground, style: StrokeStyle(lineWidth: 1.4 * k, lineCap: .round, lineJoin: .round))
            var p = Path()
            p.move(to: CGPoint(x: 11 * k, y: 5 * k))
            p.addQuadCurve(to: CGPoint(x: 17 * k, y: 11 * k), control: CGPoint(x: 11.5 * k, y: 10.5 * k))
            p.addQuadCurve(to: CGPoint(x: 11 * k, y: 17 * k), control: CGPoint(x: 11.5 * k, y: 11.5 * k))
            p.addQuadCurve(to: CGPoint(x: 5 * k, y: 11 * k), control: CGPoint(x: 10.5 * k, y: 11.5 * k))
            p.addQuadCurve(to: CGPoint(x: 11 * k, y: 5 * k), control: CGPoint(x: 10.5 * k, y: 10.5 * k))
            c.fill(p, with: .foreground)
        }
        .accessibilityHidden(true)
    }
}
    // MARK: - Veri yükleme, koleksiyon ve bildirimler

    private func verileriYukle() async {
        if baglam == nil && yuklenenBaglam == nil {
            yuklenenBaglam = await GoruntuleyiciBaglami.yukle()
        }
        if let il = try? await IlerlemeKoprusu.shared.oku() {
            kotuler = il.kotuGorseller
            koleksiyonda = KoleksiyonKurallari.koleksiyondaMi(il, eser: simdikiEser)
            gelistirici = il[alan: "gelistirici"]?.nesne != nil
        }
        if (gelistirici || ortalama) && !gizli {
            odakVerisi = OdakVerisi(veriler: await SiteVerisi().veriler(OdakVerisi.dosyalar))
            kendiliginOdak()
        }
        if !ilkAcilisYapildi {
            ilkAcilisYapildi = true
            if incelemeyeBasla, let ayrinti = simdikiAyrinti {
                bekleyenNokta = incelemeNokta
                incelemeBaslat(ayrinti)
            } else if hikayeyeBasla, simdikiHikaye != nil {
                hikayeAcik = true
            }
        }
    }

    private func eserDegisti() {
        if odakModu { odakModu = false }
        zorlananGorsel = nil
        sifirla(animasyonlu: false)
        bildirMenuAcik = false
        mesaj = ""
        hikayeAcik = false
        bilgiAcik = false
        if etkinInceleme != nil {
            incelemeBitir(geriDon: false)
        }
        kendiliginOdak()
        Task {
            if let il = try? await IlerlemeKoprusu.shared.oku() {
                kotuler = il.kotuGorseller
                koleksiyonda = KoleksiyonKurallari.koleksiyondaMi(il, eser: simdikiEser)
            }
        }
    }

    private func koleksiyonDegistir(eser: Eser) async {
        let bugun = GunTarihi.gun(Date())
        do {
            var yeniDurum = !koleksiyonda
            try await IlerlemeKoprusu.shared.degistir { il in
                yeniDurum = KoleksiyonKurallari.degistir(&il, eser: eser, tarih: bugun)
            }
            koleksiyonda = yeniDurum
            goster(yeniDurum ? "Koleksiyona eklendi" : "Koleksiyondan çıkarıldı")
        } catch {
            // Site köprüsü henüz hazır değilse yerel durumu güncelle
            koleksiyonda.toggle()
            goster(koleksiyonda ? "Koleksiyona eklendi" : "Koleksiyondan çıkarıldı")
        }
    }

    private func nedenSec(neden: String, eser: Eser, gorsel: Gorsel?) async {
        bildirMenuAcik = false
        let bugun = GunTarihi.gun(Date())
        var sonraki: Gorsel? = nil
        do {
            try await IlerlemeKoprusu.shared.degistir { il in
                sonraki = BildirimKurallari.eseriBildir(&il, eser: eser, gorsel: gorsel, neden: neden, tarih: bugun)
                kotuler = il.kotuGorseller
            }
        } catch {
            // Köprü hazır değilse bellekteki `kotuler` üzerinde uygula
            var gecici = (try? Ilerleme(json: .nesne(.bos))) ?? Ilerleme(hamBos: true)
            gecici.kotuGorseller = kotuler
            sonraki = BildirimKurallari.eseriBildir(&gecici, eser: eser, gorsel: gorsel, neden: neden, tarih: bugun)
            kotuler = gecici.kotuGorseller
        }

        if neden == "Kötü görsel" {
            if let sonraki {
                zorlananGorsel = sonraki
                goster("Başka bir görsele geçildi")
            } else {
                goster("Başka görseli yok; pekiştirmede çıkmayacak")
            }
        } else {
            goster("Bildirildi: pekiştirmede çıkmayacak")
        }
    }
}

// MARK: - Z2c-3b: elle odak (sitenin js/goruntuleyici.js odak kipi, İş 150/159/161)

extension Goruntuleyici {
    /// Odak düğmesi geliştirici modunda ve "Sırayla ortala"da görünür
    private var odakGorunur: Bool { !gizli && (gelistirici || ortalama) && simdikiGorsel != nil }

    /// Görselin yerel adı (`gorselAdi(g)`); yoksa odak kaydedilemez
    private var simdikiAd: String { simdikiGorsel.flatMap { etkinBaglam.gorselAdresleri.yerelAd($0) } ?? "" }

    /// Odak verisi, bu cihazdaki elle odaklarla (her işaretten sonra `elleSurum` artar)
    private var guncelOdak: OdakVerisi {
        _ = elleSurum
        var o = odakVerisi
        o.cihaz = ElleOdaklar.hepsi
        return o
    }

    /// `elleOdakKaynagi(g)`: "cihaz", "depo" ya da nil
    private func odakKaynagi(_ ad: String) -> String? {
        let o = guncelOdak
        if OdakVerisi.gecerli(o.cihaz[ad]) { return "cihaz" }
        return OdakVerisi.gecerli(o.elleDosya[ad]) ? "depo" : nil
    }

    private func odakDurumu() -> String {
        let ad = simdikiAd
        let yazi: String
        switch odakKaynagi(ad) {
        case "cihaz": yazi = "Elle ortalandı ✓"
        case "depo": yazi = "Elle ortalandı ✓ (kalıcı)"
        default: yazi = guncelOdak.odak(ad) != nil ? "Otomatik (yüz bulma)" : "Otomatik (ortadan)"
        }
        var sayac = ""
        if ortalama {
            let n = eserler.filter { e in
                etkinBaglam.secilenGorsel(e, kotuler: kotuler).flatMap { etkinBaglam.gorselAdresleri.yerelAd($0) }
                    .map { odakKaynagi($0) != nil } ?? false
            }.count
            sayac = " · ortalanan \(n) / \(eserler.count)"
        }
        return "Odak: \(yazi)\(sayac)"
    }

    @ViewBuilder
    private func odakSatiri() -> some View {
        HStack(spacing: 8) {
            Button {
                if odakModu { odakModu = false; mesaj = "" } else { odakBasla() }
            } label: {
                Text(odakModu ? "Bitti" : "Odağı işaretle")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(GoruntuleyiciTema.murekkep)
                    .padding(.horizontal, 16)
                    .frame(minHeight: 44)
                    .background(RoundedRectangle(cornerRadius: 14).fill(GoruntuleyiciTema.zemin))
                    .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(GoruntuleyiciTema.kenar, lineWidth: 1))
            }
            .buttonStyle(.plain)
            if odakModu && odakKaynagi(simdikiAd) == "cihaz" {
                Button {
                    ElleOdaklar.koy(simdikiAd, nil)
                    elleSurum += 1
                    mesaj = "Elle odak kaldırıldı; otomatik odağa dönüldü."
                } label: {
                    Text("Otomatiğe dön")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(GoruntuleyiciTema.murekkep)
                        .padding(.horizontal, 16)
                        .frame(minHeight: 44)
                        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(GoruntuleyiciTema.kenar, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
        Text(odakDurumu())
            .font(.system(size: 12.5))
            .foregroundStyle(GoruntuleyiciTema.ikincilMurekkep)
    }

    private func odakBasla() {
        sifirla(animasyonlu: true)
        odakModu = true
        mesaj = "Ekranın ortasına gelecek noktaya dokun (yüz, ana figür). Çerçeve Tuval’de görünen alan."
    }

    /// "Sırayla ortala"da her yeni eserde odak kipi kendiliğinden açılır (Bitti ile kapatılan eserde yeniden açılmaz)
    private func kendiliginOdak() {
        guard ortalama, odakGorunur, !odakModu, kendiliginden != sira else { return }
        kendiliginden = sira
        odakBasla()
    }

    /// Tablonun ekrandaki dikdörtgeni (sahnenin yerel koordinatında)
    private func resimCercevesi(taban: CGSize, sahne: CGSize) -> CGRect {
        let s = olcek * CGFloat(1.0 - cekOrani * 0.45)
        let w = taban.width * s, h = taban.height * s
        return CGRect(x: sahne.width / 2 + kayma.width - w / 2, y: sahne.height / 2 + kayma.height - h / 2,
                      width: w, height: h)
    }

    /// Bugün'ün açılışta göstereceği alan: ekranı kaplar, odak yatayda ortada, dikeyde %36 (`cerceveGoster`)
    private func tuvalCercevesi(taban: CGSize, sahne: CGSize) -> CGRect? {
        guard sahne.width > 0, sahne.height > 0, taban.width > 0, taban.height > 0 else { return nil }
        let r = resimCercevesi(taban: taban, sahne: sahne)
        let ekranOrani = sahne.width / sahne.height
        let o = taban.width / taban.height
        let fw = o > ekranOrani ? ekranOrani / o : 1
        let fh = o > ekranOrani ? 1 : o / ekranOrani
        let p = guncelOdak.odak(simdikiAd) ?? [50, 50]
        let sol = min(1 - fw, max(0, p[0] / 100 - fw * 0.5))
        let ust = min(1 - fh, max(0, p[1] / 100 - fh * 0.36))
        return CGRect(x: r.minX + sol * r.width, y: r.minY + ust * r.height, width: fw * r.width, height: fh * r.height)
    }

    private func odakIsaretle(_ konum: CGPoint, taban: CGSize, sahne: CGSize) {
        let r = resimCercevesi(taban: taban, sahne: sahne)
        guard r.contains(konum) else { return }
        let nokta = [Double((konum.x - r.minX) / r.width * 100), Double((konum.y - r.minY) / r.height * 100)]
        let ad = simdikiAd
        guard !ad.isEmpty else { mesaj = "Bu görselin yerel kopyası yok; odak kaydedilemedi."; return }
        ElleOdaklar.koy(ad, nokta)
        elleSurum += 1
        mesaj = ortalama
            ? "Kaydedildi ✓ Beğenmezsen yeniden dokun; sonraki tabloya kaydır."
            : "Kaydedildi ✓ (%\(Int(nokta[0].rounded())), %\(Int(nokta[1].rounded()))). Beğenmezsen yeniden dokun, bitince “Bitti”. Kalıcı olması için Ayarlar → Elle odaklar’dan kopyala."
    }
}

private extension Ilerleme {
    init(hamBos: Bool) {
        try! self.init(json: .nesne(.bos))
    }
}
