// Kaynak: Atlas-Sanatci-Paket (Emre, 2026-12-12): Claude-Atlas-Sanatci.txt madde 1–4 ve 6, Atlas-Sanatci-Referans.pdf
// s. 1–2, Atlas-Akis.mp4 (portre ve kaydırma), Atlas-Oyku.mp4 (hikâye kartı), web prototipi Atlas-Oyku.js (#vgs).
// Z5a: sanatçı sayfasının üstü. Tam ekran portre yavaşça aydınlanır; ad, yıllar, imza ve telaffuz; "Hayatı ve eserleri"
// biyografiye kaydırır; biyografi özeti ve tam metin (kaynağıyla); kitap kapaklı hikâye kartı; sayfaya özel ışık.
// Prototipteki Van Gogh metinleri taşınmaz: ad, yıllar, imza, biyografi, hikâye ve süreler uygulamanın verisinden.
import NoraCekirdek
import SwiftUI
import UIKit

// MARK: Işık (Gece / Gündüz, yalnız bu sayfada)

/// Prototipte ışık düğmesi sayfanın temasını değiştirir, sayfadan çıkınca eski tema döner (`kok.dataset.tema = eski`).
/// Burada genel tema ayarı değişmez: sayfanın içi öbür temanın renkleriyle çizilir. Geçiş 1,25 sn.
struct SanatciIsigi: ViewModifier {
    /// nil: uygulamanın teması
    let isik: TemaAdi?
    @Environment(TemaDeposu.self) private var ust

    func body(content: Content) -> some View {
        content.environment(depo)
    }

    private var depo: TemaDeposu {
        guard let isik, isik != ust.ayar.tema else { return ust }
        var ayar = ust.ayar
        ayar.tema = isik
        let r = TemaRenkleri.ekran(isik, gunduz: ust.gunduz, palet: nil)
        return TemaDeposu(renkler: r, ayar: ayar, siteRengi: UIColor(r.zemin), gunduz: ust.gunduz)
    }

    static let sure = 1.25
}

// MARK: Kapak (tam ekran portre)

/// Madde 1: tam ekran portre yavaşça aydınlanır; ad, yıllar ve imza belirir. Adın yanında altın hoparlör (44 pt) adın
/// okunuşunu çalar; IPA ses boyunca görünür. Madde 2: "Hayatı ve eserleri" ve aşağı ok tek düğme.
struct SanatciKapagi: View {
    let s: Sanatci
    let galeri: GaleriKatalogu
    let yukseklik: CGFloat
    /// Durum çubuğunun yüksekliği (sayfa güvenli alanı yok sayar)
    let ustBosluk: CGFloat
    /// Portre yoksa en bilinen eser
    let yedekGorsel: URL?
    let geri: () -> Void
    let isikDegistir: () -> Void
    let hayati: () -> Void
    /// Z5d: küçük portre kapağında üstteki eser ve adresleri; dokununca eser detayı
    var resim: GaleriResim? = nil
    var kapakEseri: Eser? = nil
    var eserAc: (Eser, CGRect?) -> Void = { _, _ in }
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketi
    @State private var aydin = false
    @State private var ipaGorunur = false
    @State private var ipaGorevi: Task<Void, Never>?

    private var kayit: JSONDeger? { galeri.kunye?[s.id] }
    private var portre: URL? {
        kayit?["portre"]?.doluMetin != nil ? SiteVerisi.site.appendingPathComponent("gorseller/portre/\(s.id).jpg") : nil
    }

    /// Z5d (02-Portre): düşük çözünürlüklü ya da kötü kırpılmış portrede küçük portre kapağı; net portrelerde mevcut tam
    /// ekran kapak aynen kalır. Karar veriden (görsel inmeden) verilir: kapak açılırken iki tasarım arasında zıplamaz.
    var body: some View {
        if case .kucuk(let m) = duzen, let resim {
            KucukPortreKapagi(s: s, galeri: galeri, resim: resim, madalyon: m, portre: portre, eser: kapakEseri,
                              yukseklik: yukseklik, ustBosluk: ustBosluk, geri: geri, isikDegistir: isikDegistir,
                              hayati: hayati, eserAc: eserAc)
        } else {
            tamEkran
        }
    }

