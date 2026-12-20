// Z13 · Bugün yeni tasarımı: biyografi (`#paper`), "Hikâyelerde" (`#shelf`), "Nasıl tanırım?" (`#compare`) ve eser
// seçkisi (`#gallery`). Kaynak: Bugun-Ton-Claude.zip (Bugun-Ton.html CSS'i, `load()`, `related()`).
import NoraCekirdek
import SwiftUI

struct BugunKagidi: View {
  let s: BugunTablosu
  let depo: BugunDeposu
  let d: BugunSahnesi.Durum
  let W: Double
  let H: Double
  let yan: Double
  let durgun: Bool
  let ad: () -> Void
  /// Z23: ada dokununca sanatçı sayfası
  let sanatciAc: () -> Void
  let eserAc: (Int) -> Void

  @State private var devamAcik = false
  @State private var hikayeler = HikayeDeposu.shared

  /// Sanatçının kimliğiyle eşleşen hikâyeler ve dizi bölümleri
  @MainActor static func yapraklar(_ sanatci: String) -> [BugunYapragi] {
    let h = HikayeDeposu.shared
    return BugunYapragi.liste(sanatci: sanatci, hikaye: h.hikaye(sanatci), bolumler: h.sanatcininBolumleri(sanatci)) {
      h.dizi($0)?.ad
    }
  }

  var body: some View {
    let bio = BugunTonu.biyografi(s.hayat)
    let yapraklar = Self.yapraklar(s.tablo.sanatciId)
    VStack(alignment: .leading, spacing: 0) {
      susBasligi.opacity(d.baslikOpak)
      adSatiri.padding(.top, 16).opacity(d.adOpak).offset(y: d.yukselme)
      Text(s.sonKunye).font(TonYazi.news(18, italik: true)).foregroundStyle(TonRenk.vurgu)
        .padding(.top, 12).padding(.bottom, 24)
        .opacity(d.adOpak).offset(y: d.yukselme)
      Group {
        if !bio.ozet.isEmpty { ozet(bio.ozet) }
        devam(bio.devam)
      }
      .opacity(d.govdeOpak)
      if !yapraklar.isEmpty {
        BugunRafi(yapraklar: yapraklar, yan: yan, H: H, durgun: durgun)
          .padding(.top, 32).padding(.bottom, 42)
          .id("raf")
      }
      if depo.eserler.count > 1 {
        karsilastirma.padding(.top, yapraklar.isEmpty ? 35 : 0).id("karsilastir")
      }
    }
    .padding(.top, 54).padding(.horizontal, yan).padding(.bottom, 45)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(alignment: .top) { perde }
    .task { await hikayeler.yukle() }
    .onChange(of: s.tablo.sanatciId) { _, _ in devamAcik = false }
  }

  // MARK: Zemin

  /// `#paper:after`: tablonun koyulaştırılmış rengi sağ üstten yayılır; üstte 34svh yukarı taşar ve maskeyle sahneye
  /// karışır (beyaz geçiş ya da sert sınır yok). Saydamlığı `--veil`.
  private var perde: some View {
    GeometryReader { g in
      let toplam = max(1, Double(g.size.height) + 0.34 * H)
      let p = depo.pigment
      let renk = Color(.sRGB, red: p.r, green: p.g, blue: p.b, opacity: 1)
      let merkez = UnitPoint(x: 0.88, y: min(1, 0.31 * H / toplam))
      ZStack {
        LinearGradient(
          stops: [
            .init(color: TonRenk.hex("#211d19"), location: 0),
            .init(color: TonRenk.hex("#201c19"), location: min(1, 0.7 * H / toplam)),
            .init(color: TonRenk.komur, location: 1),
          ], startPoint: .top, endPoint: .bottom)
        Rectangle()
          .fill(RadialGradient(colors: [renk.opacity(0.86), renk.opacity(0)], center: merkez, startRadius: 0,
                               endRadius: 0.88 * W))
          .scaleEffect(x: 1, y: 0.48 * H / (0.88 * W), anchor: merkez)
      }
      .frame(width: W, height: toplam)
      .clipped()
      .mask {
        if durgun {
          Color.black
        } else {
          LinearGradient(
            stops: [
              .init(color: .clear, location: 0), .init(color: .clear, location: min(1, 0.04 * H / toplam)),
              .init(color: .black.opacity(0.2), location: min(1, 0.13 * H / toplam)),
              .init(color: .black.opacity(13.0 / 15), location: min(1, 0.28 * H / toplam)),
              .init(color: .black, location: min(1, 0.35 * H / toplam)), .init(color: .black, location: 1),
            ], startPoint: .top, endPoint: .bottom)
        }
      }
      .offset(y: -0.34 * H)
      .opacity(d.perde)
    }
    .allowsHitTesting(false)
    .accessibilityHidden(true)
  }

