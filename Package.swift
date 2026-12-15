// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Pixelschieber",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "Pixelschieber", targets: ["Pixelschieber"]),
        .library(name: "SchiebeKern", targets: ["SchiebeKern"]),
    ],
    targets: [
        // Spielregeln, Level und Löser – reines Swift ohne Oberfläche (testbar)
        .target(name: "SchiebeKern"),
        // Die Mac-App: SwiftUI-Menüs + SpriteKit-Spielfeld
        .executableTarget(name: "Pixelschieber", dependencies: ["SchiebeKern"]),
        .testTarget(name: "SchiebeKernTests", dependencies: ["SchiebeKern"]),
    ]
)
