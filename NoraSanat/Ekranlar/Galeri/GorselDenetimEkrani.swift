// Sitede yok; uygulamaya özel (Z19, Emre 2026-12-15). Galeri menüsünün altındaki "Görsel denetimi"nden açılır.
// Kurallar ve dışa aktarma biçimleri: Paketler/NoraCekirdek/.../Galeri/GorselDenetimi.swift.
// Uygulama hiçbir görseli kendisi kaldırmaz, R2'ye yazmaz: işaretler telefonda durur, dosya olarak dışa aktarılır.
import NoraCekirdek
import SwiftUI

/// İşaretlerin telefondaki kaydı (Application Support/GorselDenetimi/gorsel_isaretleri.json; yedeklemeye girer)
@MainActor
@Observable
final class GorselIsaretDeposu {
    static let shared = GorselIsaretDeposu()

    private(set) var isaretler = GorselIsaretleri()
    private(set) var hata: String?
    private let klasor: URL

    init() {
        let destek = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        klasor = destek.appendingPathComponent("GorselDenetimi", isDirectory: true)
        if let d = try? Data(contentsOf: dosya) {
            do { isaretler = try GorselIsaretleri.coz(d) } catch {
                // Okunamayan dosyanın üstüne yazılmasın: kenara al
                hata = "İşaret dosyası okunamadı; eski dosya kenara alındı."
                try? FileManager.default.moveItem(at: dosya, to: klasor.appendingPathComponent("bozuk-\(Int(Date().timeIntervalSince1970)).json"))
            }
        }
    }

    private var dosya: URL { klasor.appendingPathComponent("gorsel_isaretleri.json") }

    /// Son bakılan görsel (yeniden açınca oradan sürer)
    var sonKimlik: String? {
        get { UserDefaults.standard.string(forKey: "gorselDenetimiSon") }
        set { UserDefaults.standard.set(newValue, forKey: "gorselDenetimiSon") }
    }

    @discardableResult
    func degistir(_ g: DenetimGorseli, _ p: GorselPuani?) -> GorselPuani? {
        let sonuc = isaretler.degistir(g, p)
        kaydet()
        return sonuc
    }

    private func kaydet() {
        do {
            try FileManager.default.createDirectory(at: klasor, withIntermediateDirectories: true)
            try isaretler.veri().write(to: dosya, options: .atomic)
            hata = nil
        } catch {
            hata = "İşaret kaydedilemedi."
        }
    }

    /// Dışa aktarılacak dosyalar (geçici klasöre yazılır, paylaşma sayfasına verilir)
    func disaAktar() throws -> [URL] {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd-HHmm"
        let k = FileManager.default.temporaryDirectory.appendingPathComponent("gorsel-isaretleri-\(f.string(from: Date()))", isDirectory: true)
        try FileManager.default.createDirectory(at: k, withIntermediateDirectories: true)
        let dosyalar: [(String, Data)] = [
            ("gorsel_isaretleri.csv", Data(isaretler.tumuCSV().utf8)),
            ("degistir.csv", Data(isaretler.degistirCSV().utf8)),
            ("cikarilacaklar.json", try isaretler.cikarJSON()),
            ("gorsel_isaretleri.json", try isaretler.veri()),
        ]
        return try dosyalar.map { ad, veri in
            let u = k.appendingPathComponent(ad)
            try veri.write(to: u, options: .atomic)
            return u
        }
    }
}

/// Z19b: eser detayındaki derece şeridi (Emre: "bu derecelendirme şeyleri yok"). Aynı kayıt; aynı düğme işareti kaldırır.
struct GorselDereceSeridi: View {
    let gorsel: DenetimGorseli
    var titresim = true
    @State private var depo = GorselIsaretDeposu.shared