  // MARK: Başlık

  /// `.orn`: ✧ RESSAMIN HAYATI ——— imza (sağda; çıkışta sağa doğru açılır)
  private var susBasligi: some View {
    HStack(spacing: 10) {
      Text("✧").font(TonYazi.news(16)).accessibilityHidden(true)
      TonEtiket("Ressamın hayatı", renk: TonRenk.vurgu)
      Rectangle().fill(TonRenk.vurgu.opacity(0.5)).frame(maxWidth: 70, maxHeight: 1).frame(height: 1)
        .accessibilityHidden(true)
      if let imza = depo.imza {
        let en = W * 0.32
        Spacer(minLength: 0)
        Image(uiImage: imza).renderingMode(.template).resizable().scaledToFit()
          .frame(width: en, height: 42, alignment: .trailing)
          .foregroundStyle(TonRenk.imza)
          .mask(alignment: .leading) { Rectangle().frame(width: en * (1 - d.silme)) }
          .accessibilityLabel(s.tablo.sanatci + " imzası")
      } else {
        Spacer(minLength: 0)
      }
    }
    .foregroundStyle(TonRenk.vurgu)
    .frame(minHeight: 42)
    .padding(.bottom, 9)
    .accessibilityElement(children: .combine)
    .accessibilityAddTraits(.isHeader)
  }

  /// `#paper h2`: ilk parça eğik ve küçük, son parça Bodoni; yanında "Adını dinle"
  private var adSatiri: some View {
    let boy = BugunTonu.olcek(W, 37, 10, 54)
    let p = BugunTonu.kagitAdi(s.tablo.sanatci)
    let yazi = TonYazi.uiBodoni(boy)
    return HStack(alignment: .center, spacing: 9) {
      VStack(alignment: .leading, spacing: 1) {
        if !p.ilk.isEmpty {
          Text(p.ilk).font(TonYazi.news(boy * 0.7, italik: true, stil: .title1)).tracking(-0.03 * boy * 0.7)
        }
        Text(p.son).font(Font(yazi)).tracking(-0.055 * boy)
          .tonSatir(yazi, boy * 1.04)
          .lineLimit(2).minimumScaleFactor(0.6)
      }
      .foregroundStyle(TonRenk.fildisi)
      .frame(maxWidth: .infinity, alignment: .leading)
      .contentShape(Rectangle())
      .onTapGesture(perform: sanatciAc)
      .accessibilityElement(children: .combine)
      .accessibilityLabel(s.tablo.sanatci)
      .accessibilityHint("Sanatçı sayfasını açar")
      .accessibilityAddTraits([.isHeader, .isButton])
      .accessibilityAction(perform: sanatciAc)
      if SesOzelligi.acik {
        Button(action: ad) {
          TonIkon(simge: .ses).foregroundStyle(TonRenk.vurgu)
            .frame(width: 44, height: 44)
            .overlay(Circle().strokeBorder(TonRenk.hex("#ab835a", 0x7a / 255), lineWidth: 1))
            .contentShape(Circle())
        }
        .buttonStyle(TonBasma())
        .accessibilityLabel("Adını dinle")
        .accessibilityHint(ipa.map { "Okunuşu: " + $0 } ?? "")
      }
    }
  }

  private var ipa: String? { depo.kunye?["ipa"]?["yazi"]?.metin ?? depo.kunye?["ipa"]?.metin }

  // MARK: Biyografi

  private var metinBoyu: Double { BugunTonu.olcek(W, 18, 4.9, 22) }

