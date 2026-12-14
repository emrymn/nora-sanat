import CoreSpotlight
import NoraCekirdek
import SwiftUI

/// Uygulamanın kökü (ISLER.md K1): yerli sekmeler. Z2c'den beri site yalnız ilk taşımada ve DEBUG karşılaştırmalarında
/// kurulur (`WebKabugu.gerekli`); kurulduğunda da yalnız seçili sekme taşınmamışsa görünür. Hiç sekme taşınmadıysa yerli çubuk hiç kurulmaz ve uygulama bugünküyle birebir aynıdır. Bkz. `Gecis`.
/// Yerli ekranların çubuğu `YerliSekmeCubugu` (T4): sitenin çubuğuyla aynı yerde, aynı görünüşte.
struct KokGorunum: View {
    @State private var durum = KabukDurumu.shared
    @State private var tema = TemaDeposu.shared
    /// Z4e: hikâye çalarının tam ekranı (küçük çalara ya da okumadaki çalara dokununca)
    @State private var hikayeCalari = HikayeCalari.shared
    @Environment(\.scenePhase) private var evre
    /// Z3j: sekme seçilince içeriği sitedeki gibi yükselerek belirir (`GirisHareketi`)
    @State private var girisSayaci: [Sekme: Int] = [:]

    var body: some View {
        ZStack {
            if !Gecis.yerliSekmeler.isEmpty {
                // Sistemin sekme çubuğu gizli; yerine sitenin çubuğunun aynısı (T4) en üstte durur
                // Z4b (Emre): Ben sekme değil; açıkken altta açıldığı sekme durur, Ben onun üstünde sayfa olarak açılır
                TabView(selection: Binding(get: { durum.secili == .ben ? durum.benOncesi : durum.secili },
                                           set: { durum.sec($0) })) {
                    ForEach(Sekme.allCases.filter { $0 != .ben }) { s in
                        yerliEkran(s)
                            // Bugün tam ekran resim: yalnız belirir (kayınca üstte boşluk açılırdı)
                            .girisHareketi(girisSayaci[s] ?? 0, kayma: s == .bugun ? 0 : 12)
                            .toolbar(.hidden, for: .tabBar)
                            // Kaydırılan içerik yüzen çubuğun altında kalmasın (sitede sayfanın alt boşluğu)
                            .safeAreaInset(edge: .bottom, spacing: 0) {
                                Color.clear.frame(height: SekmeCubugu.Olcu.yukseklik + SekmeCubugu.Olcu.enAzAlt)
                            }
                            .tag(s)
                    }
                }
            }
            // Z4b: Ben, kişi düğmesiyle bulunduğun sekmenin üstünde tam ekran sayfa; geri ya da kenardan kaydırma
            // açıldığı sekmeye döner. Çubuk ve küçük çalar Ben açıkken görünmez (`KabukDurumu.cubukGorunur`).
            if Gecis.yerli(.ben) && durum.secili == .ben {
                BenSayfasi()
                    .transition(.move(edge: .trailing))
                    .zIndex(1)
            }
            // Z2c-3b: site yalnız gerektiğinde (taşıma, DEBUG karşılaştırma); bkz. `WebKabugu.gerekli`
            if WebKabugu.gerekli {
                site
                    .opacity(durum.siteGorunur ? 1 : 0)
                    .allowsHitTesting(durum.siteGorunur)
                    .accessibilityHidden(!durum.siteGorunur)
            }
            if !Gecis.yerliSekmeler.isEmpty {
                // Z4b: Hikâye dinlenirken (okuma ekranı dışında) çubuğun hemen üstünde küçük çalar
                HikayeMiniCalar()
                    .opacity(durum.cubukGorunur && !durum.hizliAcik ? 1 : 0)
                    .allowsHitTesting(durum.cubukGorunur && !durum.hizliAcik)
                    .accessibilityHidden(!durum.cubukGorunur)
            }
            if !Gecis.yerliSekmeler.isEmpty {
                // Site görünürken de kurulu (saydam): hap sitenin seçimini izler, yerliye geçince oradan kayar
                YerliSekmeCubugu()
                    .opacity(durum.cubukGorunur ? 1 : 0)
                    .allowsHitTesting(durum.cubukGorunur)
                    .accessibilityHidden(!durum.cubukGorunur)
            }
        }
        .animation(tema.ayar.hareketAzaltilmis ? .easeOut(duration: 0.15) : .timingCurve(0.2, 0.8, 0.2, 1, duration: 0.4),
                   value: durum.secili == .ben)
        .fullScreenCover(isPresented: $hikayeCalari.tamEkran) {
            HikayeTamCalar().environment(tema).environment(durum)
        }
        .environment(tema)
        .environment(durum)
        // Saat/pil çubuğu sitenin rengine uysun (koyu zeminde açık yazı)
        .preferredColorScheme(tema.koyu ? .dark : .light)
        // Widget'a dokununca: norasanat://bugun
        .onOpenURL { Gezgin.shared.ac($0) }
        // Z3o: iPhone aramasında (Spotlight) sanatçıya ya da akıma dokununca o sayfa
        .onContinueUserActivity(CSSearchableItemActionType) { Spotlight.ac($0) }
        .onChange(of: durum.secili) { _, yeni in girisSayaci[yeni, default: 0] += 1 }
        // Z2c: renkler (TemaHesabi), rozetler ve hatırlatmalar (SayacDeposu) Swift'teki kayıttan; açılışta ve her
        // dönüşte (gün değişmiş olabilir); kapanırken yarının sayısı
        .task {
            TemaHesabi.yenile()
            await SayacDeposu.hatirlatmalariYenile()
            await Spotlight.guncelle()
        }
        .onChange(of: evre) { _, yeni in
            switch yeni {
            case .active:
                durum.rozetiYenile()
                TemaHesabi.yenile()
                Task { await SayacDeposu.hatirlatmalariYenile() }
            case .background:
                // Uygulama askıya alınmadan bitsin (Z10a: süre dolarsa da istek kapanır; hatırlatmalar ve rozet
                // kurulana kadar beklenir)
                let sure = ArkaPlanSuresi("kapanis-hatirlatmalari")
                Task {
                    await SayacDeposu.hatirlatmalariYenile(kapaniyor: true)
                    sure.bitir()
                }
            default: break
            }
        }
    }