    var body: some View {
        let secili = depo.isaretler.puan(gorsel.kimlik)
        HStack(spacing: 5) {
            ForEach(GorselPuani.allCases, id: \.self) { p in
                let bu = secili == p
                Button {
                    Titresim.secim(acik: titresim)
                    depo.degistir(gorsel, p)
                } label: {
                    Text(p.ad).font(Yazi.sans(12, agirlik: 600, stil: .caption1)).lineLimit(1).minimumScaleFactor(0.75)
                        .frame(maxWidth: .infinity, minHeight: 34)
                        .foregroundStyle(bu ? Color.white : p.renk)
                        .background(Capsule().fill(bu ? p.renk : p.renk.opacity(0.1)))
                        .overlay(Capsule().stroke(p.renk.opacity(bu ? 0 : 0.45), lineWidth: 1))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Görsel: \(p.ad)")
                .accessibilityAddTraits(bu ? .isSelected : [])
            }
        }
    }
}

/// Puanın rengi: üç iyi derece yeşilden sarıya, Değiştir turuncu, Çıkar kırmızı
extension GorselPuani {
    var renk: Color {
        switch self {
        case .cokIyi: return Color(red: 0.18, green: 0.55, blue: 0.34)
        case .iyi: return Color(red: 0.42, green: 0.62, blue: 0.30)
        case .orta: return Color(red: 0.72, green: 0.60, blue: 0.22)
        case .degistir: return Color(red: 0.85, green: 0.45, blue: 0.15)
        case .cikar: return Color(red: 0.75, green: 0.20, blue: 0.18)
        }
    }

    var simge: String {
        switch self {
        case .cokIyi: return "star.fill"
        case .iyi: return "hand.thumbsup"
        case .orta: return "minus.circle"
        case .degistir: return "arrow.triangle.2.circlepath"
        case .cikar: return "trash"
        }
    }
}

/// Bütün eser görsellerine tek tek bakıp işaretleme: görsel, künye, beş düğme. İşaretleyince sıradakine geçer.
/// Yana kaydırma (ya da ‹ ›) önceki ve sonraki; "Yalnız işaretsizler" açıksa sıradaki işaretsiz görsele atlar.
struct GorselDenetimEkrani: View {
    let galeri: GaleriKatalogu
    let il: Ilerleme
    @Environment(TemaDeposu.self) private var tema
    @Environment(\.dismiss) private var kapat
    @State private var depo = GorselIsaretDeposu.shared
    @State private var liste: [DenetimGorseli] = []
    @State private var sira = 0
    @State private var yalnizIsaretsiz = true
    @State private var sanatciSecici = false
    @State private var disaAktarma = false
    @State private var yakindan: Eser?
    @State private var surukleme: CGFloat = 0

    private var k: SiteKatalogu { galeri.katalog }
    private var simdiki: DenetimGorseli? { liste.indices.contains(sira) ? liste[sira] : nil }

    var body: some View {
        let r = tema.renkler
        VStack(spacing: 0) {
            ustSatir
            if let g = simdiki {
                gorsel(g)
                kunye(g)
                dugmeler(g)
                altSatir
            } else if liste.isEmpty {
                Spacer()
                ProgressView("Görseller hazırlanıyor…").font(Yazi.sans(15)).foregroundStyle(Color(r.murekkep2))
                Spacer()
            }
        }
        .background(Color(r.zemin).ignoresSafeArea())
        .task {
            guard liste.isEmpty else { return }
            let g = galeri, kotu = il.kotuGorseller
            let l = await Task.detached { GorselDenetimSirasi.liste(katalog: g.katalog, eserler: g.eserler, kotuler: kotu) }.value
            liste = l
            if let son = depo.sonKimlik, let i = l.firstIndex(where: { $0.kimlik == son }) { sira = i }
            else if let i = l.firstIndex(where: { depo.isaretler.puan($0.kimlik) == nil }) { sira = i }
        }
        .onChange(of: sira) { _, _ in depo.sonKimlik = simdiki?.kimlik }
        .sheet(isPresented: $sanatciSecici) {
            DenetimSanatciSecici(liste: liste, katalog: k, isaretler: depo.isaretler) { id in
                sanatciSecici = false
                if let i = GorselDenetimSirasi.sanatciBasi(liste, id) { sira = i }
            }
            .environment(tema)
        }
        .sheet(isPresented: $disaAktarma) {
            DenetimDisaAktarma(depo: depo, toplam: liste.count).environment(tema)
                .presentationDetents([.medium, .large])
        }
        .fullScreenCover(item: $yakindan) { e in
            Goruntuleyici(eserler: [e], baslangic: 0)
        }
    }

