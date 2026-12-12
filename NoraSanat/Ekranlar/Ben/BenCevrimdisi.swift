// Kaynak: sanat-atlasi js/ekranlar/ayarlar.js (ayarlarSayfasi'ndaki data-test="devasa-indir" bölümü, devasaBilgisi,
// devasaGoster, devasaSil) @ a866b86
// Z3x: görünüş Neon'un Yön 2'si (yon-2.html "Görseller ve çevrimdışı"): "En büyük kopyalar" satırı, yüzde, 3 pt ilerleme
// çizgisi (süren pirinç, biten yeşil), İndir / İndirmeyi sürdür · Durdur · Telefondan sil; sitenin uzun açıklaması
// kartın altında dipnot. Davranış C5'teki gibi.
import NoraCekirdek
import SwiftUI

/// "En büyük kopyaları telefona indir" (C5). İndirme Swift'te (`CevrimdisiIndirici`); yazılar ve düğmeler sitenin
/// kurallarıyla (`CevrimdisiGorunum`), satırın özeti `CevrimdisiOzeti`.
struct BenCevrimdisi: View {
    let depo: BenDeposu
    @State private var silOnay = false
    /// Nora-Inceleme 06: eklenecek paket ve gereken ek alan
    @State private var aday: CevrimdisiPaket?
    @State private var ekAlan: Double?
    @State private var bosAlan: Double?
    @State private var silinecek: CevrimdisiPaket?
    @Environment(TemaDeposu.self) private var tema
    private var ind: CevrimdisiIndirici { CevrimdisiIndirici.shared }

