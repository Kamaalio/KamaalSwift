// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "KamaalSwift",
    defaultLocalization: "en",
    platforms: [
        .macOS(.v13), .iOS(.v16), .watchOS(.v7),
    ],
    products: [
        .library(
            name: "KamaalUI",
            targets: ["KamaalUI"],
        ),
        .library(
            name: "KamaalExtensions",
            targets: ["KamaalExtensions"],
        ),
        .library(
            name: "KamaalLogger",
            targets: ["KamaalLogger"],
        ),
        .library(
            name: "KamaalStructures",
            targets: ["KamaalStructures"],
        ),
        .library(
            name: "KamaalNavigation",
            targets: ["KamaalNavigation"],
        ),
        .library(
            name: "KamaalBrowser",
            targets: ["KamaalBrowser"],
        ),
        .library(
            name: "KamaalPopUp",
            targets: ["KamaalPopUp"],
        ),
        .library(
            name: "KamaalNetworker",
            targets: ["KamaalNetworker"],
        ),
        .library(
            name: "KamaalAPIServices",
            targets: ["KamaalAPIServices"],
        ),
        .library(
            name: "KamaalSettings",
            targets: ["KamaalSettings"],
        ),
        .library(
            name: "KamaalCoreData",
            targets: ["KamaalCoreData"],
        ),
        .library(
            name: "KamaalAlgorithms",
            targets: ["KamaalAlgorithms"],
        ),
        .library(
            name: "KamaalUtils",
            targets: ["KamaalUtils"],
        ),
        .library(
            name: "KamaalCloud",
            targets: ["KamaalCloud"],
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/simibac/ConfettiSwiftUI.git", "2.0.0" ..< "3.0.0"),
        .package(
            url: "https://github.com/mattgallagher/CwlPreconditionTesting.git", "2.0.0" ..< "3.0.0",
        ),
    ],
    targets: [
        .target(
            name: "KamaalUI",
            dependencies: [],
            exclude: ["README.md"],
            resources: [.process("PrivacyInfo.xcprivacy")],
        ),
        .target(
            name: "KamaalExtensions",
            dependencies: [],
            exclude: ["README.md"],
            resources: [.process("PrivacyInfo.xcprivacy")],
        ),
        .target(
            name: "KamaalLogger",
            dependencies: ["KamaalStructures"],
            exclude: ["README.md"],
            resources: [.process("PrivacyInfo.xcprivacy")],
        ),
        .target(
            name: "KamaalStructures",
            dependencies: [],
            exclude: ["README.md"],
            resources: [.process("PrivacyInfo.xcprivacy")],
        ),
        .target(
            name: "KamaalNavigation",
            dependencies: ["KamaalUI", "KamaalExtensions"],
            exclude: ["README.md"],
            resources: [.process("PrivacyInfo.xcprivacy")],
        ),
        .target(
            name: "KamaalBrowser",
            dependencies: [],
            exclude: ["README.md"],
            resources: [.process("PrivacyInfo.xcprivacy")],
        ),
        .target(
            name: "KamaalPopUp",
            dependencies: ["KamaalUI"],
            exclude: ["README.md"],
            resources: [.process("Resources"), .process("PrivacyInfo.xcprivacy")],
        ),
        .target(
            name: "KamaalNetworker",
            dependencies: ["KamaalExtensions"],
            exclude: ["README.md"],
            resources: [.process("PrivacyInfo.xcprivacy")],
        ),
        .target(
            name: "KamaalAPIServices",
            dependencies: ["KamaalNetworker", "KamaalExtensions"],
            exclude: ["README.md"],
            resources: [.process("PrivacyInfo.xcprivacy")],
        ),
        .target(
            name: "KamaalSettings",
            dependencies: [
                "KamaalExtensions",
                "KamaalLogger",
                "KamaalUI",
                "KamaalBrowser",
                "KamaalNavigation",
                "KamaalAPIServices",
                "ConfettiSwiftUI",
                "KamaalPopUp",
                "KamaalAlgorithms",
            ],
            exclude: ["README.md"],
            resources: [
                .process("Internal/Resources"),
                .process("PrivacyInfo.xcprivacy"),
            ],
        ),
        .target(
            name: "KamaalCoreData",
            dependencies: ["KamaalExtensions"],
            exclude: ["README.md"],
            resources: [.process("PrivacyInfo.xcprivacy")],
        ),
        .target(
            name: "KamaalAlgorithms",
            dependencies: ["KamaalExtensions"],
            exclude: ["README.md"],
            resources: [.process("PrivacyInfo.xcprivacy")],
        ),
        .target(
            name: "KamaalUtils",
            dependencies: ["KamaalExtensions"],
            exclude: ["README.md"],
            resources: [.process("PrivacyInfo.xcprivacy")],
        ),
        .target(
            name: "KamaalCloud",
            dependencies: ["KamaalExtensions"],
            exclude: ["README.md"],
            resources: [.process("PrivacyInfo.xcprivacy")],
        ),
        .testTarget(
            name: "KamaalUITests",
            dependencies: ["KamaalUI"],
        ),
        .testTarget(
            name: "KamaalExtensionsTests",
            dependencies: ["KamaalExtensions"],
        ),
        .testTarget(
            name: "KamaalLoggerTests",
            dependencies: ["KamaalLogger", "CwlPreconditionTesting", "KamaalExtensions"],
        ),
        .testTarget(
            name: "KamaalStructuresTests",
            dependencies: ["KamaalStructures"],
        ),
        .testTarget(
            name: "KamaalNavigationTests",
            dependencies: ["KamaalNavigation"],
        ),
        .testTarget(
            name: "KamaalNetworkerTests",
            dependencies: ["KamaalNetworker"],
        ),
        .testTarget(
            name: "KamaalAPIServicesTests",
            dependencies: ["KamaalAPIServices"],
        ),
        .testTarget(
            name: "KamaalSettingsTests",
            dependencies: ["KamaalSettings"],
        ),
        .testTarget(
            name: "KamaalCoreDataTests",
            dependencies: ["KamaalCoreData", "KamaalExtensions"],
        ),
        .testTarget(
            name: "PrivacyManifestTests",
            dependencies: [
                "KamaalAPIServices",
                "KamaalAlgorithms",
                "KamaalBrowser",
                "KamaalCloud",
                "KamaalCoreData",
                "KamaalExtensions",
                "KamaalLogger",
                "KamaalNavigation",
                "KamaalNetworker",
                "KamaalPopUp",
                "KamaalSettings",
                "KamaalStructures",
                "KamaalUI",
                "KamaalUtils",
            ],
        ),
        .testTarget(
            name: "KamaalUtilsTests",
            dependencies: ["KamaalUtils", "KamaalExtensions"],
            resources: [.process("Internal/Resources")],
        ),
        .testTarget(
            name: "KamaalCloudTests",
            dependencies: [],
        ),
        .testTarget(
            name: "KamaalAlgorithmsTests",
            dependencies: ["KamaalAlgorithms"],
        ),
    ],
)