  /// `.bio`: ilk harf Bodoni 60, vurgu renginde; metin harfin yanından akar
  private func ozet(_ metin: String) -> some View {
    let font = TonYazi.uiNews(metinBoyu)
    return BuyukHarfliParagraf(
      harf: String(metin.prefix(1)), metin: String(metin.dropFirst()), font: font,
      harfFont: TonYazi.uiBodoni(60), satir: font.pointSize * 1.42,
      renk: UIColor(TonRenk.govde), harfRengi: UIColor(TonRenk.vurgu))
  }

  /// `details`: "Hayatını okumaya devam et" (devamı yoksa "Kaynak"); kaynak bağlantısıyla
  @ViewBuilder private func devam(_ metin: String) -> some View {
    if !metin.isEmpty || s.kaynakAdresi != nil {
      VStack(alignment: .leading, spacing: 0) {
        Button {
          if durgun { devamAcik.toggle() } else { withAnimation(.easeInOut(duration: 0.3)) { devamAcik.toggle() } }
        } label: {
          HStack(spacing: 8) {
            Image(systemName: "arrowtriangle.right.fill").font(.system(size: 9))
              .rotationEffect(.degrees(devamAcik ? 90 : 0))
            Text(metin.isEmpty ? "Kaynak" : "Hayatını okumaya devam et").font(TonYazi.outfit(15))
          }
          .foregroundStyle(TonRenk.vurgu)
          .padding(.vertical, 17).frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
        }
        .buttonStyle(TonBasma())
        .accessibilityValue(devamAcik ? "Açık" : "Kapalı")
        if devamAcik {
          VStack(alignment: .leading, spacing: 14) {
            ForEach(Array(metin.split(whereSeparator: \.isNewline).enumerated()), id: \.offset) { _, p in
              Text(String(p)).font(TonYazi.news(18)).foregroundStyle(TonRenk.govde)
                .tonSatir(TonYazi.uiNews(18), 18 * 1.42)
                .fixedSize(horizontal: false, vertical: true)
            }
            if let u = s.kaynakAdresi {
              Link(destination: u) {
                Text((s.kaynak.isEmpty ? (u.host ?? "Kaynak") : s.kaynak) + " ↗").font(TonYazi.outfit(13))
                  .foregroundStyle(TonRenk.vurgu).frame(minHeight: 44)
              }
            } else if !s.kaynak.isEmpty {
              Text("Kaynak: " + s.kaynak).font(TonYazi.outfit(13)).foregroundStyle(TonRenk.vurgu)
            }
          }
          .transition(.opacity)
        }
      }
    }
  }

  // MARK: Karşılaştırma

  /// `#compare`: "Nasıl tanırım?" · "Yan yana iki eser"; sürüklenen çizgiyle iki eser, künyeleri ve tanıma notu
  private var karsilastirma: some View {
    let a = depo.eserler[0], b = depo.eserler[1]
    func kunye(_ e: Eser) -> String {
      [e.gorunenAd, e.yil.map(String.init) ?? (e.tarih.isEmpty ? nil : e.tarih)].compactMap { $0 }.joined(separator: " · ")
    }
    return VStack(alignment: .leading, spacing: 0) {
      TonEtiket("Nasıl tanırım?", renk: TonRenk.vurgu)
      (Text("Yan yana ").font(TonYazi.news(33, stil: .title1))
        + Text("iki eser").font(TonYazi.news(33, italik: true, stil: .title1)))
        .foregroundStyle(TonRenk.fildisi).tracking(-0.7)
        .padding(.top, 11).padding(.bottom, 17)
        .accessibilityAddTraits(.isHeader)
      // Soldaki günün eseri: sahnede zaten açık olan resim kullanılır (Emre: "ikinci resim çıkmıyor"; 1280 px kopya
      // açılmayınca yer tutucu kalıyordu). Ötekiler için yedek adres de verilir.
      BugunKarsilastirma(sol: depo.adres(a, genislik: 1280), sag: depo.adres(b, genislik: 1280),
                         solYedek: depo.yedekAdres(a), sagYedek: depo.yedekAdres(b),
                         solHazir: a.id == s.eser?.id ? depo.resim : nil,
                         solAd: a.gorunenAd, sagAd: b.gorunenAd)
      HStack(alignment: .top, spacing: 20) {
        Text(kunye(a)).frame(maxWidth: .infinity, alignment: .leading)
        Text(kunye(b)).multilineTextAlignment(.trailing).frame(maxWidth: .infinity, alignment: .trailing)
      }
      .font(TonYazi.news(16, italik: true)).foregroundStyle(TonRenk.vurgu)
      .padding(.vertical, 14)
      if !s.taninma.isEmpty {
        Text(s.taninma).font(TonYazi.news(18)).foregroundStyle(TonRenk.govde)
          .tonSatir(TonYazi.uiNews(18), 18 * 1.42)
          .fixedSize(horizontal: false, vertical: true)
      }
    }
  }
}

