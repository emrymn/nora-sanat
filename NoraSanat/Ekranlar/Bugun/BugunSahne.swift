// Z13 · Bugün yeni tasarımı: tam ekran sahne (`#stage`). Kaynak: Bugun-Ton-Claude.zip (Bugun-Ton.html `#stage`, `#scene`,
// `#front`, `#coverText`, `#inside`, `.note` CSS'i ve `update()`). Bütün değerler `BugunSahnesi.Durum`'dan.
import NoraCekirdek
import SwiftUI

struct BugunSahneGorunumu: View {
  enum Eylem { case tamEkran, dinle, hayati, gez, basa, menu, kaydet, sanatci }

  let s: BugunTablosu
  let resim: UIImage
  let sahne: BugunSahnesi
  let d: BugunSahnesi.Durum
  let notlar: [(etiket: String, baslik: String, metin: String)]
  let yan: Double
  let notAlti: Double
  let kapakAlti: Double
  let ust: Double
  let imza: UIImage?
  /// Bulanık zemin için tablonun küçük kopyası (BugunDeposu.yikama)
  let yikamaResmi: UIImage?
  let imzaAcik: Bool
  let yaziAcik: Bool
  let durgun: Bool
  let egim: CGPoint?
  let koleksiyonda: Bool
  let sikisik: Set<Int>
  let dinlenir: Bool
  let eylem: (Eylem) -> Void
  let notBoyu: (Int, Double) -> Void

  @Environment(\.accessibilityReduceMotion) private var hareketAz
  @State private var salinim = false

  private var W: Double { sahne.genislik }
  private var H: Double { sahne.yukseklik }

  var body: some View {
    ZStack(alignment: .topLeading) {
      TonRenk.sahne
      yikama
      sahneResmi
      icBaslik
      notKatmani
      onBaslik
      kapakYazisi
    }
    .frame(width: W, height: H)
    .clipped()
  }

  // MARK: Tablo

  /// `#stage:before`: tablonun bulanık rengi, çıkışta yayılır (`--glow`)
  @ViewBuilder private var yikama: some View {
    if d.parilti > 0.001, let yikamaResmi {
      Image(uiImage: yikamaResmi).resizable().scaledToFill()
        .frame(width: W * 1.24, height: H * 1.24)
        .blur(radius: 49).saturation(0.82)
        .frame(width: W, height: H)
        .opacity(d.parilti)
        .allowsHitTesting(false).accessibilityHidden(true)
    }
  }

  private var sahneResmi: some View {
    let r = d.resim
    let h = r.w / sahne.oran
    let aci = durgun ? 0 : Double(d.kapak)
    let gorunen = min(d.maskeSon, H - d.kirpAlt)
    let a = min(max(0, d.maskeDolu / H), 1)
    let b = min(1, max(a + 0.001, gorunen / H))
    return ZStack(alignment: .topLeading) {
      Image(uiImage: resim).resizable()
        .frame(width: r.w, height: h)
        .offset(x: r.x, y: r.y)
        .rotation3DEffect(.degrees(Double(egim?.x ?? 0) * 3 * aci), axis: (0, 1, 0))
        .rotation3DEffect(.degrees(-Double(egim?.y ?? 0) * 3 * aci), axis: (1, 0, 0))
        .opacity(d.resimOpak)
      // Hareketi Azalt: yakınlaşma yok; ayrıntı tablonun üstünde ince bir çerçeveyle gösterilir
      if durgun, let n = ayrintiNo, s.kayit.noktalar.indices.contains(n) {
        let k = s.kayit.noktalar[n].alan
        Rectangle().strokeBorder(TonRenk.altin, lineWidth: 1.5)
          .frame(width: max(8, k.width * r.w), height: max(8, k.height * h))
          .offset(x: r.x + k.minX * r.w, y: r.y + k.minY * h)
      }
      // `#scene:after` (`--hero`): kapakta üstte ve altta koyu geçiş
      LinearGradient(
        stops: [
          .init(color: TonRenk.hex("#120d09", 0x6b / 255), location: 0), .init(color: .clear, location: 0.2),
          .init(color: .clear, location: 0.45), .init(color: TonRenk.hex("#130f0c", 0x57 / 255), location: 0.61),
          .init(color: TonRenk.hex("#120d0a", 0xde / 255), location: 0.85), .init(color: TonRenk.hex("#15110e"), location: 1),
        ], startPoint: .top, endPoint: .bottom
      )
      .frame(width: W, height: H)
      .opacity(d.kapak)
    }
    .frame(width: W, height: H, alignment: .topLeading)
    .mask {
      LinearGradient(
        stops: [.init(color: .black, location: 0), .init(color: .black, location: a), .init(color: .clear, location: b)],
        startPoint: .top, endPoint: .bottom)
    }
    .contentShape(Rectangle())
    .onTapGesture { eylem(.tamEkran) }
    .accessibilityElement()
    .accessibilityLabel(s.tablo.eser + " · Tam ekran")
    .accessibilityAddTraits(.isButton)
    .accessibilityAction { eylem(.tamEkran) }
  }

