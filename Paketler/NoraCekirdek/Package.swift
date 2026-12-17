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
        .target(name: "NoraCekirdek", resources: [.copy("Galeri/Donemler/donem_sayfalari.json")]),
        .testTarget(name: "NoraCekirdekTests", dependencies: ["NoraCekirdek"],
                    resources: [.copy("Ornekler")]),
    ]
)