/// `.compare`: alttaki ikinci eser, üstte günün eseri soldan çizgiye kadar; çizgi sürüklenir ya da dokunulan yere gelir.
/// Sayfanın dikey kaydırması bozulmasın diye yalnız çizginin çevresinden sürüklenir.
struct BugunKarsilastirma: View {
  let sol: URL?
  let sag: URL?
  var solYedek: URL? = nil
  var sagYedek: URL? = nil
  /// Elde olan resim (günün eseri sahnede zaten yüklü)
  var solHazir: UIImage? = nil
  let solAd: String
  let sagAd: String
  @State private var bolum = 0.52

  var body: some View {
    GeometryReader { g in
      let w = Double(g.size.width)
      ZStack(alignment: .topLeading) {
        UzakGorsel(url: sag, icerik: .fill, yedek: sagYedek, odak: [50, 14])
        UzakGorsel(url: sol, icerik: .fill, yedek: solYedek, odak: [50, 23], hazir: solHazir)
          .mask(alignment: .leading) { Rectangle().frame(width: w * bolum) }
        Rectangle().fill(TonRenk.fildisi).frame(width: 1).offset(x: w * bolum)
          .accessibilityHidden(true)
        TonIkon(simge: .ikiYon, boyut: 21).foregroundStyle(TonRenk.yaprakYazi)
          .padding(10).background(TonRenk.hex("#fcf6e7"), in: Circle())
          .shadow(color: .black.opacity(0.2), radius: 3, y: 1)
          .position(x: w * bolum, y: Double(g.size.height) / 2)
          .accessibilityHidden(true)
        // Çizginin çevresi sürüklenir
        Color.clear.frame(width: 64).contentShape(Rectangle())
          .offset(x: w * bolum - 32)
          .gesture(DragGesture(minimumDistance: 0, coordinateSpace: .named("karsilastir")).onChanged { v in
            bolum = min(1, max(0, Double(v.location.x) / max(1, w)))
          })
      }
      .coordinateSpace(.named("karsilastir"))
      .contentShape(Rectangle())
      .gesture(SpatialTapGesture().onEnded { v in
        withAnimation(.easeOut(duration: 0.25)) { bolum = min(1, max(0, Double(v.location.x) / max(1, w))) }
      })
    }
    .aspectRatio(1.09, contentMode: .fit)
    .clipped()
    .shadow(color: TonRenk.hex("#321803", 0x30 / 255), radius: 12, y: 9)
    .accessibilityElement()
    .accessibilityLabel("İki eseri karşılaştır: \(solAd) ve \(sagAd)")
    .accessibilityValue("%\(Int((bolum * 100).rounded()))")
    .accessibilityHint("Çizgiyi yana sürükle")
    .accessibilityAdjustableAction { yon in
      switch yon {
      case .increment: bolum = min(1, bolum + 0.1)
      case .decrement: bolum = max(0, bolum - 0.1)
      @unknown default: break
      }
    }
  }
}

// MARK: Hikâyelerde

/// `#shelf`: yatay kaydırmalı kartlar, "1 / n"
struct BugunRafi: View {
  let yapraklar: [BugunYapragi]
  let yan: Double
  let H: Double
  let durgun: Bool
  @State private var gorunen: String?
  @State private var depo = HikayeDeposu.shared