  /// Hareketi Azalt'ta gösterilen ayrıntı (notun sırası − 2)
  private var ayrintiNo: Int? {
    let j = Int(d.k.rounded())
    return j >= 2 ? j - 2 : nil
  }

  // MARK: Üst şeritler

  /// `#front`: tarih; kaydet ve menü
  private var onBaslik: some View {
    HStack(alignment: .center) {
      Text(Date().formatted(.dateTime.day().month(.wide).locale(Locale(identifier: "tr_TR")))
        .uppercased(with: Locale(identifier: "tr_TR")))
        .font(TonYazi.outfit(10.5, agirlik: 500)).tracking(2).foregroundStyle(TonRenk.fildisi)
      Spacer()
      Button { eylem(.kaydet) } label: {
        TonIkon(simge: .kaydet, dolu: koleksiyonda ? TonRenk.hex("#ecc991") : nil)
          .frame(width: 40, height: 44).contentShape(Rectangle())
      }
      .accessibilityLabel(koleksiyonda ? "Kaydedilenlerden çıkar" : "Eseri kaydet")
      .accessibilityAddTraits(koleksiyonda ? .isSelected : [])
      Button { eylem(.menu) } label: {
        TonIkon(simge: .daha).frame(width: 40, height: 44).contentShape(Rectangle())
      }
      .accessibilityLabel("Menü")
    }
    .buttonStyle(TonBasma())
    .foregroundStyle(TonRenk.fildisi)
    .shadow(color: .black.opacity(0.5), radius: 6, y: 1)
    .padding(.top, ust + 19 - 0).padding(.horizontal, yan)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    .opacity(d.kapak)
    .allowsHitTesting(d.kapakEtkin)
    .accessibilityHidden(!d.kapakEtkin)
  }

  /// `#inside`: "↑ Bugün" ve "Hayatı ↓"
  private var icBaslik: some View {
    HStack {
      Button { eylem(.basa) } label: {
        HStack(spacing: 6) { TonIkon(simge: .yukari, boyut: 18); Text("Bugün") }
          .frame(minHeight: 44).contentShape(Rectangle())
      }
      .accessibilityLabel("Başa dön")
      Spacer()
      Button { eylem(.hayati) } label: {
        HStack(spacing: 6) { Text("Hayatı"); TonIkon(simge: .asagi, boyut: 18) }
          .frame(minHeight: 44).contentShape(Rectangle())
      }
    }
    .font(TonYazi.outfit(14)).foregroundStyle(TonRenk.fildisi)
    .shadow(color: .black, radius: 6, y: 1)
    .buttonStyle(TonBasma())
    .padding(.top, ust + 19).padding(.horizontal, yan)
    .frame(maxWidth: .infinity, alignment: .top)
    .background(alignment: .top) {
      LinearGradient(colors: [TonRenk.hex("#160e08", 0x6b / 255), .clear], startPoint: .top, endPoint: .bottom)
        .frame(height: ust + 85).allowsHitTesting(false)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    .opacity(d.icBaslik)
    .allowsHitTesting(d.icEtkin)
    .accessibilityHidden(!d.icEtkin)
  }

  // MARK: Kapak

  private var adBoyu: Double { BugunTonu.kapakAdBoyu(genislik: W, ad: s.tablo.sanatci, imzali: imza != nil) }

  /// `#coverText`: ad (imzasızda daha büyük), imza, "Eser · yıl", dinle ve tam ekran, "Resmin içinde gezin"
  private var kapakYazisi: some View {
    let ad = adBoyu
    let adYazi = TonYazi.uiBodoni(ad)
    let eserSatiri = [s.tablo.eser, s.tablo.yil.map(String.init)].compactMap { $0 }.joined(separator: " · ")
    let eserBoyu = BugunTonu.eserSatiriBoyu(s.tablo.eser)
    return VStack(alignment: .leading, spacing: 0) {
      Button { eylem(.sanatci) } label: {
        Text(s.tablo.sanatci)
          .font(Font(adYazi)).tracking(-0.055 * ad)
          .tonSatir(adYazi, ad * 1.04)
          .lineLimit(2).minimumScaleFactor(26 / ad)
          .multilineTextAlignment(.leading)
          .frame(maxWidth: .infinity, alignment: .leading)
          .contentShape(Rectangle())
      }
      .accessibilityLabel(s.tablo.sanatci)
      .accessibilityHint("Sanatçı sayfasını açar")
      .accessibilityAddTraits(.isHeader)
      if let imza {
        let boy = min(66, max(38, H * 0.06)), en = W * 0.44
        Image(uiImage: imza).renderingMode(.template).resizable().scaledToFit()
          .frame(width: en, height: boy, alignment: .leading)
          .foregroundStyle(TonRenk.imza)
          // `@keyframes sign`: soldan sağa yazılır
          .mask(alignment: .leading) { Rectangle().frame(width: imzaAcik ? en : 0) }
          .padding(.top, 7)
          .accessibilityLabel(s.tablo.sanatci + " imzası")
      }
      HStack(alignment: .center, spacing: 8) {
        Text(eserSatiri).font(TonYazi.news(eserBoyu, italik: true))
          .tonSatir(TonYazi.uiNews(eserBoyu, italik: true), eserBoyu * 1.19)
          .frame(maxWidth: .infinity, alignment: .leading)
        if dinlenir {
          Button { eylem(.dinle) } label: { TonIkon(simge: .dinle).frame(width: 42, height: 44).contentShape(Rectangle()) }
            .accessibilityLabel("Dinleyerek bak")
        }
        Button { eylem(.tamEkran) } label: {
          TonIkon(simge: .genislet).frame(width: 42, height: 44).contentShape(Rectangle())
        }
        .accessibilityLabel("Tam ekran")
      }
      Button { eylem(.gez) } label: {
        HStack(spacing: 10) {
          Text("Resmin içinde gezin")
          TonIkon(simge: .asagi, boyut: 17).offset(y: salinim ? 4 : 0)
        }
        .font(TonYazi.outfit(14)).foregroundStyle(TonRenk.davet)
        .frame(maxWidth: .infinity, minHeight: 44).contentShape(Rectangle())
      }
      .padding(.top, H <= 730 ? 0 : 13)
    }
    .buttonStyle(TonBasma())
    .foregroundStyle(TonRenk.fildisi)
    .shadow(color: TonRenk.hex("#16110b").opacity(0.6), radius: 8, y: 2)
    .padding(.horizontal, yan).padding(.bottom, kapakAlti)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
    .offset(y: -38 * (1 - d.kapak) + (yaziAcik ? 0 : 15))
    .opacity(d.kapak)
    .allowsHitTesting(d.kapakEtkin)
    .accessibilityHidden(!d.kapakEtkin)
    .onAppear {
      guard !durgun else { return }
      withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) { salinim = true }
    }
  }

