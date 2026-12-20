// Z6: Çalış ana ekranı, 28 dönemin ders girişi (Claude-Calis-28 paketi: Claude.txt, Calis.pdf, Calis.jpg,
// Kaynak/index.html). Sıra: kenardan kenara kapak (16 sn yakınlaşma, odak dönemin eserinde), kemerli içerik (dönemin
// mührü ve kenar süsü), ders (üst yazı, ‹ başlık ›, künye), adımlar (Gör · Öğren · Ayırt et · Harita), ipucu, tek dolu
// düğme, yan yana Günlük tekrar | Dersler ve turlar. Dönemler arasında yatay kaydırma ya da başlığın yanındaki oklarla
// geçilir; "Dersler ve turlar" yaprağında dönem/sanatçı araması ve dört tur var. Takvim, oynat/durdur ve "yarın" yok.
// Dönemin rengi, odağı, mührü, süsü ve ipucu `DonemTasarimlari`'nda (NoraCekirdek). İlerleme, kilit, adımlar, süreler,
// sanatçı sayıları ve kapak eseri uygulamanın gerçek verisinden: `CalisDersKurallari` (dersAdimlari, dersBilgisi,
// dersKapakEseri, haritaBilgisi, davet), `CalisOturumu` (süreler, kilitli satır), `CalisKurallari` (tur bilgileri).
// Önceki Yön 4 düzeni (Z3u: hafıza ritmi, dönem yolu, derinleşmek istersen) bu girişle yer değiştirdi.
// Z22d (Atlas-Calis-Claude, 00-CLAUDE.md): kapak yeni tasarımda (dönemin tarihi, dönemin yazısıyla adı, "ressam · N sanatçı",
// yuvarlak oklar, "Dersler ve turlar" hapı). Paketteki 24 dönemde gövde `CalisAnaDuzeni.swift`'te (Gör · Öğren · Atölye
// birimleri, kenar süsü, harita satırı, Günlük tekrar); paketsiz dönemlerde Z6 gövdesi (Ayırt et dahil) başlıksız sürer.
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
        return durumlar.filter { calistaVar($0.ad) }.compactMap { d -> DonemDersi? in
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

    /// Çalış yalnız paketteki 24 dönemi (Gotik → Ekspresyonizm) gösterir; Emre'nin isteğiyle Ekspresyonizm sonrası
    /// (Kübizm, Dada, Sürrealizm, Savaş sonrası figürasyon) Çalış'tan çıktı. Paket yüklenemezse hiçbiri süzülmez.
    static func calistaVar(_ akim: String) -> Bool {
        CalisPaketi.paket == nil || CalisPaketi.donem(akim) != nil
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
        let baslangic = liste.firstIndex { $0.akim == bugunDers?.akim } ?? liste.firstIndex(where: \.acik) ?? 0
        let i = seciliAkim.flatMap { a in liste.firstIndex { $0.akim == a } } ?? baslangic
        let yan = min(29, max(17, boyut.width * 0.06))
        // Atlas-Calis-Claude: `.hero{height:clamp(300px,44dvh,440px)}`
        let kapakBoyu = min(440, max(300, boyut.height * 0.44))
        let payi = ust + 52
        let paketRenk = liste.indices.contains(i)
            ? CalisPaketi.donem(liste[i].akim).map { PaketRenkleri($0.gorunus, koyu: tema.renkler.koyu) } : nil

        return ZStack(alignment: .top) {
            ScrollViewReader { kaydir in
                ScrollView {
                    VStack(spacing: 0) {
                        if liste.indices.contains(i) {
                            let d = liste[i]
                            kapak(d, i: i, liste: liste,
                                  etiket: kapakEtiketi(d, i: i, liste: liste, bugun: d.akim == bugunDers?.akim,
                                                       dersDakika: dersDakika),
                                  katalog: katalog, ust: ust, en: boyut.width, boy: kapakBoyu)
                                .background(
                                    GeometryReader { g in
                                        Color.clear.preference(key: CalisBaslikKonumu.self, value: g.frame(in: .named("calis-kaydir")).maxY)
                                    }
                                )
                                .simultaneousGesture(donemKaydirma(i, liste))
                            icerik(d, i: i, liste: liste, bugun: d.akim == bugunDers?.akim, dersDakika: dersDakika,
                                   karisik: karisik, katalog: katalog, il: il, yan: yan, ekranBoyu: boyut.height, payi: payi,
                                   bosAcik: acikSanatcilar.isEmpty, en: boyut.width)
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
                // Paketteki dönemde gövdenin zemini sayfanın sonuna kadar sürer
                .background(paketRenk?.zemin ?? Color(tema.renkler.zemin))
                .onPreferenceChange(CalisBaslikKonumu.self) { maxY in
                    let acik = maxY < ust + 64
                    if acik != ustCubukAcik {
                        withAnimation(.easeOut(duration: 0.2)) { ustCubukAcik = acik }
                    }
                }
                .onChange(of: kaydirHedefi, initial: true) { _, hedef in
                    guard let hedef else { return }
                    kaydirHedefi = nil
                    // Z22f: ders sayfasının yerine ana sayfa o dönemle açılır
                    if hedef.hasPrefix("donem:") {
                        seciliAkim = String(hedef.dropFirst(6))
                        seciliAdim = nil
                        return
                    }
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

    /// Atlas-Calis-Claude (Calis-Kaynak `.hero`, `header`, `.heroText`, `period()`): üstte "Çalış" ve "Dersler ve turlar"
    /// hapı; altta dönemin tarihi (çizgili üst yazı), dönemin yazısıyla adı, "ressam · N sanatçı" ve iki yuvarlak ok
    private func kapak(_ d: DonemDersi, i: Int, liste: [DonemDersi], etiket: String, katalog: SiteKatalogu, ust: CGFloat,
                       en: CGFloat, boy: CGFloat)
        -> some View {
        let ozel = DonemTasarimlari.eserOzel(d.tasarim, eserAdi: d.kapak?.gorunenAd)
        let imza = ozel != nil ? d.tasarim.sanatci : (d.kapak.flatMap { katalog.bilinenAd($0.sid) } ?? "")
        let p = CalisPaketi.donem(d.akim)
        let sira = p?.sira ?? -1
        let ad = CalisAnaDuzeni.kapakAdi(sira: sira, akim: d.akim)
        let boyut = CGFloat(CalisAnaDuzeni.baslikBoyu(sira: sira, ad: ad))
        let aile = p?.gorunus.yazi ?? "BodoniModa-Italic"
        let sanatci = d.acik ? d.bilgi.acikSanatcilar.count : d.sanatcilar.count
        let icPay = en * 0.06
        let krem = Color(red: 1, green: 248 / 255, blue: 233 / 255)
        return ZStack(alignment: .topLeading) {
            Button {
                // Z22f: paketteki dönemde kapak Gör'ü açar (eski ders sayfası yok)
                guard d.acik && dokunma.gecerli() else { return }
                if CalisPaketi.donem(d.akim) != nil { adimaGit(d.akim, .gor) } else { derseGit(d.akim) }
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
            .accessibilityHint(d.acik ? (CalisPaketi.donem(d.akim) != nil ? "Gör adımını açar" : "\(d.akim) dersini açar") : "")

            // `.hero:after`: üstte, ortadan aşağıda ve altta koyu erime; soldan çapraz gölge
            ZStack {
                LinearGradient(
                    stops: [
                        .init(color: Color(red: 16 / 255, green: 12 / 255, blue: 11 / 255).opacity(0.73), location: 0),
                        .init(color: .clear, location: 0.27),
                        .init(color: .clear, location: 0.44),
                        .init(color: Color(red: 16 / 255, green: 14 / 255, blue: 16 / 255).opacity(0.58), location: 0.71),
                        .init(color: Color(red: 16 / 255, green: 13 / 255, blue: 13 / 255).opacity(0.92), location: 1),
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                LinearGradient(
                    stops: [
                        .init(color: Color(red: 15 / 255, green: 12 / 255, blue: 14 / 255).opacity(0.35), location: 0),
                        .init(color: .clear, location: 0.67),
                    ],
                    startPoint: UnitPoint(x: 0.1, y: 0.85),
                    endPoint: UnitPoint(x: 0.9, y: 0.15)
                )
            }
            .frame(width: en, height: boy)
            .allowsHitTesting(false)

            // `header`: "Çalış" ve "Dersler ve turlar" hapı
            HStack(alignment: .center, spacing: 10) {
                Text("Çalış")
                    .font(Yazi.serif(34, stil: .largeTitle))
                    .tracking(-1)
                    .foregroundStyle(krem)
                    .shadow(color: Color(red: 38 / 255, green: 29 / 255, blue: 18 / 255).opacity(0.65), radius: 6, y: 1)
                    .accessibilityAddTraits(.isHeader)
                // A2'nin "Deneme" hapı Emre'nin isteğiyle Çalış kapağından kalktı (Ben'de durur)
                Spacer(minLength: 0)
                Button {
                    yaprak = 0
                } label: {
                    HStack(spacing: 7) {
                        SimgeSekli(komutlar: SVGYolu.komutlar(d: Self.rafSimgesi))
                            .stroke(style: StrokeStyle(lineWidth: 1.45, lineCap: .round, lineJoin: .round))
                            .frame(width: 18, height: 18)
                        Text("Dersler ve turlar")
                            .font(Yazi.giris(14, stil: .footnote))
                            .lineLimit(1)
                    }
                    .foregroundStyle(krem)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(Color(red: 27 / 255, green: 19 / 255, blue: 15 / 255).opacity(0.42)))
                    .overlay(Capsule().strokeBorder(Color(red: 1, green: 245 / 255, blue: 220 / 255).opacity(0.4), lineWidth: 1))
                    .frame(minHeight: 44)
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityHint("Dönem ve tur listesini açar")
                .accessibilityIdentifier("dersler-turlar")
            }
            .padding(.horizontal, icPay)
            .padding(.top, ust + 8)
            .frame(width: en, alignment: .leading)

            // `.heroText`: üst yazı, başlık, künye (dokunma kapağa geçer); sağ altta oklar
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 8) {
                    Rectangle().frame(width: 20, height: 1)
                    Text(etiket)
                        .font(Yazi.giris(11, agirlik: 500, stil: .caption2))
                        .tracking(1.6)
                        .lineLimit(1)
                        .accessibilityIdentifier("ders-ust-yazi")
                }
                .foregroundStyle(Color(red: 1, green: 221 / 255, blue: 164 / 255))
                Text(ad)
                    .font(CalisYazi.font(aile, boyut))
                    .tracking(-0.6)
                    .foregroundStyle(krem)
                    .lineLimit(3)
                    .minimumScaleFactor(0.5)
                    .fixedSize(horizontal: false, vertical: true)
                    .shadow(color: Color(red: 19 / 255, green: 13 / 255, blue: 7 / 255), radius: 6, y: 2)
                    .padding(.top, 7)
                    .padding(.bottom, 12)
                    .accessibilityAddTraits(.isHeader)
                Text(CalisAnaDuzeni.kunye(ressam: imza, sanatci: sanatci))
                    .font(Yazi.okuma(16, stil: .callout))
                    .foregroundStyle(Color(red: 1, green: 244 / 255, blue: 223 / 255))
                    .lineLimit(2)
                    .frame(maxWidth: min(245, en * 0.61), alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.trailing, icPay)
            .padding(.leading, icPay)
            .frame(width: en, height: boy - 42, alignment: .bottomLeading)
            .opacity(yaziSaydam)
            .offset(x: yaziKay)
            .allowsHitTesting(false)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("bugunun-dersi")
            .accessibilityAdjustableAction { yon in
                switch yon {
                case .increment: donemGoster(i + 1, yon: 1, liste: liste)
                case .decrement: donemGoster(i - 1, yon: -1, liste: liste)
                @unknown default: break
                }
            }

            HStack(spacing: 7) {
                kapakOku(geri: true, i: i, liste: liste)
                kapakOku(geri: false, i: i, liste: liste)
            }
            .padding(.trailing, icPay)
            .frame(width: en, height: boy - 36, alignment: .bottomTrailing)
        }
        .frame(width: en, height: boy)
    }

    /// `.shelf svg`: üç kemerli sütun
    static let rafSimgesi = "M3 20V9a3 3 0 0 1 6 0v11M9 20V6a3 3 0 0 1 6 0v14M15 20V9a3 3 0 0 1 6 0v11M2 20H22"

    /// `.controls button`: 43 pt yuvarlak, ince krem çizgi
    private func kapakOku(geri: Bool, i: Int, liste: [DonemDersi]) -> some View {
        Button {
            guard dokunma.gecerli() else { return }
            donemGoster(i + (geri ? -1 : 1), yon: geri ? -1 : 1, liste: liste)
        } label: {
            SimgeSekli(komutlar: SVGYolu.komutlar(d: geri ? "M16 4L8 12L16 20" : "M8 4L16 12L8 20"))
                .stroke(style: StrokeStyle(lineWidth: 1.45, lineCap: .round, lineJoin: .round))
                .frame(width: 17, height: 17)
                .foregroundStyle(Color(red: 1, green: 248 / 255, blue: 233 / 255))
                .frame(width: 43, height: 43)
                .background(Circle().fill(Color(red: 32 / 255, green: 29 / 255, blue: 24 / 255).opacity(0.18)))
                .overlay(Circle().strokeBorder(Color(red: 1, green: 230 / 255, blue: 182 / 255).opacity(0.47), lineWidth: 1))
                .frame(width: 44, height: 44)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .disabled(liste.count < 2)
        .accessibilityLabel(geri ? "Önceki dönem" : "Sonraki dönem")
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

    // MARK: Gövde

    /// Paketteki dönem: Atlas-Calis-Claude gövdesi (birimler, harita satırı, Günlük tekrar). Pakette olmayan dönem (sitenin
    /// dersi Ayırt et adımıyla sürer): Z6 içeriği (kemer, mühür, süs, adımlar, ipucu, düğme, ikili); başlığı kapakta.
    @ViewBuilder
    private func icerik(
        _ d: DonemDersi, i: Int, liste: [DonemDersi], bugun: Bool, dersDakika: Int, karisik: TurOzeti,
        katalog: SiteKatalogu, il: Ilerleme, yan: CGFloat, ekranBoyu: CGFloat, payi: CGFloat, bosAcik: Bool, en: CGFloat
    ) -> some View {
        if let p = CalisPaketi.donem(d.akim) {
            paketGovdesi(d, p, i: i, liste: liste, karisik: karisik, katalog: katalog, il: il, ekranBoyu: ekranBoyu,
                         payi: payi, bosAcik: bosAcik, en: en)
        } else {
            eskiGovde(d, i: i, liste: liste, karisik: karisik, katalog: katalog, il: il, yan: yan, ekranBoyu: ekranBoyu,
                      payi: payi, bosAcik: bosAcik)
                .padding(.top, -21)
        }
    }

    /// Kapağın üst yazısı: paketteki dönemde tarihi (`d.era`), öbürlerinde bugünün dersi ya da sırası
    private func kapakEtiketi(_ d: DonemDersi, i: Int, liste: [DonemDersi], bugun: Bool, dersDakika: Int) -> String {
        if let p = CalisPaketi.donem(d.akim) { return CalisAnaDuzeni.ustYazi(p.tarih) }
        let ust = bugun
            ? (dersDakika > 0 ? "Bugünün dersi · \(dersDakika) dk" : "Bugünün dersi")
            : "Dönem dersi · \(String(format: "%02d", i + 1)) / \(liste.count)"
        return CalisAnaDuzeni.ustYazi(ust)
    }

    /// `.body`: dönemin zemini (120°'lik altın ışık), kenar süsü, üç birim, harita satırı, Günlük tekrar
    private func paketGovdesi(
        _ d: DonemDersi, _ p: CalisDonemi, i: Int, liste: [DonemDersi], karisik: TurOzeti, katalog: SiteKatalogu,
        il: Ilerleme, ekranBoyu: CGFloat, payi: CGFloat, bosAcik: Bool, en: CGFloat
    ) -> some View {
        let renk = PaketRenkleri(p.gorunus, koyu: tema.renkler.koyu)
        let b = d.bilgi
        let biten = Set(b.durum.adimlar.filter(\.bitti).map(\.adim))
        let ozel = DonemTasarimlari.eserOzel(d.tasarim, eserAdi: d.kapak?.gorunenAd)
        let m = p.gorunus.mercek
        let kapakUrl = d.kapak.flatMap { model.gorsel($0, 640) }
        // Gör: kapaktaki örnek eserde paketin merceği (`[x, y, z][k]`); başka bir kapakta eserin ortasına yakın bakış
        let gor = ozel != nil && m.count == 3
            ? CalisBirimGorseli(tur: .mercek, url: kapakUrl, odak: [m[0], m[1]], yakinlik: m[2])
            : CalisBirimGorseli(tur: .mercek, url: kapakUrl, odak: [50, 40], yakinlik: 1.6)
        // Öğren: dönemin sanatçısının portresi (`face`); portresi yoksa ilk dersin eseri
        let portre = p.ogrenSanatcisi?.sid.flatMap { DersPortreleri.shared.adres($0) }
            ?? p.ogren.first?.eserler.first.flatMap { PaketEseri.adres($0.eser, katalog: katalog) }
        let portreOdak: [Double] = p.sira == 0 ? [10, 50] : (p.gorunus.duzen == "wave" ? [50, 27] : [50, 50])
        let birimler: [CalisBirimleri.Birim] = [
            .init(adim: .gor, baslik: "Gör", alt: p.gorOzeti, gorsel: gor, bitti: biten.contains(.gor)),
            .init(adim: .ogren, baslik: "Öğren", alt: p.ogrenOzeti,
                  gorsel: CalisBirimGorseli(tur: .portre, url: portre, odak: portreOdak), bitti: biten.contains(.ogren)),
            .init(adim: .ayirt, baslik: "Atölye", alt: p.atolye.ad,
                  gorsel: CalisBirimGorseli(tur: .atolye, url: PaketEseri.adres(p.atolye.eser, katalog: katalog)),
                  bitti: biten.contains(.ayirt)),
        ]
        // Harita satırı: kilitliyse dönemin ne zaman açılacağı, ders bitince harita sınavının daveti
        let haritaYazisi: String
        if !d.acik {
            haritaYazisi = CalisOturumu.kilitliAltYazisi(d.durum, islenen: il.islenenKume)
        } else if b.durum.bitti {
            let h = CalisDersKurallari.haritaBilgisi(b, katalog: katalog, ilerleme: il,
                                                     kaynak: model.dersKaynagi, yuruyus: model.yuruyus)
            haritaYazisi = CalisDersKurallari.davet(b, harita: h).duz
        } else {
            haritaYazisi = "Dersin sonunda harita sınavı"
        }
        let n = liste.count
        // `.cards img`: komşu dönemlerin kapakları
        let kartlar: [URL?] = n == 0 ? [] : (0..<3).compactMap { j in liste[((i + 2 - j) % n + n) % n].kapak }
            .map { model.gorsel($0, 160) }
        let alt = karisik.toplam > 0
            ? "\(karisik.toplam) kart　·　\(karisik.yaklasikDakika) dk"
            : CalisKurallari.turAltYazisi(karisik)
        let icEn = min(en, 640) * 0.9
        return VStack(spacing: 0) {
            CalisBirimleri(donem: p, birimler: birimler, renk: renk, en: icEn, ekranBoyu: ekranBoyu, acik: d.acik,
                           hareketAz: hareketAz) { a in
                Titresim.secim()
                adimaGit(d.akim, a)
            }
            .id(d.akim)

            CalisKilitSatiri(yazi: haritaYazisi, acik: d.acik && b.durum.bitti, renk: renk) {
                if !d.acik {
                    adreseGit("#/ilerleme")
                } else if b.durum.bitti {
                    adreseGit("#/harita")
                }
            }
            .accessibilityHint(!d.acik ? "Konuları açar" : (b.durum.bitti ? "Harita sınavını açar" : ""))

            CalisTekrarKarti(kartlar: kartlar, alt: alt, renk: renk) {
                turBaslat(.sanatci(.karisik), nil)
            }
            .kaydirmaCapasi("tekrar", pay: payi)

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
        .frame(width: icEn)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity, minHeight: ekranBoyu * 0.56, alignment: .top)
        .background(alignment: .top) {
            GeometryReader { g in
                ZStack(alignment: .top) {
                    // `.body{background:linear-gradient(120deg, trim %13, transparent 49%, #08051911), var(--bg)}`
                    ZStack {
                        renk.zemin
                        LinearGradient(stops: [.init(color: renk.cizgi.opacity(0.13), location: 0),
                                               .init(color: .clear, location: 0.49),
                                               .init(color: Color(red: 8 / 255, green: 5 / 255, blue: 25 / 255).opacity(0.07), location: 1)],
                                       startPoint: UnitPoint(x: 0.07, y: 0.25), endPoint: UnitPoint(x: 0.93, y: 0.75))
                    }
                    .frame(width: g.size.width, height: g.size.height)
                    // `#rays{inset:-26px 0 0}`: kenar kapağın altına taşar
                    CalisSusu(sira: p.sira, renk: renk, hareketAz: hareketAz)
                        .id(d.akim)
                        .frame(width: g.size.width, height: g.size.height + 26, alignment: .top)
                        .clipped()
                        .offset(y: -26)
                }
            }
            .allowsHitTesting(false)
        }
        .task { await DersPortreleri.shared.yukle() }
    }

    /// Pakette olmayan dönemin içeriği (Z6): kemer, mühür, süs, adımlar (Ayırt et dahil), ipucu, düğme, ikili
    private func eskiGovde(
        _ d: DonemDersi, i: Int, liste: [DonemDersi], karisik: TurOzeti,
        katalog: SiteKatalogu, il: Ilerleme, yan: CGFloat, ekranBoyu: CGFloat, payi: CGFloat, bosAcik: Bool
    ) -> some View {
        let r = tema.renkler
        let renk = DonemRengi(tasarim: d.tasarim, koyu: r.koyu)
        return VStack(spacing: 0) {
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
        let sirali = durumlar.filter {
            calistaVar($0.ad) && CalisDersKurallari.dersBul(kaynak: model.dersKaynagi, akim: $0.ad) != nil
        }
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
