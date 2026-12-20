// Kaynak: sanat-atlasi js/ekranlar/{gozat,akim,arama,koleksiyon,basyapit,zaman}.js @ a866b86
import NoraCekirdek
import SwiftUI

/// Galeri yerli sekmedir: G1 + G2 + G2b + G3. DEBUG `-yalnizSite` ile site (CI karşılaştırması).
enum GaleriGecisi {
    static var sekmeler: Set<Sekme> {
        #if DEBUG
        if CommandLine.arguments.contains("-yalnizSite") { return [] }
        #endif
        return [.galeri]
    }
}

enum GaleriYolu: Hashable {
    case akim(String), sanatci(String), eserler(String), konular(String), konu(String), ara, koleksiyon
    /// `#/basyapitlar`, `#/basyapit/<anahtar>` ve `#/basyapit/<anahtar>/ders` (ayrıntılı anlatım açık)
    case basyapitlar, okuma(String), okumaDers(String)
    /// `#/zaman` (G5): Galeri'nin dördüncü sekmesi
    case zaman
    case akimKarsilastir(String, String), sanatciKarsilastir(String, String)
    /// Z22a: sanatçının kitaplığı. `#/sanatci/<id>/kitap/<kitap>[/<eser anahtarı>]` ve
    /// `#/sanatci/<id>/baglantilar[/karsilastirma]` ("Eserleri bul"; karşılaştırmaya kayarak)
    case kitap(String, String, String), kitaplik(String, Bool)
    init?(adres: String) {
        let p = adres.drop(while: { $0 == "#" || $0 == "/" }).split(separator: "/").map { String($0).removingPercentEncoding ?? String($0) }
        let id = p.dropFirst().first ?? ""
        switch p.first {
        case "akim-karsilastir" where p.count == 3: self = .akimKarsilastir(id, p[2])
        case "karsilastir" where p.count == 3: self = .sanatciKarsilastir(id, p[2])
        case "akim": self = .akim(id)
        case "sanatci" where p.count >= 4 && p[2] == "kitap": self = .kitap(id, p[3], p.count > 4 ? p[4...].joined(separator: "/") : "")
        case "sanatci" where p.count >= 3 && p[2] == "baglantilar": self = .kitaplik(id, p.count > 3 && p[3] == "karsilastirma")
        case "sanatci": self = p.last == "eserler" ? .eserler(id) : .sanatci(id)
        case "ara": self = .ara
        case "koleksiyon": self = .koleksiyon
        case "konu": self = .konu(id)
        case "konular": self = .konular(id)
        case "basyapitlar": self = .basyapitlar
        case "zaman": self = .zaman
        case "basyapit" where p.count == 3 && p[2] == "ders": self = .okumaDers(id)
        case "basyapit": self = .okuma(id)
        default: return nil
        }
    }
}

private struct AcilanEserler: Identifiable {
    let id = UUID()
    let eserler: [Eser]
    let sira: Int
    var kirpim: TanimaKirpimi?
    var aciklama = ""
    /// Rehberli incelemeyle aç (G3: "Yakından bak"), istenirse bir ayrıntı noktasında
    var incele = false
    var nokta: Int?
    /// Z21b: Görüntüleyici'ye eklenecek inceleme kaydı (dönem sayfasının "Ayrıntıyı büyüt"ü)
    var kayit: AyrintiKaydi?
    /// Z22a: künyeye eklenecek satırlar (eser anahtarı → "Cehennem · Kanto 5 · 6 / 8") ve kapanınca son sıra
    var kunyeEkleri: [String: String] = [:]
    var kapaninca: ((Int) -> Void)?
}

