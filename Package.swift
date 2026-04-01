// swift-tools-version: 5.10

import PackageDescription

let package = Package(
    name: "Candelabra",
    platforms: [.macOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/ordo-one/FuzzyMatch", from: "1.0.0"),
    ],
    targets: [
        .executableTarget(
            name: "Candelabra",
            dependencies: [.product(name: "FuzzyMatch", package: "FuzzyMatch")],
            path: "Candelabra/Sources",
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("CoreServices"),
                .linkedFramework("NaturalLanguage"),
            ]
        ),
        .testTarget(
            name: "CandelabraTests",
            dependencies: ["Candelabra"],
            path: "CandelabraTests"
        ),
    ]
)
