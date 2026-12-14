// Z13 · Bugün yeni tasarımı: "Bugün" menüsü (`menu()`) ve "Sanatçılar" seçicisi (`picker()`). Kaynak: Bugun-Ton-Claude.zip
// (Bugun-Ton.html `dialog` CSS'i). Seçici, Ayarlar'daki "Başka bir sanatçı getir" ile aynı kayda (`gununDegisim`)
// yazar; havuz sitenin `gununHavuzu()`'su.
import NoraCekirdek
import SwiftUI

/// `dialog#panel`: açık kâğıt, satırlar arasında ince çizgi, sağda ok
struct BugunMenusu: View {
  struct Oge {
    let ad: String
    /// Sayfadaki bölümün çapası (menü kapanınca oraya kayılır)
    var bolum: String?
    /// Öncesinde ayraç ("Uygulamada")
    var ayrac = false
    var eylem: (() -> Void)?

    init(ad: String, bolum: String) {
      self.ad = ad
      self.bolum = bolum
    }

    init(ad: String, ayrac: Bool = false, eylem: @escaping () -> Void) {
      self.ad = ad
      self.ayrac = ayrac
      self.eylem = eylem
    }
  }

  let ogeler: [Oge]
  let sec: (Oge) -> Void
  @Environment(\.dismiss) private var kapat

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 0) {
        BugunYaprakBasligi(baslik: "Bugün") { kapat() }
        ForEach(Array(ogeler.enumerated()), id: \.offset) { _, o in
          if o.ayrac {
            TonEtiket("Uygulamada", renk: TonRenk.yaprakVurgu).padding(.top, 22).padding(.bottom, 8)
              .accessibilityAddTraits(.isHeader)
          }
          BugunYaprakSatiri(ad: o.ad) { sec(o) }
        }
      }
      .padding(.horizontal, BugunTonu.yan(390)).padding(.top, 20).padding(.bottom, 26)
    }
    .background(TonRenk.yaprak)
    .presentationDetents([.medium, .large])
    .presentationCornerRadius(22)
    .presentationBackground(TonRenk.yaprak)
    .environment(\.colorScheme, .light)
  }
}

struct BugunYaprakBasligi: View {
  let baslik: String
  let kapat: () -> Void
  var body: some View {
    HStack {
      TonEtiket(baslik, renk: TonRenk.yaprakVurgu).accessibilityAddTraits(.isHeader)
      Spacer()
      Button(action: kapat) {
        TonIkon(simge: .kapat).foregroundStyle(TonRenk.yaprakYazi).frame(width: 44, height: 44).contentShape(Rectangle())
      }
      .buttonStyle(TonBasma())
      .accessibilityLabel("Kapat")
    }
    .padding(.bottom, 6)
  }
}

struct BugunYaprakSatiri<Sol: View>: View {
  let ad: String
  let sol: Sol
  let yap: () -> Void

  init(ad: String, yap: @escaping () -> Void) where Sol == EmptyView {
    self.ad = ad
    self.sol = EmptyView()
    self.yap = yap
  }

  init(ad: String, yap: @escaping () -> Void, @ViewBuilder sol: () -> Sol) {
    self.ad = ad
    self.sol = sol()
    self.yap = yap
  }

  var body: some View {
    Button(action: yap) {
      HStack(spacing: 14) {
        sol
        Text(ad).font(TonYazi.outfit(15)).multilineTextAlignment(.leading)
        Spacer(minLength: 8)
        TonIkon(simge: .sag, boyut: 18).foregroundStyle(TonRenk.yaprakVurgu)
      }
      .foregroundStyle(TonRenk.yaprakYazi)
      .frame(maxWidth: .infinity, minHeight: 53, alignment: .leading)
      .overlay(alignment: .top) { Rectangle().fill(TonRenk.yaprakCizgi).frame(height: 1) }
      .contentShape(Rectangle())
    }
    .buttonStyle(TonBasma())
  }
}

/// `picker()`: "Sanatçılar · n", "Günün sanatçısına dön", arama, adlar (küçük görsel, ad, dönem)
struct BugunSanatciSecici: View {
  let depo: BugunDeposu
  /// nil: günün sanatçısına dön
  let sec: (String?) -> Void
  @State private var arama = ""
  @Environment(\.dismiss) private var kapat

  private struct Satir: Identifiable {
    let id, ad, donem: String
    let gorsel: URL?
  }

  private var satirlar: [Satir] {
    guard let k = depo.baglam?.katalog else { return [] }
    let tr = Locale(identifier: "tr_TR")
    func katla(_ s: String) -> String {
      s.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: tr).replacingOccurrences(of: "ı", with: "i")
    }
    let aranan = katla(arama.trimmingCharacters(in: .whitespaces))
    return depo.havuz.compactMap { id -> Satir? in
      guard let s = k.harita[id] else { return nil }
      guard aranan.isEmpty || katla(s.ad + " " + id).contains(aranan) else { return nil }
      return Satir(id: id, ad: s.ad, donem: s.akim, gorsel: k.eserGorselAdresi(id, sira: 0, kotuler: depo.kotuler))
    }
    .sorted { $0.ad.compare($1.ad, locale: tr) == .orderedAscending }
  }

  var body: some View {
    let l = satirlar
    ScrollView {
      LazyVStack(alignment: .leading, spacing: 0) {
        BugunYaprakBasligi(baslik: "Sanatçılar · \(depo.havuz.count)") { kapat() }
        BugunYaprakSatiri(ad: "Günün sanatçısına dön") { sec(nil) }
        TextField("Sanatçı ara", text: $arama)
          .font(TonYazi.outfit(16)).foregroundStyle(TonRenk.yaprakYazi)
          .textInputAutocapitalization(.never).autocorrectionDisabled()
          .padding(14).background(TonRenk.hex("#eee5d7"), in: RoundedRectangle(cornerRadius: 9))
          .padding(.vertical, 9)
          .accessibilityLabel("Sanatçı ara")
        if l.isEmpty {
          Text("Sanatçı bulunamadı.").font(TonYazi.news(18)).foregroundStyle(TonRenk.yaprakYazi).padding(.vertical, 18)
        }
        ForEach(l) { s in
          BugunYaprakSatiri(ad: "", yap: { sec(s.id) }) {
            UzakGorsel(url: s.gorsel, icerik: .fill).frame(width: 40, height: 50).clipped().accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
              Text(s.ad).font(TonYazi.news(20, italik: true))
              TonEtiket(s.donem, renk: TonRenk.yaprakVurgu, aralik: 1, boyut: 9)
            }
          }
          .frame(minHeight: 68)
          .accessibilityLabel("\(s.ad), \(s.donem)")
        }
      }
      .padding(.horizontal, BugunTonu.yan(390)).padding(.top, 20).padding(.bottom, 26)
    }
    .scrollDismissesKeyboard(.interactively)
    .background(TonRenk.yaprak)
    .presentationDetents([.large])
    .presentationCornerRadius(22)
    .presentationBackground(TonRenk.yaprak)
    .environment(\.colorScheme, .light)
  }
}
