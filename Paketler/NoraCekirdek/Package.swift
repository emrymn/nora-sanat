// swift-tools-version:5.9
// Nora Sanat'ın arayüzden bağımsız mantığı: günün tablosu seçimi, tekrar hatırlatma planı.
// Linux'ta da derlenir; `swift test` ile Mac olmadan sınanabilir.
import PackageDescription

let package = Package(
    name: "NoraCekirdek",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "NoraCekirdek", targets: ["NoraCekirdek"]),
    ],
    targets: [
        // Z21: Galeri › Akımlar iç sayfalarının verisi (AtlasDonemler paketinden, katalog anahtarlarıyla)
        // Z22a: kitap resimleyen sanatçıların kitaplığı (Atlas-Claude-Dore 01, doğrulanmış görsellerle)
        // Z22c: Çalış'ın Gör · Öğren · Atölye verisi (Atlas-Claude-Dore 02, koordinatlar sitenin görsellerine göre)
        .target(name: "NoraCekirdek", resources: [.copy("Galeri/Donemler/donem_sayfalari.json"),
                                                  .copy("Galeri/Kitaplik/kitapliklar.json"),
                                                  .copy("Calis/Paket/calis_paketi.json"),
                                                  .copy("Calis/Paket/calis_susler.json")]),
        .testTarget(name: "NoraCekirdekTests", dependencies: ["NoraCekirdek"],
                    resources: [.copy("Ornekler")]),
    ]
)
