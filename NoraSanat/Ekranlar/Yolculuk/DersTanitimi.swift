// Kaynak: Atlas-Ders-Eser-Claude paketi, 01-Ders (BASLA.txt "Tasarım ve hareket" 1. madde, "Birleştirme kuralı";
// Ders.js `intro`, `pick`, `turnTo`, `picture`; Ders.css `.intro`, `.art`, `.caption`, `.thumbs`, `.info`, `footer`,
// `@keyframes hang/tile/sign/incoming/outgoing/depart/point`; Tanitim.jpg, Tanitim.mp4). Sitede yok; Z9a.
//
// Bölüm turunun sanatçı tanıtımı: kırpılmamış tablo (arkasında çizilen dallar), eserin adı, küçük görseller (seçim
// çerçevesi eserle birlikte kayar), sanatçının adı, yılları ve "Nasıl tanırım?", altta "Sanatçı n / N" ve "Sıradaki
// sanatçı". Tabloya dokununca ortak eser detayı (Z5d) seçili eserden doğrudan açılır; küçük görseller ve yana kaydırma
// ana tabloyu değiştirir. Veriler turun kendisinden (`TurKaydi.tanisma`); örnek içerik yok.
import NoraCekirdek
import SwiftUI

struct DersTanitimi: View {
    let model: PekistirmeModeli
    let tur: TurKaydi
    let durak: YolculukDuragi
    let seviye: BolumSeviyesi
    let kapat: () -> Void
    /// "Teste geç": tanıtımın kalanı atlanır, sorular açılır
    let testeGec: () -> Void
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketi
    @State private var secili = 0
    @State private var yon = 0
    @State private var acildi = false
    @State private var ayriliyor = false
    @State private var detay: DersEserAcilisi?
    @State private var tabloYeri: CGRect = .zero

    private var sakin: Bool { HareketAzaltildi.mi(sistemHareketi, tema) }
    private var t: TurKaydi.Tanisma? { tur.tanisma }
    private var sanatci: Sanatci? { t?.simdiki.flatMap(model.sanatci) }
    private var eserler: [Eser] {
        guard let t, let id = t.simdiki else { return [] }
        return t.gosterilen.compactMap { model.eser(id, $0) }
    }
    private var son: Bool { t.map { $0.konum + 1 >= $0.sira.count } ?? true }
    private var soruSayisi: Int { tur.oturum.kuyruk.count }
    private var eser: Eser? { eserler.indices.contains(secili) ? eserler[secili] : eserler.first }

