# DesignKit

DesignKit is a SwiftUI design system for macOS 26 and iOS 26 apps. It gives you the parts of an
app window in a quiet, neutral style with Liquid Glass: a frosted shell with a sidebar, toolbars,
settings groups, sheets, flyouts, pop-ups, status views and a 431-icon set. Every public type
starts with `Kit`.

## Requirements

- macOS 26 or iOS 26
- Swift 6.2 and Xcode 26

## Add DesignKit to your app

Add DesignKit with Swift Package Manager:

```swift
// Package.swift
dependencies: [
    .package(url: "https://github.com/hardimpactdev/design-kit", branch: "main")
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "DesignKit", package: "design-kit")
    ])
]
```

When releases are tagged, pin one with `from:` instead of `branch:`.

In Xcode, choose File > Add Package Dependencies, paste
`https://github.com/hardimpactdev/design-kit`, and add the `DesignKit` library to your target.

### Local checkout

You can also depend on a local clone. Either the repository root or its `DesignKit/` folder
works as a package path:

```swift
.package(path: "../design-kit")            // product: .product(name: "DesignKit", package: "design-kit")
.package(path: "../design-kit/DesignKit")  // product: .product(name: "DesignKit", package: "DesignKit")
```

Then use it:

```swift
import SwiftUI
import DesignKit

struct SettingsView: View {
    @State private var notifications = true

    var body: some View {
        KitShell(sidebarWidth: 220) {
            KitSidebarRow("General", icon: .setup, selected: true) {}
        } content: {
            KitGroup("General") {
                KitRow("Notifications", detail: "Show a banner for new items") {
                    KitSwitch("Notifications", isOn: $notifications)
                }
            }
            .padding(Kit.columnMargin)
        }
        .kitAppearance()
    }
}
```

On macOS, use a window with `.windowStyle(.hiddenTitleBar)` and add `KitWindowChrome()` as a
background to place the window controls.

## What is in it

- **Tokens and theme:** `Kit` spacing, radii and motion; `KitTheme`, `kitAppearance()`; the
  `Color.kit…` palette and `Font.kit…` text styles.
- **Window and shell:** `KitShell`, `KitWindowChrome`, `KitHeaderSurface`, `KitMaterial`,
  `KitScrollView`, `KitTabPages`.
- **Sidebar and toolbar:** `KitSidebarRow`, `KitSectionLabel`, `kitTopBar`, `KitToolbarGroup`,
  `KitToolbarButton`, `KitToolbarMenu`, `KitToolbarPicker`, `KitHeaderSearchField`,
  `KitGlassSegmented`.
- **Controls and rows:** button styles, `KitSwitch`, `KitPicker`, `KitSegmented`,
  `KitTextField`, `KitSearchField`, `KitTokenField`, `KitKeyCap`, `KitCopyButton`, `KitGroup`,
  `KitRow`, `KitListRow`, `KitCollapsibleCard`, `KitBadge`, `KitNotice`.
- **Sheets, flyouts and pop-ups:** `KitSheet`, `KitFlyout`, `KitPopup`, `KitComposer`.
- **Status:** `KitStatusIcon`, `KitStatusPill`, `KitProgressBar`.
- **Icons:** `KitIcon` and `KitIconImage`, drawn from the bundled SuperHeroicons set or SF Symbols.

## License

The DesignKit source code is available under the MIT license. See [LICENSE](LICENSE).

The product names, logos, menu bar glyphs and app icons in `Resources/BrandIcons.xcassets` and
`Resources/AppIcons` are **not** covered by the MIT license. They remain all rights reserved,
Hard Impact. Do not use them to brand your own app. See [NOTICE](NOTICE).

The bundled icons come from Heroicons (MIT), SuperHeroicons (MIT) and Lucide (ISC, with Feather
portions under MIT). See [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