struct GaleriSekmesi: View {
    @Environment(TemaDeposu.self) private var tema
    @Environment(KabukDurumu.self) private var durum
    @State private var galeri: GaleriKatalogu?
    @State private var ilerleme: Ilerleme?
    @State private var dizin: [GaleriKaydi] = []
    @State private var yol: [GaleriYolu] = []
    @State private var acilan: AcilanEserler?
    @State private var sayfa = 0
    @State private var sorgu = ""
    @State private var hata: String?
    @State private var deneme = 0
    @State private var dizinAcik = false
    @State private var yenilemeHatasi = false
    @State private var basyapitBaglami: BasyapitBaglami?
    @State private var bsyDonem = ""
    /// Z3j: bölümler (Akımlar, Başyapıtlar, Konular, Zaman) arası geçiş kaymasız; içerik yükselerek belirir
    @State private var bolumGirisi = 0
    /// Z7a: seçili bölüm. Dört bölümün kökü yığının altında yan yana yaşar (kaydırma yeri korunur); yığın (`yol`) yalnız
    /// ayrıntı sayfalarıdır. Bölümden çıkarken yığın saklanır, dönünce geri gelir (`GaleriBolumHafizasi`).
    @State private var bolum: GaleriBolumu = .akimlar
    @State private var gorulen: Set<GaleriBolumu> = [.akimlar]
    @State private var hafiza = GaleriBolumHafizasi<GaleriYolu>()
    @State private var menuAcik = false
    /// Z19: görsel denetimi (menüden; menü kapanınca açılır)
    @State private var denetimBekliyor = false
    @State private var denetimAcik = false
    @State private var konularGrup = ""
    /// Zaman'ın seçili yılı (bölümler arasında korunur)
    @State private var zamanYili: Int?
    /// Z3j: arama, dokunulan haptan büyüyerek açılır (iOS 18)
    @Namespace private var aramaAlani
    @State private var aramaKaynagi: String?
    /// Z23: başka sekmeden açılan sayfanın dönüş sekmesi ve yığın derinliği
    @State private var donus: (sekme: Sekme, derinlik: Int)?
    private static let depo = SiteVerisi()
    @State private var dersler = DersDeposu(depo: GaleriSekmesi.depo)

