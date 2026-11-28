// Z4m · Hikâyeler'de dönem rafları ve liste sayfası. Tasarım: Gemini "Öneri A · Dönem Rafları & Tema Köprüleri"
// (Emre seçti; dal claude/tasarim-hikayeler, tasarim/hikayeler-oneri.html): her dönem yana kayan bir raf, başlığın
// yanında "Tümü (n) ›", rafın altında "Bu dönemin teması" köprüsü. Emre'nin eki: bütün hikâyeler için "Tümünü gör".
import NoraCekirdek
import SwiftUI

/// Bir dönem rafı: başlık + "Tümü (n)", yana kayan hikâye kutuları, altında o dönemin tema bölümü
/// Emre: rafta en çok 5 hikâye; 5'ten fazlaysa başlığın yanında "Tümünü göster", değilse bağlantı yok
struct DonemRafi: View {
    static let enCok = 5

    let grup: HikayeRaflari.Grup<SanatciHikayesi, DiziBolumu>
    let kartGenisligi: CGFloat
    let ac: (String) -> Void
    let tumunuAc: () -> Void

    @Environment(TemaDeposu.self) private var tema
    @State private var depo = HikayeDeposu.shared

    var body: some View {
        let c = HikayeRenk(r: tema.renkler)
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(grup.raf.ad)
                        .font(Yazi.serif(21, agirlik: 500))
                        .foregroundStyle(c.yazi)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text(grup.raf.alt)
                        .font(Yazi.sans(12.5))
                        .foregroundStyle(c.yazi3)
                        .lineLimit(1)
                }
                Spacer(minLength: 6)
                if grup.hikayeler.count > Self.enCok {
                Button(action: tumunuAc) {
                    HStack(spacing: 3) {
                        Text("Tümünü göster")
                        Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold))
                    }
                    .font(Yazi.sans(13, agirlik: 600))
                    .foregroundStyle(c.pirinc)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(grup.raf.ad): tümü, \(grup.hikayeler.count) hikâye")
                .accessibilityIdentifier("raf-tumu-\(grup.raf.rawValue)")
                }
            }
            .padding(.horizontal, 22)

            ScrollView(.horizontal) {
                LazyHStack(alignment: .top, spacing: 14) {
                    ForEach(grup.hikayeler.prefix(Self.enCok)) { h in
                        HikayeKutusu(hikaye: h, ac: ac).frame(width: kartGenisligi)
                    }
                }
                .scrollTargetLayout()
                .padding(.horizontal, 22)
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollIndicators(.hidden)
            .padding(.top, 10)

            if let b = grup.tema {
                temaKoprusu(b, c)
                    .padding(.horizontal, 22)
                    .padding(.top, 16)
            }
        }
        .padding(.bottom, 30)
    }

    /// "BU DÖNEMİN TEMASI · <TEMA>": bölüm başlığı, solda pirinç çizgi
    private func temaKoprusu(_ b: DiziBolumu, _ c: HikayeRenk) -> some View {
        let temaAdi = depo.dizi(b.dizi)?.ad ?? "Tema"
        return Button { ac(b.id) } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("BU DÖNEMİN TEMASI · \(temaAdi.uppercased(with: Locale(identifier: "tr_TR")))")
                        .font(Yazi.sans(10.5, agirlik: 600))
                        .tracking(1.2)
                        .foregroundStyle(c.pirinc)
                        .lineLimit(1)
                    Text(b.baslik)
                        .font(Yazi.serif(16, agirlik: 500))
                        .foregroundStyle(c.yazi)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(c.yazi3)
            }
            .padding(.vertical, 13)
            .padding(.leading, 16)
            .padding(.trailing, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(c.yuzey))
            .overlay(alignment: .leading) {
                UnevenRoundedRectangle(topLeadingRadius: 12, bottomLeadingRadius: 12, style: .continuous)
                    .fill(c.pirinc)
                    .frame(width: 3)
            }
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(c.kenar, lineWidth: 1))
            .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Tema bölümünü aç")
        .accessibilityIdentifier("raf-tema-\(grup.raf.rawValue)")
    }
}

/// Bir rafın tamamı ya da "Tümünü gör": iki sütunlu ızgara, istenirse dönem başlıklarıyla
struct HikayeListeSayfasi: View {
    let baslik: String
    let ust: String
    let gruplar: [(String?, [SanatciHikayesi])]
    let ac: (String) -> Void

    @Environment(TemaDeposu.self) private var tema
    @Environment(\.dismiss) private var kapat
    @State private var calar = HikayeCalari.shared
    @State private var depo = HikayeDeposu.shared

    private let sutunlar = [GridItem(.flexible(), spacing: 14, alignment: .top),
                            GridItem(.flexible(), spacing: 14, alignment: .top)]

    private var ilk: SanatciHikayesi? { gruplar.first?.1.first }

    var body: some View {
        let c = HikayeRenk(r: tema.renkler)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(baslik)
                    .font(Yazi.okuma(31, agirlik: 600, stil: .largeTitle))
                    .tracking(-0.62)
                    .foregroundStyle(c.yazi)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 64)
                Text(ust)
                    .font(Yazi.giris(15))
                    .foregroundStyle(c.yazi2)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
                    .padding(.bottom, 18)

                ForEach(Array(gruplar.enumerated()), id: \.offset) { _, g in
                    if let ad = g.0 {
                        HStack(alignment: .firstTextBaseline) {
                            Text(ad).font(Yazi.serif(19, agirlik: 500)).foregroundStyle(c.yazi)
                                .accessibilityAddTraits(.isHeader)
                            Spacer(minLength: 8)
                            Text("\(g.1.count)").font(Yazi.sans(12.5)).foregroundStyle(c.yazi3)
                        }
                        .padding(.top, 14)
                        .padding(.bottom, 12)
                    }
                    LazyVGrid(columns: sutunlar, alignment: .leading, spacing: 22) {
                        ForEach(g.1) { h in HikayeKutusu(hikaye: h, ac: ac) }
                    }
                    .padding(.bottom, 18)
                }
                Color.clear.frame(height: calar.acik ? 96 : 24)
            }
            .padding(.horizontal, 22)
        }
        .scrollIndicators(.hidden)
        // Emre: öteki Hikâyeler sayfaları gibi hale ve dönem deseni (ilk hikâyenin kapağından ve döneminden)
        .background(SayfaZemini(donem: ilk.flatMap { depo.donem($0.id) },
                                tablo: ilk.flatMap { depo.kucukAdres($0.kapakQid, sanatci: $0.id, genislik: 400) },
                                alan: .hikayeler))
        .overlay(alignment: .topLeading) {
            Button { kapat() } label: { HikayeIkon(simge: .geri, boyut: 20, kalinlik: 1.8) }
                .buttonStyle(HikayeCamDugme())
                .accessibilityLabel("Hikâyelere dön")
                .padding(.horizontal, 14)
                .padding(.top, 4)
        }
        .accessibilityIdentifier("hikaye-liste")
    }
}