  var body: some View {
    let n = yapraklar.count
    let sira = (gorunen.flatMap { g in yapraklar.firstIndex { $0.id == g } } ?? 0) + 1
    VStack(alignment: .leading, spacing: 13) {
      HStack {
        TonEtiket("Hikâyelerde", renk: TonRenk.vurgu).accessibilityAddTraits(.isHeader)
        Spacer()
        if n > 1 {
          Text("\(sira) / \(n)").font(TonYazi.news(16, italik: true)).foregroundStyle(TonRenk.vurgu)
            .accessibilityLabel("\(n) hikâyeden \(sira).")
        }
      }
      GeometryReader { g in
        let en = Double(g.size.width) * (n == 1 ? 1 : 0.91)
        ScrollView(.horizontal) {
          LazyHStack(alignment: .top, spacing: 13) {
            ForEach(yapraklar) { y in
              yaprak(y).frame(width: en).id(y.id)
            }
          }
          .scrollTargetLayout()
        }
        .contentMargins(.horizontal, yan, for: .scrollContent)
        .padding(.horizontal, -yan)
        .scrollIndicators(.hidden)
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: $gorunen)
      }
      .frame(height: 300)
    }
  }

  private func yaprak(_ y: BugunYapragi) -> some View {
    let satir = depo.satir(y.hikaye)
    return Button {
      if let b = y.bolum { HikayeKoprusu.bolumAc(b) } else { HikayeKoprusu.oku(y.hikaye.id) }
    } label: {
      ZStack(alignment: .bottomLeading) {
        TonRenk.hex("#281f18")
        UzakGorsel(url: satir.kapak, icerik: .fill, yedek: satir.kapakYedek, odak: [50, 34])
          .visualEffect { c, p in
            // `--drift`: şerit ekrana girerken görsel hafifçe büyükten oturur
            let ust = Double(p.frame(in: .global).minY) / max(1, H)
            return c.scaleEffect(durgun ? 1 : 1 + 0.08 * min(1, max(0, (ust - 0.32) / 0.65)))
          }
        LinearGradient(
          stops: [
            .init(color: TonRenk.hex("#140a03", 0), location: 0),
            .init(color: TonRenk.hex("#170e07", 0x55 / 255), location: 0.27),
            .init(color: TonRenk.hex("#170e07", 0xde / 255), location: 0.78),
            .init(color: TonRenk.hex("#170e07", 0xfa / 255), location: 1),
          ], startPoint: .top, endPoint: .bottom)
        VStack(alignment: .leading, spacing: 10) {
          TonEtiket(y.etiket, renk: TonRenk.hex("#f6d098"), aralik: 1.6)
          Text(y.hikaye.baslik).font(TonYazi.news(30, stil: .title1)).tracking(-0.6)
            .tonSatir(TonYazi.uiNews(30, stil: .title1), 30 * 1.03)
            .multilineTextAlignment(.leading).lineLimit(4)
            .fixedSize(horizontal: false, vertical: true)
          HStack {
            Text("Hikâyeyi oku")
            Spacer()
            Text("⟶").accessibilityHidden(true)
          }
          .font(TonYazi.news(17, italik: true))
          .padding(.top, 12)
          .overlay(alignment: .top) { Rectangle().fill(TonRenk.hex("#ffedcf", 0x55 / 255)).frame(height: 1) }
          .padding(.top, 4)
        }
        .foregroundStyle(TonRenk.hex("#fff8e8"))
        .padding(.horizontal, 20).padding(.top, 24 + 66).padding(.bottom, 19)
      }
      .frame(maxWidth: .infinity, minHeight: 260, maxHeight: 300)
      .clipped()
      .contentShape(Rectangle())
    }
    .buttonStyle(TonBasma())
    .accessibilityElement(children: .combine)
    .accessibilityLabel("\(y.etiket): \(y.hikaye.baslik)")
    .accessibilityHint("Hikâyeyi oku")
  }
}

// MARK: Eser seçkisi

/// `#gallery`: koyu yeşil zemin, "Eser seçkisi", yatay kartlar (kırpmasız), "Seçkinin tamamı", "Başa dön" ve menü
struct BugunSeckisi: View {
  let s: BugunTablosu
  let depo: BugunDeposu
  let W: Double
  let yan: Double
  let altPay: Double
  let eserAc: (Int) -> Void
  let tamami: () -> Void
  let basa: () -> Void
  let menu: () -> Void

