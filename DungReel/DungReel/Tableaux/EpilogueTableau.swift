import SpriteKit

/// Game Over / Victory results screen
class EpilogueTableau: SKScene {

    var isVictorious: Bool = false
    var stratumReached: Int = 0
    var adversariesVanquished: Int = 0
    var ducatsAccrued: Int = 0

    private var retryEscutcheon: SKShapeNode!

    override func didMove(to view: SKView) {
        backgroundColor = ChromaticsPalette.abyssBackground

        let w = size.width
        let h = size.height

        // Immersive dungeon background
        EphemeraConjurer.conjureDungeonBackdrop(in: self, style: isVictorious ? .epilogue : .crimson)

        // Victory particles or defeat ambience
        if isVictorious {
            EphemeraConjurer.conjureVictoryCelebration(in: self)
        }

        // Result header
        let headerLabel = SKLabelNode(fontNamed: "Menlo-Bold")
        headerLabel.text = isVictorious ? "VICTORY!" : "DEFEATED"
        headerLabel.fontSize = ChromaticsPalette.scaledFontMagnitude(30, forCanvasWidth: w)
        headerLabel.fontColor = isVictorious ? ChromaticsPalette.auricGleam : ChromaticsPalette.crimsonFlare
        headerLabel.position = CGPoint(x: w / 2, y: h * 0.75)
        headerLabel.zPosition = 10
        headerLabel.setScale(0.5)
        headerLabel.alpha = 0
        addChild(headerLabel)

        headerLabel.run(SKAction.group([
            SKAction.fadeIn(withDuration: 0.3),
            SKAction.scale(to: 1.0, duration: 0.3)
        ]))

        // Subtitle
        let subLabel = SKLabelNode(fontNamed: "Menlo")
        subLabel.text = isVictorious ? "The dungeon is conquered!" : "Your expedition has ended..."
        subLabel.fontSize = ChromaticsPalette.scaledFontMagnitude(13, forCanvasWidth: w)
        subLabel.fontColor = ChromaticsPalette.ashenScript
        subLabel.position = CGPoint(x: w / 2, y: h * 0.69)
        subLabel.zPosition = 10
        subLabel.alpha = 0
        addChild(subLabel)
        subLabel.run(SKAction.sequence([SKAction.wait(forDuration: 0.3), SKAction.fadeIn(withDuration: 0.3)]))

        // Stats — staggered pop-in
        let fontSize = ChromaticsPalette.scaledFontMagnitude(15, forCanvasWidth: w)
        let lineSpacing: CGFloat = fontSize * 2.5
        let statsStartY = h * 0.55

        let stats: [(String, String, String)] = [
            ("🏔️", "Depth Reached", "Floor \(stratumReached)"),
            ("⚔️", "Foes Vanquished", "\(adversariesVanquished)"),
            ("💰", "Gold Earned", "\(ducatsAccrued)")
        ]

        for (index, stat) in stats.enumerated() {
            let y = statsStartY - CGFloat(index) * lineSpacing
            let delay = 0.5 + Double(index) * 0.25

            let rowContainer = SKNode()
            rowContainer.position = CGPoint(x: 0, y: y)
            rowContainer.zPosition = 10
            rowContainer.alpha = 0
            rowContainer.setScale(0.8)
            addChild(rowContainer)

            let iconLabel = SKLabelNode(text: stat.0)
            iconLabel.fontSize = fontSize * 1.3
            iconLabel.position = CGPoint(x: w * 0.15, y: 0)
            iconLabel.verticalAlignmentMode = .center
            rowContainer.addChild(iconLabel)

            let nameLabel = SKLabelNode(fontNamed: "Menlo")
            nameLabel.text = stat.1
            nameLabel.fontSize = fontSize * 0.85
            nameLabel.fontColor = ChromaticsPalette.ashenScript
            nameLabel.position = CGPoint(x: w * 0.42, y: 0)
            nameLabel.verticalAlignmentMode = .center
            nameLabel.horizontalAlignmentMode = .left
            rowContainer.addChild(nameLabel)

            let valueLabel = SKLabelNode(fontNamed: "Menlo-Bold")
            valueLabel.text = stat.2
            valueLabel.fontSize = fontSize
            valueLabel.fontColor = ChromaticsPalette.ivoryScript
            valueLabel.position = CGPoint(x: w * 0.88, y: 0)
            valueLabel.verticalAlignmentMode = .center
            valueLabel.horizontalAlignmentMode = .right
            rowContainer.addChild(valueLabel)

            rowContainer.run(SKAction.sequence([
                SKAction.wait(forDuration: delay),
                SKAction.group([
                    SKAction.fadeIn(withDuration: 0.25),
                    SKAction.scale(to: 1.0, duration: 0.25)
                ])
            ]))
        }

        // New record indicator
        let isNewBest = stratumReached > ChronicleKeeper.deepestStratumReached ||
                        ducatsAccrued > ChronicleKeeper.maximumDucatsAccrued ||
                        adversariesVanquished > ChronicleKeeper.maximumAdversariesVanquished

        if isNewBest {
            let newRecordLabel = SKLabelNode(fontNamed: "Menlo-Bold")
            newRecordLabel.text = "★ NEW RECORD ★"
            newRecordLabel.fontSize = ChromaticsPalette.scaledFontMagnitude(16, forCanvasWidth: w)
            newRecordLabel.fontColor = ChromaticsPalette.auricGleam
            newRecordLabel.position = CGPoint(x: w / 2, y: statsStartY - 3 * lineSpacing)
            newRecordLabel.zPosition = 10
            newRecordLabel.alpha = 0
            addChild(newRecordLabel)

            newRecordLabel.run(SKAction.sequence([
                SKAction.wait(forDuration: 1.3),
                SKAction.fadeIn(withDuration: 0.2),
                SKAction.repeatForever(SKAction.sequence([
                    SKAction.fadeAlpha(to: 0.3, duration: 0.5),
                    SKAction.fadeAlpha(to: 1.0, duration: 0.5)
                ]))
            ]))
        }

        // Save records
        ChronicleKeeper.inscribeExpeditionResult(
            stratumReached: stratumReached,
            ducatsAccrued: ducatsAccrued,
            adversariesVanquished: adversariesVanquished
        )

        // Retry button
        let btnWidth = w * 0.55
        let btnHeight: CGFloat = 50
        retryEscutcheon = SKShapeNode(rectOf: CGSize(width: btnWidth, height: btnHeight), cornerRadius: btnHeight / 2)
        retryEscutcheon.fillColor = ChromaticsPalette.escutcheonIdle
        retryEscutcheon.strokeColor = .clear
        retryEscutcheon.position = CGPoint(x: w / 2, y: h * 0.18)
        retryEscutcheon.zPosition = 10
        retryEscutcheon.name = "retryButton"
        retryEscutcheon.alpha = 0

        let retryLabel = SKLabelNode(fontNamed: "Menlo-Bold")
        retryLabel.text = "TRY AGAIN"
        retryLabel.fontSize = ChromaticsPalette.scaledFontMagnitude(16, forCanvasWidth: w)
        retryLabel.fontColor = ChromaticsPalette.ivoryScript
        retryLabel.verticalAlignmentMode = .center
        retryLabel.zPosition = 11
        retryEscutcheon.addChild(retryLabel)
        addChild(retryEscutcheon)

        // Menu button
        let menuBtn = SKShapeNode(rectOf: CGSize(width: btnWidth, height: btnHeight), cornerRadius: btnHeight / 2)
        menuBtn.fillColor = ChromaticsPalette.slateVeneer
        menuBtn.strokeColor = .clear
        menuBtn.position = CGPoint(x: w / 2, y: h * 0.10)
        menuBtn.zPosition = 10
        menuBtn.name = "menuButton"
        menuBtn.alpha = 0

        let menuLabel = SKLabelNode(fontNamed: "Menlo-Bold")
        menuLabel.text = "MAIN MENU"
        menuLabel.fontSize = ChromaticsPalette.scaledFontMagnitude(14, forCanvasWidth: w)
        menuLabel.fontColor = ChromaticsPalette.ashenScript
        menuLabel.verticalAlignmentMode = .center
        menuLabel.zPosition = 11
        menuBtn.addChild(menuLabel)
        addChild(menuBtn)

        // Buttons fade in after stats
        let buttonDelay = 1.5
        retryEscutcheon.run(SKAction.sequence([SKAction.wait(forDuration: buttonDelay), SKAction.fadeIn(withDuration: 0.3)]))
        menuBtn.run(SKAction.sequence([SKAction.wait(forDuration: buttonDelay), SKAction.fadeIn(withDuration: 0.3)]))
    }

    // MARK: - Touch

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)

        if retryEscutcheon.contains(location) {
            let gameScene = CylindriumTableau(size: self.size)
            TableauTransmutator.transmuteToTableau(gameScene, from: self)
        }

        if let menuBtn = childNode(withName: "menuButton") as? SKShapeNode, menuBtn.contains(location) {
            let menuScene = OvertureTableau(size: self.size)
            TableauTransmutator.transmuteToTableau(menuScene, from: self)
        }
    }
}
