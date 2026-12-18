// Kaynak: sanat-atlasi js/ekranlar/ders.js (dersiAl, gorAdimi, ogrenAdimi, ayirtAdimi, adimSonu, SON_YAZI,
// olaylariBagla: data-ders-gec), js/ekranlar/yonlendirme.js (#/pekistir/ders/<akım>/<adım>) @ a866b86
// Dersin bir adımı: Gör, Öğren ya da Ayırt et; adım bitince kapanış ekranı. Ders yoksa ya da kilitliyse ders sayfası
// (CalisDersSayfasi) kendi boş kutusunu gösterir.
import NoraCekirdek
import SwiftUI
import UIKit

@MainActor
struct DersAdimEkrani: View {
    let model: PekistirmeModeli
    let akim: String
    let adim: DersAdimi
    let derseDon: () -> Void
    let adimaGit: (DersAdimi) -> Void
    let adreseGit: (String) -> Void
    let turBaslat: (PekistirmeKipi, Int?) -> Void

    @Environment(TemaDeposu.self) private var tema
    @State private var bitti = false

    var body: some View {
        // Kabuk (KokGorunum) her yerli sekmeye sekme çubuğu kadar alt pay ekler (`safeAreaInset`, ~74 pt); adım ekranında
        // çubuk gizli olduğu hâlde bu pay kalıyordu. Sitede adım ekranları sekmesiz: `.ders-alt-cubuk` ve `.ders-gor-panel`
        // yalnız `env(safe-area-inset-bottom)` kadar yukarıda. Z3b: Kabuk'un payı yok sayılır, yerine yalnız pencerenin kendi
        // alt güvenli alanı konur (CI'da Gör/Öğren düğmeleri sitedekinden 74 pt yukarıdaydı; Öğren'in "Açıklama"sı alt
        // çubuğun altında kalıyordu).
        icerik
            .safeAreaPadding(.bottom, Self.pencereAlti)
            .ignoresSafeArea(.container, edges: .bottom)
    }

    /// Pencerenin alt güvenli alanı (ev çizgisi); Kabuk'un eklediği çubuk payı olmadan
    private static var pencereAlti: CGFloat {
        let sahneler = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let pencere = sahneler.flatMap(\.windows).first { $0.isKeyWindow } ?? sahneler.first?.windows.first
        return pencere?.safeAreaInsets.bottom ?? 0
    }

    @ViewBuilder
    private var icerik: some View {
        if let katalog = model.katalog, let il = model.ilerleme,
           let b = CalisDersKurallari.dersBilgisi(kaynak: model.dersKaynagi, yuruyus: model.yuruyus, katalog: katalog,
                                                  ilerleme: il, akim: akim),
           !b.acikSanatcilar.isEmpty {
            Group {
                if bitti {
                    sonEkrani(b, katalog: katalog, il: il)
                } else {
                    adimEkrani(b)
                }
            }
            .background(Color(tema.renkler.zemin).ignoresSafeArea())
        } else if model.katalog == nil {
            Color(tema.renkler.zemin).ignoresSafeArea()
        } else {
            CalisDersSayfasi(model: model, akim: akim, geri: derseDon, turBaslat: turBaslat, adreseGit: adreseGit, adimaGit: adimaGit)
        }
    }

    @ViewBuilder
    private func adimEkrani(_ b: DersBilgisi) -> some View {
        let paket = CalisPaketi.donem(akim)
        switch adim {
        case .gor:
            if let paket, !paket.gor.isEmpty {
                DersGorAdimi(model: model, b: b, eserler: paket.gorEserleri(yuruyus: model.yuruyus),
                             toplam: paket.gorAyrintiSayisi, geri: derseDon, bitir: bitir)
            } else {
                siteninGoru(b)
            }
        case .ogren:
            if let paket, !paket.ogren.isEmpty {
                PaketOgrenAdimi(model: model, b: b, donem: paket, geri: derseDon, bitir: bitir)
            } else if b.ogren.isEmpty {
                Color.clear.onAppear { bitti = true }
            } else {
                DersOgrenAdimi(model: model, b: b, geri: derseDon, bitir: bitir)
            }
        case .ayirt:
            if let paket, paket.atolye.denemeler.count == AtolyeDuzeni.sayfaSayisi {
                PaketAtolyeAdimi(model: model, b: b, donem: paket, geri: derseDon, bitir: bitir)
            } else if b.ayirt.isEmpty {
                Color.clear.onAppear { bitti = true }
            } else {
                DersAyirtAdimi(model: model, b: b, geri: derseDon, bitir: bitir, adreseGit: adreseGit)
            }
        }
    }

    @ViewBuilder
    private func siteninGoru(_ b: DersBilgisi) -> some View {
        let eserler = DersAdimKurallari.gorEserleri(ders: CalisDersKurallari.dersBul(kaynak: model.dersKaynagi, akim: akim),
                                                   yuruyus: model.yuruyus)
        if eserler.isEmpty {
            gorYok(b)
        } else {
            DersGorAdimi(model: model, b: b, eserler: eserler, geri: derseDon, bitir: bitir)
        }
    }

