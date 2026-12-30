// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "LaunchpadLite",
  platforms: [.macOS(.v14)],
  dependencies: [
    .package(url: "https://github.com/sparkle-project/Sparkle", from: "2.11.2")
  ],
  targets: [
    .executableTarget(
      name: "LaunchpadLite",
      dependencies: [.product(name: "Sparkle", package: "Sparkle")],
      // .app に同梱した Contents/Frameworks/Sparkle.framework を読み込む。
      linkerSettings: [
        .unsafeFlags(["-Xlinker", "-rpath", "-Xlinker", "@executable_path/../Frameworks"])
      ]),
    .testTarget(name: "LaunchpadLiteTests", dependencies: ["LaunchpadLite"]),
  ]
)
