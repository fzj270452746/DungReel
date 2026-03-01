import SpriteKit

/// A single symbol tile displayed in the reel grid
class SigilTileNode: SKNode {

    private let glyphLabel: SKLabelNode
    private let backdropShape: SKShapeNode
    private let glowAura: SKShapeNode
    private let tileMagnitude: CGFloat
    private var currentGlyph: SigilGlyph

    init(glyph: SigilGlyph, tileMagnitude: CGFloat) {
        self.tileMagnitude = tileMagnitude
        self.currentGlyph = glyph

        // Backdrop
        backdropShape = SKShapeNode(rectOf: CGSize(width: tileMagnitude - 4, height: tileMagnitude - 4), cornerRadius: 8)
        backdropShape.fillColor = ChromaticsPalette.slateVeneer
        backdropShape.strokeColor = ChromaticsPalette.ashenScript.withAlphaComponent(0.3)
        backdropShape.lineWidth = 1

        // Glow aura (hidden by default)
        glowAura = SKShapeNode(rectOf: CGSize(width: tileMagnitude + 2, height: tileMagnitude + 2), cornerRadius: 10)
        glowAura.fillColor = .clear
        glowAura.strokeColor = ChromaticsPalette.auricGleam
        glowAura.lineWidth = 2
        glowAura.glowWidth = 6
        glowAura.alpha = 0
        glowAura.zPosition = -1

        // Glyph label
        glyphLabel = SKLabelNode(text: glyph.rawValue)
        glyphLabel.fontSize = tileMagnitude * 0.55
        glyphLabel.verticalAlignmentMode = .center
        glyphLabel.horizontalAlignmentMode = .center
        glyphLabel.zPosition = 1

        super.init()

        addChild(glowAura)
        addChild(backdropShape)
        addChild(glyphLabel)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Update the displayed symbol
    func transmuteGlyph(_ glyph: SigilGlyph) {
        currentGlyph = glyph
        glyphLabel.text = glyph.rawValue
    }

    /// Highlight effect for winning row with persistent glow pulse
    func illuminateAsVictor() {
        removeAction(forKey: "skullWarning")

        let pulseUp = SKAction.scale(to: 1.12, duration: 0.12)
        let pulseDown = SKAction.scale(to: 1.0, duration: 0.12)
        let glowOn = SKAction.run { [weak self] in
            self?.backdropShape.fillColor = ChromaticsPalette.auricGleam.withAlphaComponent(0.25)
            self?.backdropShape.strokeColor = ChromaticsPalette.auricGleam.withAlphaComponent(0.6)
        }
        run(SKAction.sequence([glowOn, pulseUp, pulseDown]))

        // Persistent glow pulse on aura
        glowAura.alpha = 0.7
        let auraPulse = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.3, duration: 0.6),
            SKAction.fadeAlpha(to: 0.7, duration: 0.6)
        ])
        glowAura.run(SKAction.repeatForever(auraPulse), withKey: "auraPulse")
    }

    /// Skull warning — red flash
    func manifestCalamityWarning() {
        let flashRed = SKAction.run { [weak self] in
            self?.backdropShape.fillColor = ChromaticsPalette.crimsonFlare.withAlphaComponent(0.3)
        }
        let flashNormal = SKAction.run { [weak self] in
            self?.backdropShape.fillColor = ChromaticsPalette.slateVeneer
        }
        let blink = SKAction.sequence([flashRed, SKAction.wait(forDuration: 0.15), flashNormal, SKAction.wait(forDuration: 0.15)])
        run(SKAction.sequence([blink, blink, blink]), withKey: "skullWarning")

        glowAura.strokeColor = ChromaticsPalette.crimsonFlare
        glowAura.alpha = 0.5
        glowAura.run(SKAction.sequence([
            SKAction.fadeAlpha(to: 0.8, duration: 0.1),
            SKAction.fadeAlpha(to: 0, duration: 0.6)
        ]))
    }

    /// Reset to normal appearance
    func extinguishIllumination() {
        removeAction(forKey: "skullWarning")
        glowAura.removeAction(forKey: "auraPulse")
        glowAura.alpha = 0
        glowAura.strokeColor = ChromaticsPalette.auricGleam
        backdropShape.fillColor = ChromaticsPalette.slateVeneer
        backdropShape.strokeColor = ChromaticsPalette.ashenScript.withAlphaComponent(0.3)
        setScale(1.0)
    }
}
