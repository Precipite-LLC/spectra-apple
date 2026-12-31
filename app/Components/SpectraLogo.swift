import SwiftUI

/// The app icon's five bars in a square of side `size`. Widths and gaps both
/// shrink by the golden ratio; the geometry and the palette are those of
/// spectra-core's `icons/appicon/`, and change with it.
struct SpectraMark: View {
    var size: CGFloat
    /// One colour for every bar. `nil` draws the icon's own palette.
    var tint: Color? = nil

    /// Each bar's leading edge and width, in 600ths of the side.
    fileprivate static let bars: [(x: CGFloat, width: CGFloat)] = [(0, 185), (256, 115), (415, 71), (512, 44), (573, 27)]
    fileprivate static let palette: [Color] = [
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

/// The app icon as a view, in the glass the system draws it with: a dark grey
/// tile, and bars that let more of it through towards their foot, lit along
/// their top and bottom edges. The shades are those of the icon as Icon
/// Composer renders it, and nothing here moves with the light.
struct SpectraLogo: View {
    var size: CGFloat = 78

    private static let tileTop = Color(red: 0.14, green: 0.14, blue: 0.165)
    private static let tileFoot = Color(red: 0.095, green: 0.095, blue: 0.118)
    /// How much of the tile shows through a bar, down its height.
    private static let depth: [(at: CGFloat, tile: Double)] = [(0.15, 0), (0.5, 0.11), (0.75, 0.22), (1, 0.33)]

    var body: some View {
        let tile = RoundedRectangle(cornerRadius: size * 0.225, style: .continuous)
        Canvas { context, canvas in
            let unit = canvas.width / 1024
            for (bar, color) in zip(SpectraMark.bars, SpectraMark.palette) {
                let rect = CGRect(x: (212 + bar.x) * unit, y: 212 * unit, width: bar.width * unit, height: 600 * unit)
                draw(color, in: rect, unit: unit, context: context)
            }
        }
        .frame(width: size, height: size)
        .background(LinearGradient(colors: [Self.tileTop, Self.tileFoot], startPoint: .top, endPoint: .bottom), in: tile)
        .overlay(
            tile.strokeBorder(
                LinearGradient(
                    colors: [.white.opacity(0.24), .white.opacity(0.06), .white.opacity(0.18)], startPoint: .top, endPoint: .bottom),
                lineWidth: size * 0.008))
        .shadow(color: .black.opacity(0.18), radius: 16, y: 8)
    }

    private func draw(_ color: Color, in rect: CGRect, unit: CGFloat, context: GraphicsContext) {
        let shades = Self.depth.map { Gradient.Stop(color: Self.tileFoot.opacity($0.tile), location: $0.at) }
        let top = CGPoint(x: rect.midX, y: rect.minY), foot = CGPoint(x: rect.midX, y: rect.maxY)
        // A bar's own colour falls on the tile under it.
        var glow = context
        glow.addFilter(.shadow(color: color.opacity(0.2), radius: 22 * unit, y: 16 * unit, options: .shadowOnly))
        glow.fill(Path(rect), with: .color(color))
        context.fill(Path(rect.insetBy(dx: -3 * unit, dy: 0)), with: .color(.black.opacity(0.8)))
        context.fill(Path(rect), with: .color(color))
        context.fill(Path(rect), with: .linearGradient(Gradient(stops: shades), startPoint: top, endPoint: foot))
        var light = context
        light.blendMode = .plusLighter
        let edge = 7 * unit
        let glint = Gradient(colors: [.white.opacity(0.4), .clear])
        light.fill(
            Path(CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: edge)),
            with: .linearGradient(glint, startPoint: top, endPoint: CGPoint(x: top.x, y: top.y + edge)))
        light.fill(
            Path(CGRect(x: rect.minX, y: rect.maxY - edge, width: rect.width, height: edge)),
            with: .linearGradient(glint, startPoint: foot, endPoint: CGPoint(x: foot.x, y: foot.y - edge)))
    }
}