    private var duzen: PortreKapagi.Duzen {
        PortreKapagi.duzen(sanatci: s.id, portreVar: portre != nil,
                           portreEn: kayit?["portre_en"]?.sayi,
                           hedef: (Double(UIScreen.main.bounds.width), Double(yukseklik)),
                           olcek: Double(UIScreen.main.scale))
    }

    private var tamEkran: some View {
        let r = tema.renkler
        let p = galeri.katalog.adParcalari(s)
        let az = HareketAzaltildi.mi(sistemHareketi, tema)
        return ZStack(alignment: .bottom) {
            Color(r.zemin)
            // Prototip: `.portre` object-position 50% 23%
            UzakGorsel(url: portre ?? yedekGorsel, icerik: .fill, odak: [50, 23])
                .frame(maxWidth: .infinity)
                .frame(height: yukseklik)
                .clipped()
                .brightness(aydin ? 0 : -0.42)
                .scaleEffect(aydin ? 1 : 1.045)
                .accessibilityLabel(portre != nil ? "\(s.ad) portresi" : "\(s.ad), bir eseri")
            // Yazının okunması için altta zemine eriyen karartma, üstte düğmeler için ince gölge
            LinearGradient(stops: [.init(color: Color(r.zemin).opacity(0.55), location: 0),
                                   .init(color: .clear, location: 0.18),
                                   .init(color: .clear, location: 0.42),
                                   .init(color: Color(r.zemin).opacity(0.72), location: 0.72),
                                   .init(color: Color(r.zemin).opacity(0.94), location: 1)],
                           startPoint: .top, endPoint: .bottom)
                .allowsHitTesting(false)
            VStack(spacing: 0) {
                HStack(alignment: .center, spacing: 10) {
                    if !p.ilk.isEmpty {
                        Text(p.ilk).font(Yazi.okuma(40, italik: true, stil: .title1))
                            .foregroundStyle(Color(r.murekkep))
                    }
                    if SesOzelligi.acik, kayit?["dil"]?.metin != nil { hoparlor(r) }
                }
                .birKezBelir(0.35, dy: 12, sure: 0.48)
                Text(p.son).font(Yazi.serif(62, stil: .largeTitle)).tracking(-1.5)
                    .foregroundStyle(Color(r.murekkep))
                    .multilineTextAlignment(.center)
                    .lineLimit(2).minimumScaleFactor(0.5)
                    .padding(.top, p.ilk.isEmpty ? 0 : -6)
                    .accessibilityAddTraits(.isHeader)
                    .birKezBelir(0.42, dy: 12, sure: 0.48)
                if ipaGorunur, let ipa = kayit?["ipa"]?["yazi"]?.metin ?? kayit?["ipa"]?.metin {
                    Text(ipa).font(.system(size: 17, design: .serif)).foregroundStyle(Color(r.murekkep2))
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .padding(.top, 4)
                        .transition(.opacity)
                        .accessibilityLabel("Okunuşu: \(ipa)")
                }
                Text(yillar).font(Yazi.sans(13, agirlik: 500, stil: .footnote)).tracking(3)
                    .foregroundStyle(Color(r.murekkep2))
                    .padding(.top, 14)
                    .accessibilityLabel(s.yillar)
                    .birKezBelir(0.5, dy: 12, sure: 0.48)
                if galeri.imzalar?[s.id]?.doluMetin != nil {
                    SanatciImzasi(id: s.id, enCok: 150, boy: 46)
                        .padding(.top, 12)
                        .birKezBelir(0.62, dy: 12, sure: 0.48)
                }
                Button(action: hayati) {
                    VStack(spacing: 4) {
                        Text("Hayatı ve eserleri").font(Yazi.sans(15, agirlik: 500, stil: .subheadline))
                        GaleriIkon(simge: .asagi, boyut: 16, kalinlik: 1.7)
                    }
                    .foregroundStyle(Color(r.murekkep))
                    .frame(minWidth: 160, minHeight: 56)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.top, 22)
                .accessibilityHint("Biyografiye iner")
                .birKezBelir(0.8, dy: 12, sure: 0.48)
            }
            .padding(.horizontal, BenOlcu.yan)
            // Sekme çubuğunun üstünde kalsın
            .padding(.bottom, 112)
        }
        .frame(height: yukseklik)
        .overlay(alignment: .top) {
            HStack {
                Button(action: geri) { GaleriIkon(simge: .geri, boyut: 20, kalinlik: 1.7) }
                    .buttonStyle(CamDugme())
                    .accessibilityLabel("Geri")
                Spacer()
                Button(action: isikDegistir) {
                    Image(systemName: r.koyu ? "sun.max" : "moon").font(.system(size: 18, weight: .regular))
                }
                .buttonStyle(CamDugme())
                .accessibilityLabel(r.koyu ? "Gündüz ışığı" : "Gece ışığı")
            }
            .padding(.horizontal, 20)
            .padding(.top, ustBosluk + 8)
        }
        .onAppear {
            guard !aydin else { return }
            if az { aydin = true } else { withAnimation(.easeOut(duration: 1.6)) { aydin = true } }
        }
        .onDisappear {
            ipaGorevi?.cancel()
            AdOkuyucu.shared.durdur()
        }
    }

