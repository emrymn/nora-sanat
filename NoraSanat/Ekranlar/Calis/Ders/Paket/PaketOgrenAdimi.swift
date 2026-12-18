// Z22c · Öğren (Atlas-Claude-Dore 02-Calis: Ogren.html `go()`, `fit()`, `zoom()`, `contents()`, `step()`; Dersler.json).
// Her ders bir sayfa: iki eser (ayrıntı ya da tamamı), başlık, ana anlatım, hep açık ek metin ve kaynaklar. Sayfa her
// temada koyu; dersin tonu ve vurgu rengi beşli döngüden. Eski Öğren'in maddeleri, kanıtları ve başlıkları yok.
import NoraCekirdek
import SwiftUI
import UIKit

@MainActor
struct PaketOgrenAdimi: View {
    let model: PekistirmeModeli
    let b: DersBilgisi
    let donem: CalisDonemi
    let geri: () -> Void
    let bitir: () -> Void

    @Environment(TemaDeposu.self) private var tema
    @Environment(\.openURL) private var openURL
    @State private var konum = 0
    @State private var gorulen = 0
    @State private var yakin = true
    @State private var basladi = false
    @State private var gosterim: DersGosterimi?
    @State private var icindekiler = false

    private var hareketAz: Bool { tema.ayar.hareketAzaltilmis }
    private var dersler: [OgrenDersi] { donem.ogren }

