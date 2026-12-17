// Z21: Galeri › Akımlar'da bir döneme dokununca açılan iç sayfa (24 dönem). Kaynak: Emre'nin AtlasDonemler paketi
// (Claude-24-08-09 › 01-Donemler, index.html: `page`, `wall`, `historyPart`, `essayHTML`, `compare`, `ground`).
// Veri `DonemSayfalari.paket` (NoraCekirdek, katalog anahtarlarıyla). D'de olmayan akımlar eski `AkimSalonu`'nda kalır.
// Z21a: kapak, sanatçılar, dönemin hikâyesi, eserin hikâyesi, iki eserde üslup, kaynaklar, akımları karşılaştır.
// Z21b: Yakından bak (`DonemYakindan`) ve İncele stüdyosu (`DonemIncelemeStudyosu`). Öne çıkan eserin etkileşimleri Z21c'de.
// Prototipin sol üstteki dönem seçicisi yalnız önizleme içindi; yerinde geri düğmesi var.
import SwiftUI
import NoraCekirdek

/// Sayfanın çözülmüş hâli: renkler, süsler, eserlerin katalogdaki karşılıkları ve sanatçı portreleri
struct DonemOrtami {
    let sayfa: DonemSayfasi
    let sekiller: DonemSayfalari.Sekiller
    let renk: DonemRenkleri
    let galeri: GaleriKatalogu
    let resim: GaleriResim
    /// Dönem eseri → katalog eseri (paketteki görsel başta)
    let eserler: [DonemEseri: Eser]
    /// Sanatçı → portre adresi ve portre yerine eser mi (`.piece`)
    let portreler: [String: (url: URL?, eser: Bool)]

    init(sayfa: DonemSayfasi, sekiller: DonemSayfalari.Sekiller, galeri: GaleriKatalogu, il: Ilerleme) {
        self.sayfa = sayfa
        self.sekiller = sekiller
        renk = DonemRenkleri(sayfa.renk)
        self.galeri = galeri
        let resim = GaleriResim(galeri: galeri, il: il)
        self.resim = resim
        let k = galeri.katalog
        var m: [DonemEseri: Eser] = [:]
        for d in sayfa.eserler + [sayfa.hikaye.eser, sayfa.yakindan.eser] where m[d] == nil {
            // Katalog dışı eser: görseli sitede yerel adıyla (sanat-atlasi #321), kataloğa eklenmez
            if let e = d.paketEseri { m[d] = e; continue }
            guard let sid = d.sanatci else { continue }
            if let e = d.katalogEseri(galeri.eserler[sid] ?? k.eserler(sid), adresler: k.gorsel) { m[d] = e }
        }
        eserler = m
        // `face(k)`: portre (sitenin künyesi), yoksa sanatçının bu sayfadaki eseri, yoksa katalogdaki ilk eseri
        var p: [String: (url: URL?, eser: Bool)] = [:]
        for s in sayfa.sanatcilar {
            if galeri.kunye?[s.id]?["portre"]?.doluMetin != nil {
                p[s.id] = (SiteVerisi.site.appendingPathComponent("gorseller/portre/\(s.id).jpg"), false)
            } else if let d = sayfa.eserler.first(where: { $0.sanatci == s.id }), let e = m[d] {
                p[s.id] = (resim.url(e, 400), true)
            } else if let e = (galeri.eserler[s.id] ?? k.eserler(s.id)).first {
                p[s.id] = (resim.url(e, 400), true)
            } else {
                p[s.id] = (nil, false)
            }
        }
        portreler = p
    }

    func eser(_ d: DonemEseri) -> Eser? { eserler[d] }
    func adres(_ d: DonemEseri, _ boy: Int = 800) -> URL? { eserler[d].flatMap { resim.url($0, boy) } }
    func yedek(_ d: DonemEseri) -> URL? { eserler[d].flatMap { resim.yedek($0) } }
    /// Z21b: yüzde koordinatlı kılavuz (iğneler, pencereler, çizgiler, mercek noktaları) bu esere uygulanır mı: seçilen
    /// görsel paketteki görselin kendisi ve en-boy oranı aynı (kullanıcı onu "kötü" işaretlediyse başka görsel seçilir)
    func kilavuzlu(_ d: DonemEseri) -> Bool {
        guard let e = eserler[d], let g = GorselAdresleri.secilen(e, kotuler: resim.il.kotuGorseller) else { return false }
        let k = galeri.katalog.gorsel
        return k.yerelAd(g) == d.gorsel && d.kilavuzUyar(k.oran(g))
    }