  // MARK: Notlar

  /// `.note`: o adımın notu altta; künye/eser adı, başlık, metin, altında ince pirinç çizgi
  private var notKatmani: some View {
    ZStack(alignment: .bottomLeading) {
      ForEach(Array(notlar.enumerated()), id: \.offset) { j, n in
        let olcu = BugunTonu.notYazisi(genislik: W, yukseklik: H, sikisik: sikisik.contains(j))
        let opak = d.notOpak(j)
        VStack(alignment: .leading, spacing: 0) {
          TonEtiket(n.etiket).lineSpacing(2)
          Text(n.baslik).font(TonYazi.news(olcu.baslik, stil: .title2)).tracking(-1)
            .tonSatir(TonYazi.uiNews(olcu.baslik, stil: .title2), olcu.baslik)
            .padding(.top, BugunTonu.kisa(H) ? 9 : 13).padding(.bottom, BugunTonu.kisa(H) ? 9 : 12)
            .accessibilityAddTraits(.isHeader)
          Text(n.metin).font(TonYazi.news(olcu.metin)).foregroundStyle(TonRenk.not)
            .tonSatir(TonYazi.uiNews(olcu.metin), olcu.metin * olcu.satir)
            .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(TonRenk.fildisi)
        .shadow(color: TonRenk.hex("#16110b"), radius: 4, y: 2)
        .frame(maxWidth: .infinity, alignment: .leading)
        .onGeometryChange(for: Double.self) { Double($0.size.height) } action: { notBoyu(j, $0) }
        .overlay(alignment: .bottomLeading) {
          LinearGradient(colors: [TonRenk.hex("#b2925c", 0x77 / 255), .clear], startPoint: .leading, endPoint: UnitPoint(x: 0.7, y: 0))
            .frame(height: 1).offset(y: 22)
        }
        .opacity(opak)
        .offset(y: d.notKayma(j))
        .animation(hareketAz ? nil : .easeOut(duration: opak > 0.5 ? 0.2 : 0.1), value: opak > 0.5)
        .accessibilityHidden(opak < 0.5)
      }
    }
    .padding(.horizontal, yan).padding(.bottom, notAlti)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
    .allowsHitTesting(false)
  }
}

/// `button:active{transform:scale(.966);opacity:.75}`
struct TonBasma: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .scaleEffect(configuration.isPressed ? 0.966 : 1)
      .opacity(configuration.isPressed ? 0.75 : 1)
      .animation(.easeOut(duration: 0.22), value: configuration.isPressed)
  }
}