  /// Seçkide en çok bu kadar eser (tamamı Galeri'de)
  private let enCok = 12

  var body: some View {
    let digerleri = Array(depo.eserler.indices.dropFirst().prefix(enCok))
    VStack(alignment: .leading, spacing: 0) {
      TonSus(metin: "Sanatçının eserleri")
      (Text("Eser ").font(TonYazi.bodoni(39)) + Text("seçkisi").font(TonYazi.news(39, italik: true, stil: .title1)))
        .tracking(-0.055 * 39)
        .foregroundStyle(TonRenk.fildisi)
        .padding(.top, 19)
        .accessibilityAddTraits(.isHeader)
      if !digerleri.isEmpty {
        ScrollView(.horizontal) {
          LazyHStack(alignment: .top, spacing: 20) {
            ForEach(digerleri, id: \.self) { i in kart(i).frame(width: (W - 2 * yan) * 0.72) }
          }
          .scrollTargetLayout()
        }
        .scrollIndicators(.hidden)
        .scrollTargetBehavior(.viewAligned)
        .contentMargins(.horizontal, yan, for: .scrollContent)
        .padding(.horizontal, -yan)
        .padding(.vertical, 25)
      }
      Button(action: tamami) {
        HStack(spacing: 16) { Text("Seçkinin tamamı"); TonIkon(simge: .sag, boyut: 18) }
          .font(TonYazi.outfit(15)).foregroundStyle(TonRenk.altin)
          .frame(minHeight: 44).contentShape(Rectangle())
      }
      .accessibilityHint("Galeri'de sanatçının bütün eserleri")
      .padding(.bottom, 8)
      HStack {
        Button(action: basa) {
          HStack(spacing: 9) { Text("Başa dön"); TonIkon(simge: .yukari, boyut: 16) }
            .frame(minHeight: 44).contentShape(Rectangle())
        }
        Spacer()
        Button(action: menu) {
          HStack(spacing: 9) { Text("Bugünün bölümleri"); TonIkon(simge: .daha, boyut: 16) }
            .frame(minHeight: 44).contentShape(Rectangle())
        }
      }
      .font(TonYazi.outfit(14)).foregroundStyle(TonRenk.fildisi)
      .padding(.top, 16)
      .overlay(alignment: .top) { Rectangle().fill(Color.white.opacity(0.2)).frame(height: 1) }
      .padding(.top, 18)
    }
    .buttonStyle(TonBasma())
    .padding(.top, 45).padding(.horizontal, yan).padding(.bottom, altPay)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background {
      LinearGradient(
        stops: [.init(color: TonRenk.hex("#23332e"), location: 0), .init(color: TonRenk.hex("#121917"), location: 0.85)],
        startPoint: .topLeading, endPoint: .bottomTrailing)
    }
  }

  private func kart(_ i: Int) -> some View {
    let e = depo.eserler[i]
    let alt = [e.yil.map(String.init) ?? (e.tarih.isEmpty ? nil : e.tarih), e.muze.isEmpty ? nil : e.muze]
      .compactMap { $0 }.joined(separator: " · ")
    return Button { eserAc(i) } label: {
      VStack(alignment: .leading, spacing: 0) {
        UzakGorsel(url: depo.adres(e), icerik: .fit)
          .aspectRatio(0.83, contentMode: .fit)
          .background(Color.black.opacity(0.13))
          .shadow(color: .black.opacity(0.2), radius: 10, y: 9)
        Text(e.gorunenAd).font(TonYazi.news(22, italik: true))
          .tonSatir(TonYazi.uiNews(22, italik: true), 22 * 1.14)
          .foregroundStyle(TonRenk.fildisi)
          .multilineTextAlignment(.leading).lineLimit(3)
          .padding(.top, 17)
        if !alt.isEmpty {
          TonEtiket(alt, aralik: 1).lineLimit(2).padding(.top, 5)
        }
      }
      .contentShape(Rectangle())
    }
    .accessibilityElement(children: .combine)
    .accessibilityHint("Tam ekran aç")
  }
}
