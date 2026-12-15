// Kaynak: Claude-Galeri paketi 01-Menu (Claude.txt, nav.js `openGallery`, nav.css `#switcher`, BolumSec.jpg, Menu.mp4).
// Sitede yok; uygulamaya özel (Z7a). Bölüm sekmeleri (hap şeridi) kalktı; dört bölüme bu menüden geçilir.
import NoraCekirdek
import SwiftUI

/// Menüde bir bölümün satırı: kapak, alt satır. Veriler `GaleriSekmesi`nden (gerçek katalog).
struct GaleriMenuSatiri: Identifiable {
    let bolum: GaleriBolumu
    let not: String
    let kapak: URL?
    var yedek: URL?
    var id: Int { bolum.rawValue }
}

/// `#switcher`: üstten inen panel ("Galeri" · ×), dört satır; seçili satır vurgu renginde ve işaretli, öbürleri ›.
/// Arkadaki sayfa (sekme çubuğu dahil) bulanıklaşıp kararır. Dışarıya, seçili satıra ya da ×'e dokununca kapanır.
/// Açılış 340 ms (.19,.7,.21,1), 26 pt yukarıdan; hareket azaltılmışsa birden.
struct GaleriMenusu: View {
    let secili: GaleriBolumu
    let satirlar: [GaleriMenuSatiri]
    /// nil: yalnız kapat
    let sec: (GaleriBolumu?) -> Void
    /// Z19: menünün altındaki "Görsel denetimi" (Emre'nin görselleri işaretleme aracı); nil ise satır yok.
    /// Çağrılınca menü kapanır, denetim menü kapandıktan sonra açılır (`GaleriSekmesi`).
    var denetim: (() -> Void)? = nil
    var denetimNotu = ""
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.accessibilityReduceMotion) private var sistemHareketAz
    @State private var acik = false
    @State private var kapaniyor = false

    private var sakin: Bool { HareketAzaltildi.mi(sistemHareketAz, tema) }

    var body: some View {
        let r = tema.renkler
        ZStack(alignment: .top) {
            // `::backdrop`: #281a10 %37 + bulanıklık 6
            ZStack {
                Rectangle().fill(.ultraThinMaterial)
                Color(red: 0x28 / 255, green: 0x1a / 255, blue: 0x10 / 255).opacity(r.koyu ? 0.5 : 0.37)
            }
            .ignoresSafeArea()
            .opacity(acik ? 1 : 0)
            .contentShape(Rectangle())
            .onTapGesture { kapat(nil) }
            .accessibilityHidden(true)

            panel
                .opacity(acik ? 1 : 0)
                .offset(y: acik ? 0 : -26)
        }
        .onAppear {
            withAnimation(sakin ? nil : .timingCurve(0.19, 0.7, 0.21, 1, duration: 0.34)) { acik = true }
        }
        .accessibilityAction(.escape) { kapat(nil) }
    }

    private var panel: some View {
        let r = tema.renkler
        return VStack(spacing: 0) {
            // `#switcher header`: 68 yükseklik, 26px Bodoni "Galeri", sağda ×
            HStack {
                Text("Galeri").font(Yazi.serif(26, stil: .title2)).foregroundStyle(Color(r.murekkep))
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Button { kapat(nil) } label: {
                    GaleriIkon(simge: .kapat, boyut: 20, kalinlik: 1.6)
                        .foregroundStyle(Color(r.murekkep))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Kapat")
            }
            .frame(minHeight: 68)
            .padding(.leading, 23).padding(.trailing, 12)
            VStack(spacing: 0) {
                ForEach(satirlar) { s in satir(s) }
                if denetim != nil { denetimSatiri }
            }
            .padding(.horizontal, 22).padding(.bottom, 19)
        }
        .frame(maxWidth: 470)
        .background {
            UnevenRoundedRectangle(cornerRadii: .init(bottomLeading: 22, bottomTrailing: 22), style: .continuous)
                .fill(Color(r.zemin))
                .shadow(color: Color(red: 0x29 / 255, green: 0x17 / 255, blue: 0).opacity(r.koyu ? 0.45 : 0.15), radius: 21, y: 8)
                .ignoresSafeArea(edges: .top)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Galeri bölümleri")
        .accessibilityAddTraits(.isModal)
    }

    /// `#switcher section button`: üst çizgi, en az 87 yükseklik, 16 aralık; kapak 55 × 63; ad 23px Bodoni (−0,6),
    /// alt satır 15px Newsreader italik; seçili `aria-current` (#954529) ve ✓, öbürleri ›
    private func satir(_ s: GaleriMenuSatiri) -> some View {
        let r = tema.renkler
        let bu = s.bolum == secili
        let renk = Color(bu ? r.vurgu : r.murekkep)
        return Button { kapat(s.bolum) } label: {
            HStack(spacing: 16) {
                UzakGorsel(url: s.kapak, icerik: .fill, yedek: s.yedek)
                    .frame(width: 55, height: 63)
                    .clipped()
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(s.bolum.ad).font(Yazi.serif(23, stil: .title3)).tracking(-0.6)
                        .foregroundStyle(renk)
                    Text(s.not).font(Yazi.okuma(15, italik: true, stil: .subheadline))
                        .foregroundStyle(Color(r.murekkep2))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .multilineTextAlignment(.leading)
                Group {
                    if bu {
                        Image(systemName: "checkmark").font(.system(size: 15, weight: .regular))
                    } else {
                        GaleriIkon(simge: .ileri, boyut: 17, kalinlik: 1.5)
                    }
                }
                .foregroundStyle(renk)
                .accessibilityHidden(true)
            }
            .frame(minHeight: 87)
            .overlay(alignment: .top) { Ayrac() }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(s.bolum.ad), \(s.not)")
        .accessibilityAddTraits(bu ? .isSelected : [])
    }

    /// Z19: bölüm satırlarından küçük, ayraçlı tek satır (tasarımın dört satırı değişmez)
    private var denetimSatiri: some View {
        let r = tema.renkler
        return Button {
            guard !kapaniyor else { return }
            denetim?()
            kapat(nil)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "checklist").font(.system(size: 15))
                Text("Görsel denetimi").font(Yazi.sans(15, stil: .subheadline))
                Spacer()
                if !denetimNotu.isEmpty {
                    Text(denetimNotu).font(Yazi.okuma(14, italik: true, stil: .footnote))
                }
                GaleriIkon(simge: .ileri, boyut: 14, kalinlik: 1.4)
            }
            .foregroundStyle(Color(r.murekkep2))
            .frame(minHeight: 48)
            .overlay(alignment: .top) { Ayrac() }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(denetimNotu.isEmpty ? "Görsel denetimi" : "Görsel denetimi, \(denetimNotu)")
    }

    private func kapat(_ b: GaleriBolumu?) {
        guard !kapaniyor else { return }
        kapaniyor = true
        if sakin {
            sec(b)
            return
        }
        withAnimation(.timingCurve(0.4, 0, 0.6, 1, duration: 0.2)) { acik = false }
        Task {
            try? await Task.sleep(nanoseconds: 200_000_000)
            sec(b)
        }
    }
}