    /// "1853 – 1890" (sitenin yıl yazısı, tire boşluklu)
    private var yillar: String { s.yillar.replacingOccurrences(of: "–", with: " – ") }

    /// İnce altın hoparlör: yalnız dokununca çalar; IPA sesin süresince görünür (kayıtlar 1–3 sn; 3,2 sn gösterilir)
    private func hoparlor(_ r: TemaRenkleri) -> some View {
        Button {
            AdOkuyucu.shared.oku(id: s.id, ad: s.ad, kunye: kayit)
            ipaGorevi?.cancel()
            withAnimation(.easeOut(duration: 0.2)) { ipaGorunur = true }
            ipaGorevi = Task {
                try? await Task.sleep(for: .seconds(3.2))
                guard !Task.isCancelled else { return }
                withAnimation(.easeOut(duration: 0.3)) { ipaGorunur = false }
            }
        } label: {
            GaleriIkon(simge: .ses, boyut: 17, kalinlik: 1.5)
                .foregroundStyle(Color(r.pirinc))
                .frame(width: 32, height: 32)
                .overlay(Circle().strokeBorder(Color(r.pirinc).opacity(0.55), lineWidth: 1))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(s.ad): adın okunuşunu dinle")
    }
}

/// Ressamın imzası (`gorseller/imza/<id>.png` maskesi) altın geçişle
struct SanatciImzasi: View {
    let id: String
    var enCok: CGFloat = 250
    var boy: CGFloat = 52
    /// Z5d: düz renk (küçük portre kapağında mürekkep); nil ise altın geçiş
    var renk: Color? = nil
    private static let altin: [Color] = ["#a8782a", "#f6dc8e", "#c9973a", "#fff1c4", "#c9973a", "#e8c46e", "#9a6b1f"]
        .map { Color(RGBA(css: $0)!) }

    var body: some View {
        AsyncImage(url: SiteVerisi.site.appendingPathComponent("gorseller/imza/\(id).png")) { faz in
            if let resim = faz.image {
                resim.resizable().scaledToFit().opacity(0)
                    .overlay {
                        if let renk {
                            renk.mask(resim.resizable().scaledToFit())
                        } else {
                            LinearGradient(colors: Self.altin, startPoint: .leading, endPoint: .trailing)
                                .mask(resim.resizable().scaledToFit())
                        }
                    }
            } else {
                Color.clear
            }
        }
        .frame(maxWidth: enCok, maxHeight: boy)
        .frame(height: boy)
        .accessibilityLabel("Sanatçının imzası")
    }
}

// MARK: Biyografi

/// Madde 3: akım etiketi, baş harfi büyük biyografi özeti, "Biyografiyi oku" (tam metin kaynağıyla). Ders bilgisi altında.
struct SanatciBiyografisi: View {
    let s: Sanatci
    let biyografi: Biyografi?
    /// "1853–1890 · Kursta Konu 36" ve seviye satırı
    let dersSatirlari: [String]
    /// Z15: biyografinin altındaki eserler (anahtar sırasıyla) ve görselleri
    var eserler: [Eser] = []
    var resim: GaleriResim?
    var eserAc: ((Eser) -> Void)?
    let akimaGit: () -> Void
    @Environment(TemaDeposu.self) private var tema
    @State private var tamAcik = false