    /// Z21c (loss8): Giampietrino kopyası ve oranı; bugünkü duvar resmi (`works[1]`) ve kopya paketteki kırpımlarıyla
    /// aynı değilse karşılaştırma gösterilmez
    var kopyaKarsilastirmasi: (bugun: DonemEseri, kopya: Eser, oran: Double)? {
        let s = sayfa
        guard let k = s.kopya, let e = k.eser, s.eserler.count > 1, kilavuzlu(s.eserler[1]),
              let g = e.gorseller.first, let oran = galeri.katalog.gorsel.oran(g),
              k.oran > 0, abs(oran - k.oran) / k.oran <= 0.03 else { return nil }
        return (s.eserler[1], e, oran)
    }

    /// Sanatçı sayfası yalnız görünür (resim) sanatçılar için var
    func sanatciVar(_ id: String) -> Bool { galeri.katalog.harita[id] != nil }

    var murekkep: Color { Color(renk.murekkep) }
    var altin: Color { Color(renk.altin) }
    /// `--line`: altının yarısı
    var cizgi: Color { Color(renk.altin, 0.5) }
}

struct DonemSayfasiGorunumu: View {
    let sayfa: DonemSayfasi
    let sayfalar: DonemSayfalari
    let galeri: GaleriKatalogu
    let il: Ilerleme
    let eylem: GaleriEylemleri
    @State private var karsilastirilan: DonemSayfasi?
    @State private var okuma = DonemOkuma()
    /// İncele stüdyosu (kapak eserine ya da "İncele"ye dokununca)
    @State private var studyo = false
    @Environment(TemaDeposu.self) private var tema

    var body: some View {
        let o = DonemOrtami(sayfa: sayfa, sekiller: sayfalar.sekiller, galeri: galeri, il: il)
        GeometryReader { ekran in
            ScrollViewReader { kaydir in
                ScrollView {
                    VStack(spacing: 0) {
                        DonemKapagi(o: o, ust: ekran.safeAreaInsets.top, genislik: ekran.size.width, geri: eylem.geri,
                                    tamEkran: { goster(o, o.sayfa.kapakEseri) }, incele: { studyo = true })
                        DonemPaletSeridi(o: o)
                        DonemKunyesi(o: o, genislik: ekran.size.width, tamEkran: { goster(o, o.sayfa.kapakEseri) },
                                     incele: { studyo = true })
                        DonemDuvari(o: o, genislik: ekran.size.width) { eylem.git(.sanatci($0)) }
                        DonemFolyosu(o: o, genislik: ekran.size.width, goster: { goster(o, $0) },
                                     buyut: { e, k, n in eylem.ayrintida(e, k, n) },
                                     tamEkran: { eylem.goruntule($0, false, nil) },
                                     odakla: { kaydir.scrollTo($0, anchor: .center) })
                        karsilastir(o, ekran.size.width)
                        alt(o, ekran.size.width, ekran.safeAreaInsets.bottom)
                    }
                    .frame(width: ekran.size.width)
                    .background(alignment: .top) { DonemSayfaZemini(o: o) }
                    .background {
                        GeometryReader { g in
                            Color.clear.onChange(of: g.frame(in: .named("donem")).minY) { _, y in
                                let toplam = max(1, g.size.height - ekran.size.height - ekran.safeAreaInsets.top)
                                okuma.oran = min(1, max(0, -y / toplam))
                            }
                        }
                    }
                }
                .coordinateSpace(name: "donem")
                .scrollIndicators(.hidden)
                .ignoresSafeArea(edges: .top)
                #if DEBUG
                .task {
                    await GaleriKarsilastirma.kaydir(kaydir, "hikaye")
                    await GaleriKarsilastirma.kaydir(kaydir, "uslup")
                    await GaleriKarsilastirma.kaydir(kaydir, "yakindan")
                    await GaleriKarsilastirma.kaydir(kaydir, "oneCikan")
                    // Z21b: İncele stüdyosunun ekran görüntüsü
                    if GaleriKarsilastirma.bolum == "incele" {
                        try? await Task.sleep(for: .seconds(2))
                        studyo = true
                        try? await Task.sleep(for: .seconds(4))
                        try? Data().write(to: GaleriKarsilastirma.hazir)
                    }
                }
                #endif
            }
            .overlay(alignment: .top) { DonemOkumaCizgisi(okuma: okuma, renk: o.altin).ignoresSafeArea(edges: .top) }
        }
        .background(Color(o.renk.zemin).ignoresSafeArea())
        .fullScreenCover(isPresented: $studyo) {
            DonemIncelemeStudyosu(o: o).environment(tema)
        }
        .sheet(item: $karsilastirilan) { z in
            DonemYanYana(o: o, z: DonemOrtami(sayfa: z, sekiller: sayfalar.sekiller, galeri: galeri, il: il)) {
                karsilastirilan = nil
                eylem.yerineGec(.akim(z.akim))
            }
        }
    }

