// Z13 · Bugün yeni tasarımı ("Bugün · Ton"). Kaynak: Emre'nin yüklediği Bugun-Ton-Claude.zip (Claude-Bugun-Ton.txt,
// Bugun-Ton.html `layout()`/`update()`/`load()`, Bugun-Ton.mp4, Bugun-Ton.jpg). Prototip WebView'e gömülmez; veri
// uygulamanın kendi kaynaklarından (BugunDeposu: günün sanatçısı, odak, ayrıntılar, biyografi, imza, katalog).
// Hesaplar `NoraCekirdek/Bugun/BugunSahnesi.swift`'te (kâhin: Testler/kahin/bugun_ton.mjs).
//
// Sayfa: tam ekran tablo (kapak) → kaydırdıkça kamera her ayrıntının kendi kadrajına gider (yukarı kaydırınca geri) →
// son ayrıntıdan sonra tablo yumuşakça tam kadraja döner, rengi biyografinin zeminine yayılır; imza, ad ve metin
// sırayla belirir → "Hikâyelerde" (sanatçının hikâyesi ve dizi bölümleri; yoksa hiç yer tutmaz) → "Nasıl tanırım?"
// karşılaştırma → eser seçkisi.
import NoraCekirdek
import SwiftUI

/// T7: Bugün yerli sekme (G4 + G4b). DEBUG `-yalnizSite` ile site.
enum BugunGecisi {
  static var sekmeler: Set<Sekme> {
    #if DEBUG
    if CommandLine.arguments.contains("-yalnizSite") { return [] }
    #endif
    return [.bugun]
  }
}

struct BugunSekmesi: View {
  @Environment(KabukDurumu.self) private var kabuk
  @Environment(TemaDeposu.self) private var tema
  @Environment(\.scenePhase) private var evre
  @Environment(\.accessibilityReduceMotion) private var hareketAz
  @State private var depo = BugunDeposu()
  @State private var hareket = BugunHareketi()
  @State private var tarih = GunTarihi.gun(Date())
  @State private var deneme = 0
  @State private var acilan: Acilis?
  /// Dikey kaydırma konumu (biyografi ve sekme çubuğu için; sahne kendi konumunu doğrudan okur)
  @State private var kayma = 0.0
  /// Z23: kaydırmanın anlık konumu (yaslanma bırakılan yerden hesaplar; `kayma` ile aynı, sınıf olduğu için davranış
  /// her zaman son değeri okur)
  @State private var anlik = BugunAnlikKayma()
  /// Z23: başa dönüşte örtü (kamera bütün ayrıntılardan hızla geçmesin diye kaydırma örtünün arkasında olur)
  @State private var basaOrtu = 0.0
  @State private var yonKaymasi = 0.0
  @State private var asagi = true
  @State private var notBoylari: [Int: Double] = [:]
  @State private var sikisik: Set<Int> = []
  @State private var kagitBoyu = 0.0
  @State private var cubukGizli = false
  @State private var ekranUstu = 0.0
  @State private var ekranAlti = 0.0
  @State private var acilisBasladi = false
  @State private var imzaAcik = false
  @State private var yaziAcik = false
  @State private var hareketHatasi = false
  @State private var menu = false
  @State private var secici = false
  @State private var bildirim: String?
  @State private var bildirimIsi: Task<Void, Never>?
  /// Menüde seçilen öğe: menü kapanınca uygulanır (bölümse oraya kayılır)
  @State private var secilen: BugunMenusu.Oge?
  @State private var hedefBolum: String?
  @State private var adimBoyu = 1.0
  /// Z3v: "Paylaş" yaprağı (günün tablosu tek görsel olarak)
  @State private var paylas: PaylasIcerigi?
  #if DEBUG
  @State private var ciHazir = false
  #endif