    // MARK: Parçalar

    private var ustSatir: some View {
        let r = tema.renkler
        let isaretli = depo.isaretler.kayitlar.count
        return HStack(spacing: 4) {
            Button { kapat() } label: {
                GaleriIkon(simge: .kapat, boyut: 20, kalinlik: 1.6).frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .accessibilityLabel("Kapat")
            VStack(spacing: 2) {
                Text("Görsel denetimi").font(Yazi.serif(21, stil: .headline))
                Text(liste.isEmpty ? " " : "\(sira + 1) / \(liste.count) · \(isaretli) işaretli")
                    .font(Yazi.sans(12, stil: .caption1)).monospacedDigit().foregroundStyle(Color(r.murekkep2))
            }
            .frame(maxWidth: .infinity)
            Button { disaAktarma = true } label: {
                Image(systemName: "square.and.arrow.up").font(.system(size: 18)).frame(width: 44, height: 44)
            }
            .accessibilityLabel("Dışa aktar")
        }
        .buttonStyle(.plain)
        .foregroundStyle(Color(r.murekkep))
        .padding(.horizontal, 8)
        .overlay(alignment: .bottom) {
            if let h = depo.hata {
                Text(h).font(Yazi.sans(12)).foregroundStyle(Color(r.yanlis)).offset(y: 16)
            }
        }
    }

    private func gorsel(_ g: DenetimGorseli) -> some View {
        let r = tema.renkler
        return ZStack(alignment: .topTrailing) {
            UzakGorsel(url: GorselAdresleri.url(g.mevcutUrl), icerik: .fit,
                       yedek: GorselAdresleri.url(k.gorsel.yedek(g.gorsel)))
                .id(g.kimlik)
            if let p = depo.isaretler.puan(g.kimlik) {
                Label(p.ad, systemImage: p.simge)
                    .font(Yazi.sans(13, agirlik: 600)).foregroundStyle(.white)
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(Capsule().fill(p.renk))
                    .padding(10)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(r.yuzey))
        .offset(x: surukleme)
        .contentShape(Rectangle())
        .onTapGesture(count: 2) { yakindan = g.eser }
        .gesture(
            DragGesture(minimumDistance: 20)
                .onChanged { d in if abs(d.translation.width) > abs(d.translation.height) { surukleme = d.translation.width * 0.4 } }
                .onEnded { d in
                    withAnimation(.easeOut(duration: 0.15)) { surukleme = 0 }
                    guard abs(d.translation.width) > 60, abs(d.translation.width) > abs(d.translation.height) else { return }
                    git(d.translation.width < 0 ? 1 : -1)
                }
        )
        .accessibilityLabel("\(g.eser.gorunenAd). İki kez dokununca yakından bakılır.")
        .accessibilityAddTraits(.isImage)
    }

    private func kunye(_ g: DenetimGorseli) -> some View {
        let r = tema.renkler
        let yil = g.eser.yil.map { String($0) } ?? g.eser.tarih
        return VStack(alignment: .leading, spacing: 3) {
            Text(k.bilinenAd(g.sanatciId) ?? g.sanatci).font(Yazi.sans(13, agirlik: 600, stil: .footnote))
                .foregroundStyle(Color(r.murekkep2))
            Text(g.eser.gorunenAd).font(Yazi.serif(20, stil: .title3)).foregroundStyle(Color(r.murekkep)).lineLimit(2)
            Text([yil, g.eser.muze, g.yerel ? g.kimlik : "yerel adı yok"].filter { !$0.isEmpty }.joined(separator: " · "))
                .font(Yazi.okuma(13, italik: true, stil: .footnote)).foregroundStyle(Color(r.murekkep3)).lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 18).padding(.top, 12)
    }

    private func dugmeler(_ g: DenetimGorseli) -> some View {
        let secili = depo.isaretler.puan(g.kimlik)
        return HStack(spacing: 6) {
            ForEach(GorselPuani.allCases, id: \.self) { p in
                let bu = secili == p
                Button { isaretle(g, p) } label: {
                    VStack(spacing: 4) {
                        Image(systemName: p.simge).font(.system(size: 17, weight: .medium))
                        Text(p.ad).font(Yazi.sans(12, agirlik: 600, stil: .caption1)).lineLimit(1).minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity, minHeight: 58)
                    .foregroundStyle(bu ? Color.white : p.renk)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(bu ? p.renk : p.renk.opacity(0.12)))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(p.renk.opacity(bu ? 0 : 0.5), lineWidth: 1))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(p.ad)
                .accessibilityAddTraits(bu ? .isSelected : [])
            }
        }
        .padding(.horizontal, 12).padding(.top, 14)
    }

    private var altSatir: some View {
        let r = tema.renkler
        return HStack(spacing: 8) {
            Button { git(-1) } label: { Image(systemName: "chevron.left").frame(width: 44, height: 44) }
                .accessibilityLabel("Önceki")
            Button { sanatciSecici = true } label: {
                Label("Sanatçı", systemImage: "person.crop.rectangle").font(Yazi.sans(14))
            }
            Spacer(minLength: 4)
            Toggle(isOn: $yalnizIsaretsiz) { Text("Yalnız işaretsizler").font(Yazi.sans(14)) }
                .toggleStyle(.button).tint(Color(r.vurgu))
            Spacer(minLength: 4)
            Button { git(1) } label: { Image(systemName: "chevron.right").frame(width: 44, height: 44) }
                .accessibilityLabel("Sonraki")
        }
        .buttonStyle(.plain)
        .foregroundStyle(Color(r.murekkep))
        .padding(.horizontal, 12).padding(.vertical, 8)
    }

    // MARK: Eylemler

    private func isaretle(_ g: DenetimGorseli, _ p: GorselPuani) {
        Titresim.secim(acik: Titresim.acik(il))
        let yeni = depo.degistir(g, p)
        // İşaret kaldırıldıysa aynı görselde kalınır; işaretlendiyse kısa bir an gösterilip sıradakine geçilir
        guard yeni != nil else { return }
        let kimlik = g.kimlik
        Task {
            try? await Task.sleep(nanoseconds: 220_000_000)
            guard simdiki?.kimlik == kimlik else { return }
            ilerle()
        }
    }

    /// İşaretten sonra: işaretsizler açıksa sıradaki işaretsiz, değilse bir sonraki
    private func ilerle() {
        if yalnizIsaretsiz {
            if let i = GorselDenetimSirasi.sonrakiIsaretsiz(liste, depo.isaretler, bas: sira) { sira = i }
        } else if sira + 1 < liste.count {
            sira += 1
        }
    }

    /// ‹ › ve yana kaydırma: her zaman komşu görsel (işaretliye geri dönüp düzeltebilmek için)
    private func git(_ adim: Int) {
        let yeni = sira + adim
        guard liste.indices.contains(yeni) else { return }
        sira = yeni
    }
}

/// Sanatçıya atlama: arama, her sanatçının işaretli / toplam görsel sayısı
private struct DenetimSanatciSecici: View {
    let liste: [DenetimGorseli]
    let katalog: SiteKatalogu
    let isaretler: GorselIsaretleri
    let sec: (String) -> Void
    @State private var sorgu = ""

