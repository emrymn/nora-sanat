// Kaynak: sanat-atlasi js/kunye.js (oynatmaOturumu, sesDosyasi, sesSec, oku, sesGelmedi) @ a866b86
import AVFoundation
import NoraCekirdek
import os

/// "Dinle" düğmeleri (Bugün'ün sonu, sanatçı künyesi) için tek ses: adın kaydı varsa o, yoksa telefonun o dildeki sesi.
/// Site gibi ses oturumu "oynatma" türündedir: sessiz moddayken de duyulur. Aynı sanatçıya ikinci dokunuş durdurur.
/// Z4 (Emre: "sanatçıların ismini dinle kısmı çalışmıyor"): kayıt açılamaz ya da 4 sn içinde çalmaya başlamazsa düğme
/// sessiz kalıyordu. Artık telefonun sesiyle okunur (sitede dosya yoksa okunan yol) ve nedeni günlüğe yazılır
/// (Xcode konsolu, alt sistem "nora.adokuyucu").
@MainActor
final class AdOkuyucu {
    static let shared = AdOkuyucu()
    private let sentez = AVSpeechSynthesizer()
    private var oynatici: AVPlayer?
    private var calan: String?
    private var gozcu: NSKeyValueObservation?
    private var bekci: Task<Void, Never>?
    private let gunluk = Logger(subsystem: "nora.adokuyucu", category: "dinle")

    func oku(id: String, ad: String, kunye k: JSONDeger?) {
        // Aynı ad hâlâ çalıyorsa ikinci dokunuş durdurur; bitmişse yeniden okur
        let caliyor = calan == id && (sentez.isSpeaking || (oynatici?.rate ?? 0) > 0)
        durdur()
        if caliyor { return }
        oturumuAc()
        calan = id
        guard let uzanti = GaleriKatalogu.sesUzantisi(k) else {
            konus(ad, dil: k?["dil"]?.metin)
            return
        }
        let url = SiteVerisi.site.appendingPathComponent("gorseller/ses/\(id).\(uzanti)")
        let oge = AVPlayerItem(url: url)
        let p = AVPlayer(playerItem: oge)
        p.automaticallyWaitsToMinimizeStalling = false
        oynatici = p
        let dil = k?["dil"]?.metin
        gozcu = oge.observe(\.status) { [weak self] o, _ in
            guard o.status == .failed else { return }
            let neden = o.error?.localizedDescription ?? "bilinmiyor"
            Task { @MainActor in self?.yedege(id: id, ad: ad, dil: dil, neden: "açılamadı: \(neden)") }
        }
        p.play()
        // Kayıt kısa (1–3 sn): 4 sn içinde hiç ilerlemediyse çalmıyor demektir
        bekci = Task { [weak self] in
            try? await Task.sleep(for: .seconds(4))
            guard !Task.isCancelled, let self, self.oynatici === p, p.currentTime().seconds < 0.05 else { return }
            self.yedege(id: id, ad: ad, dil: dil, neden: "çalmadı (durum \(p.timeControlStatus.rawValue), \(url.lastPathComponent))")
        }
    }

    func durdur() {
        bekci?.cancel()
        bekci = nil
        gozcu = nil
        oynatici?.pause()
        oynatici = nil
        if sentez.isSpeaking { sentez.stopSpeaking(at: .immediate) }
        calan = nil
    }

    /// Kayıt çalmadıysa telefonun sesiyle okur
    private func yedege(id: String, ad: String, dil: String?, neden: String) {
        guard calan == id else { return }
        gunluk.error("\(id, privacy: .public): kayıt \(neden, privacy: .public); telefonun sesiyle okunuyor")
        bekci?.cancel()
        gozcu = nil
        oynatici?.pause()
        oynatici = nil
        konus(ad, dil: dil)
    }

    private func konus(_ ad: String, dil: String?) {
        let soz = AVSpeechUtterance(string: GaleriKatalogu.okunacakAd(ad))
        soz.voice = Self.sesSec(dil)
        // sitenin u.rate = 0.85'i (Web'de 1 olağan hız; AVSpeech'te olağan hız 0.5)
        soz.rate = AVSpeechUtteranceDefaultSpeechRate * 0.85
        sentez.speak(soz)
    }

    /// iOS 17+ `navigator.audioSession.type = 'playback'`
    private func oturumuAc() {
        let o = AVAudioSession.sharedInstance()
        do {
            try o.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
            try o.setActive(true)
        } catch {
            gunluk.error("ses oturumu açılamadı: \(error.localizedDescription, privacy: .public)")
        }
    }

    /// `sesSec`: dil koduna ("nl") uyan ses ("nl-NL", "nl-BE"); önce telefonun dilindeki bölge, sonra daha kaliteli olan
    private static func sesSec(_ dil: String?) -> AVSpeechSynthesisVoice? {
        guard let dil = dil?.lowercased(), !dil.isEmpty else { return nil }
        let uyan = AVSpeechSynthesisVoice.speechVoices().filter {
            $0.language.lowercased().replacingOccurrences(of: "_", with: "-").split(separator: "-").first.map(String.init) == dil
        }
        let varsayilan = AVSpeechSynthesisVoice(language: dil)
        if let v = varsayilan, uyan.contains(where: { $0.identifier == v.identifier }) {
            return uyan.filter { $0.language == v.language }.max { $0.quality.rawValue < $1.quality.rawValue } ?? v
        }
        return uyan.max { $0.quality.rawValue < $1.quality.rawValue } ?? varsayilan
    }
}