    var body: some View {
        let r = tema.renkler
        VStack(alignment: .leading, spacing: 0) {
            Button(action: akimaGit) {
                Text(s.akim.uppercased(with: Locale(identifier: "tr_TR")))
                    .font(Yazi.sans(11, agirlik: 600, stil: .caption1)).tracking(3)
                    .foregroundStyle(Color(r.pirinc))
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint("Akımın salonu açılır")
            if let b = biyografi {
                BasHarfliMetin(metin: b.ozet(), renk: UIColor(r.murekkep), harfRengi: UIColor(r.pirinc))
                    .padding(.top, 14)
                if !b.ozetTamami {
                    Button { tamAcik = true } label: {
                        HStack(spacing: 10) {
                            Text("Biyografiyi oku").font(Yazi.okuma(19, italik: true))
                            GaleriIkon(simge: .ileri, boyut: 16, kalinlik: 1.7)
                        }
                        .foregroundStyle(Color(r.pirinc))
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 10)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                ForEach(dersSatirlari, id: \.self) { satir in
                    Text(satir).font(Yazi.sans(14, stil: .subheadline)).foregroundStyle(Color(r.murekkep2))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.top, biyografi == nil ? 6 : 12)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .sheet(isPresented: $tamAcik) {
            if let b = biyografi {
                BiyografiSayfasi(ad: s.ad, b: b, eserler: eserler, resim: resim, eserAc: eserAc).environment(tema)
            }
        }
    }
}

/// Tam biyografi ve kaynağı
struct BiyografiSayfasi: View {
    let ad: String
    let b: Biyografi
    /// Z15: biyografinin altında eser görselleri (mevcut görsel kaynağından, kırpmasız); dokununca eser detayı
    var eserler: [Eser] = []
    var resim: GaleriResim?
    var eserAc: ((Eser) -> Void)?
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.dismiss) private var kapat
    @Environment(\.openURL) private var adresAc

    var body: some View {
        let r = tema.renkler
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(ad).font(Yazi.serif(34, stil: .title1)).foregroundStyle(Color(r.murekkep))
                        .accessibilityAddTraits(.isHeader)
                    ForEach(Array(b.paragraflar.enumerated()), id: \.offset) { _, p in
                        Text(p).font(Yazi.okuma(19)).lineSpacing(6).foregroundStyle(Color(r.murekkep))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if let resim {
                        ForEach(eserler, id: \.anahtar) { e in eserSatiri(e, resim, r) }
                    }
                    if !b.kaynakAd.isEmpty {
                        Button {
                            if let u = b.kaynakUrl { adresAc(u) }
                        } label: {
                            Text("Kaynak: " + b.kaynakAd).font(Yazi.sans(13, stil: .footnote))
                                .foregroundStyle(Color(r.murekkep2)).underline(b.kaynakUrl != nil)
                        }
                        .buttonStyle(.plain)
                        .disabled(b.kaynakUrl == nil)
                        .padding(.top, 6)
                    }
                }
                .padding(.horizontal, BenOlcu.yan)
                .padding(.vertical, 20)
            }
            .background(Color(r.zemin).ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Kapat") { kapat() }.foregroundStyle(Color(r.pirinc))
                }
            }
            .navigationTitle("Biyografi")
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDragIndicator(.visible)
    }

    /// Z15: kırpmasız eser, altında adı ve yılı; dokununca sayfa kapanır, eserin detayı açılır
    private func eserSatiri(_ e: Eser, _ resim: GaleriResim, _ r: TemaRenkleri) -> some View {
        let yil = e.yil.map { SiteYazisi.yilYaz($0) } ?? e.tarih
        return Button {
            guard let eserAc else { return }
            kapat()
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(350))
                eserAc(e)
            }
        } label: {
            VStack(spacing: 8) {
                resim.gorsel(e, 1200, kip: .fit)
                    .frame(maxWidth: .infinity, maxHeight: 420)
                Text([e.gorunenAd, yil].filter { !$0.isEmpty }.joined(separator: " · "))
                    .font(Yazi.okuma(16, italik: true)).foregroundStyle(Color(r.murekkep2))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.top, 10)
        .accessibilityLabel(e.gorunenAd)
        .accessibilityHint(eserAc == nil ? "" : "Eserin detayını açar")
    }
}

/// Baş harfi iki satır yüksekliğinde (altın Bodoni) metin; satırlar harfin çevresinden akar (UITextView dışlama yolu).
/// Büyük yazıda ölçek Dinamik Yazı'ya uyar; VoiceOver düz metni okur.
struct BasHarfliMetin: UIViewRepresentable {
    let metin: String
    let renk: UIColor
    let harfRengi: UIColor
    var boyut: CGFloat = 20

