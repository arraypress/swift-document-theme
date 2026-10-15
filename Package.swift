// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "swift-document-theme",
    // Foundation and the PDF writer only, so the same theme dresses a
    // document on an iPhone.
    platforms: [
        .macOS(.v14), .iOS(.v17),
    ],
    products: [
        .library(name: "DocumentTheme", targets: ["DocumentTheme"]),
    ],
    dependencies: [
        // Page sizes, colours and the font loader a typeface becomes.
        .package(url: "https://github.com/arraypress/swift-text-pdf.git", from: "0.3.0"),
        // The strict reading every hand-written file in the family shares.
        .package(url: "https://github.com/arraypress/swift-recipe-kit.git", from: "0.3.0"),
    ],
    targets: [
        .target(
            name: "DocumentTheme",
            dependencies: [
                .product(name: "TextPDF", package: "swift-text-pdf"),
                .product(name: "RecipeKit", package: "swift-recipe-kit"),
            ],
            // The bundled families, once for the whole family of documents.
            resources: [.copy("Resources/Fonts")]
        ),
        .testTarget(name: "DocumentThemeTests", dependencies: ["DocumentTheme"]),
    ]
)

// Swift 7's import rule, today: a file must import every module whose members
// it uses, rather than leaning on another file's imports.
for target in package.targets where target.type != .system && target.type != .binary && target.type != .plugin {
    target.swiftSettings = (target.swiftSettings ?? []) + [.enableUpcomingFeature("MemberImportVisibility")]
}