    var body: some View {
        GeometryReader { g in
            let H = g.size.height + g.safeAreaInsets.top + g.safeAreaInsets.bottom
            let kisa = DersTasarimi.kisa(Double(H))
            let p = min(29, max(17, g.size.width * 0.056))
            let tabloH = CGFloat(DersTasarimi.tanitimTabloYuksekligi(ekran: Double(H),
                                                                     guvenli: Double(g.safeAreaInsets.top + g.safeAreaInsets.bottom)))
            ZStack {
                DersZemini(soru: false)
                ScrollView {
                    VStack(spacing: 0) {
                        ust.padding(.top, 9)
                        tablo(g.size.width - 2 * p, tabloH)
                            .padding(.top, kisa ? 7 : 13)
                            .modifier(Ayrilis(aktif: ayriliyor))
                        if let e = eser {
                            Text(e.gorunenAd)
                                .font(DersYazi.news(17, italik: true))
                                .foregroundStyle(DersRenk.alt)
                                .multilineTextAlignment(.center)
                                .lineLimit(3)
                                .padding(.top, kisa ? 12 : 18).padding(.bottom, kisa ? 7 : 10)
                                .id("ad-\(secili)")
                                .transition(.opacity.combined(with: .offset(y: 5)))
                                .dersBelirme(acildi, kayma: 10)
                                .modifier(Ayrilis(aktif: ayriliyor))
                        }
                        if eserler.count > 1 { kucukler(kisa).modifier(Ayrilis(aktif: ayriliyor)) }
                        if let s = sanatci {
                            bilgi(s, kisa: kisa).modifier(Ayrilis(aktif: ayriliyor))
                        }
                        Spacer(minLength: 0)
                        alt(kisa)
                            .padding(.top, kisa ? 12 : 18)
                            .padding(.bottom, 15)
                            .dersBelirme(acildi && !ayriliyor, kayma: ayriliyor ? -9 : 10)
                            .animation(sakin ? nil : ayriliyor ? .easeIn(duration: 0.32) : .ders(0.52, gecikme: 0.6), value: acildi)
                    }
                    .padding(.horizontal, p)
                    .frame(minHeight: g.size.height)
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .foregroundStyle(DersRenk.yazi)
        .environment(\.colorScheme, .light)
        .onAppear {
            if sakin { acildi = true } else { withAnimation(.ders(0.52, gecikme: 0.05)) { acildi = true } }
        }
        .dersEserDetayi($detay, model: model, tema: tema)
        .accessibilityIdentifier("tanisma")
    }

    // MARK: Üst

    private var ust: some View {
        let y = DersTasarimi.ustYazilar(akim: durak.akim, no: durak.no, bolumSayisi: durak.adet, seviye: seviye)
        return ZStack {
            VStack(spacing: 4) {
                DersEtiketi(yazi: y.ust)
                Text(y.alt).font(DersYazi.news(15, italik: true, stil: .subheadline)).foregroundStyle(DersRenk.murekkep)
            }
            .lineLimit(1).minimumScaleFactor(0.8)
            .padding(.horizontal, 92)
            .accessibilityElement(children: .combine)
            HStack {
                Button(action: kapat) {
                    DersCarpi().stroke(style: StrokeStyle(lineWidth: 1.55, lineCap: .round))
                        .frame(width: 21, height: 21).frame(width: 44, height: 44).contentShape(Rectangle())
                }
                .buttonStyle(DersBasma())
                .padding(.leading, -10)
                .accessibilityLabel("Haritaya dön")
                Spacer()
                if DersTasarimi.testeGecGorunur(son: son, soruSayisi: soruSayisi) {
                    Button { ayril(testeGec) } label: {
                        Text("Teste geç").font(DersYazi.news(16, italik: true)).frame(minHeight: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(DersBasma())
                    .padding(.trailing, -8)
                    .accessibilityHint("Kalan sanatçıları atlayıp sorulara geçer")
                }
            }
        }
        .foregroundStyle(DersRenk.murekkep)
        .frame(height: 48)
    }

    // MARK: Tablo

    /// `.art`: kırpılmamış tablo, arkasında dallar; dokununca eser detayı, yana kaydırınca öbür eser
    private func tablo(_ w: CGFloat, _ h: CGFloat) -> some View {
        ZStack {
            DersSusu(soru: false, sakin: sakin)
                .frame(width: w * 1.32)
                .frame(width: w, height: h)
            if let e = eser {
                Button { ac(e) } label: {
                    UzakGorsel(url: model.gorsel(e, 900), icerik: .fit, yedek: yedek(e))
                        .shadow(color: DersRenk.c("#271b1291"), radius: 11, y: 11)
                        .shadow(color: DersRenk.c("#311c1973"), radius: 2, y: 1)
                        .frame(width: w, height: h)
                        .contentShape(Rectangle())
                }
                .buttonStyle(DersBasma())
                .id(e.anahtar)
                .transition(sakin ? .opacity : .asymmetric(
                    insertion: .opacity.combined(with: .offset(x: 50 * CGFloat(yon))),
                    removal: .opacity.combined(with: .offset(x: -46 * CGFloat(yon)))))
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { tabloYeri = $0 }
                .accessibilityLabel("\(e.gorunenAd), eser detayını aç")
                .accessibilityAdjustableAction { y in sec(secili + (y == .increment ? 1 : -1)) }
            }
        }
        .frame(width: w, height: h)
        // `@keyframes hang`: yukarıdan inip açılarak asılır
        .mask(alignment: .top) {
            Rectangle()
                .frame(width: w * 1.4, height: acildi || sakin ? h * 1.44 : h * 0.08)
                .offset(y: -0.22 * h)
        }
        .opacity(acildi ? 1 : 0)
        .offset(y: acildi ? 0 : -18)
        .animation(sakin ? nil : .ders(0.87), value: acildi)
        .gesture(DragGesture(minimumDistance: 20).onEnded { v in
            if let a = DersTasarimi.kaydirma(dx: Double(v.translation.width), dy: Double(v.translation.height)) {
                sec(secili + a)
            }
        })
    }

    // MARK: Küçük görseller

    /// `.thumbs`: 41 × 50 görseller; seçim çerçevesi eserle birlikte kayar
    private func kucukler(_ kisa: Bool) -> some View {
        let en: CGFloat = kisa ? 34 : 41, boy: CGFloat = kisa ? 40 : 50, ara: CGFloat = 9
        let adim = en + ara
        return HStack(spacing: ara) {
            ForEach(Array(eserler.enumerated()), id: \.element.anahtar) { j, e in
                Button { sec(j) } label: {
                    UzakGorsel(url: model.gorsel(e, 240), icerik: .fill, yedek: yedek(e))
                        .frame(width: en, height: boy)
                        .clipShape(RoundedRectangle(cornerRadius: 3))
                        .opacity(j == secili ? 1 : 0.62)
                        .offset(y: j == secili && !sakin ? -2 : 0)
                        .frame(width: max(en, 44), height: max(boy, 44))
                        .frame(width: en)
                        .contentShape(Rectangle())
                }
                .buttonStyle(DersBasma())
                .opacity(acildi ? 1 : 0)
                .offset(y: acildi ? 0 : 14)
                .rotationEffect(.degrees(acildi ? 0 : -6))
                .animation(sakin ? nil : .ders(0.6, gecikme: 0.16 + Double(j) * 0.065), value: acildi)
                .accessibilityLabel(e.gorunenAd)
                .accessibilityAddTraits(j == secili ? .isSelected : [])
            }
        }
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 6)
                .stroke(DersRenk.cerceve, lineWidth: 1)
                .frame(width: en + 6, height: boy + 6)
                .offset(x: -3 + adim * CGFloat(secili))
                .animation(sakin ? nil : .ders(0.45), value: secili)
                .opacity(acildi ? 1 : 0)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .animation(sakin ? nil : .ders(0.32), value: secili)
    }

    // MARK: Künye

    /// `.info`: ✧ ayracı, ad (ilk sözcük italik), yıllar, "Nasıl tanırım?" ve metni
    private func bilgi(_ s: Sanatci, kisa: Bool) -> some View {
        let a = DersTasarimi.ad(s.ad)
        let ipucu = model.ipucu(s.id)
        let bas = min(43, max(30, (UIScreen.main.bounds.width) * 0.087))
        return VStack(spacing: 0) {
            ZStack {
                Rectangle().fill(DersRenk.cizgi).frame(height: 1)
                Text("✧").font(DersYazi.outfit(15)).foregroundStyle(DersRenk.altin)
                    .padding(.horizontal, 12)
                    .background(DersRenk.c("#f9f2e6"))
                    .scaleEffect(acildi || sakin ? 1 : 0.1)
                    .rotationEffect(.degrees(acildi || sakin ? 0 : -110))
                    .opacity(acildi ? 1 : 0)
                    .animation(sakin ? nil : .ders(0.83, gecikme: 0.13), value: acildi)
            }
            .accessibilityHidden(true)
            (Text(a.ilk.isEmpty ? "" : a.ilk + " ").font(DersYazi.news(bas, italik: true))
                + Text(a.kalan).font(DersYazi.bodoni(bas))
                + Text(a.ek.map { " " + $0 } ?? "").font(DersYazi.bodoni(bas)))
                .tracking(-1.2)
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .minimumScaleFactor(0.7)
                .padding(.top, kisa ? 12 : 20)
                // `@keyframes sign`: soldan yazılır gibi açılır
                .mask(alignment: .leading) {
                    GeometryReader { m in
                        Rectangle().frame(width: acildi || sakin ? m.size.width * 1.04 : 0)
                    }
                    .padding(.vertical, -10)
                }
                .animation(sakin ? nil : .ders(0.96, gecikme: 0.16), value: acildi)
                .accessibilityLabel(s.ad)
                .accessibilityAddTraits(.isHeader)
            Text(CevapYazilari.yillar(s))
                .font(DersYazi.news(15, italik: true))
                .foregroundStyle(DersRenk.murekkep)
                .padding(.top, kisa ? 4 : 7)
                .padding(.bottom, kisa ? 12 : 17)
                .dersBelirme(acildi)
                .animation(sakin ? nil : .ders(0.52, gecikme: 0.38), value: acildi)
            if !ipucu.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    DersEtiketi(yazi: "Nasıl tanırım?")
                        .dersBelirme(acildi)
                        .animation(sakin ? nil : .ders(0.52, gecikme: 0.47), value: acildi)
                    Text(ipucu)
                        .font(DersYazi.news(kisa ? 16 : 18))
                        .lineSpacing((kisa ? 16 : 18) * 0.31)
                        .foregroundStyle(DersRenk.yazi)
                        .fixedSize(horizontal: false, vertical: true)
                        .dersBelirme(acildi)
                        .animation(sakin ? nil : .ders(0.52, gecikme: 0.54), value: acildi)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.top, kisa ? 15 : 23)
    }

    // MARK: Alt

    /// `footer`: "Sanatçı n / N" ve çizgi; sağda "Sıradaki sanatçı" / "Teste başla"
    private func alt(_ kisa: Bool) -> some View {
        let konum = t?.konum ?? 0, toplam = t?.sira.count ?? 0
        let geriVar = (t?.gecmis.last).map { t?.sira.indices.contains($0) ?? false } ?? false
        return HStack(spacing: 12) {
            HStack(spacing: 6) {
                if geriVar {
                    Button { ayril { Task { await model.tanismaGeri() } } } label: {
                        Image(systemName: "chevron.left").font(.system(size: 14, weight: .light))
                            .frame(width: 30, height: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(DersBasma())
                    .padding(.leading, -8)
                    .accessibilityLabel("Önceki sanatçı")
                }
                VStack(alignment: .leading, spacing: 7) {
                    Text(DersTasarimi.sanatciSayaci(konum, toplam)).font(DersYazi.outfit(14))
                    DersCizgisi(konum: konum, toplam: toplam, genislik: 79)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(DersTasarimi.sanatciSayaci(konum, toplam))
            }
            .foregroundStyle(DersRenk.murekkep)
            Spacer(minLength: 0)
            DersDugmesi(yazi: DersTasarimi.tanitimDugmesi(son: son, soruSayisi: soruSayisi), kisa: kisa,
                        okKaymasi: ayriliyor && !sakin ? 12 : 0) {
                ayril { Task { await model.tanismaGec() } }
            }
            .accessibilityIdentifier("tanisma-gec")
        }
    }

    // MARK: Eylemler

    private func yedek(_ e: Eser) -> URL? {
        guard let k = model.katalog, let g = GorselAdresleri.secilen(e, kotuler: model.ilerleme?.kotuGorseller ?? [:]) else { return nil }
        return URL(string: k.gorsel.yedek(g))
    }

    /// `pick(j)`: küçük görsel ya da kaydırma ana tabloyu değiştirir (uçlarda sarar)
    private func sec(_ j: Int) {
        let k = DersTasarimi.secim(j, adet: eserler.count)
        guard k != secili else { return }
        Titresim.secim(acik: Titresim.acik(model.ilerleme))
        yon = DersTasarimi.yon(eski: secili, yeni: k)
        if sakin { secili = k } else { withAnimation(.ders(0.57)) { secili = k } }
    }

    /// Seçili eserden ortak eser detayı (bu sanatçının gösterilen eserleri)
    private func ac(_ e: Eser) {
        guard let s = sanatci else { return }
        Titresim.secim(acik: Titresim.acik(model.ilerleme))
        animasyonsuz {
            detay = DersEserAcilisi(eserler: eserler, sira: secili, sanatci: model.katalog?.bilinenAd(s.id) ?? s.ad,
                                    akim: s.akim, gizli: false, kaynak: tabloYeri == .zero ? nil : tabloYeri,
                                    donusAdi: "Derse dön")
        }
    }

    /// `turnTo`: sayfa 340 ms'de sola süzülüp silikleşir, sonra eylem
    private func ayril(_ eylem: @escaping () -> Void) {
        guard !ayriliyor else { return }
        if sakin { eylem(); return }
        withAnimation(.easeIn(duration: 0.34)) { ayriliyor = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.335) { eylem() }
    }
}

/// `@keyframes depart`: sola 28 pt, bulanık, silik
private struct Ayrilis: ViewModifier {
    let aktif: Bool
    func body(content: Content) -> some View {
        content.opacity(aktif ? 0 : 1).offset(x: aktif ? -28 : 0).blur(radius: aktif ? 2 : 0)
    }
}