    func makeUIView(context: Context) -> UITextView {
        let v = UITextView()
        v.isEditable = false
        v.isSelectable = false
        v.isScrollEnabled = false
        v.backgroundColor = .clear
        v.textContainerInset = .zero
        v.textContainer.lineFragmentPadding = 0
        v.adjustsFontForContentSizeCategory = false
        v.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        let harf = UILabel()
        harf.tag = 7
        harf.isAccessibilityElement = false
        v.addSubview(harf)
        v.accessibilityLabel = metin
        return v
    }

    func updateUIView(_ v: UITextView, context: Context) {
        kur(v)
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView v: UITextView, context: Context) -> CGSize? {
        let w = proposal.width ?? 340
        kur(v, genislik: w)
        v.textContainer.size = CGSize(width: w, height: .greatestFiniteMagnitude)
        v.layoutManager.ensureLayout(for: v.textContainer)
        let h = v.layoutManager.usedRect(for: v.textContainer).height
        let harf = v.viewWithTag(7)?.frame.maxY ?? 0
        return CGSize(width: w, height: ceil(max(h, harf)))
    }

    private func kur(_ v: UITextView, genislik: CGFloat? = nil) {
        guard let ilk = metin.first else { v.attributedText = nil; return }
        let govde = UIFontMetrics(forTextStyle: .body).scaledFont(for: Yazi.uiFont(.okuma, boyut))
        let satir = ceil(govde.pointSize * 1.52)
        let stil = NSMutableParagraphStyle()
        stil.minimumLineHeight = satir
        stil.maximumLineHeight = satir
        let geri = String(metin.dropFirst())
        let yazi = NSAttributedString(string: geri, attributes: [.font: govde, .foregroundColor: renk, .paragraphStyle: stil])
        if v.attributedText != yazi { v.attributedText = yazi }
        // Baş harf: iki satır yüksekliğinde
        let harfFont = Yazi.uiFont(.serif, satir * 2 * 0.92)
        let harf = v.viewWithTag(7) as? UILabel
        harf?.attributedText = NSAttributedString(string: String(ilk), attributes: [.font: harfFont, .foregroundColor: harfRengi])
        harf?.sizeToFit()
        let hw = ceil(harf?.bounds.width ?? 0)
        harf?.frame = CGRect(x: 0, y: -satir * 0.12, width: hw, height: satir * 2.1)
        v.textContainer.exclusionPaths = [UIBezierPath(rect: CGRect(x: 0, y: 0, width: hw + 10, height: satir * 2 - 2))]
    }
}

// MARK: Hikâye kartı (kitap kapağı)

/// Madde 4: hikâye varsa küçük kitap kapağı, başlık ve süreler. Kapak ve Oku okuyucuyu kitap açılışıyla başlatır
/// (HikayeOkuma'nın `KapakAcilisi`'si); Dinle mevcut oynatıcıyı açar. Ses yoksa Dinle, hikâye yoksa kart gizlenir.
struct HikayeKitapKarti: View {
    let sanatci: String
    @Environment(TemaDeposu.self) private var tema
    @State private var depo = HikayeDeposu.shared

