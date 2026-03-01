import SpriteKit
import StoreKit

/// Title / Menu screen
class OvertureTableau: SKScene {

    private var titleLabel: SKLabelNode!
    private var subtitleLabel: SKLabelNode!
    private var commenceEscutcheon: SKShapeNode!
    private var recordsContainer: SKNode!
    private var achievementEscutcheon: SKShapeNode!
    private var compendiumEscutcheon: SKShapeNode!
    private var rateEscutcheon: SKShapeNode!

    override func didMove(to view: SKView) {
        backgroundColor = ChromaticsPalette.abyssBackground

        let w = size.width
        let h = size.height

        // Immersive dungeon background
        EphemeraConjurer.conjureDungeonBackdrop(in: self, style: .overture)

        // Floating symbols background
        fabricateFloatingSymbols()

        // Title with glow
        titleLabel = SKLabelNode(fontNamed: "Menlo-Bold")
        titleLabel.text = "DUNGEON REEL"
        titleLabel.fontSize = ChromaticsPalette.scaledFontMagnitude(32, forCanvasWidth: w)
        titleLabel.fontColor = ChromaticsPalette.auricGleam
        titleLabel.position = CGPoint(x: w / 2, y: h * 0.68)
        titleLabel.zPosition = 10
        addChild(titleLabel)

        // Title glow duplicate behind
        let titleGlow = SKLabelNode(fontNamed: "Menlo-Bold")
        titleGlow.text = "DUNGEON REEL"
        titleGlow.fontSize = ChromaticsPalette.scaledFontMagnitude(32, forCanvasWidth: w)
        titleGlow.fontColor = ChromaticsPalette.auricGleam.withAlphaComponent(0.3)
        titleGlow.position = CGPoint(x: w / 2, y: h * 0.68)
        titleGlow.zPosition = 9
        addChild(titleGlow)

        let glowPulse = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.1, duration: 1.2),
            SKAction.fadeAlpha(to: 0.4, duration: 1.2)
        ])
        titleGlow.run(SKAction.repeatForever(glowPulse))

        // Subtitle
        subtitleLabel = SKLabelNode(fontNamed: "Menlo")
        subtitleLabel.text = "Spin Your Fate"
        subtitleLabel.fontSize = ChromaticsPalette.scaledFontMagnitude(14, forCanvasWidth: w)
        subtitleLabel.fontColor = ChromaticsPalette.ashenScript
        subtitleLabel.position = CGPoint(x: w / 2, y: h * 0.62)
        subtitleLabel.zPosition = 10
        addChild(subtitleLabel)

        // Decorative symbols
        let symbolRow = SKLabelNode(fontNamed: "Menlo")
        symbolRow.text = "⚔️ 🛡️ 💎 🧪 💀 ⭐"
        symbolRow.fontSize = ChromaticsPalette.scaledFontMagnitude(24, forCanvasWidth: w)
        symbolRow.position = CGPoint(x: w / 2, y: h * 0.55)
        symbolRow.zPosition = 10
        addChild(symbolRow)

        // Start button
        let btnWidth = w * 0.55
        let btnHeight: CGFloat = 52
        commenceEscutcheon = SKShapeNode(rectOf: CGSize(width: btnWidth, height: btnHeight), cornerRadius: btnHeight / 2)
        commenceEscutcheon.fillColor = ChromaticsPalette.escutcheonIdle
        commenceEscutcheon.strokeColor = ChromaticsPalette.escutcheonIdle.withAlphaComponent(0.5)
        commenceEscutcheon.lineWidth = 1
        commenceEscutcheon.glowWidth = 4
        commenceEscutcheon.position = CGPoint(x: w / 2, y: h * 0.40)
        commenceEscutcheon.zPosition = 10
        commenceEscutcheon.name = "commenceButton"

        let btnLabel = SKLabelNode(fontNamed: "Menlo-Bold")
        btnLabel.text = "NEW EXPEDITION"
        btnLabel.fontSize = ChromaticsPalette.scaledFontMagnitude(16, forCanvasWidth: w)
        btnLabel.fontColor = ChromaticsPalette.ivoryScript
        btnLabel.verticalAlignmentMode = .center
        btnLabel.zPosition = 11
        commenceEscutcheon.addChild(btnLabel)
        addChild(commenceEscutcheon)

        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.05, duration: 0.8),
            SKAction.scale(to: 1.0, duration: 0.8)
        ])
        commenceEscutcheon.run(SKAction.repeatForever(pulse))

        // Best records
        fabricateRecordsDisplay(at: CGPoint(x: w / 2, y: h * 0.22), canvasWidth: w)

        // Menu buttons row: Achievements | How to Play | Rate
        fabricateMenuButtons(canvasWidth: w, canvasHeight: h)

        // Version
        let versionLabel = SKLabelNode(fontNamed: "Menlo")
        versionLabel.text = "v1.0"
        versionLabel.fontSize = ChromaticsPalette.scaledFontMagnitude(10, forCanvasWidth: w)
        versionLabel.fontColor = ChromaticsPalette.ashenScript.withAlphaComponent(0.5)
        versionLabel.position = CGPoint(x: w / 2, y: 20)
        versionLabel.zPosition = 10
        addChild(versionLabel)

        // Fade in
        self.alpha = 0
        self.run(SKAction.fadeIn(withDuration: 0.5))
    }

    // MARK: - Floating Symbols

    private func fabricateFloatingSymbols() {
        let symbols = ["⚔️", "🛡️", "💎", "🧪", "⭐", "💀"]
        let w = size.width
        let h = size.height

        for _ in 0..<8 {
            let symbol = SKLabelNode(text: symbols.randomElement()!)
            symbol.fontSize = CGFloat.random(in: 18...30)
            symbol.alpha = CGFloat.random(in: 0.06...0.15)
            symbol.position = CGPoint(
                x: CGFloat.random(in: 0...w),
                y: CGFloat.random(in: 0...h)
            )
            symbol.zPosition = 1
            addChild(symbol)

            let duration = TimeInterval.random(in: 6...12)
            let dx = CGFloat.random(in: -30...30)
            let dy = CGFloat.random(in: 20...60)

            let drift = SKAction.moveBy(x: dx, y: dy, duration: duration)
            let fadeOut = SKAction.fadeOut(withDuration: duration * 0.3)
            let respawn = SKAction.run { [weak self] in
                guard let self = self else { return }
                symbol.position = CGPoint(
                    x: CGFloat.random(in: 0...self.size.width),
                    y: -20
                )
                symbol.alpha = CGFloat.random(in: 0.06...0.15)
                symbol.text = symbols.randomElement()!
            }
            let riseAgain = SKAction.moveBy(x: CGFloat.random(in: -30...30), y: h + 40, duration: duration)

            symbol.run(SKAction.repeatForever(SKAction.sequence([
                SKAction.group([drift, SKAction.sequence([SKAction.wait(forDuration: duration * 0.7), fadeOut])]),
                respawn,
                riseAgain
            ])))
        }
    }

    // MARK: - Menu Buttons

    private func fabricateMenuButtons(canvasWidth w: CGFloat, canvasHeight h: CGFloat) {
        let btnW = w * 0.27
        let btnH: CGFloat = 38
        let fontSize = ChromaticsPalette.scaledFontMagnitude(10, forCanvasWidth: w)
        let y = h * 0.10
        let spacing: CGFloat = 8
        let totalW = btnW * 3 + spacing * 2
        let startX = (w - totalW) / 2 + btnW / 2

        // Achievements
        achievementEscutcheon = SKShapeNode(rectOf: CGSize(width: btnW, height: btnH), cornerRadius: btnH / 2)
        achievementEscutcheon.fillColor = ChromaticsPalette.slateVeneer
        achievementEscutcheon.strokeColor = ChromaticsPalette.auricGleam.withAlphaComponent(0.3)
        achievementEscutcheon.lineWidth = 1
        achievementEscutcheon.position = CGPoint(x: startX, y: y)
        achievementEscutcheon.zPosition = 10
        achievementEscutcheon.name = "achievementButton"

        let achLabel = SKLabelNode(fontNamed: "Menlo-Bold")
        achLabel.text = "🏆 Achieve"
        achLabel.fontSize = fontSize
        achLabel.fontColor = ChromaticsPalette.ivoryScript
        achLabel.verticalAlignmentMode = .center
        achLabel.zPosition = 11
        achievementEscutcheon.addChild(achLabel)
        addChild(achievementEscutcheon)

        // How to Play
        compendiumEscutcheon = SKShapeNode(rectOf: CGSize(width: btnW, height: btnH), cornerRadius: btnH / 2)
        compendiumEscutcheon.fillColor = ChromaticsPalette.slateVeneer
        compendiumEscutcheon.strokeColor = ChromaticsPalette.ceruleanGlow.withAlphaComponent(0.3)
        compendiumEscutcheon.lineWidth = 1
        compendiumEscutcheon.position = CGPoint(x: startX + btnW + spacing, y: y)
        compendiumEscutcheon.zPosition = 10
        compendiumEscutcheon.name = "compendiumButton"

        let compLabel = SKLabelNode(fontNamed: "Menlo-Bold")
        compLabel.text = "📖 Guide"
        compLabel.fontSize = fontSize
        compLabel.fontColor = ChromaticsPalette.ivoryScript
        compLabel.verticalAlignmentMode = .center
        compLabel.zPosition = 11
        compendiumEscutcheon.addChild(compLabel)
        addChild(compendiumEscutcheon)

        // Rate App
        rateEscutcheon = SKShapeNode(rectOf: CGSize(width: btnW, height: btnH), cornerRadius: btnH / 2)
        rateEscutcheon.fillColor = ChromaticsPalette.slateVeneer
        rateEscutcheon.strokeColor = ChromaticsPalette.verdantPulse.withAlphaComponent(0.3)
        rateEscutcheon.lineWidth = 1
        rateEscutcheon.position = CGPoint(x: startX + (btnW + spacing) * 2, y: y)
        rateEscutcheon.zPosition = 10
        rateEscutcheon.name = "rateButton"

        let rateLabel = SKLabelNode(fontNamed: "Menlo-Bold")
        rateLabel.text = "⭐ Rate"
        rateLabel.fontSize = fontSize
        rateLabel.fontColor = ChromaticsPalette.ivoryScript
        rateLabel.verticalAlignmentMode = .center
        rateLabel.zPosition = 11
        rateEscutcheon.addChild(rateLabel)
        addChild(rateEscutcheon)
    }

    // MARK: - Records

    private func fabricateRecordsDisplay(at position: CGPoint, canvasWidth: CGFloat) {
        recordsContainer = SKNode()
        recordsContainer.position = position
        recordsContainer.zPosition = 10

        let fontSize = ChromaticsPalette.scaledFontMagnitude(12, forCanvasWidth: canvasWidth)
        let lineSpacing: CGFloat = fontSize * 2.2

        let records: [(String, String)] = [
            ("Best Floor", "\(ChronicleKeeper.deepestStratumReached)"),
            ("Best Gold", "\(ChronicleKeeper.maximumDucatsAccrued)"),
            ("Best Kills", "\(ChronicleKeeper.maximumAdversariesVanquished)"),
            ("Expeditions", "\(ChronicleKeeper.totalExpeditionsUndertaken)")
        ]

        let headerLabel = SKLabelNode(fontNamed: "Menlo-Bold")
        headerLabel.text = "— RECORDS —"
        headerLabel.fontSize = fontSize
        headerLabel.fontColor = ChromaticsPalette.auricGleam.withAlphaComponent(0.7)
        headerLabel.position = CGPoint(x: 0, y: lineSpacing * 2)
        recordsContainer.addChild(headerLabel)

        for (index, record) in records.enumerated() {
            let label = SKLabelNode(fontNamed: "Menlo")
            label.text = "\(record.0): \(record.1)"
            label.fontSize = fontSize
            label.fontColor = ChromaticsPalette.ashenScript
            label.position = CGPoint(x: 0, y: lineSpacing * CGFloat(1 - index))
            recordsContainer.addChild(label)
        }

        addChild(recordsContainer)
    }

    // MARK: - Touch

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)

        if commenceEscutcheon.contains(location) {
            commenceEscutcheon.fillColor = ChromaticsPalette.escutcheonPressed
            let gameScene = CylindriumTableau(size: self.size)
            TableauTransmutator.transmuteToTableau(gameScene, from: self)
        } else if achievementEscutcheon.contains(location) {
            let scene = AchievementTableau(size: self.size)
            TableauTransmutator.transmuteWithSlide(scene, from: self, direction: .left)
        } else if compendiumEscutcheon.contains(location) {
            let scene = CompendiumTableau(size: self.size)
            TableauTransmutator.transmuteWithSlide(scene, from: self, direction: .left)
        } else if rateEscutcheon.contains(location) {
            if let windowScene = view?.window?.windowScene {
                SKStoreReviewController.requestReview(in: windowScene)
            }
        }
    }
}
