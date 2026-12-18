// Kaynak: sanat-atlasi js/ekranlar/gozat.js (konularCiz, knGovdeCiz, knSahne, knKart, hepsineBak, konuGrupSeridi,
// bsySahneBagla, konuSayfasi, konuSahnesiniDoldur, metniKatla, konuGalerisiAc), js/ikonografi.js (TUR_AD, TUR_SIRA),
// css/app.css (.by-haplar, .by-sahne*, .by-noktalar, .by-bas, .by-hepsi, .by-duvar, .by-cerceve, .by-yazi, .vitrin-akim,
// .serit-son, .konu-sahne*, .konu-baslik, .konu-ust, .konu-ad, .konu-kaynak, .konu-galeri-ac, .konu-ozet, .konu-bolum,
// .konu-ilk, .konu-uzat, .konu-ipuclari, .konu-yol*, .konu-duraklar, .konu-durak*, .konu-dipnot) @ a866b86
// Ölçüler canlı sitenin hesaplanmış stillerinden (393 pt, Gece).
// Z7e: Konular listesi (`KonularSayfasi`, `OneCikanlar`) yerini `KonuAlbumuGorunumu`'na bıraktı; burada tek konu sayfası kaldı.
import NoraCekirdek
import SwiftUI

/// `konuSayfasi(id)`: üstte grup etiketi; kenardan kenara kapak sahnesi (künye hapı, büyüt), grup · n eser, 44 px ad,
/// kaynak, "Bütün resimler"; italik özet; hikâye (ilk harf büyük, katlanır); tanıma maddeleri (kırpımlarla);
/// "Aynı hikâye, n kez" şeridi (zaman sırasıyla); dipnot.
struct KonuSayfasi: View {
    /// `TUR_AD`: konu türünün adı (Z7e'ye dek `KonularSayfasi`'ndaydı)
    static func turAdi(_ t: String) -> String {
        GaleriKatalogu.turler.firstIndex(of: t).map { GaleriKatalogu.turAdlari[$0] } ?? ""
    }

    let konu: GaleriKonusu
    let galeri: GaleriKatalogu
    let il: Ilerleme
    let eylem: GaleriEylemleri
    let kirpim: (TanimaKirpimi, [Eser], String) -> AnyView
    @Environment(TemaDeposu.self) private var tema
    @State private var acik = false
    @State private var galeriAcik = false

    private var resim: GaleriResim { GaleriResim(galeri: galeri, il: il) }

