import SwiftUI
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