    var body: some View {
        let toplam = dersler.count
        let i = min(konum, max(0, toplam - 1))
        let ders = dersler[i]
        let renk = OgrenDuzeni.renk(ders: i, donem: donem.sira)
        let vurgu = Color(RGBA(css: renk.vurgu) ?? RGBA(0.9, 0.72, 0.59))
        let ton = Color(RGBA(css: renk.ton) ?? RGBA(0.34, 0.21, 0.21))

        VStack(spacing: 0) {
            ust(i: i, toplam: toplam, vurgu: vurgu)
            ScrollViewReader { kaydir in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        Color.clear.frame(height: 0).id("bas")
                        ForEach(Array(ders.eserler.enumerated()), id: \.offset) { j, e in
                            cerceve(ders, j: j, e: e)
                        }
                        gorunumCizgisi(vurgu: vurgu)
                        makale(ders, vurgu: vurgu)
                            .id(i)
                            .transition(hareketAz ? .identity : .opacity.combined(with: .offset(y: 6)))
                    }
                }
                .scrollIndicators(.hidden)
                .onChange(of: konum) { _, _ in kaydir.scrollTo("bas", anchor: .top) }
            }
            alt(i: i, toplam: toplam)
        }
        .foregroundStyle(Color(red: 0.95, green: 0.93, blue: 0.92))
        .background {
            ZStack {
                LinearGradient(colors: [Color(red: 0.11, green: 0.1, blue: 0.1), Color(red: 0.08, green: 0.08, blue: 0.08)],
                               startPoint: .top, endPoint: UnitPoint(x: 0.5, y: 0.65))
                RadialGradient(colors: [ton.opacity(0.52), ton.opacity(0)], center: UnitPoint(x: 0.03, y: 0.51),
                               startRadius: 0, endRadius: 360)
                    .animation(hareketAz ? nil : .easeOut(duration: 0.4), value: i)
            }
            .ignoresSafeArea()
        }
        .environment(\.colorScheme, .dark)
        .accessibilityIdentifier("ders-ogren")
        .fullScreenCover(item: $gosterim) { g in
            Goruntuleyici(eserler: g.eserler, baslangic: g.baslangic).environment(tema)
        }
        .sheet(isPresented: $icindekiler) { icindekilerYapragi }
        .onAppear {
            guard !basladi else { return }
            basladi = true
            konum = CalisDersKurallari.kalinanYer(i: b.kayit.ogren.i, toplam: toplam)
            gorulen = DersAdimKurallari.gorulen(i: b.kayit.ogren.i, toplam: toplam)
            #if DEBUG
            Task {
                try? await Task.sleep(nanoseconds: 4_000_000_000)
                DersKarsilastirma.hazirYaz()
            }
            #endif
        }
    }

    // MARK: Üst ve alt çubuk

    private func ust(i: Int, toplam: Int, vurgu: Color) -> some View {
        HStack {
            Button(action: geri) {
                Text("‹ ÇALIŞ").font(Yazi.giris(11)).tracking(1).foregroundStyle(vurgu)
                    .frame(minWidth: 44, minHeight: 44, alignment: .leading)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Derse dön")
            Spacer(minLength: 8)
            Text(donem.akim)
                .font(Yazi.okuma(15, italik: true))
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            Button { icindekiler = true } label: {
                Text(OgrenDuzeni.sayac(i, adet: toplam)).font(Yazi.giris(13))
                    .foregroundStyle(Color(red: 0.82, green: 0.78, blue: 0.75))
                    .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Dersler, \(i + 1). ders, toplam \(toplam)")
            .accessibilityIdentifier("ogren-icindekiler")
        }
        .padding(.horizontal, 18)
    }

    private func alt(i: Int, toplam: Int) -> some View {
        HStack {
            Button { git(i - 1) } label: {
                Text("← Geri").font(Yazi.giris(14)).frame(minHeight: 44)
            }
            .buttonStyle(.plain)
            .opacity(i > 0 ? 1 : 0)
            .disabled(i == 0)
            .accessibilityHidden(i == 0)
            .accessibilityIdentifier("ogren-geri")
            Spacer()
            Button { ileri() } label: {
                Text(OgrenDuzeni.ileriYazisi(i, adet: toplam))
                    .font(Yazi.okuma(19, italik: true))
                    .foregroundStyle(Color(red: 0.95, green: 0.9, blue: 0.83))
                    .frame(minHeight: 44)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("ogren-ileri")
        }
        .padding(.horizontal, 22)
        .padding(.top, 3)
        .padding(.bottom, 8)
        .background(Color(red: 0.08, green: 0.08, blue: 0.08).ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Color.white.opacity(0.09).frame(height: 1) }
        .foregroundStyle(Color(red: 0.83, green: 0.8, blue: 0.77))
    }

    // MARK: Eserler (`figure`)

    private func cerceve(_ ders: OgrenDersi, j: Int, e: OgrenDersi.Eser) -> some View {
        let katalog = model.katalog
        let kayit = PaketEseri.eser(e.eser, katalog: katalog)
        let alt = OgrenDuzeni.altYazi(e)
        return VStack(alignment: .leading, spacing: 0) {
            Button {
                let liste = ders.eserler.compactMap { PaketEseri.eser($0.eser, katalog: katalog) }
                guard let kayit, !liste.isEmpty else { return }
                gosterim = DersGosterimi(eserler: liste, baslangic: liste.firstIndex { $0.anahtar == kayit.anahtar } ?? 0)
            } label: {
                OgrenCercevesi(eser: e, adres: PaketEseri.adres(e.eser, katalog: katalog), yakin: yakin, hareketAz: hareketAz)
            }
            .buttonStyle(.plain)
            .disabled(kayit == nil)
            .accessibilityLabel("\(e.eser.kisaAd), \(alt.sanatci)")
            .accessibilityHint(kayit == nil ? "" : "Eseri tam ekran açar")
            HStack(alignment: .firstTextBaseline) {
                Text(alt.sanatci)
                    .font(Yazi.okuma(16, italik: true))
                    .foregroundStyle(Color(red: 0.93, green: 0.91, blue: 0.88))
                    .lineLimit(2)
                Spacer(minLength: 6)
                Text(alt.yil.isEmpty ? "⤢" : "\(alt.yil)　⤢")
                    .font(Yazi.giris(12))
                    .foregroundStyle(Color(red: 0.75, green: 0.72, blue: 0.68))
            }
            .padding(.horizontal, 1)
            .padding(.top, 7)
            .padding(.bottom, 6)
            .accessibilityHidden(true)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 1)
    }

    /// `.line`: Eserlerin tamamı ↗ / Ayrıntılara dön ↙
    private func gorunumCizgisi(vurgu: Color) -> some View {
        let cizgi = LinearGradient(colors: [.clear, Color(red: 0.91, green: 0.85, blue: 0.77).opacity(0.27)],
                                   startPoint: .leading, endPoint: .trailing)
        return HStack(spacing: 12) {
            cizgi.frame(height: 1)
            Button {
                if hareketAz { yakin.toggle() } else { withAnimation(.timingCurve(0.23, 0.65, 0.25, 1, duration: 1.15)) { yakin.toggle() } }
            } label: {
                Text(OgrenDuzeni.gorunumYazisi(yakin: yakin)).font(Yazi.giris(14)).foregroundStyle(vurgu)
                    .frame(minHeight: 44)
            }
            .buttonStyle(.plain)
            .fixedSize()
            .accessibilityIdentifier("ogren-gorunum")
            cizgi.frame(height: 1).scaleEffect(x: -1)
        }
        .padding(.horizontal, 24)
    }

    // MARK: Metin (`article`)

    private func makale(_ ders: OgrenDersi, vurgu: Color) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(ders.baslik)
                .font(Yazi.okuma(32, italik: true))
                .foregroundStyle(Color(red: 1, green: 0.98, blue: 0.96))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 5)
                .padding(.bottom, 12)
                .accessibilityAddTraits(.isHeader)
            Text(ders.metin)
                .font(Yazi.okuma(18))
                .lineSpacing(5)
                .foregroundStyle(Color(red: 0.89, green: 0.87, blue: 0.86))
                .fixedSize(horizontal: false, vertical: true)
            // `.continued`: ek metin hep açık
            VStack(alignment: .leading, spacing: 8) {
                Text(ders.ekBaslik)
                    .font(Yazi.okuma(20, italik: true))
                    .foregroundStyle(vurgu)
                    .accessibilityAddTraits(.isHeader)
                ForEach(Array(ders.ekParagraflari.enumerated()), id: \.offset) { _, p in
                    Text(p)
                        .font(Yazi.okuma(18))
                        .lineSpacing(5)
                        .foregroundStyle(Color(red: 0.89, green: 0.87, blue: 0.86))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.vertical, 18)
            // `.refs`
            VStack(alignment: .leading, spacing: 0) {
                ForEach(ders.kaynaklar) { k in
                    Button {
                        if let u = k.url { openURL(u) }
                    } label: {
                        HStack(alignment: .firstTextBaseline, spacing: 0) {
                            Text(k.tur).font(Yazi.giris(12)).foregroundStyle(vurgu).frame(minWidth: 64, alignment: .leading)
                            Text("\(k.ad) ↗").font(Yazi.giris(13))
                                .foregroundStyle(Color(red: 0.9, green: 0.87, blue: 0.83))
                                .multilineTextAlignment(.leading)
                            Spacer(minLength: 0)
                        }
                        .padding(.vertical, 7)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(k.tur): \(k.ad)")
                    .accessibilityAddTraits(.isLink)
                }
            }
            .padding(.top, 9)
            .padding(.bottom, 14)
            .overlay(alignment: .top) { Color.white.opacity(0.13).frame(height: 1) }
        }
        .padding(.horizontal, 24)
        .padding(.top, 5)
        .padding(.bottom, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: İçindekiler (`contents()`)

    private var icindekilerYapragi: some View {
        NavigationStack {
            List {
                ForEach(Array(dersler.enumerated()), id: \.offset) { j, d in
                    Button {
                        icindekiler = false
                        git(j)
                    } label: {
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            Text(String(format: "%02d", j + 1)).font(Yazi.giris(13)).foregroundStyle(.secondary)
                            Text(d.baslik).font(Yazi.okuma(19)).foregroundStyle(.primary)
                        }
                    }
                    .accessibilityAddTraits(j == konum ? .isSelected : [])
                }
            }
            .navigationTitle(donem.akim)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Kapat") { icindekiler = false } }
            }
        }
        .presentationDetents([.medium, .large])
    }

    // MARK: Gezinme (`step()`)

    private func git(_ yeni: Int) {
        guard dersler.indices.contains(yeni) else { return }
        if hareketAz {
            konum = yeni
            yakin = true
        } else {
            withAnimation(.easeOut(duration: 0.48)) {
                konum = yeni
                yakin = true
            }
        }
    }

    /// İleri: ders ilk kez geçiliyorsa ilerleme yazılır; son derste adım biter
    private func ileri() {
        let toplam = dersler.count
        let son = konum >= toplam - 1
        let yeni = konum + 1
        if yeni > gorulen {
            gorulen = yeni
            Task {
                await model.dersAdimiIsle(akim: b.akim, adim: .ogren, gorulen: yeni, toplam: toplam)
                if son { bitir() }
            }
            if son { return }
        } else if son {
            bitir()
            return
        }
        git(konum + 1)
    }
}

/// Eser çerçevesi (`figure button`, en/boy 2,17): resim `fit()` kuralıyla yerleşir; ayrıntı ile tamamı arasında kayar
private struct OgrenCercevesi: View {
    let eser: OgrenDersi.Eser
    let adres: URL?
    let yakin: Bool
    let hareketAz: Bool
    @State private var resim: UIImage?
    @State private var bitti = false

    var body: some View {
        GeometryReader { g in
            let W = g.size.width, H = g.size.height
            ZStack(alignment: .topLeading) {
                Color(red: 0.07, green: 0.05, blue: 0.035)
                if let resim {
                    let w = resim.size.width * resim.scale, h = resim.size.height * resim.scale
                    let y = OgrenDuzeni.yerlesim(resim: (Double(w), Double(h)), cerceve: (Double(W), Double(H)),
                                                 odak: eser.odak, genislik: eser.genislik, yakin: yakin)
                    Image(uiImage: resim)
                        .resizable()
                        .frame(width: w * y.s, height: h * y.s)
                        .offset(x: y.x, y: y.y)
                } else if bitti {
                    PaketGorselYok(ad: eser.eser.kisaAd, sanatci: eser.eser.sanatciAdi)
                }
            }
            .frame(width: W, height: H, alignment: .topLeading)
            .clipped()
        }
        .aspectRatio(OgrenDuzeni.cerceveOrani, contentMode: .fit)
        .overlay(Rectangle().strokeBorder(Color(red: 0.87, green: 0.64, blue: 0.42).opacity(0.2), lineWidth: 1))
        .contentShape(Rectangle())
        .task(id: adres) {
            resim = nil
            bitti = false
            if let adres { resim = await GorselCozucu.shared.resim(adres, piksel: 1280) }
            bitti = true
        }
    }
}
