// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "SwiftFlutterBloc",
  platforms: [
    .iOS(.v16), .macOS(.v13)
  ],
  products: [
    .library(name: "SwiftFlutterBloc", targets: ["SwiftFlutterBloc"]),
  ],
  targets: [
    .target(
      name: "SwiftFlutterBloc",
      dependencies: []
    ),
    .testTarget(
      name: "SwiftFlutterBlocTests",
      dependencies: ["SwiftFlutterBloc"]
    ),
  ]
)
