import Foundation
import SwiftUI

// MARK: ─ (merged from views/BundleImageLoader.swift)

#if canImport(UIKit)
    import UIKit
#endif

// Loads token images from the asset catalog by name.
// On non-Apple targets, replace the UIKit branch with whatever image-loading API the
// platform provides.
enum BundleImageLoader {
    #if canImport(UIKit)
        private static let imageCache: NSCache<NSString, UIImage> = {
            let cache = NSCache<NSString, UIImage>()
            cache.countLimit = 64
            // Bound by total pixel cost too — prevents the resident-memory
            // footprint from scaling linearly with countLimit when icons are
            // high-res bitmaps. 16 MB is plenty for 64 token icons at 256×256.
            cache.totalCostLimit = 16 * 1024 * 1024
            return cache
        }()
    #endif

    /// Returns the asset-catalog image named `name`, or nil if there is none.
    static func image(named name: String) -> UIImage? {
        #if canImport(UIKit)
            let key = name as NSString
            if let cached = imageCache.object(forKey: key) { return cached }
            guard let image = UIImage(named: name) else { return nil }
            let cost = approximateByteCost(for: image)
            imageCache.setObject(image, forKey: key, cost: cost)
            return image
        #else
            return nil
        #endif
    }

    #if canImport(UIKit)
        private static func approximateByteCost(for image: UIImage) -> Int {
            let scale = image.scale
            return Int(image.size.width * scale * image.size.height * scale * 4)
        }
    #endif

    /// Returns true when a bundle image exists for the given name.
    static func hasImage(named name: String) -> Bool { image(named: name) != nil }
}

/// A SwiftUI view that renders a token image from `BundleImageLoader`.
/// Falls back to `nil` content when the image is unavailable so callers can provide their own fallback.
struct BundleTokenImage: View {
    let name: String
    var size: CGFloat = 40

    var body: some View {
        if let uiImage = BundleImageLoader.image(named: name) {
            Image(uiImage: uiImage)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: size, height: size)
        }
    }
}

// MARK: ─ (merged from views/IconUIHelpers.swift)

#if canImport(UIKit)
    import UIKit