    private var site: some View {
        WebKabugu(tema: tema)
            .ignoresSafeArea()
            .background(Color(uiColor: tema.siteRengi).ignoresSafeArea())
    }

    @ViewBuilder
    private func yerliEkran(_ s: Sekme) -> some View {
        if Gecis.yerli(s) {
            switch s {
            case .bugun: BugunSekmesi()
            case .hikayeler: HikayelerSekmesi()
            case .yolculuk: YolculukSekmesi()
            case .galeri: GaleriSekmesi()
            case .calis: CalisSekmesi()
            case .ben: EmptyView()   // Ben sekme değil: `BenSayfasi`
            }
        } else {
            // Taşınmamış sekme seçilince site bunun üstüne gelir
            Color(uiColor: tema.siteRengi).ignoresSafeArea()
        }
    }
}

/// Henüz yazılmamış yerli sekmenin yeri (DEBUG `-yerliSekme` ile denenir). Şerit işi bunu kendi ekranıyla değiştirir.
struct SekmeYeri: View {
    let sekme: Sekme
    @Environment(TemaDeposu.self) private var tema
    @Environment(KabukDurumu.self) private var durum

    var body: some View {
        VStack(spacing: 12) {
            Text(sekme.baslik).font(Yazi.serif(34, stil: .largeTitle))
            Text("Yerli ekran henüz yazılmadı").font(Yazi.sans(15)).foregroundStyle(Color(tema.renkler.murekkep2))
            if let a = durum.yerliAdres[sekme] {
                Text(a).font(Yazi.sans(13)).monospaced().foregroundStyle(Color(tema.renkler.murekkep3))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(tema.renkler.zemin).ignoresSafeArea())
        .foregroundStyle(Color(tema.renkler.murekkep))
    }
}

/// Z4b: Ben sayfası (sekme değil). Sol kenardan sağa kaydırınca açıldığı sekmeye döner.
private struct BenSayfasi: View {
    @Environment(KabukDurumu.self) private var kabuk
    @Environment(TemaDeposu.self) private var tema
    @State private var surukle: CGFloat = 0

    var body: some View {
        GeometryReader { g in
            BenSekmesi()
                .background(Color(tema.renkler.zemin).ignoresSafeArea())
                .offset(x: surukle)
                .overlay(alignment: .leading) {
                    // Kenardan geri: UIKit'in geri hareketi gibi, 20 pt'lik şeritten
                    Color.clear.frame(width: 20).contentShape(Rectangle())
                        .gesture(DragGesture(minimumDistance: 10, coordinateSpace: .global)
                            .onChanged { d in surukle = max(0, d.translation.width) }
                            .onEnded { d in
                                if d.translation.width > g.size.width * 0.3 || d.predictedEndTranslation.width > g.size.width * 0.6 {
                                    kabuk.sec(kabuk.benOncesi)
                                } else {
                                    withAnimation(.easeOut(duration: 0.2)) { surukle = 0 }
                                }
                            })
                        .accessibilityHidden(true)
                }
        }
        .ignoresSafeArea(.keyboard)
    }
}