    private func bitir() {
        if tema.ayar.hareketAzaltilmis { bitti = true } else { withAnimation(.easeOut(duration: 0.3)) { bitti = true } }
    }

    // MARK: Gör verisi yok (Dada, Sürrealizm, Savaş sonrası figürasyon)

    private func gorYok(_ b: DersBilgisi) -> some View {
        let r = tema.renkler
        let tumu = CalisDersKurallari.dersDurumu(b.kayit, adimlar: DersAdimi.allCases)
        return ScrollView {
            VStack(spacing: 0) {
                DersAdimUst(etiket: DersAdimKurallari.ustEtiketi(akim: akim, adim: .gor, adimlar: DersAdimi.allCases),
                            baslik: "Gör", durum: tumu, adim: .gor, geri: derseDon)
                    .padding(.bottom, 14)
                VStack(spacing: 12) {
                    Text("Gör adımı yakında")
                        .font(Yazi.serif(34, stil: .largeTitle))
                        .cssSatir(.serif, 34, 37.4)
                        .foregroundStyle(Color(r.murekkep))
                    Text("Bu dönemin eserleri için yürüyüş henüz yazılmadı. Ders Öğren adımıyla başlar.")
                        .font(Yazi.okuma(17))
                        .cssSatir(.okuma, 17, 24.65)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Color(r.murekkep2))
                    Button { adimaGit(.ogren) } label: {
                        HStack {
                            Text("Öğren adımını aç")
                            Spacer(minLength: 8)
                            BenIkon(simge: .ileri, boyut: 18, kalinlik: 1.8)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(DersDugme(tur: .dolu))
                    .padding(.top, 20)
                }
                .padding(.top, 88)
            }
            .padding(.horizontal, BenOlcu.yan)
            .padding(.top, 12)
            .frame(maxWidth: 640)
            .frame(maxWidth: .infinity)
        }
        .accessibilityIdentifier("gor-yok")
    }

    // MARK: Adım sonu (`adimSonu`)

    private func sonEkrani(_ b: DersBilgisi, katalog: SiteKatalogu, il: Ilerleme) -> some View {
        let sonraki = DersAdimKurallari.sonrakiAdim(adim, adimlar: b.adimlar, durum: b.durum)
        let harita = b.durum.bitti
            ? CalisDersKurallari.haritaBilgisi(b, katalog: katalog, ilerleme: il, kaynak: model.dersKaynagi, yuruyus: model.yuruyus)
            : nil
        let paket = CalisPaketi.donem(akim)
        let adimAdi = CalisPaketi.adimAdi(adim, akim: akim)
        var yazilar: [String]
        if let paket {
            yazilar = [CalisPaketi.sonYazisi(adim, donem: paket)]
        } else {
            yazilar = [DersAdimKurallari.sonYazisi(adim, gorEser: b.gor.eserler.count, gorToplam: b.gor.toplam,
                                                  ogren: b.ogren.count, ayirt: b.ayirt.count)]
        }
        if let harita { yazilar.append(DersAdimKurallari.dersBittiYazisi(akim: akim, kilit: harita.kilit)) }
        var dugmeler: [DersAdimSonu.Dugme] = []
        if let sonraki {
            dugmeler.append(.init(id: "ders-sonraki-adim", yazi: "Sıradaki adım: \(CalisPaketi.adimAdi(sonraki, akim: akim))", simge: .ileri) { adimaGit(sonraki) })
        }
        if harita != nil {
            dugmeler.append(.init(id: "ders-haritaya-gec", yazi: "Haritaya geç", harita: true) { adreseGit("#/harita") })
        }
        dugmeler.append(.init(id: "ders-derse-don", yazi: "Derse dön", dolu: false) { derseDon() })

        return ScrollView {
            VStack(spacing: 0) {
                DersAdimUst(etiket: DersAdimKurallari.ustEtiketi(akim: akim, adim: adim, adimlar: b.adimlar),
                            baslik: adimAdi, durum: b.durum, adim: adim, geri: derseDon)
                    .padding(.bottom, 14)
                DersAdimSonu(baslik: "\(adimAdi) tamam", yazilar: yazilar, dugmeler: dugmeler)
                    .padding(.top, 88)
            }
            .padding(.horizontal, BenOlcu.yan)
            .padding(.top, 12)
            .padding(.bottom, 128)
            .frame(maxWidth: 640)
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
        #if DEBUG
        .task {
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            DersKarsilastirma.hazirYaz()
        }
        #endif
    }
}

#if DEBUG
/// CI karşılaştırması (C3): `-calisSayfa ders:<akım>:<adım>` adım ekranını açar; ekran hazır olunca `tmp/ders-hazir`
/// işaret dosyası yazılır. `-dersCevapla`: Ayırt et ikilisi soldaki eser seçilmiş kurulur (fark bölümü görünsün).
enum DersKarsilastirma {
    static let hazir = FileManager.default.temporaryDirectory.appendingPathComponent("ders-hazir")
    static func hazirYaz() { try? Data().write(to: hazir) }
}
#endif