    private struct Satir: Identifiable { let id: String; let ad: String; let akim: String; let toplam: Int; let isaretli: Int }

    private var satirlar: [Satir] {
        var sira: [String] = [], toplam: [String: Int] = [:], isaretli: [String: Int] = [:], akim: [String: String] = [:]
        for g in liste {
            if toplam[g.sanatciId] == nil { sira.append(g.sanatciId); akim[g.sanatciId] = g.akim }
            toplam[g.sanatciId, default: 0] += 1
            if isaretler.puan(g.kimlik) != nil { isaretli[g.sanatciId, default: 0] += 1 }
        }
        let l = sira.map { Satir(id: $0, ad: katalog.bilinenAd($0) ?? $0, akim: akim[$0] ?? "", toplam: toplam[$0] ?? 0,
                                 isaretli: isaretli[$0] ?? 0) }
        let s = sorgu.trimmingCharacters(in: .whitespaces)
        guard !s.isEmpty else { return l }
        return l.filter { $0.ad.localizedStandardContains(s) || $0.akim.localizedStandardContains(s) }
    }

    var body: some View {
        NavigationStack {
            List(satirlar) { s in
                Button { sec(s.id) } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(s.ad).font(Yazi.sans(16))
                            Text(s.akim).font(Yazi.sans(12)).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("\(s.isaretli) / \(s.toplam)").font(Yazi.sans(13)).monospacedDigit()
                            .foregroundStyle(s.isaretli == s.toplam ? Color.green : Color.secondary)
                    }
                }
                .foregroundStyle(.primary)
            }
            .searchable(text: $sorgu, prompt: "Sanatçı ya da akım")
            .navigationTitle("Sanatçıya git")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

/// Sayılar ve dosyalar: Değiştir → bul.py girdisi, Çıkar → cikarilan_gorseller.json anahtarları, hepsi → CSV ve JSON
private struct DenetimDisaAktarma: View {
    let depo: GorselIsaretDeposu
    let toplam: Int
    @State private var dosyalar: [URL] = []
    @State private var hata: String?

