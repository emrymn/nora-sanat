// Z6: Çalış ana ekranı, 28 dönemin ders girişi (Claude-Calis-28 paketi: Claude.txt, Calis.pdf, Calis.jpg,
// Kaynak/index.html). Sıra: kenardan kenara kapak (16 sn yakınlaşma, odak dönemin eserinde), kemerli içerik (dönemin
// mührü ve kenar süsü), ders (üst yazı, ‹ başlık ›, künye), adımlar (Gör · Öğren · Ayırt et · Harita), ipucu, tek dolu
// düğme, yan yana Günlük tekrar | Dersler ve turlar. Dönemler arasında yatay kaydırma ya da başlığın yanındaki oklarla
// geçilir; "Dersler ve turlar" yaprağında dönem/sanatçı araması ve dört tur var. Takvim, oynat/durdur ve "yarın" yok.
// Dönemin rengi, odağı, mührü, süsü ve ipucu `DonemTasarimlari`'nda (NoraCekirdek). İlerleme, kilit, adımlar, süreler,
// sanatçı sayıları ve kapak eseri uygulamanın gerçek verisinden: `CalisDersKurallari` (dersAdimlari, dersBilgisi,
// dersKapakEseri, haritaBilgisi, davet), `CalisOturumu` (süreler, kilitli satır), `CalisKurallari` (tur bilgileri).
// Önceki Yön 4 düzeni (Z3u: hafıza ritmi, dönem yolu, derinleşmek istersen) bu girişle yer değiştirdi.
import NoraCekirdek
import SwiftUI

/// Çalış ana ekranı (`#/pekistir`)
@MainActor
struct CalisAnaGorunumu: View {
    @Bindable var model: PekistirmeModeli
    /// Ekranın gideceği bölüm ("tekrar": günlük tekrar, "turlar": Dersler ve turlar yaprağı Turlar sekmesinde); işlenince
    /// nil yapılır. CalisSekmesi Başka turlar adresinde "turlar" verir.
    @Binding var kaydirHedefi: String?
    let turBaslat: (PekistirmeKipi, Int?) -> Void
    let derseGit: (String) -> Void
    /// Dersin adımını açar (`dersAdresi(akim, adim)`)
    let adimaGit: (String, DersAdimi) -> Void
    let donemlereGit: (_ salonlaraIn: Bool) -> Void
    let adreseGit: (String) -> Void

    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketAz
    @State private var ustCubukAcik = false
    /// İlk kullanım (ek 03): "Kursta nerede kaldın?" seçiminin onayı
    @State private var ilkOnay: (konu: Konu, toplu: BenPanosu.TopluIsleme)?
    /// Gösterilen dönemin akımı (nil: bugünün dersi)
    @State private var seciliAkim: String?
    /// Seçili adım ("gor", "ogren", "ayirt", "harita"; nil: dersin sıradaki adımı)
    @State private var seciliAdim: String?
    /// Dersler ve turlar yaprağı (0: Dönemler, 1: Turlar)
    @State private var yaprak: Int?
    // Dönem geçişi: resim .25 → 1 saydamlık ve yön × 24 px (520 ms); yazılar 0 → 1 ve yön × 14 px (400 ms)
    @State private var resimSaydam = 1.0
    @State private var resimKay: CGFloat = 0
    @State private var yaziSaydam = 1.0
    @State private var yaziKay: CGFloat = 0
    /// Z11b: yana kaydırmanın yönü (nil: belli değil) ve kaydırınca gelen dokunmanın süzgeci
    @State private var donemYatay: Bool?
    @State private var dokunma = DokunmaSuzgeci()

    private var hareketAz: Bool { HareketAzaltildi.mi(sistemHareketAz, tema) }

