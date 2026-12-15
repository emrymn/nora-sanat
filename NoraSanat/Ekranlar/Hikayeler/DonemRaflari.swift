// Z8 · Hikâyeler yeni tasarımı (Atlas-Hikayeler-Claude paketi): dönem rafları paketin kitap rafıyla (`#books`, `.book`),
// liste sayfaları ve Kaydedilenler paketin `aside` listesiyle (`.item` satırları).
// Z4m · Hikâyeler'de dönem rafları ve liste sayfası. Tasarım: Gemini "Öneri A · Dönem Rafları & Tema Köprüleri"
// (Emre seçti; dal claude/tasarim-hikayeler, tasarim/hikayeler-oneri.html): her dönem yana kayan bir raf, başlığın
// yanında "Tümü (n) ›", rafın altında "Bu dönemin teması" köprüsü. Emre'nin eki: bütün hikâyeler için "Tümünü gör".
import NoraCekirdek
import SwiftUI

/// Bir dönem rafı: başlık ve alt satır, yana kayan kitaplar, altında o dönemin dizi bölümü
/// Emre: rafta en çok 5 hikâye; 5'ten fazlaysa başlığın yanında "Tümü (n)", değilse bağlantı yok
struct DonemRafi: View {
    static let enCok = 5

    let grup: HikayeRaflari.Grup<SanatciHikayesi, DiziBolumu>
    let kenar: CGFloat
    let ekran: CGFloat
    let ac: (String) -> Void
    let tumunuAc: () -> Void

    @Environment(TemaDeposu.self) private var tema
    @State private var depo = HikayeDeposu.shared

    var body: some View {
        let r = tema.renkler
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .lastTextBaseline, spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(grup.raf.ad)
                        .font(HikayeYazi.news(23, stil: .title2))
                        .tracking(-0.5)
                        .foregroundStyle(Color(r.murekkep))
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text(grup.raf.alt)
                        .font(HikayeYazi.outfit(12.5))
                        .foregroundStyle(Color(r.murekkep3))
                        .lineLimit(2)
                }
                Spacer(minLength: 6)
                if grup.hikayeler.count > Self.enCok {
                    HikayeTumuDugmesi(yazi: "Tümü (\(grup.hikayeler.count))", eylem: tumunuAc)
                        .accessibilityLabel("\(grup.raf.ad): tümü, \(grup.hikayeler.count) hikâye")
                        .accessibilityIdentifier("raf-tumu-\(grup.raf.rawValue)")
                }
            }
            .padding(.horizontal, kenar)
            .padding(.top, 22)

            HikayeKitapRafi(hikayeler: Array(grup.hikayeler.prefix(Self.enCok)), kenar: kenar, ekran: ekran, ac: ac)

            if let b = grup.tema {
                temaKoprusu(b)
                    .padding(.horizontal, kenar)
                    .padding(.bottom, 6)
            }
        }
    }

    /// "BU DÖNEMİN DİZİSİ · <DİZİ>": bölüm başlığı, solda ince pirinç çizgi (`.plate div` gibi)
    private func temaKoprusu(_ b: DiziBolumu) -> some View {
        let r = tema.renkler
        let diziAdi = depo.dizi(b.dizi)?.ad ?? "Dizi"
        return Button { ac(b.id) } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    HikayeKucukYazi(metin: "Bu dönemin dizisi · \(diziAdi)", boyut: 9.5, aralik: 1.6)
                        .lineLimit(1)
                    Text(b.baslik)
                        .font(HikayeYazi.news(19, stil: .title3))
                        .foregroundStyle(Color(r.murekkep))
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 4)
                HikayeIkon(simge: .sag, boyut: 19, kalinlik: 1.55)
                    .foregroundStyle(Color(r.murekkep2))
            }
            .padding(.vertical, 6)
            .padding(.leading, 13)
            .overlay(alignment: .leading) { Rectangle().fill(HikayeBoya.bagCizgisi).frame(width: 1) }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(HikayeBasma())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Dizi bölümünü aç")
        .accessibilityIdentifier("raf-tema-\(grup.raf.rawValue)")
    }
}

/// Bir rafın tamamı ya da "Sanatçı hikâyeleri › Tümü": `aside` listesi, istenirse dönem başlıklarıyla
struct HikayeListeSayfasi: View {
    let baslik: String
    let ust: String
    let gruplar: [(String?, [SanatciHikayesi])]
    let ac: (String) -> Void

    @Environment(TemaDeposu.self) private var tema
    @Environment(\.dismiss) private var kapat
    @State private var calar = HikayeCalari.shared
    @State private var depo = HikayeDeposu.shared