    /// `art(i)`: eseri tam ekranda (Görüntüleyici) aç
    private func goster(_ o: DonemOrtami, _ d: DonemEseri?) {
        guard let d, let e = o.eser(d) else { return }
        eylem.goruntule(e, false, nil)
    }

    // MARK: Akımları karşılaştır

    /// `section > details`: komşu akımlar; satıra dokununca "Yan yana" (`compare(z)`)
    private func karsilastir(_ o: DonemOrtami, _ w: CGFloat) -> some View {
        DonemAcilir(baslik: "Akımları karşılaştır", o: o) {
            VStack(spacing: 0) {
                ForEach(o.sayfa.komsular, id: \.self) { ad in
                    if let z = sayfalar.sayfa(ad) {
                        DonemSatiri(o: o, z: DonemOrtami(sayfa: z, sekiller: sayfalar.sekiller, galeri: galeri, il: il)) {
                            karsilastirilan = z
                        }
                    }
                }
            }
        }
        .padding(.horizontal, w * 0.07)
    }

    // MARK: Alt

    /// `footer`: Akımlar'a dön ve sonraki akım (sonuncuda "Başa dön")
    private func alt(_ o: DonemOrtami, _ w: CGFloat, _ guvenli: CGFloat) -> some View {
        let sonraki = sayfalar.sonraki(o.sayfa)
        return HStack {
            Button { eylem.akimlar() } label: {
                Text("☰\u{3000}Akımlar").frame(minHeight: 44)
            }
            .accessibilityLabel("Akımlar")
            Spacer(minLength: 12)
            if let sonraki {
                Button { eylem.yerineGec(.akim(sonraki.sayfa.akim)) } label: {
                    Text(sonraki.basaDon ? "Başa dön\u{3000}→" : "Sonraki akım\u{3000}→").frame(minHeight: 44)
                }
                .accessibilityLabel(sonraki.basaDon ? "Başa dön: \(sonraki.sayfa.akim)" : "Sonraki akım: \(sonraki.sayfa.akim)")
            }
        }
        .buttonStyle(.plain)
        .font(DonemYazi.font("e", 20))
        .foregroundStyle(o.murekkep)
        .padding(.horizontal, w * 0.07)
        .padding(.top, 50)
        .padding(.bottom, max(34, guvenli) + 35)
    }
}

// MARK: - Okuma çizgisi

/// `.reading`: sayfanın ne kadarının okunduğu (üstte 3 pt altın çizgi). Kaydırma yalnız bu görünümü yeniler.
@Observable final class DonemOkuma {
    var oran: CGFloat = 0
}

struct DonemOkumaCizgisi: View {
    let okuma: DonemOkuma
    let renk: Color

    var body: some View {
        Rectangle().fill(renk)
            .frame(height: 3)
            .scaleEffect(x: okuma.oran, y: 1, anchor: .leading)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

// MARK: - Açılır bölüm ve satırlar

/// `details > summary`: Jost 16 (Kaynaklar'da EB Garamond 20), altın alt çizgili; dokununca içerik açılır
struct DonemAcilir<Icerik: View>: View {
    let baslik: String
    let o: DonemOrtami
    var yazi = "j"
    var boy: CGFloat = 16
    @ViewBuilder let icerik: () -> Icerik
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketi
    @State private var acik = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(HareketAzaltildi.mi(sistemHareketi, tema) ? nil : .easeOut(duration: 0.3)) { acik.toggle() }
            } label: {
                Text(baslik)
                    .font(DonemYazi.font(yazi, boy))
                    .underline(true, color: o.altin)
                    .foregroundStyle(o.murekkep)
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(acik ? "Açık" : "Kapalı")
            if acik { icerik().transition(.opacity) }
        }
    }
}

