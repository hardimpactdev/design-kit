// swift-tools-version: 6.2
// Root manifest for installs by URL. It builds the same target as DesignKit/Package.swift,
// which stays in place for apps that depend on the DesignKit folder by path.
import PackageDescription

let package = Package(
    name: "DesignKit",
    platforms: [.macOS(.v26), .iOS(.v26)],
    products: [.library(name: "DesignKit", targets: ["DesignKit"])],
    targets: [
        .target(name: "DesignKit",
                path: "DesignKit/Sources/DesignKit",
                // SuperHeroicons 20/solid: Heroicons (MIT, Tailwind Labs) plus additions, some derived from
                // Lucide (ISC). See Resources/Heroicons-LICENSE, Resources/Lucide-LICENSE and
                // THIRD-PARTY-NOTICES.md at the repository root.
                resources: [.process("Resources/SuperHeroicons.xcassets"), .copy("Resources/Heroicons-LICENSE"), .copy("Resources/Lucide-LICENSE"),
                            .process("Resources/ProgressiveScrollBlur.metal"),
                            .process("Resources/AppIcons"),
                            .process("Resources/BrandIcons.xcassets")])
    ]
)