  enum Acilis: Identifiable, Equatable {
    case resim, hikaye, incele, dinle
    /// Sanatçının n. eseri (seçki, karşılaştırma)
    case eser(Int)
    var id: String {
      switch self {
      case .resim: "resim"
      case .hikaye: "hikaye"
      case .incele: "incele"
      case .dinle: "dinle"
      case let .eser(i): "eser\(i)"
      }
    }
  }

  private var durgun: Bool { hareketAz || tema.ayar.hareket == "kapali" }
  private var etkin: Bool { evre == .active && kabuk.secili == .bugun }
  // js/egim.js egimBaslat: ayar açıkken eğim dinlenir (yalnız kapakta görünür)
  private var algilama: Bool { etkin && depo.egimAcik && !durgun && acilan == nil && kayma < 40 }

  var body: some View {
    Group {
      if let s = depo.sayfa, let resim = depo.resim {
        GeometryReader { g in
          sayfa(s, resim, g.size)
        }
        .ignoresSafeArea()
      } else if let hata = depo.hata {
        ContentUnavailableView {
          Text(hata)
        } description: {
          // Z4q: neyin neden inmediği (ör. "sanat-atlasi.pages.dev: data/yuruyus.json · İnternet bağlantısı yok")
          if let neden = depo.neden { Text(neden) }
        } actions: {
          Button("Yeniden dene") { deneme += 1 }
        }
      } else {
        ProgressView("Günün tablosu yükleniyor").tint(TonRenk.altin).foregroundStyle(TonRenk.fildisi)
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(TonRenk.komur.ignoresSafeArea())
    // Bugün her temada koyu (tablo önde); yalnız sayfanın kendisi, yapraklar ve tam ekranlar kendi temasında
    .environment(\.colorScheme, .dark)
    .background {
      GeometryReader { geo in
        Color.clear.onAppear { guvenliAlan(geo) }.onChange(of: geo.safeAreaInsets) { _, _ in guvenliAlan(geo) }
      }
    }
    .task(id: "\(etkin)-\(tarih)-\(deneme)") {
      guard etkin else { return }
      await depo.yukle(tarih: tarih)
    }
    .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
      tarih = GunTarihi.gun(Date())
    }
    .onChange(of: evre) { _, yeni in if yeni == .active { tarih = GunTarihi.gun(Date()) } }
    .onChange(of: algilama) { _, ac in if ac { hareket.baslat() } else { hareket.durdur() } }
    .onChange(of: depo.sayfa?.tablo.sanatciId) { _, _ in
      notBoylari = [:]
      sikisik = []
      acilisBasladi = false
      if evre == .active { acilisiBaslat() }
    }
    .onDisappear {
      hareket.durdur()
      AdOkuyucu.shared.durdur()
    }
    .overlay(alignment: .bottom) { bildirimBalonu }
    .alert("Hareket ayarı kaydedilemedi", isPresented: $hareketHatasi) { Button("Tamam") {} }
    .sheet(item: $paylas) { PaylasYapragi(icerik: $0) }
    .sheet(isPresented: $menu, onDismiss: menuKapandi) {
      if let s = depo.sayfa {
        BugunMenusu(ogeler: menuOgeleri(s)) { oge in
          secilen = oge
          menu = false
        }
      }
    }
    .sheet(isPresented: $secici) {
      BugunSanatciSecici(depo: depo) { id in
        secici = false
        Task {
          if await depo.sanatciSec(id) {
            deneme += 1
          } else {
            bildir("Sanatçı değiştirilemedi")
          }
        }
      }
    }
    #if DEBUG
    .task(id: depo.sayfa?.tablo.tarih) { await paylasKartlariniCiz() }
    #endif
    .sekmeCubuguGizli(cubukGizli && etkin, sekme: .bugun)
    .fullScreenCover(item: $acilan) { kip in tamEkran(kip) }
  }

  @ViewBuilder private func tamEkran(_ kip: Acilis) -> some View {
    if let e = depo.sayfa?.eser, kip == .dinle, let b = depo.baglam {
      DinleEkrani(eser: e, baglam: b)  // Y1
    } else if case let .eser(i) = kip, depo.eserler.indices.contains(i) {
      Goruntuleyici(eserler: depo.eserler, baslangic: i, baglam: depo.baglam)
    } else if let e = depo.sayfa?.eser {
      Goruntuleyici(
        eserler: [e], baslangic: 0, incelemeyeBasla: kip == .incele,
        hikayeyeBasla: kip == .hikaye, baglam: depo.baglam)
    }
  }

  private func guvenliAlan(_ geo: GeometryProxy) {
    // Kabuğun sekme çubuğu için yaptığı ek inset ölçüye ikinci kez katılmasın.
    let pencere = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
      .first { $0.activationState == .foregroundActive }?.keyWindow
    ekranUstu = Double(pencere?.safeAreaInsets.top ?? geo.safeAreaInsets.top)
    ekranAlti = Double(pencere?.safeAreaInsets.bottom ?? 0)
  }

  // MARK: Sayfa

  /// Notlar: önce tablonun kendisi (künye, ad, eserin notu), sonra ayrıntılar
  private func notlar(_ s: BugunTablosu) -> [(etiket: String, baslik: String, metin: String)] {
    let kunye = [s.tablo.yil.map(String.init), s.akim].compactMap { $0 }.joined(separator: " · ")
    var l = [(BugunTonu.notEtiketi(0, eser: s.tablo.eser, kunye: kunye), s.tablo.eser,
              depo.eserNotu.isEmpty ? s.kunye : depo.eserNotu)]
    for (j, n) in s.kayit.noktalar.enumerated() {
      l.append((BugunTonu.notEtiketi(j + 1, eser: s.tablo.eser, kunye: kunye), n.ad, n.metin))
    }
    return l
  }

  private func sahneKur(_ s: BugunTablosu, _ resim: UIImage, _ boy: CGSize, notAlti: Double) -> BugunSahnesi {
    let H = Double(boy.height)
    let ustler = notlar(s).indices.map { H - notAlti - (notBoylari[$0] ?? H * 0.26) }
    return BugunSahnesi(
      genislik: Double(boy.width), yukseklik: H,
      oran: Double(resim.size.width / max(1, resim.size.height)), kirp: depo.kirp,
      odak: (Double(depo.odak.x), Double(depo.odak.y)), yakin: depo.yakin,
      noktalar: s.kayit.noktalar.map(\.alan), notUstleri: ustler, azHareket: durgun)
  }

  private func sayfa(_ s: BugunTablosu, _ resim: UIImage, _ boy: CGSize) -> some View {
    let W = Double(boy.width), H = Double(max(1, boy.height))
    let notAlti = BugunTonu.notAlti(yukseklik: H, altGuvenli: ekranAlti)
    let sahne = sahneKur(s, resim, boy, notAlti: notAlti)
    let d = sahne.durum(kayma)
    let yan = BugunTonu.yan(W)
    return ScrollViewReader { kaydir in
      ScrollView {
        VStack(spacing: 0) {
          ZStack(alignment: .top) {
            // Adımların çapaları (`step(i)`, "Resmin içinde gezin")
            VStack(spacing: 0) {
              ForEach(0...sahne.notSayisi, id: \.self) { i in
                Color.clear.frame(height: sahne.adim).id("adim\(i)")
              }
            }
            .accessibilityHidden(true)
            // Sahne kaydırılan bölümün içinde ekrana yapışık (`position: sticky`); kendi konumunu aynı yerleşim
            // geçişinde okur, kamera kaydırmayla birebir gider.
            GeometryReader { g in
              let ust = -Double(g.frame(in: .scrollView).minY)
              let yapis = min(max(0, ust), sahne.turYuksekligi - H)
              BugunSahneGorunumu(
                s: s, resim: resim, sahne: sahne, d: sahne.durum(ust), notlar: notlar(s), yan: yan, notAlti: notAlti,
                kapakAlti: BugunTonu.kapakAlti(yukseklik: H, altGuvenli: ekranAlti), ust: ekranUstu,
                imza: depo.imza, yikamaResmi: depo.yikama, imzaAcik: imzaAcik || durgun, yaziAcik: yaziAcik || durgun,
                durgun: durgun, egim: hareket.deger, koleksiyonda: depo.koleksiyonda, sikisik: sikisik,
                dinlenir: SesOzelligi.acik && s.eser != nil && depo.baglam != nil,
                eylem: { sahneEylemi($0, kaydir) },
                notBoyu: { j, h in notOlculdu(j, h, H: H, baslik: notlar(s)[j].baslik) }
              )
              .frame(width: W, height: H)
              .offset(y: yapis)
            }
            .frame(height: sahne.turYuksekligi)
          }
          .frame(height: sahne.turYuksekligi, alignment: .top)
          .id("bas")

          BugunKagidi(
            s: s, depo: depo, d: d, W: W, H: H, yan: yan, durgun: durgun,
            ad: { AdOkuyucu.shared.oku(id: s.tablo.sanatciId, ad: s.tablo.sanatci, kunye: depo.kunye) },
            sanatciAc: { sanatciSayfasi(s) },
            eserAc: { acilan = .eser($0) }
          )
          .padding(.top, -sahne.bindirme)
          .onGeometryChange(for: Double.self) { Double($0.size.height) } action: { kagitBoyu = $0 }
          .id("hayat")

          BugunSeckisi(
            s: s, depo: depo, W: W, yan: yan, altPay: BugunTonu.galeriAlti(altGuvenli: ekranAlti),
            eserAc: { acilan = .eser($0) },
            tamami: { git("#/sanatci/" + s.tablo.sanatciId + "/eserler", .galeri, donus: true) },
            basa: { kaydirGit("bas", kaydir) },
            menu: { menu = true }
          )
          .id("galeri")
        }
        .modifier(BugunKaymaIzi(icerik: true) { kaydi($0, sahne) })
      }
      .scrollIndicators(.hidden)
      // Bir kaydırmada en çok bir not (Emre: "yanlışlıkla iki sayfa iniyor")
      .scrollTargetBehavior(BugunAdimDavranisi(sahne: sahne, anlik: anlik))
      .modifier(BugunKaymaIzi(icerik: false) { kaydi($0, sahne) })
      .background(TonRenk.komur)
      .overlay { TonRenk.komur.opacity(basaOrtu).ignoresSafeArea().allowsHitTesting(basaOrtu > 0) }
      .onChange(of: hedefBolum) { _, hedef in
        guard let hedef else { return }
        hedefBolum = nil
        kaydirGit(hedef, kaydir)
      }
      // Sekmeye yeniden dokununca başa döner (Emre'nin isteği)
      .onChange(of: kabuk.yenidenDokunma[.bugun]) { _, _ in
        guard kayma > 1 else { return }
        kaydirGit("bas", kaydir)
      }
      .onChange(of: kabuk.yerliAdres[.bugun], initial: true) { _, adres in
        guard let adres else { return }
        if adres.hasPrefix("#/gunun/") {
          git("#/sanatci/" + String(adres.dropFirst("#/gunun/".count)), .galeri)
        } else if adres == "#/gunun" {
          anlik.serbest()
          kaydir.scrollTo("hayat", anchor: .top)
        } else {
          anlik.serbest()
          kaydir.scrollTo("bas", anchor: .top)
        }
        kabuk.adresIslendi(.bugun)
      }
      #if DEBUG
      .task { ciKaydirBaslat(s, sahne, kaydir) }
      #endif
      .onAppear {
        #if DEBUG
          if CommandLine.arguments.contains("-bugunKarsilastir"), NoraSanatApp.arguman("-bugunKaydir") == nil {
            try? Data(s.tablo.sanatciId.utf8).write(
              to: FileManager.default.temporaryDirectory.appendingPathComponent("bugun-hazir"), options: .atomic)
          }
        #endif
        if evre == .active { acilisiBaslat() }
      }
      // Uygulama açılırken ekran açılış görüntüsünün arkasında kurulur; hareket uygulama öne gelince başlar.
      .onChange(of: evre) { _, yeni in if yeni == .active { acilisiBaslat() } }
    }
  }

  private func notOlculdu(_ j: Int, _ h: Double, H: Double, baslik: String) {
    if notBoylari[j] != h { notBoylari[j] = h }
    if !sikisik.contains(j), BugunTonu.sikisikMi(baslik: baslik, notBoyu: h, yukseklik: H) { sikisik.insert(j) }
  }

  private func kaydi(_ y: Double, _ sahne: BugunSahnesi) {
    anlik.y = y
    if abs(y - yonKaymasi) > 6 {
      asagi = y > yonKaymasi
      yonKaymasi = y
    }
    kayma = y
    if adimBoyu != sahne.adim { adimBoyu = sahne.adim }
    let gizle = BugunTonu.cubukGizli(y: y, sahne: sahne, galeriUstu: sahne.kagitUstu + kagitBoyu, asagi: asagi)
    if gizle != cubukGizli { cubukGizli = gizle }
  }

  private func kaydirGit(_ hedef: String, _ kaydir: ScrollViewProxy) {
    anlik.serbest()
    if durgun {
      kaydir.scrollTo(hedef, anchor: .top)
    } else if hedef == "bas", kayma > adimBoyu * 1.5 {
      basaDon(kaydir)
    } else {
      withAnimation(.easeInOut(duration: 0.9)) { kaydir.scrollTo(hedef, anchor: .top) }
    }
  }

  /// Z23 (Emre: "Bugün tuşuna basınca animasyonlu şekilde yukarı çıksın, bütün sayfaları aşırı hızlı geçiyor"):
  /// sayfa 0,28 sn'de koyulaşır, örtünün arkasında başa atlanır, kapak 0,55 sn'de yeniden belirir ve açılış yazısı oynar.
  private func basaDon(_ kaydir: ScrollViewProxy) {
    guard basaOrtu == 0 else { return }
    withAnimation(.easeIn(duration: 0.28)) { basaOrtu = 1 }
    Task { @MainActor in
      try? await Task.sleep(for: .milliseconds(300))
      var t = Transaction()
      t.disablesAnimations = true
      anlik.serbest()
      withTransaction(t) { kaydir.scrollTo("bas", anchor: .top) }
      acilisBasladi = false
      try? await Task.sleep(for: .milliseconds(60))
      acilisiBaslat()
      withAnimation(.easeOut(duration: 0.55)) { basaOrtu = 0 }
    }
  }

  /// Z23: adına dokununca sanatçı sayfası; geri dönünce Bugün'e gelinir
  private func sanatciSayfasi(_ s: BugunTablosu) {
    git("#/sanatci/" + s.tablo.sanatciId, .galeri, donus: true)
  }

  private func sahneEylemi(_ e: BugunSahneGorunumu.Eylem, _ kaydir: ScrollViewProxy) {
    switch e {
    case .tamEkran: if depo.sayfa?.eser != nil { acilan = .resim }
    case .dinle: acilan = .dinle
    case .hayati: kaydirGit("hayat", kaydir)
    case .sanatci: if let s = depo.sayfa { sanatciSayfasi(s) }
    case .gez: kaydirGit("adim1", kaydir)
    case .basa: kaydirGit("bas", kaydir)
    case .menu: menu = true
    case .kaydet:
      Titresim.secim()
      Task {
        guard let yeni = await depo.koleksiyonDegistir() else { return bildir("Kaydedilemedi") }
        bildir(yeni ? "Eser kaydedildi" : "Kaydedilenlerden çıkarıldı")
      }
    }
  }

  // MARK: Menü

  private func menuOgeleri(_ s: BugunTablosu) -> [BugunMenusu.Oge] {
    var l: [BugunMenusu.Oge] = [
      .init(ad: "Sanatçıyı değiştir") { secici = true },
      .init(ad: s.tablo.sanatci, bolum: "bas"),
      .init(ad: "Resmin içinde gezin", bolum: "adim1"),
      .init(ad: "Hayatı", bolum: "hayat"),
    ]
    if !BugunKagidi.yapraklar(s.tablo.sanatciId).isEmpty { l.append(.init(ad: "Hikâyelerde", bolum: "raf")) }
    if depo.eserler.count > 1 { l.append(.init(ad: "Eserleri karşılaştır", bolum: "karsilastir")) }
    if depo.eserler.count > 1 { l.append(.init(ad: "Eser seçkisi", bolum: "galeri")) }
    l.append(.init(ad: "Paylaş") { paylas = PaylasIcerigi(s, depo: depo, adim: Int((kayma / max(1, adimBoyu)).rounded())) })
    // Uygulamanın öbür yerleri (önceki Bugün'ün bağlantıları)
    let tur = BugunTuru(adet: kabuk.calisRozeti)
    l.append(.init(ad: "Sanatçı sayfası", ayrac: true) { sanatciSayfasi(s) })
    l.append(.init(ad: tur.adet > 0 ? "\(tur.baslik) · \(tur.alt)" : tur.baslik) { git(tur.adres, .calis) })
    if let e = s.eser, depo.baglam?.ayrinti(e) != nil { l.append(.init(ad: "İncele") { acilan = .incele }) }
    if let e = s.eser, depo.baglam?.hikaye(e) != nil { l.append(.init(ad: "Eserin hikâyesi") { acilan = .hikaye }) }
    if SesOzelligi.acik, s.eser != nil, depo.baglam != nil { l.append(.init(ad: "Dinleyerek bak") { acilan = .dinle }) }
    if !durgun, hareket.varMi {
      l.append(.init(ad: depo.egimAcik ? "Telefonu eğince tablo oynasın: açık" : "Telefonu eğince tablo oynasın: kapalı") {
        egimDegistir()
      })
    }
    l.append(.init(ad: "Ben: ilerleme ve ayarlar") { git("#/ilerleme", .ben) })
    return l
  }

  private func menuKapandi() {
    guard let o = secilen else { return }
    secilen = nil
    if let b = o.bolum { hedefBolum = b } else { o.eylem?() }
  }

  private func egimDegistir() {
    let yeni = !depo.egimAcik
    Task {
      do {
        _ = try await IlerlemeKoprusu.shared.degistir { $0.ayarla("egim", .mantik(yeni)) }
        depo.egimAcik = yeni
      } catch { hareketHatasi = true }
    }
  }

  // MARK: Açılış, bildirim

  /// Açılış: imza 0,32 sn sonra 1,5 sn'de soldan sağa yazılır (`sign`), kapak yazısı 15 pt aşağıdan yükselir (850 ms)
  private func acilisiBaslat() {
    guard !acilisBasladi, depo.sayfa != nil else { return }
    acilisBasladi = true
    guard !durgun else {
      imzaAcik = true
      yaziAcik = true
      return
    }
    imzaAcik = false
    yaziAcik = false
    withAnimation(.timingCurve(0.18, 0.78, 0.24, 1, duration: 0.85)) { yaziAcik = true }
    withAnimation(.easeInOut(duration: 1.5).delay(0.32)) { imzaAcik = true }
  }

  private func bildir(_ metin: String) {
    bildirimIsi?.cancel()
    withAnimation(.easeOut(duration: 0.25)) { bildirim = metin }
    UIAccessibility.post(notification: .announcement, argument: metin)
    bildirimIsi = Task { @MainActor in
      try? await Task.sleep(for: .milliseconds(1700))
      guard !Task.isCancelled else { return }
      withAnimation(.easeOut(duration: 0.25)) { bildirim = nil }
    }
  }

  /// `#toast`
  @ViewBuilder private var bildirimBalonu: some View {
    if let bildirim {
      Text(bildirim).font(TonYazi.outfit(15)).foregroundStyle(TonRenk.hex("#302318"))
        .padding(.vertical, 12).padding(.horizontal, 20)
        .background(TonRenk.hex("#fff4dd"), in: Capsule())
        .padding(.bottom, 105).allowsHitTesting(false).transition(.opacity)
        .accessibilityHidden(true)
    }
  }

  #if DEBUG
  /// CI (Testler/ci/ekran.sh, bugun): `-bugunKaydir <bölüm>` (kapak, ayrinti, hayati, hikayeler, karsilastir, eserler)
  /// o bölüme gider; durum `tmp/bugun-durum`'a, bölümün adı `tmp/bugun-hazir`'a yazılır. `-bugunAdim n`: n. ayrıntı.
  /// Not yükseklikleri ölçülene dek (en çok 10 sn) bekler. Görünümün görevine bağlı değil: ölçüler ya da sanatçı
  /// değişip görünüm yeniden kurulunca iptal olmaz (ilk sürümde `.task(id:)` iptal olup `bugun-hazir` hiç yazılmıyordu).
  private func ciKaydirBaslat(_ s: BugunTablosu, _ sahne: BugunSahnesi, _ kaydir: ScrollViewProxy) {
    guard !ciHazir, let bolum = NoraSanatApp.arguman("-bugunKaydir") else { return }
    ciHazir = true
    let notSayisi = sahne.notSayisi
    Task { @MainActor in
      for _ in 0..<50 where notBoylari.count < notSayisi {
        try? await Task.sleep(for: .milliseconds(200))
      }
      try? await Task.sleep(for: .milliseconds(600))
      anlik.serbest()
      switch bolum {
      case "ayrinti":
        let n = Int(NoraSanatApp.arguman("-bugunAdim") ?? "") ?? 2
        kaydir.scrollTo("adim\(min(n, notSayisi))", anchor: .top)
      case "hayati": kaydir.scrollTo("hayat", anchor: .top)
      case "hikayeler": kaydir.scrollTo("raf", anchor: .top)
      case "karsilastir": kaydir.scrollTo("karsilastir", anchor: .top)
      case "eserler": kaydir.scrollTo("galeri", anchor: .top)
      default: break
      }
      try? await Task.sleep(for: .seconds(3))
      let d = sahne.durum(kayma)
      let durum = "sanatci \(s.tablo.sanatciId) kayma \(Int(kayma)) adim \(String(format: "%.2f", d.k)) "
        + "cikis \(String(format: "%.2f", d.cikis)) not \(notSayisi) olculen \(notBoylari.count) imza \(depo.imza != nil) "
        + "raf \(BugunKagidi.yapraklar(s.tablo.sanatciId).count) eser \(depo.eserler.count)"
      let tmp = FileManager.default.temporaryDirectory
      try? Data(durum.utf8).write(to: tmp.appendingPathComponent("bugun-durum"), options: .atomic)
      try? Data(bolum.utf8).write(to: tmp.appendingPathComponent("bugun-hazir"), options: .atomic)
    }
  }

  /// CI (Testler/ci/ekran.sh, bugun): `-paylasKartiCiz` ile kartın iki boyu ve iki teması tmp/paylas-<boy>-<tema>.png'ye
  /// yazılır (ilk ayrıntıyla; tasarımla karşılaştırmak için), sonra paylaş yaprağı açılır; bitince tmp/paylas-hazir.
  private func paylasKartlariniCiz() async {
    guard CommandLine.arguments.contains("-paylasKartiCiz"), let s = depo.sayfa else { return }
    try? await Task.sleep(for: .seconds(2))
    let icerik = PaylasIcerigi(s, depo: depo, adim: 0)
    guard let t = await icerik.tablo() else { return }
    let m = PaylasMalzemesi(icerik, tablo: t)
    let tmp = FileManager.default.temporaryDirectory
    var yazilan: [String] = []
    for boy in PaylasKarti.Boy.allCases {
      for ad in TemaAdi.allCases {
        guard let png = m.ciz(boy, renkler: .sabit(ad))?.pngData() else { continue }
        let dosya = "paylas-\(boy.rawValue)-\(ad.rawValue).png"
        try? png.write(to: tmp.appendingPathComponent(dosya), options: .atomic)
        yazilan.append(dosya)
      }
    }
    paylas = icerik
    try? await Task.sleep(for: .seconds(4))
    let ozet = yazilan.joined(separator: " ") + " | " + s.tablo.sanatciId + " | " + (icerik.nokta?.ad ?? "-")
    try? Data(ozet.utf8).write(to: tmp.appendingPathComponent("paylas-hazir"), options: .atomic)
  }
  #endif

  /// `donus`: açılan sayfadan geri çıkınca Bugün'e dönülür (Galeri'nin köküne değil)
  private func git(_ adres: String, _ sekme: Sekme, donus: Bool = false) {
    kabuk.donusSekmesi = donus ? .bugun : nil
    kabuk.sec(sekme)
    Gezgin.shared.git(adres)
  }
}

/// Bırakılan kaydırmayı sahnenin duraklarına yaslar (`BugunSahnesi.yaslanma`): bir el hareketi en çok bir not ilerler,
/// biyografide kaydırma serbest.
private struct BugunAdimDavranisi: ScrollTargetBehavior {
  let sahne: BugunSahnesi
  let anlik: BugunAnlikKayma
  func updateTarget(_ target: inout ScrollTarget, context: TargetContext) {
    let enCok = max(0, Double(context.contentSize.height - context.containerSize.height))
    if Date() < anlik.serbestBitis { return }
    // Z23: başlangıç bırakılan yer (önceden sistemin önerdiği varıştı: fark hep 0 olduğundan hızlı bir savurma en yakın
    // durağa, çoğu zaman geldiği yere geri dönüyordu; Emre: "hızlıca kaydırınca hareketi iptal ediyor")
    let y = sahne.yaslanma(baslangic: anlik.y, hedef: Double(target.rect.minY))
    target.rect.origin.y = CGFloat(min(max(0, y), enCok))
  }
}

/// Z23: kaydırmanın son okunan konumu (ScrollTargetBehavior değer tipi; bırakış anındaki konumu buradan okur)
final class BugunAnlikKayma {
  var y = 0.0
  /// Programla kaydırma (başa dön, menüdeki bölüm): bu ana dek yaslanma uygulanmaz. ScrollTargetBehavior `scrollTo`'ya
  /// da uygulanıyor; yoksa "başa" hedefi bir önceki durağa çekiliyordu (Emre: "Bugün'e basınca rastgele bir yere geliyor").
  var serbestBitis = Date.distantPast
  func serbest(_ sure: Double = 1.4) { serbestBitis = Date().addingTimeInterval(sure) }
}

/// Kaydırma konumu. iOS 18'de ScrollView'in kaydırma geometrisi doğrudan okunur (`icerik: false`, ScrollView'e
/// takılır); iOS 17'de içeriğin `.scrollView` uzayındaki yeri (`icerik: true`, içeriğe takılır).
private struct BugunKaymaIzi: ViewModifier {
  let icerik: Bool
  let degisti: (Double) -> Void
  func body(content: Content) -> some View {
    if #available(iOS 18, *) {
      if icerik {
        content
      } else {
        content.onScrollGeometryChange(for: Double.self) { $0.contentOffset.y + $0.contentInsets.top } action: {
          _, y in degisti(y)
        }
      }
    } else if icerik {
      content.onGeometryChange(for: Double.self) { -$0.frame(in: .scrollView).minY } action: { degisti($0) }
    } else {
      content
    }
  }
}