    var body: some View {
        let s = depo.isaretler.sayilar
        NavigationStack {
            List {
                Section {
                    ForEach(GorselPuani.allCases, id: \.self) { p in
                        HStack {
                            Label(p.ad, systemImage: p.simge).foregroundStyle(p.renk)
                            Spacer()
                            Text("\(s[p] ?? 0)").monospacedDigit()
                        }
                    }
                    HStack {
                        Text("İşaretsiz")
                        Spacer()
                        Text("\(max(0, toplam - depo.isaretler.kayitlar.count))").monospacedDigit().foregroundStyle(.secondary)
                    }
                }
                Section {
                    if !dosyalar.isEmpty {
                        ShareLink(items: dosyalar) { Label("Dört dosyayı paylaş", systemImage: "square.and.arrow.up") }
                    } else if let hata {
                        Text(hata).foregroundStyle(.red)
                    } else {
                        ProgressView()
                    }
                } footer: {
                    Text("degistir.csv: sanat-atlasi'de `bul.py calistir degistir.csv` girdisi. cikarilacaklar.json: "
                         + "data/cikarilan_gorseller.json'a eklenecek anahtarlar (elle). gorsel_isaretleri.csv: bütün "
                         + "işaretler ve puanlar. gorsel_isaretleri.json: telefondaki kaydın kopyası. Hiçbir görsel "
                         + "uygulamadan silinmez.")
                }
            }
            .navigationTitle("Dışa aktar")
            .navigationBarTitleDisplayMode(.inline)
        }
        .task {
            do { dosyalar = try depo.disaAktar() } catch { hata = "Dosyalar hazırlanamadı." }
        }
    }
}