    private var koleksiyon: Set<String> {
        Set(KoleksiyonKurallari.dogrula(depo.il?[alan: "koleksiyon"]).map(\.a))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let l = ind.liste, let g = ind.gorunum {
                if !ind.paketler.isEmpty {
                    if l.telefonAdresleri.isEmpty {
                        AyarKarti { AyarSatiri(simge: .indir, ad: "Seçili paketler", alt: "İndirilecek görsel yok") }
                    } else {
                        kart(l, g)
                    }
                    paketListesi
                }
                paketSecimi
            } else {
                AyarKarti { AyarSatiri(simge: .indir, ad: "Görseller", alt: "Hesaplanıyor…") }
            }
        }
        .task(id: depo.katalog != nil) {
            guard let k = depo.katalog else { return }
            ind.baslat()
            bosAlan = CevrimdisiIndirici.bosAlan
            await ind.hazirla(k, koleksiyon: koleksiyon)
            #if DEBUG
            // CI: -cevrimdisiIndir -cevrimdisiParca 2 → küçük bir parça gerçekten iner
            if CommandLine.arguments.contains("-cevrimdisiIndir") { ind.indir() }
            #endif
        }
        .task(id: aday) {
            ekAlan = nil
            guard let aday else { return }
            ekAlan = await ind.ekAlan(aday)
            bosAlan = CevrimdisiIndirici.bosAlan
        }
        .alert("İndirilen bütün görseller telefondan silinsin mi? Görüntüleyici internet varken yine indirir.", isPresented: $silOnay) {
            Button("Vazgeç", role: .cancel) {}
            Button("Sil", role: .destructive) { Task { await ind.sil() } }
        }
        .alert(silinecek.map { "\($0.ad) paketi silinsin mi?" } ?? "",
               isPresented: Binding(get: { silinecek != nil }, set: { if !$0 { silinecek = nil } }),
               presenting: silinecek) { p in
            Button("Vazgeç", role: .cancel) {}
            Button("Sil", role: .destructive) { Task { await ind.paketSil(p) } }
        } message: { _ in
            Text("Başka bir pakette de olan görseller telefonda kalır.")
        }
    }

    // MARK: Paketler (Nora-Inceleme 06)

    /// İndirilen paketler: ad, telefondaki oran ve tahmini boy, Sil
    private var paketListesi: some View {
        let r = tema.renkler
        return AyarKarti {
            ForEach(Array(ind.paketler.enumerated()), id: \.element.id) { i, p in
                if i > 0 { AyarCizgisi() }
                let b = ind.paketBilgisi[p.id]
                AyarSatiri(simge: .indir, ad: p.ad,
                           alt: b.map { "\(CevrimdisiOzeti.binlik($0.telefonda)) / \(CevrimdisiOzeti.binlik($0.hepsi)) görsel · ≈ \(CevrimdisiGorunum.gb($0.bayt)) GB" }
                               ?? "Hesaplanıyor…") {
                    Button("Sil") { silinecek = p }
                        .buttonStyle(CamHap(tehlike: true))
                        .disabled(ind.mesgul)
                        .accessibilityLabel("\(p.ad) paketini sil")
                }
            }
            if ind.mesgul {
                Text("Paket silmek için önce indirmeyi durdur.")
                    .font(Yazi.sans(12, stil: .caption1)).foregroundStyle(Color(r.murekkep2))
                    .padding(.horizontal, 16).padding(.bottom, 12)
            }
        }
    }

    /// "Neyi indirmek istersin?": Koleksiyonum, bir dönem ya da tüm arşiv; ek alan, boş yer ve Wi-Fi işlemden önce
    private var paketSecimi: some View {
        let r = tema.renkler
        let akimlar = (depo.katalog?.akimlar ?? []).filter { a in depo.katalog?.sanatcilar.contains { $0.akim == a.ad } == true }
        let donem: String? = { if case .donem(let a) = aday { return a }; return nil }()
        let kolSayi = koleksiyon.count
        return VStack(alignment: .leading, spacing: 0) {
            AyarKarti {
                VStack(alignment: .leading, spacing: 10) {
                    Text(ind.paketler.isEmpty ? "Neyi indirmek istersin?" : "Paket ekle")
                        .font(Yazi.sans(15, agirlik: 600)).foregroundStyle(Color(r.murekkep))
                    SecenekSatiri(ad: "Koleksiyonum",
                                  aciklama: kolSayi == 0 ? "Koleksiyonun boş" : "\(kolSayi) eser",
                                  secili: aday == .koleksiyon) { aday = .koleksiyon }
                        .disabled(kolSayi == 0 || ind.paketler.contains(.koleksiyon))
                    Menu {
                        ForEach(akimlar) { a in
                            Button(a.ad) { aday = .donem(a.ad) }
                                .disabled(ind.paketler.contains(.donem(a.ad)))
                        }
                    } label: {
                        SecenekSatiri(ad: "Dönem seç", aciklama: donem ?? "Bir akımın bütün eserleri",
                                      secili: donem != nil) {}
                            .allowsHitTesting(false)
                    }
                    SecenekSatiri(ad: "Tüm arşiv",
                                  aciklama: ind.paketler.contains(.hepsi) ? "İndirildi" : "Bütün görseller (çok yer kaplar)",
                                  secili: aday == .hepsi) { aday = .hepsi }
                        .disabled(ind.paketler.contains(.hepsi))
                    AyarCizgisi().padding(.vertical, 4)
                    AnahtarSatiri(simge: .indir, ad: "Yalnız Wi-Fi",
                                  acik: Binding(get: { ind.yalnizWifi }, set: { ind.yalnizWifiKoy($0) }))
                        .padding(.horizontal, -16)
                    if let aday {
                        let yetmez = (ekAlan ?? 0) > (bosAlan ?? .infinity)
                        HStack {
                            Text("Ek alan").foregroundStyle(Color(r.murekkep2))
                            Spacer()
                            Text(ekAlan.map { "≈ " + Self.boyut($0) } ?? "Hesaplanıyor…").monospacedDigit()
                                .foregroundStyle(Color(yetmez ? r.yanlisIkon : r.murekkep))
                        }
                        .font(Yazi.sans(14))
                        if let bosAlan {
                            Text("Cihazda \(Self.boyut(bosAlan)) boş yer var.")
                                .font(Yazi.sans(12.5, stil: .footnote)).foregroundStyle(Color(r.murekkep2))
                        }
                        Button("\(aday.ad) görsellerini indir") {
                            let p = aday
                            self.aday = nil
                            Task { await ind.paketEkle(p) }
                        }
                        .buttonStyle(BirincilHap())
                        .disabled(ekAlan == nil || yetmez)
                        .padding(.top, 4)
                    }
                }
                .padding(16)
            }
            AyarDipnotu("Paketler yalnız görselleri içerir; ses kayıtları dahil değildir. İki pakette ortak olan görsel bir kez iner.")
        }
    }

    /// Bayt → "320 MB" ya da "8,2 GB"
    static func boyut(_ b: Double) -> String {
        b < 1e9 ? "\(max(1, Int((b / 1e6).rounded()))) MB" : "\(CevrimdisiGorunum.gb(b)) GB"
    }

    private func kart(_ l: CevrimdisiListe, _ g: CevrimdisiGorunum) -> some View {
        let r = tema.renkler
        let o = CevrimdisiOzeti(liste: l, telefonda: ind.telefonda, durum: ind.durum)
        let mesaj = ind.silindi && ind.durum == nil ? "Silindi." : g.mesaj
        let tur: CevrimdisiGorunum.Tur = ind.silindi && ind.durum == nil ? .tamam : g.mesajTuru
        return VStack(alignment: .leading, spacing: 0) {
            AyarKarti {
                AyarSatiri(simge: .indir, ad: "Seçili paketler", alt: o.altYazi) {
                    SagDeger(metin: o.yuzdeYazisi, renk: o.tamam ? \TemaRenkleri.dogruIkon : \TemaRenkleri.pirinc)
                        .accessibilityLabel("Yüzde \(o.yuzde)")
                }
                VStack(alignment: .leading, spacing: 12) {
                    InceIlerleme(oran: o.oran, tamam: o.tamam)
                        .accessibilityElement()
                        .accessibilityLabel("İndirme")
                        .accessibilityValue("\(o.telefonda) / \(o.hepsi)")
                    // Satır yetmezse düğmeler alt alta
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 8) { dugmeler(g, o) }
                        VStack(alignment: .leading, spacing: 8) { dugmeler(g, o) }
                    }
                    if !mesaj.isEmpty {
                        // .mesaj: .hata --wrong-ikon, .tamam --right-ikon
                        Text(mesaj)
                            .font(Yazi.sans(12.5, agirlik: 500, stil: .footnote))
                            .foregroundStyle(Color(tur == .hata ? r.yanlisIkon : tur == .tamam ? r.dogruIkon : r.murekkep2))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.horizontal, 16).padding(.bottom, 16)
            }
            AyarDipnotu(g.bilgi)
        }
    }

    @ViewBuilder
    private func dugmeler(_ g: CevrimdisiGorunum, _ o: CevrimdisiOzeti) -> some View {
        if g.indir {
            Button(o.telefonda > 0 && !o.tamam ? "İndirmeyi sürdür" : "İndir") { ind.indir() }
                .buttonStyle(CamHap())
                .disabled(g.indirKapali)
        }
        if g.durdur { Button("Durdur") { ind.durdur() }.buttonStyle(CamHap()) }
        if g.sil { Button("Hepsini sil") { silOnay = true }.buttonStyle(CamHap(tehlike: true)) }
    }
}
