import SpriteKit

/// How-to-play / game guide screen
class CompendiumTableau: SKScene {

    private var backEscutcheon: SKShapeNode!
    private var scrollContainer: SKNode!

    private let sections: [(String, String)] = [
        ("🎰 Reel Mechanic",
         "Spin the reels to determine your actions.\nMatch symbols to attack, defend, earn\ngold, heal, or trigger special effects."),
        ("⚔️ Combat",
         "Encounter enemies on each floor.\nYour spin results determine damage dealt\nand received. Match swords to attack,\nshields to defend."),
        ("💎 Symbols",
         "⚔️ Sword — Deal damage\n🛡️ Shield — Reduce damage taken\n💎 Gem — Earn bonus gold\n🧪 Potion — Restore health\n💀 Skull — Bad luck, enemy attacks\n⭐ Star — Powerful wildcard"),
        ("👑 Bosses",
         "Bosses appear on certain floors with\nspecial mechanics: sealing symbols,\nchanging weaknesses, regeneration,\ndouble strikes, and more."),
        ("🗺️ Dungeon Map",
         "Each floor has branching paths.\nYour spin results influence which\npath you take. Choose between\nbattles, shops, treasure, and rest."),
        ("🏪 Shop & Treasure",
         "Visit shops to buy upgrades.\nOpen treasure chests for gold.\nRest at campfires to heal."),
        ("🔮 Relics",
         "Defeat bosses to earn powerful relics.\nRelics provide passive bonuses\nthroughout your expedition."),
        ("🏔️ Progression",
         "Descend through 20 floors of\nincreasing difficulty. Defeat the\nfinal boss on Floor 20 to win!"),
        ("💡 Tips",
         "• Balance offense and defense\n• Save gold for shop upgrades\n• Rest before boss fights\n• Relics stack — collect many!\n• Watch for random events between floors"),
    ]

    override func didMove(to view: SKView) {
        backgroundColor = ChromaticsPalette.abyssBackground
        EphemeraConjurer.conjureDungeonBackdrop(in: self, style: .overture)

        let w = size.width
        let h = size.height
        let safeTop = max(view.safeAreaInsets.top, 20)

        // Header
        let header = SKLabelNode(fontNamed: "Menlo-Bold")
        header.text = "📖 HOW TO PLAY"
        header.fontSize = ChromaticsPalette.scaledFontMagnitude(22, forCanvasWidth: w)
        header.fontColor = ChromaticsPalette.auricGleam
        header.position = CGPoint(x: w / 2, y: h - safeTop - 30)
        header.zPosition = 20
        addChild(header)

        // Back button
        let btnW = w * 0.35
        let btnH: CGFloat = 42
        backEscutcheon = SKShapeNode(rectOf: CGSize(width: btnW, height: btnH), cornerRadius: btnH / 2)
        backEscutcheon.fillColor = ChromaticsPalette.slateVeneer
        backEscutcheon.strokeColor = .clear
        backEscutcheon.position = CGPoint(x: w / 2, y: 36)
        backEscutcheon.zPosition = 20
        backEscutcheon.name = "backButton"

        let backLabel = SKLabelNode(fontNamed: "Menlo-Bold")
        backLabel.text = "BACK"
        backLabel.fontSize = ChromaticsPalette.scaledFontMagnitude(14, forCanvasWidth: w)
        backLabel.fontColor = ChromaticsPalette.ivoryScript
        backLabel.verticalAlignmentMode = .center
        backLabel.zPosition = 21
        backEscutcheon.addChild(backLabel)
        addChild(backEscutcheon)

        // Scroll container
        scrollContainer = SKNode()
        scrollContainer.zPosition = 15
        addChild(scrollContainer)

        populateSections()
    }

    private func populateSections() {
        let w = size.width
        let h = size.height
        let cardW = w - 32
        let fontSize = ChromaticsPalette.scaledFontMagnitude(11, forCanvasWidth: w)
        var currentY = h - max(view?.safeAreaInsets.top ?? 20, 20) - 65

        for section in sections {
            let lines = section.1.components(separatedBy: "\n")
            let cardH: CGFloat = CGFloat(lines.count + 1) * (fontSize * 2.0) + 16

            let card = SKShapeNode(rectOf: CGSize(width: cardW, height: cardH), cornerRadius: 10)
            card.fillColor = ChromaticsPalette.obsidianSurface
            card.strokeColor = ChromaticsPalette.slateVeneer
            card.lineWidth = 1
            card.position = CGPoint(x: w / 2, y: currentY - cardH / 2)

            // Section title
            let title = SKLabelNode(fontNamed: "Menlo-Bold")
            title.text = section.0
            title.fontSize = fontSize * 1.2
            title.fontColor = ChromaticsPalette.auricGleam
            title.horizontalAlignmentMode = .left
            title.position = CGPoint(x: -cardW / 2 + 12, y: cardH / 2 - fontSize * 2.0)
            card.addChild(title)

            // Body lines
            for (i, line) in lines.enumerated() {
                let label = SKLabelNode(fontNamed: "Menlo")
                label.text = line
                label.fontSize = fontSize
                label.fontColor = ChromaticsPalette.ivoryScript.withAlphaComponent(0.8)
                label.horizontalAlignmentMode = .left
                label.position = CGPoint(x: -cardW / 2 + 12, y: cardH / 2 - fontSize * 2.0 * CGFloat(i + 2))
                card.addChild(label)
            }

            scrollContainer.addChild(card)
            currentY -= cardH + 10
        }
    }

    // MARK: - Touch & Scroll

    private var touchStartY: CGFloat = 0
    private var scrollStartY: CGFloat = 0

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        touchStartY = touch.location(in: self).y
        scrollStartY = scrollContainer.position.y
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let currentY = touch.location(in: self).y
        let delta = currentY - touchStartY
        scrollContainer.position.y = scrollStartY + delta
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let moved = abs(location.y - touchStartY)
        guard moved < 10 else { return }

        if backEscutcheon.contains(location) {
            let menu = OvertureTableau(size: self.size)
            TableauTransmutator.transmuteWithSlide(menu, from: self, direction: .right)
        }
    }
}
