import SpriteKit

/// Central color theme for the dungeon aesthetic
enum ChromaticsPalette {
    // MARK: - Foundational Hues
    static let abyssBackground = SKColor(red: 0.08, green: 0.06, blue: 0.14, alpha: 1.0)
    static let obsidianSurface = SKColor(red: 0.12, green: 0.10, blue: 0.20, alpha: 1.0)
    static let slateVeneer = SKColor(red: 0.18, green: 0.16, blue: 0.28, alpha: 1.0)

    // MARK: - Accent Pigments
    static let auricGleam = SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
    static let crimsonFlare = SKColor(red: 0.90, green: 0.20, blue: 0.25, alpha: 1.0)
    static let verdantPulse = SKColor(red: 0.18, green: 0.80, blue: 0.44, alpha: 1.0)
    static let ceruleanGlow = SKColor(red: 0.20, green: 0.60, blue: 0.95, alpha: 1.0)
    static let amethystShimmer = SKColor(red: 0.58, green: 0.30, blue: 0.85, alpha: 1.0)

    // MARK: - Typographic Tints
    static let ivoryScript = SKColor(red: 0.95, green: 0.93, blue: 0.88, alpha: 1.0)
    static let ashenScript = SKColor(red: 0.55, green: 0.52, blue: 0.60, alpha: 1.0)

    // MARK: - Interactive Pigments
    static let escutcheonIdle = SKColor(red: 0.22, green: 0.65, blue: 0.88, alpha: 1.0)
    static let escutcheonPressed = SKColor(red: 0.16, green: 0.50, blue: 0.70, alpha: 1.0)
    static let escutcheonDisabled = SKColor(red: 0.30, green: 0.28, blue: 0.35, alpha: 1.0)

    // MARK: - Vitality Gauge
    static let vitalityReplete = SKColor(red: 0.18, green: 0.80, blue: 0.44, alpha: 1.0)
    static let vitalityWaning = SKColor(red: 1.0, green: 0.75, blue: 0.0, alpha: 1.0)
    static let vitalityPerilous = SKColor(red: 0.90, green: 0.20, blue: 0.25, alpha: 1.0)
    static let vitalityDepleted = SKColor(red: 0.25, green: 0.22, blue: 0.30, alpha: 1.0)

    // MARK: - Nexus (Map Node) Tints
    static let nexusSkirmish = crimsonFlare
    static let nexusTrove = auricGleam
    static let nexusEmporium = ceruleanGlow
    static let nexusRespite = verdantPulse
    static let nexusOverlord = amethystShimmer

    // MARK: - Streak & Combo
    static let streakEmber = SKColor(red: 1.0, green: 0.55, blue: 0.1, alpha: 1.0)
    static let streakInferno = SKColor(red: 1.0, green: 0.3, blue: 0.05, alpha: 1.0)

    // MARK: - Relic Tints
    static let relicLegendary = SKColor(red: 1.0, green: 0.65, blue: 0.0, alpha: 1.0)
    static let relicMystic = SKColor(red: 0.45, green: 0.25, blue: 0.85, alpha: 1.0)

    // MARK: - Ephemera
    static let stardustMote = SKColor(red: 0.7, green: 0.65, blue: 0.9, alpha: 0.3)

    // MARK: - Proportional Sizing Helpers
    static func scaledFontMagnitude(_ baseMagnitude: CGFloat, forCanvasWidth canvasWidth: CGFloat) -> CGFloat {
        let referenceWidth: CGFloat = 375.0
        return baseMagnitude * (canvasWidth / referenceWidth)
    }

    // MARK: - Gradient Background Helper
    static func fabricateGradientTexture(
        size: CGSize,
        topPigment: SKColor,
        bottomPigment: SKColor
    ) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let colors = [topPigment.cgColor, bottomPigment.cgColor] as CFArray
            let colorSpace = CGColorSpaceCreateDeviceRGB()
            guard let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0.0, 1.0]) else { return }
            ctx.cgContext.drawLinearGradient(
                gradient,
                start: CGPoint(x: 0, y: 0),
                end: CGPoint(x: 0, y: size.height),
                options: []
            )
        }
        return SKTexture(image: image)
    }
}
