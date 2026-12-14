import UIKit

/// Z10a: iOS'tan arka planda bitirilecek iş için süre ister. Süre dolduğunda da istek kapanır: bitiş işleyicisi
/// olmadan (`beginBackgroundTask()` ya da `expirationHandler: nil`) süre dolarsa iOS uygulamayı sonlandırır
/// ("has active assertions beyond permitted time"). `bitir()` birden çok kez çağrılabilir; yalnız ilki iş görür.
///
///     let sure = ArkaPlanSuresi("kapanis")
///     Task { await is(); sure.bitir() }
@MainActor
final class ArkaPlanSuresi {
    private var kimlik: UIBackgroundTaskIdentifier = .invalid

    init(_ ad: String) {
        // İşleyici `self`'i güçlü tutar: istek kapanınca UIKit işleyiciyi bırakır
        kimlik = UIApplication.shared.beginBackgroundTask(withName: ad) {
            MainActor.assumeIsolated { self.bitir() }
        }
    }

    func bitir() {
        guard kimlik != .invalid else { return }
        UIApplication.shared.endBackgroundTask(kimlik)
        kimlik = .invalid
    }
}
