import SpriteKit

/// Achievement gallery screen
class AchievementTableau: SKScene {

    private var backEscutcheon: SKShapeNode!
    private var scrollContainer: SKNode!
    private var selectedCategory: AchievementCategory? = nil
    private var categoryButtons: [SKShapeNode] = []
    private let cardHeight: CGFloat = 64

    override func didMove(to view: SKView) {
        backgroundColor = ChromaticsPalette.abyssBackground
        EphemeraConjurer.conjureDungeonBackdrop(in: self, style: .overture)

        let w = size.width
        let h = size.height
        let safeTop = max(view.safeAreaInsets.top, 20)

        // Header
        let header = SKLabelNode(fontNamed: "Menlo-Bold")
        header.text = "🏆 ACHIEVEMENTS"
        header.fontSize = ChromaticsPalette.scaledFontMagnitude(22, forCanvasWidth: w)
        header.fontColor = ChromaticsPalette.auricGleam
        header.position = CGPoint(x: w / 2, y: h - safeTop - 30)
        header.zPosition = 20
        addChild(header)

        // Progress
        let progress = SKLabelNode(fontNamed: "Menlo")
        progress.text = "\(AchievementLedger.unlockedCount) / \(AchievementLedger.totalCount)"
        progress.fontSize = ChromaticsPalette.scaledFontMagnitude(13, forCanvasWidth: w)
        progress.fontColor = ChromaticsPalette.ashenScript
        progress.position = CGPoint(x: w / 2, y: h - safeTop - 55)
        progress.zPosition = 20
        addChild(progress)

        // Category filter tabs
        fabricateCategoryTabs(y: h - safeTop - 85, canvasWidth: w)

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

        populateAchievements()
    }

    // MARK: - Category Tabs

    private func fabricateCategoryTabs(y: CGFloat, canvasWidth: CGFloat) {
        let categories: [(String, AchievementCategory?)] = [
            ("All", nil),
            ("⚔️", .combat),
            ("🗺️", .exploration),
            ("💰", .wealth),
            ("⭐", .mastery),
            ("🎁", .collection),
        ]

        let tabW: CGFloat = canvasWidth / CGFloat(categories.count) - 6
        let tabH: CGFloat = 30
        let startX = (canvasWidth - (tabW + 6) * CGFloat(categories.count)) / 2 + tabW / 2 + 3

        for (i, cat) in categories.enumerated() {
            let tab = SKShapeNode(rectOf: CGSize(width: tabW, height: tabH), cornerRadius: tabH / 2)
            tab.fillColor = cat.1 == selectedCategory ? ChromaticsPalette.escutcheonIdle : ChromaticsPalette.slateVeneer
            tab.strokeColor = .clear
            tab.position = CGPoint(x: startX + CGFloat(i) * (tabW + 6), y: y)
            tab.zPosition = 20
            tab.name = "cat_\(i)"

            let label = SKLabelNode(fontNamed: "Menlo-Bold")
            label.text = cat.0
            label.fontSize = ChromaticsPalette.scaledFontMagnitude(11, forCanvasWidth: canvasWidth)
            label.fontColor = ChromaticsPalette.ivoryScript
            label.verticalAlignmentMode = .center
            label.zPosition = 21
            tab.addChild(label)

            addChild(tab)
            categoryButtons.append(tab)
        }
    }

    // MARK: - Populate

    private func populateAchievements() {
        scrollContainer.removeAllChildren()

        let w = size.width
        let h = size.height
        let filtered: [AchievementMedallion]
        if let cat = selectedCategory {
            filtered = AchievementLedger.allAchievements.filter { $0.category == cat }
        } else {
            filtered = AchievementLedger.allAchievements
        }

        let topY = h - max(view?.safeAreaInsets.top ?? 20, 20) - 115
        let cardW = w - 32

        for (i, achievement) in filtered.enumerated() {
            let y = topY - CGFloat(i) * (cardHeight + 8)
            let card = fabricateAchievementCard(achievement, width: cardW, at: CGPoint(x: w / 2, y: y))
            scrollContainer.addChild(card)
        }
    }

    private func fabricateAchievementCard(_ achievement: AchievementMedallion, width: CGFloat, at position: CGPoint) -> SKNode {
        let unlocked = achievement.isUnlocked
        let card = SKShapeNode(rectOf: CGSize(width: width, height: cardHeight), cornerRadius: 10)
        card.fillColor = unlocked ? ChromaticsPalette.obsidianSurface : ChromaticsPalette.abyssBackground.withAlphaComponent(0.8)
        card.strokeColor = unlocked ? ChromaticsPalette.auricGleam.withAlphaComponent(0.4) : ChromaticsPalette.slateVeneer
        card.lineWidth = 1
        card.position = position

        let fontSize = ChromaticsPalette.scaledFontMagnitude(11, forCanvasWidth: size.width)

        // Icon
        let icon = SKLabelNode(text: unlocked ? achievement.iconGlyph : "🔒")
        icon.fontSize = fontSize * 2.2
        icon.position = CGPoint(x: -width / 2 + 28, y: -4)
        icon.verticalAlignmentMode = .center
        card.addChild(icon)

        // Title
        let title = SKLabelNode(fontNamed: "Menlo-Bold")
        title.text = unlocked ? achievement.appellationText : "???"
        title.fontSize = fontSize * 1.1
        title.fontColor = unlocked ? ChromaticsPalette.auricGleam : ChromaticsPalette.ashenScript
        title.horizontalAlignmentMode = .left
        title.position = CGPoint(x: -width / 2 + 56, y: 6)
        card.addChild(title)

        // Description
        let desc = SKLabelNode(fontNamed: "Menlo")
        desc.text = achievement.descriptionText
        desc.fontSize = fontSize * 0.9
        desc.fontColor = unlocked ? ChromaticsPalette.ivoryScript.withAlphaComponent(0.7) : ChromaticsPalette.ashenScript.withAlphaComponent(0.5)
        desc.horizontalAlignmentMode = .left
        desc.position = CGPoint(x: -width / 2 + 56, y: -12)
        card.addChild(desc)

        return card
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

        // Only handle taps, not scrolls
        guard moved < 10 else { return }

        if backEscutcheon.contains(location) {
            let menu = OvertureTableau(size: self.size)
            TableauTransmutator.transmuteWithSlide(menu, from: self, direction: .right)
            return
        }

        // Category tab taps
        let categories: [AchievementCategory?] = [nil, .combat, .exploration, .wealth, .mastery, .collection]
        for (i, btn) in categoryButtons.enumerated() {
            if btn.contains(location) {
                selectedCategory = categories[i]
                // Update tab colors
                for (j, b) in categoryButtons.enumerated() {
                    b.fillColor = j == i ? ChromaticsPalette.escutcheonIdle : ChromaticsPalette.slateVeneer
                }
                scrollContainer.position.y = 0
                populateAchievements()
                return
            }
        }
    }
}