    var body: some View {
        Group {
            if let h = depo.hikaye(sanatci) { kart(h) }
        }
        .task { await depo.yukle() }
    }

    private func kart(_ h: SanatciHikayesi) -> some View {
        let r = tema.renkler
        let s = depo.satir(h)
        let dinlenir = depo.dinlenebilir(h)
        return HStack(alignment: .top, spacing: 22) {
            Button { HikayeKoprusu.oku(h.id) } label: {
                KitapKapagi(url: s.kapak, yedek: s.kapakYedek)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(h.baslik): hikâyeyi oku")
            VStack(alignment: .leading, spacing: 0) {
                Text("HİKÂYESİ").font(Yazi.sans(11, agirlik: 600, stil: .caption1)).tracking(2)
                    .foregroundStyle(Color(r.pirinc))
                Text(h.baslik).font(Yazi.okuma(25, stil: .title2))
                    .foregroundStyle(Color(r.murekkep))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
                HStack(spacing: 0) {
                    eylem("Oku", sure: s.okumaDk, simge: "book") { HikayeKoprusu.oku(h.id) }
                    if dinlenir {
                        eylem("Dinle", sure: s.dinlemeDk, simge: "headphones") { HikayeKoprusu.dinle(h) }
                    }
                }
                .padding(.top, 12)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 22)
        .overlay(alignment: .top) { Rectangle().fill(Color(r.kenar)).frame(height: 1) }
        .overlay(alignment: .bottom) { Rectangle().fill(Color(r.kenar)).frame(height: 1) }
        .accessibilityIdentifier("hikaye-koprusu-\(sanatci)")
    }

    private func eylem(_ ad: String, sure: Int, simge: String, _ f: @escaping () -> Void) -> some View {
        let r = tema.renkler
        return Button(action: f) {
            HStack(alignment: .center, spacing: 10) {
                Image(systemName: simge).font(.system(size: 17, weight: .light)).foregroundStyle(Color(r.pirinc))
                VStack(alignment: .leading, spacing: 1) {
                    Text(ad).font(Yazi.sans(15, agirlik: 500, stil: .subheadline)).foregroundStyle(Color(r.murekkep))
                    Text("\(sure) dk").font(Yazi.sans(12.5, stil: .caption1)).foregroundStyle(Color(r.murekkep2))
                }
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(ad), \(sure) dakika")
    }
}

/// Küçük kitap kapağı: sırtta gölge, sağda ve altta sayfa kenarları
struct KitapKapagi: View {
    let url: URL?
    let yedek: URL?
    var genislik: CGFloat = 92
    var yukseklik: CGFloat = 128

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Sayfalar (kapak arkasında, sağa ve aşağı 4 pt taşar)
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(LinearGradient(colors: [Color(white: 0.93), Color(white: 0.82)], startPoint: .leading, endPoint: .trailing))
                .frame(width: genislik, height: yukseklik)
                .offset(x: 4, y: 4)
            UzakGorsel(url: url, icerik: .fill, yedek: yedek, odak: [50, 30])
                .frame(width: genislik, height: yukseklik)
                .clipShape(RoundedRectangle(cornerRadius: 2, style: .continuous))
                .overlay(
                    // Sırt
                    LinearGradient(stops: [.init(color: .black.opacity(0.38), location: 0),
                                           .init(color: .white.opacity(0.12), location: 0.06),
                                           .init(color: .clear, location: 0.12)],
                                   startPoint: .leading, endPoint: .trailing)
                        .clipShape(RoundedRectangle(cornerRadius: 2, style: .continuous))
                )
        }
        .frame(width: genislik + 4, height: yukseklik + 4, alignment: .topLeading)
        .shadow(color: .black.opacity(0.35), radius: 8, x: 2, y: 6)
    }
}