    var body: some View {
        let r = tema.renkler
        let eserler = galeri.konuEserleri(konu)
        let kapak = galeri.konuKapagi(eserler)
        let tur = KonuSayfasi.turAdi(konu.tur)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SanatciUst(etiket: tur, geri: eylem.geri) { eylem.git(.konular(konu.tur)) }
                sahne(kapak, eserler)
                    .padding(.horizontal, -BenOlcu.yan)
                    .padding(.top, -6)
                // `.konu-baslik`: sahnenin üstüne 56 px biner
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 8) {
                        Text(tur); Text("·").accessibilityHidden(true); Text("\(konu.baglar.count) eser")
                    }
                    .font(Yazi.sans(12, agirlik: 600, stil: .caption1)).tracking(1.92).textCase(.uppercase)
                    .foregroundStyle(Color(r.murekkep2))
                    .padding(.bottom, 8)
                    Text(konu.ad).font(Yazi.serif(44, stil: .largeTitle)).tracking(-0.44).cssSatir(.serif, 44, 44.88)
                        .foregroundStyle(Color(r.murekkep))
                        .accessibilityAddTraits(.isHeader)
                    if !konu.kaynak.isEmpty {
                        HStack(spacing: 10) {
                            Rectangle().fill(Color(r.murekkep3)).frame(width: 18, height: 1)
                            Text(konu.kaynak)
                        }
                        .font(Yazi.sans(14, stil: .subheadline)).foregroundStyle(Color(r.murekkep3))
                        .padding(.top, 12)
                    }
                    Button { galeriAcik = true } label: {
                        HStack(spacing: 10) {
                            GaleriIkon(simge: .izgara, boyut: 18, kalinlik: 1.6)
                            Text("Bütün resimler").font(Yazi.sans(15, agirlik: 600, stil: .subheadline))
                            Text("\(eserler.count)").font(Yazi.sans(13, agirlik: 700, stil: .footnote))
                                .foregroundStyle(Color(r.zemin))
                                .padding(.horizontal, 8).frame(minWidth: 30, minHeight: 30)
                                .background(Capsule().fill(Color(GaleriRenk.karis(r.vurgu, r.murekkep, 0.5))))
                        }
                        .foregroundStyle(Color(r.murekkep))
                        .padding(.leading, 16).padding(.trailing, 8)
                        .frame(height: 44)
                        .background(Capsule().fill(Color(r.notrYuzey)))
                        .overlay(Capsule().strokeBorder(Color(r.notrKenar), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .disabled(eserler.isEmpty)
                    .padding(.top, 18)
                }
                .padding(.top, kapak == nil ? 8 : -56)
                if !konu.ozet.isEmpty {
                    Text(konu.ozet).font(Yazi.serif(22, italik: true, stil: .title2)).cssSatir(.serif, 22, 30.8)
                        .foregroundStyle(Color(r.murekkep))
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 18)
                        // `::before`: 64 px “ işareti, `--vurgu-acik` %70
                        .overlay(alignment: .topLeading) {
                            Text("\u{201C}").font(Yazi.serif(64)).foregroundStyle(Color(r.vurguAcik, 0.7))
                                .offset(x: -4, y: -14 - 10).accessibilityHidden(true)
                        }
                        .padding(.top, 26)
                }
                hikaye
                if !konu.tanima.isEmpty { tanima(eserler) }
                yol(eserler)
                kitapliktan
                Text("Metni Claude yazdı, ikinci bir istekte denetledi. Konu, eserlerin adından çıkarıldı; arada yanlış eşleşme olabilir.")
                    .font(Yazi.sans(13, stil: .footnote)).cssSatir(.sans, 13, 19.5)
                    .foregroundStyle(Color(r.murekkep3))
                    .padding(.top, 36)
            }
            .padding(.horizontal, BenOlcu.yan).padding(.top, 12).padding(.bottom, 32)
        }
        .scrollIndicators(.hidden)
        .background(SayfaZemini(donem: nil, ustHale: true, tablo: galeri.konuKapagi(eserler).flatMap { resim.url($0, 400) }))
        .sheet(isPresented: $galeriAcik) {
            KonuGalerisi(baslik: konu.ad, eserler: eserler, resim: resim) { i in
                galeriAcik = false
                eylem.ac(eserler, i)
            }
        }
    }

    /// Z22a: konunun kitaplıklardaki karşılığı (Doré'nin gravürü ya da tablosu); dokununca kitabındaki yerine
    @ViewBuilder private var kitapliktan: some View {
        let baglar = galeri.kitapliklar.values.sorted { $0.sid < $1.sid }
            .flatMap { k in k.konular.filter { $0.konu == konu.id }.map { (k, $0) } }
        if !baglar.isEmpty {
            let r = tema.renkler
            VStack(alignment: .leading, spacing: 10) {
                Text("Kitaplıkta").font(Yazi.serif(24, stil: .title2)).foregroundStyle(Color(r.murekkep))
                    .accessibilityAddTraits(.isHeader)
                ForEach(Array(baglar.enumerated()), id: \.offset) { _, x in
                    let k = x.0
                    let b = x.1
                    let yer = b.kitap.flatMap { k.kitap($0)?.ad } ?? "Tablolar ve çizimler"
                    GaleriSatir(ad: b.eser.gorunenAd, alt: [resim.bilinenAd(k.sid), yer].filter { !$0.isEmpty }.joined(separator: " · "),
                                kare: resim.url(b.eser, 400)) {
                        KitaplikAcici(kitaplik: k, eylem: eylem).ac(b.eser)
                    }
                }
            }
            .padding(.top, 32)
        }
    }

    /// `.konu-sahne { height: min(62vh, 520px) }`
    private var sahneYuksekligi: CGFloat { min(520, UIScreen.main.bounds.height * 0.62) }

    /// `.konu-sahne`: kapak, sağ üstte künye hapı, sağ altta büyüt; alttan zemine silinir
    @ViewBuilder private func sahne(_ kapak: Eser?, _ eserler: [Eser]) -> some View {
        let r = tema.renkler
        if let kapak {
            Button { eylem.ac(eserler, eserler.firstIndex(of: kapak) ?? 0) } label: {
                ZStack(alignment: .topTrailing) {
                    resim.gorsel(kapak, 1000).frame(height: sahneYuksekligi).clipped()
                    LinearGradient(stops: [.init(color: Color(r.zemin, 0), location: 0.55), .init(color: Color(r.zemin), location: 1)],
                                   startPoint: .top, endPoint: .bottom)
                    Text("\(resim.bilinenAd(kapak.sid)) · \(kapak.gorunenAd)" + (kapak.tarih.isEmpty ? "" : ", \(kapak.tarih)"))
                        .font(Yazi.sans(12, stil: .caption1)).cssSatir(.sans, 12, 15.6).lineLimit(2)
                        .foregroundStyle(Color(r.murekkep2))
                        .padding(.vertical, 6).padding(.horizontal, 10)
                        .background(Capsule().fill(Color(r.zemin, 0.6)))
                        .padding(.top, 14).padding(.trailing, BenOlcu.yan)
                        .frame(maxWidth: 260, alignment: .trailing)
                    GaleriIkon(simge: .buyut, boyut: 18, kalinlik: 1.6).foregroundStyle(Color(r.murekkep))
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(Color(r.zemin, 0.6)))
                        .overlay(Circle().strokeBorder(Color(r.notrKenar), lineWidth: 1))
                        .padding(.trailing, BenOlcu.yan).padding(.bottom, 44)
                        .frame(maxHeight: .infinity, alignment: .bottom)
                }
                .frame(height: sahneYuksekligi)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Resmi büyüt")
        }
    }

    /// `.konu-hikaye`: ilk paragrafın ilk harfi büyük; uzunsa ilk satırlar görünür, gerisi solar ("Devamını oku")
    private var hikaye: some View {
        let r = tema.renkler
        let ilk = konu.hikaye.first ?? ""
        return VStack(alignment: .leading, spacing: 14) {
            Etiket("Hikâye").padding(.top, 1)
            VStack(alignment: .leading, spacing: 14) {
                IlkHarfliParagraf(metin: ilk)
                ForEach(Array(konu.hikaye.dropFirst().enumerated()), id: \.offset) { _, p in OkumaMetni(metin: p) }
            }
            .frame(maxHeight: acik ? nil : 300, alignment: .top)
            .clipped()
            .mask {
                LinearGradient(stops: acik ? [.init(color: .black, location: 0), .init(color: .black, location: 1)]
                               : [.init(color: .black, location: 0), .init(color: .black, location: 0.55), .init(color: .black.opacity(0), location: 1)],
                               startPoint: .top, endPoint: .bottom)
            }
            if konu.hikaye.count > 1 || ilk.count > 400 {
                Button { withAnimation(.easeOut(duration: 0.5)) { acik.toggle() } } label: {
                    HStack(spacing: 6) {
                        Text(acik ? "Daha az göster" : "Devamını oku").font(Yazi.sans(15, agirlik: 600, stil: .subheadline))
                        GaleriIkon(simge: .asagi, boyut: 18, kalinlik: 1.8).rotationEffect(.degrees(acik ? 180 : 0))
                    }
                    .foregroundStyle(Color(r.murekkep))
                    .padding(.horizontal, 2).frame(height: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.bottom, 14)
        .overlay(alignment: .top) { Ayrac() }
        .overlay(alignment: .bottom) { Ayrac() }
        .padding(.top, 40)
    }

    /// `.konu-ipuclari li`: `--surface` kart (14 px köşe), solda eserden kırpım, yanında madde (16 px)
    private func tanima(_ eserler: [Eser]) -> some View {
        let r = tema.renkler
        return VStack(alignment: .leading, spacing: 12) {
            VurguEtiket("Resimde nasıl tanınır?", renk: r.murekkep2).padding(.top, 1)
            ForEach(Array(konu.tanima.enumerated()), id: \.offset) { i, metin in
                HStack(alignment: .center, spacing: 12) {
                    if let k = galeri.konuKirpimlari[konu.id]?.first(where: { $0.madde == i }) {
                        kirpim(k, eserler, metin).frame(width: 76).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    } else {
                        GaleriIkon(simge: .ara, boyut: 18, kalinlik: 1.6).foregroundStyle(Color(r.murekkep2)).frame(width: 24)
                    }
                    Text(metin).font(Yazi.sans(16)).cssSatir(.sans, 16, 24).foregroundStyle(Color(r.murekkep))
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.vertical, 12).padding(.leading, 12).padding(.trailing, 16)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color(r.yuzey)))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Color(r.kenar), lineWidth: 1))
            }
        }
        .padding(.top, 40)
    }

    /// `.konu-yol`: "Aynı hikâye, n kez", "Tümünü göster ›", not; zaman sırasıyla duraklar (yıl, 240 × 300 resim, ad)
    private func yol(_ eserler: [Eser]) -> some View {
        let r = tema.renkler
        return VStack(alignment: .leading, spacing: 0) {
            HStack {
                Etiket("Aynı hikâye, \(eserler.count) kez")
                Spacer()
                if !eserler.isEmpty {
                    Button { galeriAcik = true } label: {
                        HStack(spacing: 4) {
                            Text("Tümünü göster").font(Yazi.sans(14, agirlik: 500, stil: .subheadline))
                            GaleriIkon(simge: .ileri, boyut: 15, kalinlik: 1.7)
                        }
                        .foregroundStyle(Color(r.murekkep)).frame(height: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            Text("Zaman sırasıyla; kaydır, dokunup büyüt.").font(Yazi.sans(14, stil: .subheadline))
                .foregroundStyle(Color(r.murekkep3)).padding(.top, -2).padding(.bottom, 14)
            if eserler.isEmpty {
                Text("Bu konudaki eserlerin görseli bulunamadı.").font(Yazi.sans(13, stil: .footnote)).foregroundStyle(Color(r.murekkep2))
            } else {
                ScrollView(.horizontal) {
                    LazyHStack(alignment: .top, spacing: 16) {
                        ForEach(Array(eserler.enumerated()), id: \.offset) { i, e in
                            Button { eylem.ac(eserler, i) } label: {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text(e.tarih.isEmpty ? "—" : e.tarih).font(Yazi.sans(12, agirlik: 600, stil: .caption1)).tracking(0.48)
                                        .foregroundStyle(Color(r.murekkep2))
                                    resim.gorsel(e, 500).frame(width: 240, height: 300)
                                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                                        .shadow(color: .black.opacity(0.6 * 0.5), radius: 14, y: 10 - 7)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(resim.bilinenAd(e.sid)).font(Yazi.serif(19)).foregroundStyle(Color(r.murekkep))
                                        Text(e.gorunenAd).font(Yazi.sans(13, stil: .footnote)).foregroundStyle(Color(r.murekkep2))
                                            .lineLimit(2)
                                    }
                                    .multilineTextAlignment(.leading)
                                }
                                .frame(width: 240, alignment: .leading)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("\(resim.bilinenAd(e.sid)), \(e.gorunenAd) — büyüt")
                        }
                    }
                    .padding(.horizontal, BenOlcu.yan)
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
                .scrollIndicators(.hidden)
                .padding(.horizontal, -BenOlcu.yan)
            }
        }
        .padding(.top, 26)
        .overlay(alignment: .top) { Ayrac() }
        .padding(.top, 40)
    }
}

/// `.konu-ilk::first-letter`: ilk harf dört satır boyu, `--ink-2`; metin yanından akar
private struct IlkHarfliParagraf: View {
    let metin: String
    @Environment(TemaDeposu.self) private var tema

    var body: some View {
        let ilk = String(metin.prefix(1)), kalan = String(metin.dropFirst())
        (Text(ilk).font(Yazi.serif(56)).foregroundColor(Color(GaleriRenk.karis(tema.renkler.vurgu, tema.renkler.murekkep, 0.5)))
            + Text(kalan).font(Yazi.okuma(19)).foregroundColor(Color(tema.renkler.murekkep)))
            .cssSatir(.okuma, 19, 27.55)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// `konuGalerisiAc`: "Bütün resimler · n", konunun adı; iki sütunlu kırpmasız duvar
private struct KonuGalerisi: View {
    let baslik: String
    let eserler: [Eser]
    let resim: GaleriResim
    let ac: (Int) -> Void
    @Environment(\.dismiss) private var kapat
    @Environment(TemaDeposu.self) private var tema

    var body: some View {
        let r = tema.renkler
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Etiket("Bütün resimler · \(eserler.count)")
                        Text(baslik).font(Yazi.serif(30, stil: .title1)).foregroundStyle(Color(r.murekkep))
                    }
                    Spacer()
                    Button { kapat() } label: { GaleriIkon(simge: .kapat, boyut: 22, kalinlik: 1.6) }
                        .buttonStyle(YuvarlakDugme())
                        .accessibilityLabel("Kapat")
                }
                IkiSutunDuvar(eserler: eserler, resim: resim, ac: ac)
            }
            .padding(.horizontal, BenOlcu.yan).padding(.vertical, 20)
        }
        .background(Color(r.zemin).ignoresSafeArea())
        .environment(TemaDeposu.shared)
    }
}