#endif
/// Chain/token badge. Renders the bundled chain artwork when one exists;
/// otherwise falls back to a solid circle with the first letter of
/// `fallbackText`. No custom photos, no multi-letter disambiguation.
struct CoinBadge: View {
    let assetIdentifier: String?
    let fallbackText: String
    let color: Color
    var size: CGFloat = 40
    var body: some View {
        // Resolve once per body eval — this used to be a computed property
        // that recomputed (and re-hit the memoized icon-identifier Rust
        // helper) 3× per cell; locking to one `let` keeps a body eval at
        // one cache read.
        let identifier: String =
            assetIdentifier.map { Coin.normalizedIconIdentifier($0) } ?? "generic:\(fallbackText.lowercased())"
        let assetName: String? = {
            // Chain icon lookup uses the RAW assetIdentifier, not the normalized one.
            // normalizedIconIdentifier collapses e.g. "ETH on zkSync Era" → canonical
            // Ethereum identifier, which would match Ethereum's entry and show the wrong icon.
            if let raw = assetIdentifier {
                if let direct = Coin.nativeIconAssetName(forAssetIdentifier: raw) { return direct }
                // native: = chain-native token not in the visual registry → no icon.
                if raw.hasPrefix("native:") { return nil }
            }
            return TokenVisualRegistryEntry.entry(matchingAssetIdentifier: identifier)?.assetName
        }()
        let displayImage: UIImage? = assetName.flatMap { BundleImageLoader.image(named: $0) }
        return Group {
            if let displayImage {
                Image(uiImage: displayImage).resizable().interpolation(.high).scaledToFit().frame(width: size, height: size)
            } else {
                letterFallback
            }
        }.shadow(color: color.opacity(0.18), radius: 6, y: 3)
    }
    private var letterFallback: some View {
        let letter = fallbackText.first.map { String($0).uppercased() } ?? "?"
        return Circle().fill(
            LinearGradient(colors: [color, color.opacity(0.75)], startPoint: .topLeading, endPoint: .bottomTrailing)
        ).frame(width: size, height: size).overlay {
            Text(letter).font(.system(size: size * 0.5, weight: .semibold, design: .rounded)).foregroundStyle(.white)
        }
    }
}
struct ChainToggleLabel: View {
    let title: String
    let symbol: String
    var assetIdentifier: String? = nil
    let color: Color
    var body: some View {
        HStack(spacing: 10) {
            CoinBadge(assetIdentifier: assetIdentifier, fallbackText: symbol, color: color, size: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                Text(symbol).font(.caption).foregroundStyle(.secondary)
            }
        }
    }
}
/// iOS 26 wallpaper-style backdrop. Rich gradient with soft chroma clouds
/// so `.glassEffect` has something meaningful to refract. Matches Apple's
/// own Liquid Glass hero surfaces (Weather, Wallet, Maps cards) — desaturated
/// corner-anchored color blobs over a deep gradient rather than painterly
/// rainbow splatters.
struct SpectraBackdrop: View {
    @Environment(\.colorScheme) private var colorScheme
    var body: some View {
        ZStack {
            LinearGradient(colors: backdropGradientColors, startPoint: .top, endPoint: .bottom)
            Circle().fill(chroma1).frame(width: 340, height: 340).blur(radius: 90).offset(x: -140, y: -260)
            Circle().fill(chroma2).frame(width: 320, height: 320).blur(radius: 100).offset(x: 160, y: -160)
            Circle().fill(chroma3).frame(width: 300, height: 300).blur(radius: 110).offset(x: -120, y: 220)
            Circle().fill(chroma4).frame(width: 360, height: 360).blur(radius: 120).offset(x: 180, y: 320)
        }.ignoresSafeArea()
    }
    private var chroma1: Color { colorScheme == .light ? Color.blue.opacity(0.18) : Color.indigo.opacity(0.38) }
    private var chroma2: Color { colorScheme == .light ? Color.pink.opacity(0.14) : Color.purple.opacity(0.32) }
    private var chroma3: Color { colorScheme == .light ? Color.mint.opacity(0.14) : Color.teal.opacity(0.28) }
    private var chroma4: Color { colorScheme == .light ? Color.orange.opacity(0.12) : Color.pink.opacity(0.22) }
    private var backdropGradientColors: [Color] {
        if colorScheme == .light {
            return [
                Color(red: 0.98, green: 0.98, blue: 1.00), Color(red: 0.95, green: 0.96, blue: 0.99),
            ]
        }
        return [
            Color(red: 0.05, green: 0.06, blue: 0.11), Color(red: 0.08, green: 0.06, blue: 0.14),
            Color(red: 0.04, green: 0.05, blue: 0.09),
        ]
    }
}
extension View {
    func spectraNumericTextLayout(minimumScaleFactor: CGFloat = 0.62) -> some View {
        lineLimit(1).minimumScaleFactor(minimumScaleFactor).allowsTightening(true)
    }
    /// iOS 26 Liquid Glass card fill. Routes all legacy `spectraCardFill`
    /// usages through a proper `.glassEffect` so every card in the app
    /// participates in the Liquid Glass design language — not a flat tinted
    /// rectangle. The subtle white tint gives the glass a visible edge
    /// without competing with the card's own content.
    func spectraCardFill(cornerRadius: CGFloat = 24) -> some View {
        glassEffect(.regular.tint(.white.opacity(0.03)), in: .rect(cornerRadius: cornerRadius))
    }
}
/// The app icon's five bars in a square of side `size`. Widths and gaps both
/// shrink by the golden ratio; the geometry and the palette are those of
/// `icons/appicon/`, and change with it.
struct SpectraMark: View {
    var size: CGFloat
    /// One colour for every bar. `nil` draws the icon's own palette.
    var tint: Color? = nil

    /// Each bar's leading edge and width, in 600ths of the side.
    private static let bars: [(x: CGFloat, width: CGFloat)] = [(0, 185), (256, 115), (415, 71), (512, 44), (573, 27)]
    private static let palette: [Color] = [
        Color(red: 1, green: 0.5, blue: 0), Color(red: 1, green: 0, blue: 0.4), Color(red: 0.5, green: 0, blue: 1),
        Color(red: 0, green: 0.4, blue: 1), Color(red: 0, green: 0.88, blue: 1),
    ]

    var body: some View {
        Canvas { context, canvas in
            let unit = canvas.width / 600
            for (bar, color) in zip(Self.bars, Self.palette) {
                let rect = CGRect(x: bar.x * unit, y: 0, width: bar.width * unit, height: canvas.height)
                context.fill(Path(rect), with: .color(tint ?? color))
            }
        }.frame(width: size, height: size)
    }
}

/// The app icon as a view: its bars on the icon's black tile.
struct SpectraLogo: View {
    var size: CGFloat = 78
    var body: some View {
        let tile = RoundedRectangle(cornerRadius: size * 0.225, style: .continuous)
        // The bars fill the same share of the tile as they do of the icon.
        SpectraMark(size: size * 600 / 1024).frame(width: size, height: size).background(Color.black, in: tile)
            .overlay(tile.strokeBorder(Color.white.opacity(0.16), lineWidth: 1)).shadow(color: .black.opacity(0.18), radius: 16, y: 8)
    }
}