    var body: some View {
        let r = tema.renkler
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                Text(ust)
                    .font(HikayeYazi.outfit(14))
                    .foregroundStyle(Color(r.murekkep2))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
                    .padding(.bottom, 8)

                ForEach(Array(gruplar.enumerated()), id: \.offset) { _, g in
                    if let ad = g.0 {
                        HStack(alignment: .lastTextBaseline) {
                            Text(ad)
                                .font(HikayeYazi.news(22, stil: .title2))
                                .foregroundStyle(Color(r.murekkep))
                                .accessibilityAddTraits(.isHeader)
                            Spacer(minLength: 8)
                            HikayeKucukYazi(metin: "\(g.1.count)")
                        }
                        .padding(.top, 26)
                        .padding(.bottom, 2)
                    }
                    ForEach(g.1) { h in
                        let s = depo.satir(h)
                        HikayeSatirOgesi(kapak: s.kapak, yedek: s.kapakYedek, odak: depo.kapakOdagi(s, varsayilan: [50, 28]),
                                         ust: "\(s.sanatci) · \(s.okumaDk) dk",
                                         baslik: h.baslik,
                                         ilerleme: depo.yer(h.id).flatMap { $0.yarim ? $0.oran : nil },
                                         kimlik: "hikaye-\(h.id)") { ac(h.id) }
                    }
                }
                Color.clear.frame(height: calar.acik ? 110 : 50)
            }
            .padding(.horizontal, 22)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .top, spacing: 0) {
            HikayeSayfaBasi(baslik: baslik, geri: { kapat() }, geriEtiketi: "Hikâyelere dön")
        }
        .background(Color(r.zemin).ignoresSafeArea())
        .accessibilityIdentifier("hikaye-liste")
    }
}

/// Z8 · Kaydedilenler (`list(1)`): okurken sağ üstteki ayraçla kaydedilenler ("Sonra oku") ve sonundaki kalple
/// beğenilenler
struct HikayeKaydedilenler: View {
    let ac: (String) -> Void

    @Environment(TemaDeposu.self) private var tema
    @Environment(\.dismiss) private var kapat
    @State private var calar = HikayeCalari.shared
    @State private var depo = HikayeDeposu.shared

    var body: some View {
        let r = tema.renkler
        let kayitli = depo.sonraOkunacaklar
        let begenilen = depo.begenilenler
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                if kayitli.isEmpty && begenilen.isEmpty {
                    Text("Okurken sağ üstteki ayraca dokunarak hikâyeyi buraya ekleyebilirsin.")
                        .font(HikayeYazi.news(19, stil: .body))
                        .foregroundStyle(Color(r.murekkep2))
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 24)
                }
                if !kayitli.isEmpty {
                    bolum("Sonra oku", kayitli)
                }
                if !begenilen.isEmpty {
                    bolum("Beğendiklerim", begenilen)
                }
                Color.clear.frame(height: calar.acik ? 110 : 50)
            }
            .padding(.horizontal, 22)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .top, spacing: 0) {
            HikayeSayfaBasi(baslik: "Kaydedilenler", geri: { kapat() }, geriEtiketi: "Hikâyelere dön")
        }
        .background(Color(r.zemin).ignoresSafeArea())
        .accessibilityIdentifier("hikaye-kaydedilenler-sayfasi")
    }

    @ViewBuilder
    private func bolum(_ ad: String, _ l: [SanatciHikayesi]) -> some View {
        HStack(alignment: .lastTextBaseline) {
            Text(ad)
                .font(HikayeYazi.news(22, stil: .title2))
                .foregroundStyle(Color(tema.renkler.murekkep))
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            HikayeKucukYazi(metin: "\(l.count)")
        }
        .padding(.top, 22)
        .padding(.bottom, 2)
        ForEach(l) { h in
            let s = depo.satir(h)
            let ust = h.dizi != nil
                ? "\(depo.diziAdi(h) ?? "Dizi") · \(h.bolumSirasi.map { "\($0). bölüm" } ?? s.sanatci)"
                : "\(s.sanatci) · \(s.okumaDk) dk"
            HikayeSatirOgesi(kapak: s.kapak, yedek: s.kapakYedek, odak: depo.kapakOdagi(s, varsayilan: [50, 28]),
                             ust: ust, baslik: h.baslik,
                             ilerleme: depo.yer(h.id).flatMap { $0.yarim ? $0.oran : nil },
                             kimlik: "kayitli-\(h.id)") { ac(h.id) }
        }
    }
}