/// `row(j)`: akımın kapak eseri (54 × 59), adı ve ok
struct DonemSatiri: View {
    let o: DonemOrtami
    let z: DonemOrtami
    let ac: () -> Void

    var body: some View {
        Button(action: ac) {
            HStack(spacing: 14) {
                DonemEserGorseli(o: z, d: z.sayfa.kapakEseri, boy: 200, kip: .fill)
                    .frame(width: 54, height: 59)
                    .clipped()
                Text(z.sayfa.akim)
                    .font(DonemYazi.font("e", 20))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("→").font(DonemYazi.font("e", 20))
            }
            .foregroundStyle(o.murekkep)
            .padding(.vertical, 14)
            .frame(minHeight: 56)
            .overlay(alignment: .top) { Rectangle().fill(Color(RGBA(css: "#bda37a80") ?? o.renk.altin)).frame(height: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Yan yana koy: \(z.sayfa.akim)")
    }
}

/// `compare(j)`: "Yan yana" penceresi: iki dönemin "iki eserde üslup" ilk eseri, adı ve ilk işareti; altta o akıma git
struct DonemYanYana: View {
    let o: DonemOrtami
    let z: DonemOrtami
    let git: () -> Void
    @Environment(\.dismiss) private var kapat

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Spacer()
                    Button { kapat() } label: {
                        Text("×").font(DonemYazi.font("e", 23, stil: nil))
                            .frame(width: 43, height: 43)
                            .overlay(Circle().strokeBorder(o.cizgi, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Kapat")
                }
                .padding(.top, 14)
                DonemYazi.ilkHarfli("Yan yana", o.altin)
                    .font(DonemYazi.font("e", 36, stil: .largeTitle))
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 8).padding(.bottom, 23)
                HStack(alignment: .top, spacing: 17) {
                    kart(o)
                    kart(z)
                }
                DonemSatiri(o: o, z: z, ac: git)
                    .padding(.top, 25)
            }
            .foregroundStyle(o.murekkep)
            .padding(.horizontal, 24)
            .padding(.bottom, 36)
        }
        .background(Color(o.renk.zemin).ignoresSafeArea())
        .presentationDragIndicator(.visible)
    }

    private func kart(_ x: DonemOrtami) -> some View {
        let d = x.sayfa.ciftEserleri.first
        return VStack(alignment: .leading, spacing: 0) {
            DonemEserGorseli(o: x, d: d, boy: 600, kip: .fit)
                .aspectRatio(d.map { CGFloat($0.oran) } ?? 1, contentMode: .fit)
                .shadow(color: Color(RGBA(css: "#13090532") ?? RGBA(0, 0, 0, 0.2)), radius: 7, y: 5)
                .padding(.bottom, 11)
            Text(x.sayfa.akim).font(DonemYazi.font("e", 17))
            if let i = x.sayfa.isaretler.first {
                Text(i.metin)
                    .font(DonemYazi.font("e", 17))
                    .lineSpacing(DonemYazi.satirArasi("e", 17, 17 * 1.4))
                    .padding(.top, 10)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Bir dönem eserinin görseli; katalogda yoksa (görseli yalnız pakette) adıyla boş çerçeve
struct DonemEserGorseli: View {
    let o: DonemOrtami
    let d: DonemEseri?
    var boy = 800
    var kip: ContentMode = .fill
    var odak: [Double]? = nil

    var body: some View {
        if let d, let u = o.adres(d, boy) {
            UzakGorsel(url: u, icerik: kip, yedek: o.yedek(d), odak: odak)
        } else {
            ZStack {
                Color(DonemRenkleri.karisim(o.renk.altin, 0.12, o.renk.zemin))
                if let d {
                    VStack(spacing: 4) {
                        Text(d.kisaAd).font(DonemYazi.font("i", 15))
                        Text("Görsel henüz eklenmedi").font(DonemYazi.font("j", 11))
                            .opacity(0.7)
                    }
                    .multilineTextAlignment(.center)
                    .foregroundStyle(o.murekkep)
                    .padding(8)
                }
            }
            .overlay(Rectangle().strokeBorder(o.cizgi, lineWidth: 1))
        }
    }
}