    var body: some View {
        let r = tema.renkler
        if let katalog = model.katalog, let il = model.ilerleme {
            GeometryReader { geo in
                anaEkran(katalog: katalog, il: il, ust: geo.safeAreaInsets.top,
                         boyut: CGSize(width: geo.size.width, height: geo.size.height + geo.safeAreaInsets.top))
            }
        } else if model.hata == nil {
            ProgressView("Çalış hazırlanıyor…")
                .font(Yazi.sans(15))
                .foregroundStyle(Color(r.murekkep2))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            VStack(spacing: 12) {
                Text(model.hata ?? "")
                    .font(Yazi.okuma(16))
                    .foregroundStyle(Color(r.murekkep2))
                Button("Yeniden yükle") { Task { await model.yukle() } }
                    .buttonStyle(HapDugme())
            }
            .padding(BenOlcu.yan)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    // MARK: Veriler

    /// Ders girişinin bir dönemi: dersin gerçek bilgisi (kilitliyse de kurulur), kilidi, kapak eseri ve tasarımı
    struct DonemDersi: Identifiable {
        var id: String { akim }
        let akim: String
        let durum: AkimDurumu
        let bilgi: DersBilgisi
        let kapak: Eser?
        let tasarim: DonemTasarimi
        /// Akımın bütün sanatçılarının adları (arama ve kilitli dönemin künyesi)
        let sanatcilar: [String]
        var acik: Bool { durum.acik }
    }

    /// Dersi olan bütün dönemler ders sırasıyla (`dersMenusu`'nun açık + kilitli sırası)
    static func donemDersleri(_ model: PekistirmeModeli, katalog: SiteKatalogu, il: Ilerleme, aciklar: [DersBilgisi])
        -> [DonemDersi] {
        let durumlar = Kilit.akimDurumlari(katalog.akimlar, katalog.sanatcilar, islenen: il.islenenKume)
        return durumlar.compactMap { d -> DonemDersi? in
            guard let b = aciklar.first(where: { $0.akim == d.ad })
                ?? CalisDersKurallari.dersBilgisi(kaynak: model.dersKaynagi, yuruyus: model.yuruyus,
                                                  katalog: katalog, ilerleme: il, akim: d.ad)
            else { return nil }
            let hepsi = katalog.sanatcilar.filter { $0.akim == d.ad }
            let kapak = CalisDersKurallari.dersKapakEseri(b, katalog: katalog, kotuler: il.kotuGorseller)
                ?? hepsi.lazy.compactMap { Temsil.enBilinen(katalog.eserler($0.id), kotuler: il.kotuGorseller) }.first
            let t = DonemTasarimlari.tasarim(akim: d.ad) ?? Self.yedekTasarim(d.ad)
            return DonemDersi(akim: d.ad, durum: d, bilgi: b, kapak: kapak, tasarim: t, sanatcilar: hepsi.map(\.ad))
        }
    }

    /// Pakette olmayan (yeni eklenmiş) bir dersin görünüşü: ilk dönemin renkleri, düz mühür ve süs
    static func yedekTasarim(_ akim: String) -> DonemTasarimi {
        var t = DonemTasarimlari.hepsi[0]
        t.akim = akim
        t.eser = ""
        t.motif = DonemTasarimlari.hepsi[1].motif
        return t
    }

    // MARK: Ekran

    private func anaEkran(katalog: SiteKatalogu, il: Ilerleme, ust: CGFloat, boyut: CGSize) -> some View {
        let acikSanatcilar = il.acikSanatcilar(katalog.sanatcilar)
        let dersler = Self.dersler(model, katalog: katalog, il: il)
        let liste = Self.donemDersleri(model, katalog: katalog, il: il, aciklar: dersler.acik)
        let karisik = CalisKurallari.turBilgisi(sanatcilar: katalog.sanatcilar, ilerleme: il, bugun: model.bugun, karisik: true)
        let bugunDers = acikSanatcilar.isEmpty ? nil : dersler.bugun
        let dersDakika = bugunDers.map(CalisOturumu.dersKalanDakika) ?? 0
        let oturumDakika = acikSanatcilar.isEmpty ? 0 : CalisOturumu.oturumDakikasi(dersDakika: dersDakika, tekrar: karisik)
        let baslangic = liste.firstIndex { $0.akim == bugunDers?.akim } ?? liste.firstIndex(where: \.acik) ?? 0
        let i = seciliAkim.flatMap { a in liste.firstIndex { $0.akim == a } } ?? baslangic
        let yan = min(29, max(17, boyut.width * 0.06))
        // Z6b: kapak paketteki %36'dan biraz uzun (telefonda resim kamera adasının altında kalsın diye üstten başlar)
        let kapakBoyu = min(440, max(290, boyut.height * (boyut.height >= 890 ? 0.44 : boyut.height < 745 ? 0.36 : 0.42)))
        let payi = ust + 52

        return ZStack(alignment: .top) {
            ScrollViewReader { kaydir in
                ScrollView {
                    VStack(spacing: 0) {
                        if liste.indices.contains(i) {
                            let d = liste[i]
                            kapak(d, katalog: katalog, dakika: oturumDakika, ust: ust, en: boyut.width, boy: kapakBoyu, yan: yan)
                                .background(
                                    GeometryReader { g in
                                        Color.clear.preference(key: CalisBaslikKonumu.self, value: g.frame(in: .named("calis-kaydir")).maxY)
                                    }
                                )
                                .simultaneousGesture(donemKaydirma(i, liste))
                            icerik(d, i: i, liste: liste, bugun: d.akim == bugunDers?.akim, dersDakika: dersDakika,
                                   karisik: karisik, katalog: katalog, il: il, yan: yan, ekranBoyu: boyut.height, payi: payi,
                                   bosAcik: acikSanatcilar.isEmpty)
                                .padding(.top, -21)
                        } else {
                            // Ders kaynağı yüklenemediyse yalnız başlık, günlük tekrar ve turlar
                            Color.clear.frame(height: ust + 20)
                            Text("Dersler yüklenemedi; bağlantı gelince yeniden dene.")
                                .font(Yazi.okuma(17, italik: true))
                                .foregroundStyle(Color(tema.renkler.murekkep2))
                                .padding(.horizontal, yan)
                            ikili(liste: liste, i: 0, karisik: karisik, katalog: katalog, il: il)
                                .kaydirmaCapasi("tekrar", pay: payi)
                                .padding(.horizontal, yan)
                        }
                    }
                    .padding(.bottom, 128)
                }
                .coordinateSpace(name: "calis-kaydir")
                .ignoresSafeArea(.container, edges: .top)
                .background(Color(tema.renkler.zemin))
                .onPreferenceChange(CalisBaslikKonumu.self) { maxY in
                    let acik = maxY < ust + 64
                    if acik != ustCubukAcik {
                        withAnimation(.easeOut(duration: 0.2)) { ustCubukAcik = acik }
                    }
                }
                .onChange(of: kaydirHedefi, initial: true) { _, hedef in
                    guard let hedef else { return }
                    kaydirHedefi = nil
                    if hedef == "turlar" {
                        yaprak = 1
                        return
                    }
                    Task {
                        try? await Task.sleep(nanoseconds: 150_000_000)
                        withAnimation(hareketAz ? nil : .easeInOut(duration: 0.35)) {
                            kaydir.scrollTo(hedef, anchor: .top)
                        }
                    }
                }
                #if DEBUG
                .task {
                    if CalisKarsilastirma.bolum == "turlar" { yaprak = 1 }
                    await CalisKarsilastirma.kaydir(kaydir)
                }
                #endif
            }

            if ustCubukAcik {
                calisUstCubugu
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .sheet(isPresented: Binding(get: { yaprak != nil }, set: { if !$0 { yaprak = nil } })) {
            DerslerVeTurlarYapragi(
                model: model,
                liste: liste,
                seciliAkim: liste.indices.contains(i) ? liste[i].akim : nil,
                baslangicSekmesi: yaprak ?? 0,
                turlar: turSatirlari(katalog: katalog, il: il),
                sec: { akim in
                    if let yeni = liste.firstIndex(where: { $0.akim == akim }) {
                        donemGoster(yeni, yon: yeni < i ? -1 : 1, liste: liste)
                    }
                }
            )
        }
    }

    // MARK: Kapak (`.hero`): kenardan kenara, 16 sn yakınlaşma

    private func kapak(_ d: DonemDersi, katalog: SiteKatalogu, dakika: Int, ust: CGFloat, en: CGFloat, boy: CGFloat, yan: CGFloat)
        -> some View {
        let ozel = DonemTasarimlari.eserOzel(d.tasarim, eserAdi: d.kapak?.gorunenAd)
        let imza = ozel != nil ? d.tasarim.sanatci : (d.kapak.flatMap { katalog.bilinenAd($0.sid) } ?? "")
        return ZStack(alignment: .topLeading) {
            Button {
                if d.acik && dokunma.gecerli() { derseGit(d.akim) }
            } label: {
                ZStack {
                    KapakUstu.zemin
                    if let eser = d.kapak {
                        kapakResmi(eser, ozel: ozel, en: en, boy: boy, ust: ust)
                            .id(eser.anahtar)
                    }
                }
                .frame(width: en, height: boy)
                .clipped()
                .opacity(resimSaydam)
                .offset(x: resimKay)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(!d.acik)
            .accessibilityLabel(d.kapak.map { "\($0.gorunenAd), \(katalog.bilinenAd($0.sid) ?? "")" } ?? "\(d.akim) kapağı")
            .accessibilityHint(d.acik ? "\(d.akim) dersini açar" : "")

            // `.art:after`: üstte ve altta koyu erime
            LinearGradient(
                stops: [
                    .init(color: Color(red: 16 / 255, green: 13 / 255, blue: 23 / 255).opacity(0.67), location: 0),
                    .init(color: .clear, location: 0.29),
                    .init(color: .clear, location: 0.65),
                    .init(color: Color(red: 18 / 255, green: 15 / 255, blue: 27 / 255).opacity(0.6), location: 1),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(width: en, height: boy)
            .allowsHitTesting(false)

            // `header`: "Çalış" ve saat simgesiyle oturumun süresi
            HStack(alignment: .center, spacing: 10) {
                Text("Çalış")
                    .font(Yazi.serif(32, stil: .largeTitle))
                    .tracking(-1)
                    .foregroundStyle(Color(red: 1, green: 252 / 255, blue: 244 / 255))
                    .shadow(color: Color(red: 38 / 255, green: 29 / 255, blue: 18 / 255).opacity(0.65), radius: 6, y: 1)
                    .accessibilityAddTraits(.isHeader)
                // A2: geliştirici modu açıkken "Deneme" (çözülenler sayılmaz)
                if model.ilerleme?.gelistiriciModu == true { DenemeIsareti(kapakUstu: true) }
                Spacer(minLength: 0)
                if dakika > 0 {
                    HStack(spacing: 7) {
                        SimgeSekli(komutlar: SVGYolu.komutlar(d: DonemCizimi.saat))
                            .stroke(style: StrokeStyle(lineWidth: 1.45, lineCap: .round, lineJoin: .round))
                            .frame(width: 16, height: 16)
                        Text("Bugün · \(dakika) dk")
                            .font(Yazi.giris(13, stil: .footnote))
                    }
                    .foregroundStyle(Color(red: 1, green: 252 / 255, blue: 244 / 255))
                    .shadow(color: Color(red: 38 / 255, green: 29 / 255, blue: 18 / 255).opacity(0.65), radius: 6, y: 1)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Bugünün oturumu yaklaşık \(dakika) dakika")
                    .accessibilityIdentifier("ders-konum")
                }
            }
            .padding(.horizontal, yan)
            .padding(.top, ust + 10)
            .frame(width: en, alignment: .leading)
            .allowsHitTesting(model.ilerleme?.gelistiriciModu == true)

            // `.signature`: sanatçının imzası
            if !imza.isEmpty {
                Text(imza)
                    .font(Yazi.okuma(16, italik: true, stil: .callout))
                    .foregroundStyle(Color(red: 1, green: 245 / 255, blue: 227 / 255))
                    .shadow(color: Color(red: 23 / 255, green: 20 / 255, blue: 19 / 255), radius: 4)
                    .lineLimit(1)
                    .opacity(yaziSaydam)
                    .offset(x: yaziKay)
                    .padding(.horizontal, yan)
                    .frame(width: en, height: boy - 37, alignment: .bottomLeading)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
        .frame(width: en, height: boy)
    }

    @ViewBuilder
    private func kapakResmi(_ eser: Eser, ozel: (odak: [Double], ipucu: String, tam: Bool)?, en: CGFloat, boy: CGFloat,
                            ust: CGFloat)
        -> some View {
        let url = model.gorsel(eser, 960)
        // Odak: paketteki örnek eserse onun odağı; değilse eserin kendi odağı (`gorsel_odak.json`, yüz bulma, elle
        // işaretlenen); o da yoksa üst-orta (tablolarda yüzler çoğu zaman üstte)
        let odak = ozel?.odak ?? model.katalog.flatMap {
            GorselOdaklari.shared.odak(eser, adresler: $0.gorsel, kotuler: model.ilerleme?.kotuGorseller ?? [:])
        } ?? [50, 30]
        let capa = UnitPoint(x: odak[0] / 100, y: odak[1] / 100)
        if ozel?.tam == true {
            // `.art.full`: resim kırpılmaz; arkada bulanık ve kararmış kopyası
            ZStack {
                UzakGorsel(url: url, icerik: .fill)
                    .frame(width: en + 40, height: boy + 40)
                    .blur(radius: 20)
                    .brightness(-0.33)
                UzakGorsel(url: url, icerik: .fit)
                    .frame(width: en, height: boy)
                    .modifier(KapakYuruyusu(capa: capa))
            }
            .task(id: eser.anahtar) { ZeminTablosu.shared.son[.calis] = url }
        } else {
            // Z6b: resim durum çubuğunun (kamera adası) altından başlar; üstteki şeritte aynı resmin bulanık, koyu
            // kopyası. Böylece eserin üstündeki yüzler kameranın altında kalmaz.
            ZStack(alignment: .top) {
                UzakGorsel(url: url, icerik: .fill, odak: [odak[0], 0])
                    .frame(width: en, height: ust + 30)
                    .blur(radius: 14)
                    .brightness(-0.25)
                    .clipped()
                UzakGorsel(url: url, icerik: .fill, odak: odak)
                    .task { await GorselOdaklari.shared.yukle() }
                    // Z3c: Çalış'ın zemini bu tablonun renklerinden
                    .task(id: eser.anahtar) { ZeminTablosu.shared.son[.calis] = url }
                    .frame(width: en, height: boy - ust)
                    .modifier(KapakYuruyusu(capa: capa))
                    .padding(.top, ust)
            }
            .frame(width: en, height: boy, alignment: .top)
        }
    }

    // MARK: İçerik (`.content`): kemer, mühür, süs, ders, adımlar, düğme, ikili

    private func icerik(
        _ d: DonemDersi, i: Int, liste: [DonemDersi], bugun: Bool, dersDakika: Int, karisik: TurOzeti,
        katalog: SiteKatalogu, il: Ilerleme, yan: CGFloat, ekranBoyu: CGFloat, payi: CGFloat, bosAcik: Bool
    ) -> some View {
        let r = tema.renkler
        let renk = DonemRengi(tasarim: d.tasarim, koyu: r.koyu)
        return VStack(spacing: 0) {
            dersBasi(d, i: i, liste: liste, bugun: bugun, dersDakika: dersDakika, renk: renk, ekranBoyu: ekranBoyu)
                .simultaneousGesture(donemKaydirma(i, liste))
            adimBolumu(d, katalog: katalog, il: il, renk: renk, ekranBoyu: ekranBoyu)
                .opacity(yaziSaydam)
                .offset(x: yaziKay)

            ikili(liste: liste, i: i, karisik: karisik, katalog: katalog, il: il)
                .kaydirmaCapasi("tekrar", pay: payi)
                .padding(.top, ekranBoyu < 780 ? 12 : (ekranBoyu < 846 ? 14 : 23))

            if let tur = model.kayit, !tur.bitti {
                CalisDevamKarti(model: model, tur: tur) {
                    model.turAcik = true
                } bitir: {
                    Task { await model.yarimBitir() }
                }
                .padding(.top, 20)
            }
            if bosAcik {
                bosAcikKutu(katalog: katalog, il: il)
                    .padding(.top, 20)
            }
        }
        .padding(.horizontal, yan)
        .padding(.top, 21 + 17)
        .frame(maxWidth: 640)
        .frame(maxWidth: .infinity)
        .background(alignment: .top) {
            ZStack(alignment: .top) {
                DonemZemini(renk: renk)
                // `.ornament`: kenar süsü (yazılarla birlikte kayarak gelir)
                DonemSusu(tasarim: d.tasarim, renk: renk)
                    .frame(height: 127)
                    .padding(.top, 21)
                    .opacity(yaziSaydam)
                    .offset(x: yaziKay)
            }
        }
        .overlay(alignment: .top) {
            DonemMuhru(tasarim: d.tasarim, renk: renk)
                .offset(y: -18)
        }
    }

    /// `.lesson`: üst yazı, oklu başlık ve künye
    private func dersBasi(
        _ d: DonemDersi, i: Int, liste: [DonemDersi], bugun: Bool, dersDakika: Int, renk: DonemRengi, ekranBoyu: CGFloat
    ) -> some View {
        let r = tema.renkler
        let ust = bugun
            ? (dersDakika > 0 ? "Bugünün dersi · \(dersDakika) dk" : "Bugünün dersi")
            : "Dönem dersi · \(String(format: "%02d", i + 1)) / \(liste.count)"
        let boyut = min(65, max(36, ekranBoyu * (ekranBoyu < 745 ? 0.05 : 0.063)))
        return VStack(spacing: 0) {
            Text(ust)
                .font(Yazi.giris(13, agirlik: 500, stil: .footnote))
                .tracking(0.6)
                .foregroundStyle(renk.altin)
                .lineLimit(1)
                .accessibilityIdentifier("ders-ust-yazi")
            HStack(spacing: 0) {
                donemOku(geri: true, i: i, liste: liste, renk: renk)
                Button {
                    if d.acik && dokunma.gecerli() { derseGit(d.akim) }
                } label: {
                    Text(d.akim)
                        .font(Yazi.serif(boyut, italik: true, stil: .largeTitle))
                        .tracking(-0.04 * boyut)
                        .foregroundStyle(renk.mavi)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.4)
                        .frame(maxWidth: .infinity, minHeight: boyut * 1.14)
                        .opacity(yaziSaydam)
                        .offset(x: yaziKay)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(.isHeader)
                .accessibilityHint(d.acik ? "Dersin sayfasını açar" : "")
                .accessibilityAdjustableAction { yon in
                    switch yon {
                    case .increment: donemGoster(i + 1, yon: 1, liste: liste)
                    case .decrement: donemGoster(i - 1, yon: -1, liste: liste)
                    @unknown default: break
                    }
                }
                donemOku(geri: false, i: i, liste: liste, renk: renk)
            }
            .padding(.horizontal, -14)
            .padding(.top, 4)
            .padding(.bottom, 6)
            Text(kunye(d, bugun: bugun))
                .font(Yazi.okuma(16, stil: .callout))
                .foregroundStyle(Color(r.murekkep2))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("bugunun-dersi")
    }

    /// `.sub`: "9 sanatçı · 18 ayrıntı" (bugünün dersi Gör'le başlıyorsa), "· 2/3 adım", "· tamam"
    private func kunye(_ d: DonemDersi, bugun: Bool) -> String {
        let b = d.bilgi
        let sanatci = d.acik ? b.acikSanatcilar.count : d.sanatcilar.count
        let ikinci: String
        if !d.acik {
            ikinci = "\(b.adimlar.count) adım"
        } else if b.durum.bitti {
            ikinci = "ders tamam"
        } else if b.durum.biten > 0 {
            ikinci = "\(b.durum.biten)/\(b.adimlar.count) adım"
        } else if bugun, b.adimlar.first == .gor, let p = CalisPaketi.donem(d.akim) {
            ikinci = "\(p.gorAyrintiSayisi) ayrıntı"
        } else if bugun, b.adimlar.first == .gor, b.gor.toplam > 0 {
            ikinci = "\(b.gor.toplam) ayrıntı"
        } else {
            ikinci = "\(b.adimlar.count) adım"
        }
        return "\(sanatci) sanatçı  ·  \(ikinci)"
    }

    private func donemOku(geri: Bool, i: Int, liste: [DonemDersi], renk: DonemRengi) -> some View {
        Button {
            guard dokunma.gecerli() else { return }
            donemGoster(i + (geri ? -1 : 1), yon: geri ? -1 : 1, liste: liste)
        } label: {
            SimgeSekli(komutlar: SVGYolu.komutlar(d: geri ? "M15 4L7 12L15 20" : "M9 4L17 12L9 20"))
                .stroke(style: StrokeStyle(lineWidth: 1.45, lineCap: .round, lineJoin: .round))
                .frame(width: 19, height: 19)
                .foregroundStyle(renk.altin)
                .frame(width: 44, height: 48)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(liste.count < 2)
        .accessibilityLabel(geri ? "Önceki dönem" : "Sonraki dönem")
    }

    // MARK: Adımlar, ipucu, düğme

    /// Seçili adım: kullanıcının seçtiği, yoksa sıradaki adım; ders bittiyse Harita
    private func etkinAdim(_ d: DonemDersi) -> String {
        let b = d.bilgi
        let gecerli = b.adimlar.map(\.rawValue) + ["harita"]
        if let s = seciliAdim, gecerli.contains(s) { return s }
        if !d.acik { return b.adimlar.first?.rawValue ?? "harita" }
        if let a = b.durum.siradaki { return a.rawValue }
        return b.durum.bitti ? "harita" : (b.adimlar.first?.rawValue ?? "harita")
    }

    private func adimBolumu(_ d: DonemDersi, katalog: SiteKatalogu, il: Ilerleme, renk: DonemRengi, ekranBoyu: CGFloat)
        -> some View {
        let r = tema.renkler
        let b = d.bilgi
        let secili = etkinAdim(d)
        let ozel = DonemTasarimlari.eserOzel(d.tasarim, eserAdi: d.kapak?.gorunenAd)
        let ipucu: String
        if !d.acik {
            ipucu = CalisOturumu.kilitliAltYazisi(d.durum, islenen: il.islenenKume)
        } else if secili == "harita" {
            if b.durum.bitti {
                let h = CalisDersKurallari.haritaBilgisi(b, katalog: katalog, ilerleme: il,
                                                         kaynak: model.dersKaynagi, yuruyus: model.yuruyus)
                ipucu = CalisDersKurallari.davet(b, harita: h).duz
            } else {
                ipucu = DonemTasarimlari.adimIpucu("harita")
            }
        } else if let p = CalisPaketi.donem(d.akim), let a = DersAdimi(rawValue: secili) {
            // Z22c: paketteki dönemde adımın içeriği (`routeSummary`, `syncStudy`, `studioTile`)
            switch a {
            case .gor: ipucu = "Gör: \(p.gorOzeti)"
            case .ogren: ipucu = "Öğren: \(p.ogrenOzeti)"
            case .ayirt: ipucu = "Atölye: \(p.atolye.ad)"
            }
        } else if secili == b.adimlar.first?.rawValue, let ozel {
            ipucu = ozel.ipucu
        } else {
            ipucu = DonemTasarimlari.adimIpucu(secili)
        }
        let kucuk = ekranBoyu < 745
        return VStack(spacing: 0) {
            // `.steps`: Gör · Öğren · Ayırt et · Harita (Gör içeriği olmayan ders Öğren'le başlar)
            HStack(spacing: 4) {
                ForEach(b.adimlar, id: \.self) { a in
                    let s = b.durum.adimlar.first { $0.adim == a }
                    adimDugmesi(ad: CalisPaketi.adimAdi(a, akim: d.akim), yol: DonemCizimi.adimSimgesi(a.rawValue), secili: secili == a.rawValue,
                                bitti: s?.bitti ?? false, kapali: !d.acik, renk: renk, kucuk: kucuk) {
                        secAdim(a.rawValue)
                    }
                }
                adimDugmesi(ad: "Harita", yol: DonemCizimi.adimSimgesi("harita"), secili: secili == "harita",
                            bitti: false, kapali: !d.acik || !b.durum.bitti, renk: renk, kucuk: kucuk) {
                    secAdim("harita")
                }
            }
            .padding(.top, kucuk ? 9 : 19)
            .padding(.bottom, kucuk ? 3 : 8)
            .accessibilityElement(children: .contain)
            .accessibilityLabel("Ders adımları")

            // `.hint`
            Text(ipucu)
                .font(Yazi.okuma(kucuk ? 15 : 17, italik: true, stil: .callout))
                .foregroundStyle(Color(r.murekkep2))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 33)
                .padding(.horizontal, 3)
                .id(ipucu)
                .transition(hareketAz ? AnyTransition.identity : AnyTransition.opacity.combined(with: .offset(y: 5)))
                .accessibilityIdentifier("ders-ipucu")

            asilDugme(d, secili: secili, renk: renk, kucuk: kucuk)
                .padding(.top, 7)
        }
        .animation(hareketAz ? nil : .easeOut(duration: 0.28), value: secili)
    }

    private func secAdim(_ a: String) {
        Titresim.secim()
        seciliAdim = a
    }

    private func adimDugmesi(
        ad: String, yol: String, secili: Bool, bitti: Bool, kapali: Bool, renk: DonemRengi, kucuk: Bool,
        eylem: @escaping () -> Void
    ) -> some View {
        let r = tema.renkler
        return Button(action: eylem) {
            VStack(spacing: 5) {
                ZStack(alignment: .topTrailing) {
                    SimgeSekli(komutlar: SVGYolu.komutlar(d: yol))
                        .stroke(style: StrokeStyle(lineWidth: 1.25, lineCap: .round, lineJoin: .round))
                        .frame(width: kucuk ? 23 : 27, height: kucuk ? 23 : 27)
                        .foregroundStyle(secili ? renk.altin : Color(r.murekkep2))
                        .frame(maxWidth: .infinity)
                        .frame(height: kucuk ? 26 : 34)
                    if bitti {
                        Image(systemName: "checkmark")
                            .font(.system(size: 7, weight: .heavy))
                            .foregroundStyle(Color(r.zemin))
                            .frame(width: 14, height: 14)
                            .background(Circle().fill(Color(r.dogru)))
                            .offset(x: -18, y: 0)
                    }
                }
                Text(ad)
                    .font(Yazi.okuma(kucuk ? 15 : 17, stil: .callout))
                    .foregroundStyle(secili ? renk.mavi : Color(r.murekkep2))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .overlay(alignment: .bottom) {
                        if secili {
                            GeometryReader { g in
                                renk.altin.frame(width: g.size.width * 0.9, height: 1)
                                    .frame(maxWidth: .infinity)
                            }
                            .frame(height: 1)
                            .offset(y: 4)
                        }
                    }
            }
            .frame(maxWidth: .infinity, minHeight: kucuk ? 53 : 64)
            .contentShape(Rectangle())
            .opacity(kapali && !secili ? 0.55 : 1)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(ad)\(bitti ? ", tamam" : "")\(kapali && ad == "Harita" ? ", ders bitince açılır" : "")")
        .accessibilityAddTraits(secili ? .isSelected : [])
    }

    /// `.primary`: seçili adımın tek dolu düğmesi (dönemin mavisi, iç altın çizgi)
    private func asilDugme(_ d: DonemDersi, secili: String, renk: DonemRengi, kucuk: Bool) -> some View {
        let b = d.bilgi
        let adim = DersAdimi(rawValue: secili)
        let yazi: String
        var sag = ""
        var etkin = true
        if !d.acik {
            yazi = "Konuları gör"
        } else if let a = adim {
            let bitti = b.durum.adimlar.first { $0.adim == a }?.bitti ?? false
            if bitti {
                yazi = "\(CalisPaketi.adimAdi(a, akim: d.akim)) adımını yeniden aç"
            } else if b.kayit[a].i > 0 {
                yazi = "\(CalisPaketi.adimAdi(a, akim: d.akim)) adımına devam"
            } else {
                yazi = CalisPaketi.donem(d.akim) == nil
                    ? DonemTasarimlari.dugmeYazisi(a.rawValue, sanatciSayisi: b.acikSanatcilar.count)
                    : CalisPaketi.dugmeYazisi(a)
            }
            let dk = CalisOturumu.dakika(CalisOturumu.adimKalani(b, a).saniye)
            if dk > 0 { sag = "\(dk) dk" }
        } else {
            yazi = DonemTasarimlari.dugmeYazisi("harita", sanatciSayisi: 0)
            etkin = b.durum.bitti
        }
        return Button {
            if !d.acik {
                adreseGit("#/ilerleme")
            } else if let a = adim {
                adimaGit(d.akim, a)
            } else if b.durum.bitti {
                adreseGit("#/harita")
            }
        } label: {
            HStack(spacing: 10) {
                Text(yazi)
                    .font(Yazi.okuma(kucuk ? 19 : 21))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .offset(y: 2)
                Spacer(minLength: 4)
                if !sag.isEmpty {
                    Text(sag)
                        .font(Yazi.giris(14))
                        .foregroundStyle(Color(red: 250 / 255, green: 224 / 255, blue: 178 / 255))
                }
                KutuSekli(komutlar: SVGYolu.komutlar(d: DonemCizimi.ok), kutu: CGSize(width: 28, height: 18))
                    .stroke(style: StrokeStyle(lineWidth: 1.45, lineCap: .round, lineJoin: .round))
                    .frame(width: 26, height: 18)
            }
            .foregroundStyle(Color(red: 1, green: 249 / 255, blue: 233 / 255))
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: kucuk ? 46 : 58)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(LinearGradient(colors: [renk.dugme, renk.dugmeKoyu], startPoint: UnitPoint(x: 0, y: 0.2),
                                         endPoint: UnitPoint(x: 1, y: 0.8)))
                    .shadow(color: Color(red: 23 / 255, green: 47 / 255, blue: 72 / 255).opacity(0.12), radius: 7.5, y: 6)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(Color(red: 224 / 255, green: 187 / 255, blue: 116 / 255).opacity(0.42), lineWidth: 1)
                    .padding(4)
            )
            .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .opacity(etkin ? 1 : 0.45)
        }
        .buttonStyle(.plain)
        .disabled(!etkin)
        .accessibilityHint(etkin ? "" : "Ders bitince harita sınavı açılır")
        .accessibilityIdentifier("ders-devam")
    }

    // MARK: İkili (`.duet`): Günlük tekrar | Dersler ve turlar

    private func ikili(liste: [DonemDersi], i: Int, karisik: TurOzeti, katalog: SiteKatalogu, il: Ilerleme) -> some View {
        let r = tema.renkler
        let n = liste.count
        // `.cards img` src: pics[(current + 2 - j) % N]
        let kartlar: [Eser] = n == 0 ? [] : (0..<3).compactMap { j in liste[((i + 2 - j) % n + n) % n].kapak }
        let alt = karisik.toplam > 0
            ? "\(karisik.toplam) kart  ·  \(karisik.yaklasikDakika) dk"
            : CalisKurallari.turAltYazisi(karisik)
        return HStack(spacing: 0) {
            Button {
                turBaslat(.sanatci(.karisik), nil)
            } label: {
                VStack(spacing: 5) {
                    ZStack {
                        ForEach(Array(kartlar.enumerated()), id: \.offset) { j, eser in
                            let aci: Double = j == 0 ? -14 : (j == 1 ? 13 : 0)
                            let x: CGFloat = j == 0 ? -4 : (j == 1 ? 4 : 0)
                            UzakGorsel(url: model.gorsel(eser, 160), icerik: .fill)
                                .frame(width: 29, height: 38)
                                .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous)
                                    .strokeBorder(Color(red: 1, green: 251 / 255, blue: 241 / 255), lineWidth: 2))
                                .shadow(color: Color(red: 24 / 255, green: 17 / 255, blue: 17 / 255).opacity(0.28), radius: 3, y: 2)
                                .rotationEffect(.degrees(aci), anchor: .bottom)
                                .offset(x: x)
                        }
                    }
                    .frame(width: 44, height: 45)
                    .accessibilityHidden(true)
                    Text("Günlük tekrar")
                        .font(Yazi.okuma(19))
                        .foregroundStyle(Color(r.murekkep))
                    Text(alt)
                        .font(Yazi.giris(12, stil: .caption1))
                        .foregroundStyle(Color(r.murekkep2))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("karisik-dugme")

            Button {
                yaprak = 0
            } label: {
                VStack(spacing: 5) {
                    KutuSekli(komutlar: SVGYolu.komutlar(d: DonemCizimi.kemerler), kutu: CGSize(width: 48, height: 40))
                        .stroke(style: StrokeStyle(lineWidth: 1.1, lineCap: .round, lineJoin: .round))
                        .frame(width: 48, height: 39)
                        .foregroundStyle(Color(r.pirinc))
                        .padding(.bottom, 1)
                        .accessibilityHidden(true)
                    Text("Dersler ve turlar")
                        .font(Yazi.okuma(19))
                        .foregroundStyle(Color(r.murekkep))
                    Text("\(n) dönem · 4 tur")
                        .font(Yazi.giris(12, stil: .caption1))
                        .foregroundStyle(Color(r.murekkep2))
                }
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .overlay(alignment: .leading) { Rectangle().fill(Color(r.kenar)).frame(width: 1) }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("dersler-turlar")
        }
        .padding(.vertical, 16)
        .overlay(alignment: .top) { Rectangle().fill(Color(r.kenar)).frame(height: 1) }
        .overlay(alignment: .bottom) { Rectangle().fill(Color(r.kenar)).frame(height: 1) }
    }

    /// Yaprağın Turlar sekmesi: Döneme göre, Bölüm turu, Konu turu, Karşılaştır (+ hata varsa Hatalarım)
    private func turSatirlari(katalog: SiteKatalogu, il: Ilerleme) -> [DerslerVeTurlarYapragi.Tur] {
        let hatalar = CalisKurallari.hatalarBilgisi(sanatcilar: katalog.sanatcilar, ilerleme: il, bugun: model.bugun)
        let bolumSayisi = CalisKurallari.bolumTuruKartSayisi(katalog: katalog, ilerleme: il)
        let kars = CalisKurallari.karsilastirSecimi(katalog: katalog, ilerleme: il)
        var l: [DerslerVeTurlarYapragi.Tur] = [
            .init(id: "tur-donem", baslik: "Döneme göre", alt: "Bir sanat dönemi seç.", resim: 12) { donemlereGit(true) },
            .init(id: "tur-bolum", baslik: "Bölüm turu",
                  alt: bolumSayisi > 0 ? "Eserin hangi bölümde olduğunu bul." : "Haritada bir bölüm açılınca başlar.",
                  resim: 19, etkin: bolumSayisi > 0) { turBaslat(.kursBolumu, nil) },
            .init(id: "tur-ikonografi", baslik: "Konu turu", alt: "Resimdeki hikâyeyi tanı.", resim: 15) {
                turBaslat(.ikonografi, nil)
            },
            .init(id: "tur-karsilastir", baslik: "Karşılaştır", alt: kars?.alt ?? "İki komşu dönem açılınca başlar.",
                  resim: 1, etkin: kars != nil) {
                if let kars { adreseGit(kars.adres) }
            },
        ]
        if !hatalar.idler.isEmpty {
            l.append(.init(id: "hatalar-satir", baslik: "Hatalarım",
                           alt: "~\(TurOzeti(toplam: hatalar.idler.count).yaklasikDakika) dk · \(hatalar.altYazi)",
                           resim: nil) { turBaslat(.sanatci(.hatalar), nil) })
        }
        return l
    }

    // MARK: Dönemler arası geçiş

    /// `show(i, dir)`: döngülü; resim ve yazılar yönüne göre kayarak gelir (hareket azaltılmışsa anında)
    private func donemGoster(_ yeni: Int, yon: CGFloat, liste: [DonemDersi]) {
        guard !liste.isEmpty else { return }
        let n = liste.count
        let akim = liste[((yeni % n) + n) % n].akim
        Titresim.secim()
        if hareketAz {
            seciliAkim = akim
            seciliAdim = nil
            return
        }
        var t = Transaction()
        t.disablesAnimations = true
        withTransaction(t) {
            seciliAkim = akim
            seciliAdim = nil
            resimSaydam = 0.25
            resimKay = yon * 24
            yaziSaydam = 0
            yaziKay = yon * 14
        }
        Task { @MainActor in
            withAnimation(.easeOut(duration: 0.52)) {
                resimSaydam = 1
                resimKay = 0
            }
            withAnimation(.easeOut(duration: 0.4)) {
                yaziSaydam = 1
                yaziKay = 0
            }
        }
    }

    /// Kapakta ve başlıkta yatay kaydırma (Z11b): yön ilk 8 pt'de belli olur, yatayda resim ve yazı parmağı yarı hızla izler;
    /// bırakınca 44 pt (ya da genişliğin %12'si) ya da hızlı itiş bir dönem geçer, yoksa yerine döner. Kaydırırken ve
    /// bırakınca kapak, başlık ve oklar dokunma saymaz (önceden kaydırınca yeni dönemin dersi açılıyordu ya da ok bir dönem
    /// daha atlıyordu). Dikey hareket sayfaya kalır.
    private func donemKaydirma(_ i: Int, _ liste: [DonemDersi]) -> some Gesture {
        DragGesture(minimumDistance: 8)
            .onChanged { v in
                let dx = Double(v.translation.width), dy = Double(v.translation.height)
                if donemYatay == nil {
                    guard let y = YatayKaydirma.yonu(dx: dx, dy: dy) else { return }
                    donemYatay = y
                }
                guard donemYatay == true, liste.count > 1 else { return }
                dokunma.kaydiriyor()
                guard !hareketAz else { return }
                let en = Double(UIScreen.main.bounds.width)
                let k = CGFloat(YatayKaydirma.kayma(fark: dx, genislik: en))
                var t = Transaction()
                t.disablesAnimations = true
                withTransaction(t) {
                    resimKay = k
                    yaziKay = k * 0.6
                }
            }
            .onEnded { v in
                defer { donemYatay = nil }
                guard donemYatay == true, liste.count > 1 else { return }
                dokunma.bitti()
                let adim = YatayKaydirma.adim(fark: Double(v.translation.width), tahmini: Double(v.predictedEndTranslation.width),
                                              genislik: Double(UIScreen.main.bounds.width))
                if adim == 0 {
                    withAnimation(hareketAz ? nil : .easeOut(duration: 0.3)) {
                        resimKay = 0
                        yaziKay = 0
                    }
                } else {
                    donemGoster(i + adim, yon: CGFloat(adim), liste: liste)
                }
            }
    }

    /// Açık ve kilitli dersler, bugünün dersi (`dersMenusu`). Z3m: Çalış'ın rengi bugünün dersinin kapağından
    /// (`kapaklariDoldur` → `ekranRengi(büyük kapak)`); CalisSekmesi bunu ekranın dışından okur.
    static func dersler(_ model: PekistirmeModeli, katalog: SiteKatalogu, il: Ilerleme)
        -> (acik: [DersBilgisi], kilitli: [AkimDurumu], bugun: DersBilgisi?, bugunkuAkim: String?) {
        let durumlar = Kilit.akimDurumlari(katalog.akimlar, katalog.sanatcilar, islenen: il.islenenKume)
        let sirali = durumlar.filter { CalisDersKurallari.dersBul(kaynak: model.dersKaynagi, akim: $0.ad) != nil }
        let acikDersler = sirali.filter(\.acik).compactMap {
            CalisDersKurallari.dersBilgisi(
                kaynak: model.dersKaynagi,
                yuruyus: model.yuruyus,
                katalog: katalog,
                ilerleme: il,
                akim: $0.ad
            )
        }
        let kilitliDersler = sirali.filter { !$0.acik }
        let bugunkuAkim = CalisDersKurallari.bugununDersi(
            acikAkimlar: acikDersler.map(\.akim),
            ilerleme: il,
            yolculukAkimi: CalisDersKurallari.yolculukAkimi(
                katalog: katalog,
                ilerleme: il,
                kaynak: model.dersKaynagi,
                yuruyus: model.yuruyus
            ),
            adimlar: { ad in acikDersler.first(where: { $0.akim == ad })?.adimlar ?? [.gor, .ogren, .ayirt] }
        )
        let bugunDers = acikDersler.first(where: { $0.akim == bugunkuAkim })
        return (acikDersler, kilitliDersler, bugunDers, bugunkuAkim)
    }

    private var calisUstCubugu: some View {
        let r = tema.renkler
        return Text("Çalış")
            .font(Yazi.serif(18, agirlik: 500))
            .foregroundStyle(Color(r.murekkep))
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(.ultraThinMaterial)
            .overlay(alignment: .bottom) { Rectangle().fill(Color(r.murekkep).opacity(0.1)).frame(height: 1) }
            .accessibilityHidden(true)
    }

    /// Nora-Inceleme ek 03 (sitede yok): açık sanatçı yoksa kullanıcı Ben'e gönderilmez; burada "Kursta nerede kaldın?"
    /// ile konu seçer (onayda kaç konunun işleneceği ve kaç sanatçının açılacağı yazar). Henüz başlamayan biri
    /// ilerlemeyi değiştirmeden dönemlere bakabilir.
    private func bosAcikKutu(katalog: SiteKatalogu, il: Ilerleme) -> some View {
        let r = tema.renkler
        return VStack(alignment: .leading, spacing: 12) {
            Text("Henüz açık sanatçı yok.")
                .font(Yazi.okuma(18))
                .foregroundStyle(Color(r.murekkep))
            Text("Kursta hangi konuya kadar geldiysen seç; o konulara kadar olan sanatçılar çalışmaya girer.")
                .font(Yazi.sans(14)).foregroundStyle(Color(r.murekkep2))
                .fixedSize(horizontal: false, vertical: true)
            Menu {
                ForEach(katalog.konular) { k in
                    Button("\(k.no) · \(k.baslik)") {
                        let t = BenPanosu.topluIsleme(katalog.konular.filter { $0.no <= k.no }.map(\.no),
                                                      il: il, sanatcilar: katalog.sanatcilar)
                        if !t.bos { ilkOnay = (k, t) }
                    }
                }
            } label: {
                HStack {
                    Text("Kursta nerede kaldın?").font(Yazi.sans(16, agirlik: 600))
                    Spacer(minLength: 8)
                    Image(systemName: "chevron.up.chevron.down").font(.system(size: 13, weight: .semibold))
                }
                .foregroundStyle(Color(r.zemin))
                .padding(.horizontal, 18).frame(minHeight: 50)
                .background(Capsule().fill(Color(r.murekkep)))
                .contentShape(Capsule())
            }
            HStack(spacing: 16) {
                Button { donemlereGit(false) } label: {
                    Text("Önce eserlere göz at").font(Yazi.sans(14, agirlik: 500)).underline()
                        .foregroundStyle(Color(r.murekkep)).frame(minHeight: 44)
                }
                .buttonStyle(.plain)
                .accessibilityHint("İlerlemeni değiştirmez")
                Button { adreseGit("#/ilerleme") } label: {
                    Text("Bütün konular").font(Yazi.sans(14)).underline()
                        .foregroundStyle(Color(r.murekkep2)).frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color(r.yuzey)))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Color(r.kenar), lineWidth: 1))
        .alert(ilkOnay.map { "\($0.konu.no). konuya kadar mı?" } ?? "",
               isPresented: Binding(get: { ilkOnay != nil }, set: { if !$0 { ilkOnay = nil } }),
               presenting: ilkOnay) { o in
            Button("Vazgeç", role: .cancel) {}
            Button("Evet, buraya kadar bitirdim") { Task { await model.konulariIsle(o.toplu.konular) } }
        } message: { o in
            Text(o.toplu.onayMetni)
        }
    }
}

// MARK: Ortak Çalış bileşenleri

private struct CalisBaslikKonumu: PreferenceKey {
    static let defaultValue: CGFloat = 1000
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

/// Kapağın üstündeki yazı ve haplar: tablonun üstünde durdukları için iki temada da aynı (tasarımdaki sabitler;
/// eski kapak kartı da böyleydi). Tema renkleri değil.
enum KapakUstu {
    /// `#141210`: görsel yüklenene kadar
    static let zemin = Color(red: 20 / 255, green: 18 / 255, blue: 16 / 255)
    /// `rgba(16, 15, 14, …)` / `rgba(18, 17, 16, …)`
    static let golge = Color(red: 17 / 255, green: 16 / 255, blue: 15 / 255)
    /// `#f4f0e8`
    static let yazi = Color(red: 244 / 255, green: 240 / 255, blue: 232 / 255)
    /// `#ecd08f`
    static let altin = Color(red: 236 / 255, green: 208 / 255, blue: 143 / 255)
}


private extension View {
    /// `ScrollViewReader` çapası: `scrollTo(ad, anchor: .top)` bölümü üst çubuğun (ve durum çubuğunun) altına getirir.
    func kaydirmaCapasi(_ ad: String, pay: CGFloat) -> some View {
        overlay(alignment: .top) {
            Color.clear
                .frame(height: 1)
                .alignmentGuide(.top) { $0[.top] + pay }
                .id(ad)
                .accessibilityHidden(true)
        }
    }
}

/// `.devam-kart`: Yarım kalan tur kartı (`js/ekranlar/pekistir.js` `devamKarti`)
struct CalisDevamKarti: View {
    let model: PekistirmeModeli
    let tur: TurKaydi
    let devamEt: () -> Void
    let bitir: () -> Void
    @Environment(TemaDeposu.self) private var tema
    /// A1a: × yarım turu onaysız silmesin
    @State private var silOnay = false

    var body: some View {
        let r = tema.renkler
        let toplam = max(1, tur.oturum.kuyruk.count)
        // Cevaplanıp geçilen kartlar (`oturum.konum` kart tam cevaplanınca artar)
        let tamamlanan = min(max(0, tur.oturum.konum), tur.oturum.kuyruk.count)
        let sira = min(tur.gorunenKonum + 1, toplam)
        let oran = Double(sira) / Double(toplam)
        let resim = tur.sonResim ?? tur.kart?.resim
        ZStack(alignment: .topTrailing) {
            Button(action: devamEt) {
                HStack(spacing: 14) {
                    if let resim {
                        UzakGorsel(url: model.gorsel(resim.eser, 320), icerik: .fill)
                            .frame(width: 58, height: 72)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .strokeBorder(.white.opacity(0.14), lineWidth: 1)
                            )
                            .shadow(color: .black.opacity(0.45), radius: 7, y: 4)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("YARIM KALAN TUR")
                            .font(Yazi.sans(11, agirlik: 600, stil: .caption2))
                            .tracking(2.2)
                            .foregroundStyle(Color(r.vurguAcik))
                        Text("\(CevapYazilari.kipAdi(tur.kip)) · \(sira) / \(toplam)")
                            .font(Yazi.okuma(19, agirlik: 500))
                            .foregroundStyle(Color(r.murekkep))
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    ZStack {
                        Circle()
                            .fill(Color(r.vurgu).opacity(0.10))
                        Circle()
                            .stroke(Color(r.vurgu).opacity(0.18), lineWidth: 2)
                            .padding(2)
                        Circle()
                            .trim(from: 0, to: oran)
                            .stroke(Color(r.vurguAcik), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                            .padding(2)
                        BenIkon(simge: .ileri, boyut: 18, kalinlik: 2.0)
                            .foregroundStyle(Color(r.vurguAcik))
                    }
                    .frame(width: 56, height: 56)
                }
                .padding(.vertical, 12)
                .padding(.leading, 12)
                .padding(.trailing, 14)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(Color(r.yuzey))
                        .overlay(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [Color(r.vurgu).opacity(0.18), Color.clear],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(Color(r.vurgu).opacity(0.32), lineWidth: 1)
                )
                .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("devam-kart")

            Button { silOnay = true } label: {
                BenIkon(simge: .kapat, boyut: 16, kalinlik: 1.6)
                    .foregroundStyle(Color(r.murekkep2))
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .padding(.top, 2)
            .padding(.trailing, 72)
            .accessibilityLabel("Yarım kalan turu sil")
            .accessibilityIdentifier("devam-bitir")
        }
        .alert("Turu sil?", isPresented: $silOnay) {
            Button("Vazgeç", role: .cancel) {}
            Button("Sil", role: .destructive, action: bitir)
        } message: {
            Text("\(tamamlanan)/\(tur.oturum.kuyruk.count) kart tamamlandı.")
        }
    }
}

/// Sitenin İş 191'i (css/app.css `kapak-yuru`): kapakta resim yavaşça bir ayrıntıya yakınlaşır, geri döner, öbür
/// ayrıntıya yakınlaşır. 16 sn döngü; duruşlar 0–8 %, 22–38 % (translate(−10 %, 6 %) scale(1,8)), 50–58 %, 72–90 %
/// (translate(14 %, −4 %) scale(1,9)); eğri cubic-bezier(0.65, 0, 0.35, 1). Z6: merkez dönemin eserinin odağı
/// (`transform-origin: x% y%`; eser paketteki örnek değilse 50 % 40 %). Hareket azaltma ya da Ayarlar'da hareket
/// kapalıysa resim durur.
struct KapakYuruyusu: ViewModifier {
    var capa = UnitPoint(x: 0.5, y: 0.4)
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var hareketAz

    struct Kare {
        var olcek: CGFloat = 1
        var x: CGFloat = 0
        var y: CGFloat = 0
    }

    func body(content: Content) -> some View {
        if hareketAz || tema.ayar.hareketAzaltilmis {
            content
        } else {
            content.keyframeAnimator(initialValue: Kare(), repeating: true) { c, k in
                c.scaleEffect(k.olcek, anchor: capa)
                    .visualEffect { v, g in v.offset(x: k.x * g.size.width, y: k.y * g.size.height) }
            } keyframes: { _ in
                KeyframeTrack(\.olcek) { Self.iz(1, 1.8, 1, 1.9) }
                KeyframeTrack(\.x) { Self.iz(0, -0.10, 0, 0.14) }
                KeyframeTrack(\.y) { Self.iz(0, 0.06, 0, -0.04) }
            }
        }
    }

    /// 16 sn: dur 1,28 · git 2,24 · dur 2,56 · dön 1,92 · dur 1,28 · git 2,24 · dur 2,88 · dön 1,6
    @KeyframeTrackContentBuilder<CGFloat>
    static func iz(_ bas: CGFloat, _ a: CGFloat, _ orta: CGFloat, _ b: CGFloat) -> some KeyframeTrackContent<CGFloat> {
        let egri = UnitCurve.bezier(startControlPoint: UnitPoint(x: 0.65, y: 0), endControlPoint: UnitPoint(x: 0.35, y: 1))
        LinearKeyframe(bas, duration: 1.28)
        LinearKeyframe(a, duration: 2.24, timingCurve: egri)
        LinearKeyframe(a, duration: 2.56)
        LinearKeyframe(orta, duration: 1.92, timingCurve: egri)
        LinearKeyframe(orta, duration: 1.28)
        LinearKeyframe(b, duration: 2.24, timingCurve: egri)
        LinearKeyframe(b, duration: 2.88)
        LinearKeyframe(bas, duration: 1.6, timingCurve: egri)
    }
}
