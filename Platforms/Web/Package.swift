// swift-tools-version: 6.2

import PackageDescription

let package = Package(
  name: "TwoofyWeb",
  platforms: [.macOS(.v14)],
  products: [
    .executable(name: "TwoofyWeb", targets: ["TwoofyWeb"])
  ],
  dependencies: [
    .package(url: "https://github.com/sebastienrousseau/SwiftCoreGames.git", from: "0.0.21"),
    .package(url: "https://github.com/sebastienrousseau/SwiftCore.git", from: "0.0.4"),
    .package(url: "https://github.com/swiftwasm/JavaScriptKit.git", exact: "0.56.1"),
  ],
  targets: [
    .executableTarget(
      name: "TwoofyWeb",
      dependencies: [
        .product(name: "SwiftCoreGames", package: "SwiftCoreGames"),
        .product(name: "SwiftCore", package: "SwiftCore"),
        .product(name: "JavaScriptKit", package: "JavaScriptKit"),
        .product(name: "JavaScriptEventLoop", package: "JavaScriptKit"),
      ]
    )
  ]
)
