// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "drink-water",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .executable(
            name: "DrinkWaterApp",
            targets: ["DrinkWaterApp"]
        ),
    ],
    targets: [
        .executableTarget(
            name: "DrinkWaterApp"
        ),
        .testTarget(
            name: "DrinkWaterAppTests",
            dependencies: ["DrinkWaterApp"]
        ),
    ]
)