    var body: some View {
        NavigationStack(path: $yol) {
            Group {
                if let g = galeri, let il = ilerleme {
                    bolumler(g, il)
                } else if let hata {
                    VStack(spacing: 16) {
                        Text(hata).font(Yazi.sans(15)).foregroundStyle(Color(tema.renkler.murekkep2))
                        Button("Yeniden dene") { deneme += 1 }.buttonStyle(HapDugme())
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(tema.renkler.zemin).ignoresSafeArea())
                } else {
                    ProgressView("Galeri hazırlanıyor…")
                        .font(Yazi.sans(15)).foregroundStyle(Color(tema.renkler.murekkep2))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color(tema.renkler.zemin).ignoresSafeArea())
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: GaleriYolu.self) { hedef in
                Group {
                    if let g = galeri, let il = ilerleme { hedefSayfa(hedef, g, il) }
                }
                .toolbar(.hidden, for: .navigationBar)
                .modifier(BuyuyerekAcilanHedef(id: hedef == .ara ? aramaKaynagi : nil, alan: aramaAlani))
            }
        }
        // Z11c: sayfaların dibi hızlı ayar dilinin (dişli) de üstünde biter (kabuğun payı yalnız sekme çubuğu kadar)
        .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: SayfaSigdirma.dilPayi) }
        .girisHareketi(bolumGirisi)
        .task(id: deneme) {
            do {
                hata = nil
                async let kayit = IlerlemeKoprusu.shared.oku()
                async let ek = Self.depo.veriler(GaleriKatalogu.dosyalar + GaleriKatalogu.ekDosyalar)
                let k = try await Self.depo.katalog()
                let dosyalar = await ek
                guard GaleriKatalogu.dosyalar.allSatisfy({ dosyalar[$0] != nil }) else { throw SiteVerisi.Hata.yok("Galeri") }
                let il = try await kayit
                let (g, d) = try await Task.detached {
                    let g = try GaleriKatalogu(katalog: k, dosyalar: dosyalar)
                    return (g, g.dizin(il))
                }.value
                guard !Task.isCancelled else { return }
                galeri = g
                dizin = d
                ilerleme = il
                if zamanYili == nil { zamanYili = ZamanKadrani.baslangic(k.sanatcilar, islenen: il.islenenKume) }
                adresiAc()
                #if DEBUG
                let ilk = GaleriKarsilastirma.yerliHazirla()
                if let y = ilk.yol { yoluAc(y) }
                if ilk.dizinAcik { dizinAcik = true }
                if let d = ilk.donem { bsyDonem = d }
                #endif
                // Başyapıtlar: hikâyesi ve rehberli incelemesi olan eserler (rozetler, öne çıkanlar, kırpımlar)
                let gb = await GoruntuleyiciBaglami.yukle(siteVerisi: Self.depo)
                if !Task.isCancelled { basyapitBaglami = BasyapitBaglami(hikayeler: gb.hikayeler, ayrintilar: gb.ayrintilar) }
            } catch { if !Task.isCancelled { hata = "Galeri yüklenemedi." } }
        }
        .task(id: durum.secili) {
            guard durum.secili == .galeri, let g = galeri else { return }
            do {
                let il = try await IlerlemeKoprusu.shared.oku()
                let yeni = await Task.detached { g.dizin(il) }.value
                guard !Task.isCancelled else { return }
                ilerleme = il
                dizin = yeni
            } catch { if !Task.isCancelled { yenilemeHatasi = true } }
        }
        // Z7a: Galeri seçiliyken sekmeye yeniden dokunmak bölüm menüsünü açar (01-Menu/Claude.txt)
        .onChange(of: durum.yenidenDokunma[.galeri]) { _, _ in
            dizinAcik = false
            menuyuAc()
        }
        .onChange(of: durum.yerliAdres[.galeri]) { _, _ in adresiAc() }
        .onChange(of: yol.count) { _, _ in donusDenetle() }
        .onChange(of: durum.secili) { _, _ in donusDenetle() }
        .fullScreenCover(item: $acilan, onDismiss: {
            Task {
                do { ilerleme = try await IlerlemeKoprusu.shared.oku() }
                catch { yenilemeHatasi = true }
            }
        }) { secim in
            GaleriGoruntuleyicisi(secim: secim, depo: Self.depo) { id in
                acilan = nil
                yol.append(.konu(id))
            }
        }
        .alert("Koleksiyon güncellenemedi.", isPresented: $yenilemeHatasi) {
            Button("Yeniden dene") { deneme += 1 }
            Button("Kapat", role: .cancel) {}
        }
    }

    private func adresiAc() {
        guard galeri != nil, let a = durum.yerliAdres[.galeri] else { return }
        yoluAc(GaleriYolu(adres: a).map { [$0] } ?? [])
        // Z23: Bugün'den açılan sayfa: geri çıkınca Bugün'e dönülür (Emre: "geri dönünce galeriye dönüyor")
        donus = durum.donusSekmesi.map { ($0, yol.count) }
        durum.donusSekmesi = nil
        durum.adresIslendi(.galeri)
    }

    /// Z23: yığın açıldığı derinliğin altına inince (geri düğmesi ya da kenardan kaydırma) açan sekmeye dönülür
    private func donusDenetle() {
        guard let d = donus else { return }
        if durum.secili != .galeri { donus = nil; return }
        guard yol.count < d.derinlik else { return }
        donus = nil
        durum.sec(d.sekme)
    }

    /// Adresle açılış: bölüm kökü o bölüme geçer; ayrıntı sayfası bulunulan bölümün yığınına tek sayfa olur; boşsa Akımlar.
    private func yoluAc(_ l: [GaleriYolu]) {
        guard let ilk = l.first else {
            bolumeGec(.akimlar)
            yol = []
            return
        }
        if let b = Self.kok(ilk) {
            bolumeGec(b)
            if case .konular(let t) = ilk { konularGrup = t }
            yol = []
        } else {
            yol = l
        }
    }

    /// Bölüm köklerinin adresleri (`#/basyapitlar`, `#/konular/<tür>`, `#/zaman`)
    private static func kok(_ h: GaleriYolu) -> GaleriBolumu? {
        switch h {
        case .basyapitlar: return .basyapitlar
        case .konular: return .konular
        case .zaman: return .zaman
        default: return nil
        }
    }

    /// Sayfa içi bağlantı: bölüm kökü o bölümün başına geçer (ör. konu sayfasındaki tür etiketi), öbürleri yığına eklenir
    private func git(_ h: GaleriYolu) {
        guard let b = Self.kok(h) else { yol.append(h); return }
        if case .konular(let t) = h { konularGrup = t }
        bolumeGec(b)
        var t = Transaction()
        t.disablesAnimations = true
        withTransaction(t) { yol = [] }
    }

    /// Z7a: bölüm değişimi kaymasız (Z3j); yeni bölüm yerinde yükselerek belirir, son konumu geri gelir
    private func bolumeGec(_ b: GaleriBolumu) {
        guard b != bolum else { return }
        var t = Transaction()
        t.disablesAnimations = true
        withTransaction(t) {
            yol = hafiza.gec(bolum, yol: yol, hedef: b)
            gorulen.insert(b)
            bolum = b
        }
        bolumGirisi += 1
    }

    private func menuyuAc() {
        guard galeri != nil, !menuAcik else { return }
        var t = Transaction()
        t.disablesAnimations = true
        withTransaction(t) { menuAcik = true }
    }

    /// Menüde dokunulan satır (nil: dışarı ya da ×)
    private func menuSecimi(_ b: GaleriBolumu?) {
        var t = Transaction()
        t.disablesAnimations = true
        withTransaction(t) { menuAcik = false }
        switch GaleriMenuSecimi.karar(secili: bolum, dokunulan: b, derinlik: yol.count) {
        case .kapat: break
        case .basaDon: withTransaction(t) { yol = [] }
        case .gec(let h): bolumeGec(h)
        }
    }

    /// Menü satırları: kapaklar ve sayılar gerçek veriden. Akımlar şu anki salonun kapağı, Başyapıtlar açık sanatçının ilk
    /// yakın okuması, Konular ilk konunun kapağı, Zaman seçili yılda yaşayan ilk açık sanatçının en bilinen eseri.
    private func menuSatirlari(_ g: GaleriKatalogu, _ il: Ilerleme) -> [GaleriMenuSatiri] {
        let r = GaleriResim(galeri: g, il: il)
        let k = g.katalog
        let islenen = il.islenenKume
        let salonlar = Kilit.akimDurumlari(k.akimlar, k.sanatcilar, islenen: islenen)
        let akimEseri = salonlar.indices.contains(sayfa) ? g.carkKapagi(salonlar[sayfa].ad, il) : nil
        let acikMi: (String) -> Bool = { id in k.harita[id]?.konu.map(islenen.contains) ?? false }
        let bsy = g.basyapitlar.first { acikMi($0.sanatci) } ?? g.basyapitlar.first
        let bsyEseri = bsy.flatMap { BasyapitKurallari.eser(g.eserler[$0.sanatci] ?? [], $0) }
        let konuEseri = g.konular.first.flatMap { g.konuKapagi(g.konuEserleri($0)) }
        let yil = zamanYili ?? ZamanKadrani.baslangic(k.sanatcilar, islenen: islenen)
        let yasayan = ZamanKadrani.yasayanlar(k.sanatcilar, yil: yil).first { acikMi($0.sanatci.id) }
        func satir(_ b: GaleriBolumu, _ e: Eser?) -> GaleriMenuSatiri {
            GaleriMenuSatiri(bolum: b, not: b.not(eserSayisi: g.basyapitlar.count),
                             kapak: e.flatMap { r.url($0, 200) }, yedek: e.flatMap { r.yedek($0) })
        }
        return [satir(.akimlar, akimEseri), satir(.basyapitlar, bsyEseri), satir(.konular, konuEseri),
                GaleriMenuSatiri(bolum: .zaman, not: GaleriBolumu.zaman.not(eserSayisi: 0),
                                 kapak: yasayan.flatMap { k.kucukGorselAdresi($0.sanatci.id, genislik: 200, kotuler: il.kotuGorseller) })]
    }

    /// Z19: menüdeki "Görsel denetimi" satırının notu (işaretli görsel sayısı)
    private var denetimNotu: String {
        let n = GorselIsaretDeposu.shared.isaretler.kayitlar.count
        return n == 0 ? "" : "\(n) işaretli"
    }

    /// Dört bölümün kökü üst üste; yalnız seçili olan görünür ve dokunulur. Bir kez açılan bölüm yaşamaya devam eder.
    private func bolumler(_ g: GaleriKatalogu, _ il: Ilerleme) -> some View {
        ZStack {
            ForEach(GaleriBolumu.allCases, id: \.self) { b in
                if gorulen.contains(b) {
                    bolumKoku(b, g, il)
                        .opacity(bolum == b ? 1 : 0)
                        .allowsHitTesting(bolum == b)
                        .accessibilityHidden(bolum != b)
                        .zIndex(bolum == b ? 1 : 0)
                }
            }
        }
        .fullScreenCover(isPresented: $menuAcik, onDismiss: {
            guard denetimBekliyor else { return }
            denetimBekliyor = false
            denetimAcik = true
        }) {
            GaleriMenusu(secili: bolum, satirlar: menuSatirlari(g, il), sec: { menuSecimi($0) },
                         denetim: { denetimBekliyor = true }, denetimNotu: denetimNotu)
                .environment(tema)
                .presentationBackground(.clear)
        }
        .background {
            Color.clear.fullScreenCover(isPresented: $denetimAcik) {
                GorselDenetimEkrani(galeri: g, il: il).environment(tema)
            }
        }
    }

    @ViewBuilder private func bolumKoku(_ b: GaleriBolumu, _ g: GaleriKatalogu, _ il: Ilerleme) -> some View {
        switch b {
        case .akimlar:
            anaSayfa(g, il)
        case .basyapitlar:
            // Z14a: Başyapıtlar sergisi (Basyapitlar-Claude.zip); başlık "Başyapıtlar ⌄" bölüm menüsünü açar
            BasyapitSergiGorunumu(galeri: g, il: il, baglam: basyapitBaglami ?? BasyapitBaglami(), eylem: eylem,
                                  menu: { menuyuAc() })
        case .konular:
            // Z7e: konuların albümü (Claude-Galeri 04-Konular); arama düğmesi albümün kendi aramasını açar
            KonuAlbumuGorunumu(galeri: g, il: il, grup: konularGrup, eylem: eylem,
                               ust: { a in ust(.konular, g, il, ara: a) })
                .id(konularGrup)
        case .zaman:
            ZamanEkrani(katalog: g.katalog, ilerleme: il, ust: ust(.zaman, g, il),
                        yil: Binding(get: { zamanYili ?? ZamanKadrani.baslangic(g.katalog.sanatcilar, islenen: il.islenenKume) },
                                     set: { zamanYili = $0 })) { id in eylem.git(.sanatci(id)) }
        }
    }

    private var eylem: GaleriEylemleri {
        GaleriEylemleri(
            git: { git($0) },
            geri: { if !yol.isEmpty { yol.removeLast() } },
            ac: { l, i in
                guard !l.isEmpty else { return }
                // Animasyonlar (Atlas-Galeri 4): küçük görselden açılırken tam ekranın kendi kayması yerine tablo
                // görselin yerinden büyür (görüntüleyici oynatır)
                var t = Transaction()
                t.disablesAnimations = GoruntuleyiciKaynagi.taze
                withTransaction(t) { acilan = AcilanEserler(eserler: l, sira: min(i, l.count - 1)) }
            },
            pekistir: { ad in
                durum.sec(.calis)
                Gezgin.shared.git("#/pekistir/donem/" + SiteYazisi.uriBileseni(ad))
            },
            goruntule: { e, incele, nokta in acilan = AcilanEserler(eserler: [e], sira: 0, incele: incele, nokta: nokta) },
            yerineGec: { h in
                if yol.isEmpty { yol.append(h) } else { yol[yol.count - 1] = h }
            },
            akimlar: {
                bolumeGec(.akimlar)
                yol = []
            },
            ayrintida: { e, k, n in acilan = AcilanEserler(eserler: [e], sira: 0, incele: true, nokta: n, kayit: k) },
            acBaglamli: { l, i, ek, son in
                guard !l.isEmpty else { return }
                acilan = AcilanEserler(eserler: l, sira: min(i, l.count - 1), kunyeEkleri: ek, kapaninca: son)
            })
    }

    /// Z7a: bölümün başlığı (dokununca menü), Akımlar'da Dizin, arama ve Koleksiyonum
    /// Z7c: `ara` verilirse arama düğmesi bölümün kendi aramasını açar (Başyapıtlar); `ekGorunum` bölümün düğmesi
    private func ust(_ etkin: GaleriBolumu, _ g: GaleriKatalogu, _ il: Ilerleme, ara: (() -> Void)? = nil,
                     ekGorunum: AnyView? = nil) -> GaleriUst {
        let kaynak = "ara-\(etkin.rawValue)"
        return GaleriUst(etkin: etkin, koleksiyonDolu: !g.koleksiyon(il).isEmpty,
                         ara: ara ?? { aramaKaynagi = kaynak; yol.append(.ara) }, koleksiyon: { yol.append(.koleksiyon) },
                         aramaKaynagi: kaynak, aramaAlani: aramaAlani, menu: { menuyuAc() },
                         ek: etkin == .akimlar ? GaleriUst.Ek(simge: "list.bullet", yazi: "Dizin", etiket: "Akım dizini", eylem: { dizinAcik = true }) : nil,
                         ekGorunum: ekGorunum, aramaEtiketi: ara == nil ? "Sanatçı, eser, konu ara" : (etkin == .konular ? "Konu ara" : "Eser veya sanatçı ara"),
                         cizgi: etkin == .akimlar || etkin == .zaman)
    }

    /// Galeri'nin ana ekranı (`gozAt`): Z7d'den beri akımların kitabı (Claude-Galeri 02-Akimlar). Başlık kitabın içinde
    /// durur (kâğıdın rengini alır); "Dizin" `dizinAcik`'ı açar.
    private func anaSayfa(_ g: GaleriKatalogu, _ il: Ilerleme) -> some View {
        let salonlar = Kilit.akimDurumlari(g.katalog.akimlar, g.katalog.sanatcilar, islenen: il.islenenKume)
        let resim = GaleriResim(galeri: g, il: il)
        return AkimKitabiGorunumu(salonlar: salonlar, galeri: g, il: il, sira: $sayfa, dizinAcik: $dizinAcik,
                                  ust: ust(.akimlar, g, il),
                                  kapak: { ad in
                                      guard let e = g.carkKapagi(ad, il) else { return (nil, nil) }
                                      return (resim.url(e, 800), resim.yedek(e))
                                  },
                                  pul: { ad in g.carkKapagi(ad, il).flatMap { resim.url($0, 400) } },
                                  gir: { yol.append(.akim($0)) })
    }

    /// Z3m: sanatçının ilk eseri (`sanatciEserleri(s)[0]`; sanatçı, tüm eserler ve karşılaştırma sayfasının rengi)
    private func ilkEser(_ id: String, _ g: GaleriKatalogu) -> Eser? { g.eserler[id]?.first }

    @ViewBuilder private func hedefSayfa(_ hedef: GaleriYolu, _ g: GaleriKatalogu, _ il: Ilerleme) -> some View {
        let e = eylem
        let r = GaleriResim(galeri: g, il: il)
        switch hedef {
        case .akim(let ad):
            // Z21: AtlasDonemler'deki 24 dönemin iç sayfası (Uluslararası Gotik → Gotik); öbür akımlar eski sayfada
            // Paketten sonra kataloğa eklenen sanatçılar (Doré) listenin sonunda
            if let d = DonemSayfalari.paket, let s = d.sayfa(ad)?.katalogla(g.katalog.sanatcilar) {
                DonemSayfasiGorunumu(sayfa: s, sayfalar: d, galeri: g, il: il, eylem: e)
                    .id(s.akim)
            } else {
                AkimSalonu(ad: ad, galeri: g, il: il, eylem: e)
            }
        case .sanatci(let id):
            if let s = g.katalog.harita[id] {
                // Z3m: `ekranRengi(ilk eser, akimRenk(s.akim))` (gozat.js sanatciSayfasi)
                SanatciSayfasi(s: s, galeri: g, il: il, eylem: e) { k, l in AnyView(kirpim(k, l, g, il)) }
                    .ekranRengi(url: ilkEser(s.id, g).flatMap { r.url($0, 400) }, yedek: r.akimRengi(s.akim))
            }
        case .eserler(let id):
            if let s = g.katalog.harita[id] {
                // Z3m: gozat.js tumEserler: sanatçının ilk eseri
                TumEserler(s: s, galeri: g, il: il, eylem: e)
                    .ekranRengi(url: ilkEser(s.id, g).flatMap { r.url($0, 400) }, yedek: r.akimRengi(s.akim))
            }
        case .koleksiyon:
            KoleksiyonSayfasi(galeri: g, il: il, eylem: e)
        case .kitap(let sid, let id, let eser):
            if let k = g.kitaplikBul(sid), let kitap = k.kitap(id) {
                KitapSayfasi(kitaplik: k, kitap: kitap, baslangic: eser, sanatciAdi: g.katalog.harita[sid]?.ad ?? "Gustave Doré",
                             galeri: g, il: il, eylem: e)
                    .id("\(sid)|\(id)|\(eser)")
            }
        case .kitaplik(let sid, let kay):
            if let k = g.kitaplikBul(sid) {
                KitaplikBaglantilari(kitaplik: k, sanatciAdi: g.katalog.harita[sid]?.ad ?? "Gustave Doré",
                                     karsilastirmayaKay: kay, galeri: g, il: il, eylem: e)
            }
        case .konular, .zaman, .basyapitlar:
            // Z7a: bölüm kökleri yığına girmez (`git`, `yoluAc`); buraya düşen olursa bölüme geçilir
            Color(tema.renkler.zemin).ignoresSafeArea()
                .onAppear { git(hedef) }
        case .konu(let id):
            if let k = g.konular.first(where: { $0.id == id }) {
                // Z3m: gozat.js konuSayfasi: `ekranRengi(kapakSec(eserler), '#8A827A')`
                KonuSayfasi(konu: k, galeri: g, il: il, eylem: e) { x, l, metin in AnyView(kirpim(x, l, g, il, aciklama: metin)) }
                    .ekranRengi(url: g.konuKapagi(g.konuEserleri(k)).flatMap { r.url($0, 400) }, yedek: "#8A827A")
            }
        case .akimKarsilastir(let a, let b):
            AkimKarsilastir(a: a, b: b, galeri: g, il: il, eylem: e)
        case .sanatciKarsilastir(let a, let b):
            // Z3m: gozat.js karsilastirSayfasi: birinci sanatçının ilk eseri
            SanatciKarsilastir(a: a, b: b, galeri: g, il: il, eylem: e)
                .ekranRengi(url: ilkEser(a, g).flatMap { r.url($0, 400) },
                            yedek: g.katalog.harita[a].map { r.akimRengi($0.akim) })
        case .ara:
            AramaSayfasi(galeri: g, il: il, dizin: dizin, sorgu: $sorgu, eylem: e)
        case .okuma(let id), .okumaDers(let id):
            if let b = BasyapitKurallari.bul(g.basyapitlar, id) {
                // Z3m: basyapit.js basyapitSayfasi: `ekranRengi(eser, akimRenk(s.akim))`
                let renkUrl = BasyapitKurallari.eser(g.eserler[b.sanatci] ?? [], b).flatMap { r.url($0, 400) }
                let renkYedek = g.katalog.harita[b.sanatci].map { r.akimRengi($0.akim) }
                if case .okumaDers = hedef {
                    YakinOkuma(b: b, galeri: g, il: il, baglam: basyapitBaglami, dersler: dersler, derinAcik: true, eylem: e).id(id)
                        .ekranRengi(url: renkUrl, yedek: renkYedek)
                } else {
                    YakinOkuma(b: b, galeri: g, il: il, baglam: basyapitBaglami, dersler: dersler, eylem: e).id(id)
                        .ekranRengi(url: renkUrl, yedek: renkYedek)
                }
            } else {
                // `hataGoster`: "Bu eser için yakın okuma bulunamadı."
                VStack(spacing: 16) {
                    SanatciUst(etiket: "Başyapıtlar", geri: e.geri)
                    Text("Bu eser için yakın okuma bulunamadı.").font(Yazi.sans(15)).foregroundStyle(Color(tema.renkler.murekkep2))
                    Spacer()
                }
                .padding(.horizontal, BenOlcu.yan).padding(.top, 12)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background(SayfaZemini(donem: nil, ustHale: true))
            }
        }
    }

    /// İş 193: tanıma maddesinin yanında eserden kırpım; dokununca görüntüleyici incelemede açılır
    @ViewBuilder private func kirpim(_ k: TanimaKirpimi, _ liste: [Eser], _ g: GaleriKatalogu, _ il: Ilerleme,
                                     aciklama: String = "") -> some View {
        if let e = k.eser(liste, katalog: g.katalog, il: il),
           let secili = GorselAdresleri.secilen(e, kotuler: il.kotuGorseller) ?? e.gorseller.first {
            let oran = g.katalog.gorsel.oran(secili) ?? 1
            let r = GaleriResim(galeri: g, il: il)
            Button { acilan = AcilanEserler(eserler: [e], sira: 0, kirpim: k, aciklama: aciklama) } label: {
                VStack(alignment: .leading, spacing: 8) {
                    GeometryReader { geo in
                        let w = geo.size.width / k.w
                        let h = w / oran
                        r.gorsel(e, 800, kip: .fit).frame(width: w, height: h)
                            .offset(x: -w * k.x, y: -h * k.y)
                    }
                    .aspectRatio(oran * k.w / k.h, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    if aciklama.isEmpty {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(k.ad).font(Yazi.sans(15, agirlik: 600, stil: .subheadline))
                                .foregroundStyle(Color(tema.renkler.murekkep))
                            Text(e.gorunenAd).font(Yazi.okuma(13, italik: true, stil: .footnote))
                                .foregroundStyle(Color(tema.renkler.murekkep2))
                        }
                        .multilineTextAlignment(.leading)
                    }
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(k.ad)
        }
    }
}

private struct GaleriGoruntuleyicisi: View {
    let secim: AcilanEserler
    let depo: SiteVerisi
    let konuSecildi: (String) -> Void
    @Environment(\.dismiss) private var kapat
    @State private var baglam: GoruntuleyiciBaglami?

    var body: some View {
        Group {
            if secim.kirpim == nil && secim.kayit == nil {
                Goruntuleyici(eserler: secim.eserler, baslangic: secim.sira, incelemeyeBasla: secim.incele,
                              incelemeNokta: secim.nokta, konuSecildi: konuSecildi, kapaninca: secim.kapaninca,
                              kunyeEkleri: secim.kunyeEkleri)
            } else if let baglam {
                Goruntuleyici(eserler: secim.eserler, baslangic: secim.sira, incelemeyeBasla: true,
                              incelemeNokta: secim.nokta, baglam: baglam, konuSecildi: konuSecildi)
            } else {
                VStack { ProgressView("Eser açılıyor…"); Button("Kapat") { kapat() } }
            }
        }.task {
            guard secim.kirpim != nil || secim.kayit != nil else { return }
            var yeni = await GoruntuleyiciBaglami.yukle(siteVerisi: depo)
            if let kirpim = secim.kirpim, let eser = secim.eserler.first {
                let kayit = kirpim.inceleme(yeni.ayrinti(eser), aciklama: secim.aciklama)
                yeni.ayrintilar.insert(kayit, at: 0)
            } else if let kayit = secim.kayit {
                // Z21b: dönem sayfasının noktaları sitedeki kaydın önüne geçer (aynı anahtar: ilk bulunan)
                yeni.ayrintilar.insert(kayit, at: 0)
            }
            if !Task.isCancelled { baglam = yeni }
        }
    }
}

#if DEBUG
/// CI karşılaştırması (G2b): yerli Galeri ekranı ile sitenin aynı sayfası (`-yalnizSite`) aynı bölümde yan yana.
/// `-galeriKaydir dizin|eserler|pekistir`: yerli ekran ve site o bölüme kayar. Yerli ekran hazır olunca `tmp/galeri-hazir`.
enum GaleriKarsilastirma {
    /// Bölüm → sitedeki karşılığı (önce tıklanacak öğe, sonra başa getirilecek öğe)
    static let siteSecicileri: [String: (tikla: String?, kaydir: String)] = [
        "dizin": ("[data-dizin-ac][aria-expanded=\"false\"]", ".akim-dizin"),
        "eserler": (nil, ".akim-bolum:has(.akim-eserler)"),
        "pekistir": (nil, ".donem-cta"),
        // G3: Başyapıtlar ve yakın okuma (tıklanacaklar "||" ile sırayla)
        "serit": (nil, ".by-govde .by-bolum"),
        "donem": (".by-haplar [data-by-donem=\"ronesans\"]", ".by-bas-donem"),
        "okuma-ayrinti": (nil, ".bsy-akis .bsy-ayrinti, .bsy-akis .bsy-serit"),
        "okuma-derin": (nil, ".bsy-derin"),
        "okuma-son": (nil, "[data-bsy-kunye]"),
        "yanyana": ("[data-bsy-derin-ac]||.bsy-kiyas[data-bsy-kiyas]", ".bsy-yan"),
    ]

    static var bolum: String? { NoraSanatApp.arguman("-galeriKaydir") }

    static let hazir = FileManager.default.temporaryDirectory.appendingPathComponent("galeri-hazir")

    /// Veriler yüklenince: istenen sayfa, istenen bölüm için dizin; bölüm istenmediyse görseller için bekleyip hazır
    @MainActor
    static func yerliHazirla() -> (yol: [GaleriYolu]?, dizinAcik: Bool, donem: String?) {
        let yol = NoraSanatApp.arguman("-galeriSayfa").map { GaleriYolu(adres: $0).map { [$0] } ?? [] }
        if bolum == nil {
            Task {
                try? await Task.sleep(nanoseconds: 6_000_000_000)
                try? Data().write(to: hazir)
            }
        }
        return (yol, bolum == "dizin", bolum == "donem" ? "ronesans" : nil)
    }

    /// Yerli sayfa: bölüm bu sayfadaysa başına kayar, sonra hazır yazar
    @MainActor
    static func kaydir(_ kaydir: ScrollViewProxy, _ id: String) async {
        guard bolum == id else { return }
        try? await Task.sleep(nanoseconds: 3_000_000_000)
        kaydir.scrollTo(id, anchor: .top)
        try? await Task.sleep(nanoseconds: 3_000_000_000)
        try? Data().write(to: hazir)
    }

    /// Site (`-yalnizSite`): yüklenince bölüm görünene kadar dener
    @MainActor
    static func siteyiKaydir() {
        guard let b = bolum, let s = siteSecicileri[b] else { return }
        func metin(_ x: String) -> String {
            (try? JSONSerialization.data(withJSONObject: [x])).flatMap { String(data: $0, encoding: .utf8) }
                .map { String($0.dropFirst().dropLast()) } ?? "''"
        }
        let tikla = (s.tikla?.components(separatedBy: "||") ?? [])
            .map { "{ const t = document.querySelector(\(metin($0))); if (t) t.click(); } " }.joined()
        let js = "(() => { \(tikla)const e = document.querySelector(\(metin(s.kaydir))); "
            + "if (!e) return false; e.scrollIntoView({ block: 'start' }); return true; })()"
        Task {
            for _ in 0..<60 {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                guard Gezgin.shared.yuklendi, let w = Gezgin.shared.webView else { continue }
                if (try? await w.evaluateJavaScript(js)) as? Bool == true {
                    try? await Task.sleep(nanoseconds: 3_000_000_000)
                    _ = try? await w.evaluateJavaScript(js)
                    return
                }
            }
        }
    }
}
#endif
