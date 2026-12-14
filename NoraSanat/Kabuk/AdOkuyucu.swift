// Kaynak: sanat-atlasi js/kunye.js (oynatmaOturumu, sesDosyasi, sesSec, oku, sesGelmedi) @ a866b86
import AVFoundation
import NoraCekirdek
import os

/// "Dinle" düğmeleri (Bugün'ün sonu, sanatçı künyesi) için tek ses: adın kaydı varsa o, yoksa telefonun o dildeki sesi.
/// Site gibi ses oturumu "oynatma" türündedir: sessiz moddayken de duyulur. Aynı sanatçıya ikinci dokunuş durdurur.
/// Z4 (Emre: "sanatçıların ismini dinle kısmı çalışmıyor"): AVPlayer kaydı açamıyordu (sunucu Range desteklemiyor);
/// kayıt artık bütün indirilip AVAudioPlayer ile çalınır. Yine de açılamazsa telefonun sesiyle okunur ve nedeni
/// günlüğe yazılır (Xcode konsolu, alt sistem "nora.adokuyucu").
/// Z10a: oturum başka uygulamaların sesini kısarak (`duckOthers`) açılır; okuma bitince ya da durdurulunca kapatılır.
/// Önceden açık kalıyordu: bir adı dinledikten sonra arkada çalan müzik uygulama kapanana kadar kısık kalıyordu.
@MainActor
final class AdOkuyucu: NSObject, AVAudioPlayerDelegate, AVSpeechSynthesizerDelegate {
    static let shared = AdOkuyucu()
    private let sentez = AVSpeechSynthesizer()
    /// Oturumu bu sınıf mı açtı (kapatırken yalnız kendi açtığını kapatır)
    private var oturumAcik = false

    override init() {
        super.init()
        sentez.delegate = self
    }
    private var oynatici: AVAudioPlayer?
    private var indirme: Task<Void, Never>?
    /// Kayıt iniyor (ikinci dokunuş bunu da durdurur)
    private var indiriliyor = false
    /// İndirilen kayıtlar (oturum boyunca; küçük)
    private static var onbellek: [URL: Data] = [:]
    private var calan: String?
    private let gunluk = Logger(subsystem: "nora.adokuyucu", category: "dinle")

    func oku(id: String, ad: String, kunye k: JSONDeger?) {
        // Aynı ad hâlâ çalıyorsa ikinci dokunuş durdurur; bitmişse yeniden okur
        let caliyor = calan == id && (sentez.isSpeaking || oynatici?.isPlaying == true || indiriliyor)
        if caliyor { durdur(); return }
        sustur()
        // Hikâye çalarken ya da duraklatılmışken ad okunacaksa önce hikâye duraklar (iki ses üst üste binmesin)
        HikayeCalari.shared.duraklat()
        oturumuAc()
        calan = id
        guard let uzanti = GaleriKatalogu.sesUzantisi(k) else {
            konus(ad, dil: k?["dil"]?.metin)
            return
        }
        let url = SiteVerisi.site.appendingPathComponent("gorseller/ses/\(id).\(uzanti)")
        let dil = k?["dil"]?.metin
        // Sitenin sunucusu parça (Range) isteklerine 206 değil bütün dosyayla (200) cevap veriyor; AVPlayer akışta
        // bunu şart koştuğu için kaydı açamıyor ve sessiz kalıyordu. Site de bu yüzden dosyayı önce bütün indirip
        // Web Audio ile çalar (js/kunye.js dosyayiCal). Kayıtlar küçük (10–40 KB): bütün indirilir, bellekten çalınır.
        indiriliyor = true
        indirme = Task { [weak self] in
            defer { if self?.calan == id { self?.indiriliyor = false } }
            do {
                let veri: Data
                if let v = Self.onbellek[url] { veri = v } else {
                    let (v, yanit) = try await URLSession.shared.data(from: url)
                    guard (yanit as? HTTPURLResponse)?.statusCode == 200, !v.isEmpty else {
                        throw URLError(.badServerResponse)
                    }
                    Self.onbellek[url] = v
                    veri = v
                }
                guard !Task.isCancelled, let self, self.calan == id else { return }
                let p = try AVAudioPlayer(data: veri)
                p.delegate = self
                self.oynatici = p
                if !p.play() { throw URLError(.cannotDecodeContentData) }
            } catch {
                guard !Task.isCancelled else { return }
                self?.yedege(id: id, ad: ad, dil: dil, neden: "\(url.lastPathComponent): \(error.localizedDescription)")
            }
        }
    }

    /// Okumayı durdurur ve ses oturumunu kapatır (öbür uygulamaların sesi eski yüksekliğine döner)
    func durdur() {
        sustur()
        oturumuKapat()
    }

    /// Çalanı durdurur; oturuma dokunmaz (yeni bir ad okunacakken)
    private func sustur() {
        indirme?.cancel()
        indirme = nil
        indiriliyor = false
        oynatici?.stop()
        oynatici = nil
        if sentez.isSpeaking { sentez.stopSpeaking(at: .immediate) }
        calan = nil
    }

    /// Kayıt ya da telefonun sesi bitti: oturum kapanır (ikinci dokunuş yine baştan okur)
    private func bitti() {
        guard !sentez.isSpeaking, oynatici?.isPlaying != true, !indiriliyor else { return }
        oynatici = nil
        oturumuKapat()
    }

    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in self.bitti() }
    }

    nonisolated func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        Task { @MainActor in self.bitti() }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in self.bitti() }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in self.bitti() }
    }

    /// Kayıt çalmadıysa telefonun sesiyle okur
    private func yedege(id: String, ad: String, dil: String?, neden: String) {
        guard calan == id else { return }
        gunluk.error("\(id, privacy: .public): kayıt \(neden, privacy: .public); telefonun sesiyle okunuyor")
        oynatici?.stop()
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
            oturumAcik = true
        } catch {
            gunluk.error("ses oturumu açılamadı: \(error.localizedDescription, privacy: .public)")
        }
    }

    /// Z10a: kısma seçeneği kalkar ve oturum kapanır; öbür uygulamalara haber verilir. Hikâye çalıyorsa (ad okunurken
    /// duraklatılır, ama arada sürdürülmüş olabilir) oturum ona kalır.
    private func oturumuKapat() {
        guard oturumAcik else { return }
        oturumAcik = false
        guard !HikayeCalari.shared.caliyor else { return }
        let o = AVAudioSession.sharedInstance()
        try? o.setCategory(.playback, mode: .spokenAudio, options: [])
        try? o.setActive(false, options: .notifyOthersOnDeactivation)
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
