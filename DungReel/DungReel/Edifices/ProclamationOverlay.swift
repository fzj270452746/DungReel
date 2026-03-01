import SpriteKit

/// Custom styled dialog overlay (replaces UIAlertController)
class ProclamationOverlay: SKNode {

    private let canvasSize: CGSize
    private let dimmingVeil: SKShapeNode
    private var panelNode: SKShapeNode
    private let titleLabel: SKLabelNode
    private let bodyLabel: SKLabelNode
    private var actionEscutcheons: [SKShapeNode] = []
    private let panelWidth: CGFloat
    private var panelHeight: CGFloat

    init(canvasSize: CGSize) {
        self.canvasSize = canvasSize
        self.panelWidth = canvasSize.width * 0.82
        self.panelHeight = min(canvasSize.height * 0.30, 280)

        // Full-screen dimming backdrop
        dimmingVeil = SKShapeNode(rectOf: canvasSize)
        dimmingVeil.fillColor = SKColor.black.withAlphaComponent(0.6)
        dimmingVeil.strokeColor = .clear
        dimmingVeil.zPosition = 900

        // Panel
        panelNode = SKShapeNode(rectOf: CGSize(width: panelWidth, height: panelHeight), cornerRadius: 16)
        panelNode.fillColor = ChromaticsPalette.obsidianSurface
        panelNode.strokeColor = ChromaticsPalette.auricGleam.withAlphaComponent(0.4)
        panelNode.lineWidth = 2
        panelNode.zPosition = 901

        // Title
        titleLabel = SKLabelNode(fontNamed: "Menlo-Bold")
        titleLabel.fontSize = ChromaticsPalette.scaledFontMagnitude(18, forCanvasWidth: canvasSize.width)
        titleLabel.fontColor = ChromaticsPalette.auricGleam
        titleLabel.verticalAlignmentMode = .center
        titleLabel.horizontalAlignmentMode = .center
        titleLabel.position = CGPoint(x: 0, y: panelHeight * 0.32)
        titleLabel.zPosition = 902

        // Body
        bodyLabel = SKLabelNode(fontNamed: "Menlo")
        bodyLabel.fontSize = ChromaticsPalette.scaledFontMagnitude(12, forCanvasWidth: canvasSize.width)
        bodyLabel.fontColor = ChromaticsPalette.ivoryScript
        bodyLabel.verticalAlignmentMode = .top
        bodyLabel.horizontalAlignmentMode = .center
        bodyLabel.numberOfLines = 0
        bodyLabel.preferredMaxLayoutWidth = panelWidth * 0.85
        bodyLabel.position = CGPoint(x: 0, y: panelHeight * 0.18)
        bodyLabel.zPosition = 902

        super.init()
        isUserInteractionEnabled = true
        zPosition = 899

        addChild(dimmingVeil)
        addChild(panelNode)
        panelNode.addChild(titleLabel)
        panelNode.addChild(bodyLabel)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Configuration

    func configureProclamation(title: String, body: String, actions: [(String, () -> Void)]) {
        titleLabel.text = title
        bodyLabel.text = body

        // Remove old buttons
        actionEscutcheons.forEach { $0.removeFromParent() }
        actionEscutcheons.removeAll()

        let useVertical = actions.count > 2
        let buttonHeight: CGFloat = 40
        let buttonSpacing: CGFloat = 10
        let topPadding: CGFloat = 20
        let bottomPadding: CGFloat = 20
        let gapBetweenTextAndButtons: CGFloat = 16

        // Measure actual text heights
        let titleHeight = titleLabel.frame.height
        let bodyHeight = bodyLabel.frame.height

        // Calculate total buttons height
        let buttonsHeight: CGFloat
        if useVertical {
            buttonsHeight = CGFloat(actions.count) * buttonHeight + CGFloat(actions.count - 1) * buttonSpacing
        } else {
            buttonsHeight = buttonHeight
        }

        // Compute needed panel height
        let neededHeight = topPadding + titleHeight + 8 + bodyHeight + gapBetweenTextAndButtons + buttonsHeight + bottomPadding
        let finalHeight = max(neededHeight, panelHeight)

        if finalHeight != panelHeight || useVertical {
            panelHeight = finalHeight
            panelNode.removeFromParent()
            panelNode = SKShapeNode(rectOf: CGSize(width: panelWidth, height: panelHeight), cornerRadius: 16)
            panelNode.fillColor = ChromaticsPalette.obsidianSurface
            panelNode.strokeColor = ChromaticsPalette.auricGleam.withAlphaComponent(0.4)
            panelNode.lineWidth = 2
            panelNode.zPosition = 901
            addChild(panelNode)
            panelNode.addChild(titleLabel)
            panelNode.addChild(bodyLabel)
        }

        // Position title at top
        let titleY = panelHeight / 2 - topPadding - titleHeight / 2
        titleLabel.position = CGPoint(x: 0, y: titleY)

        // Position body below title
        let bodyTopY = titleY - titleHeight / 2 - 8
        bodyLabel.position = CGPoint(x: 0, y: bodyTopY)

        // Position buttons from bottom up
        if useVertical {
            let buttonWidth = panelWidth * 0.75
            var yOffset = -panelHeight / 2 + bottomPadding + buttonsHeight - buttonHeight / 2

            for (index, action) in actions.enumerated() {
                let btn = SKShapeNode(rectOf: CGSize(width: buttonWidth, height: buttonHeight), cornerRadius: buttonHeight / 2)
                btn.fillColor = index == 0 ? ChromaticsPalette.escutcheonIdle : ChromaticsPalette.slateVeneer
                btn.strokeColor = .clear
                btn.position = CGPoint(x: 0, y: yOffset)
                btn.zPosition = 903
                btn.name = "proclamationAction_\(index)"

                let label = SKLabelNode(fontNamed: "Menlo-Bold")
                label.text = action.0
                label.fontSize = ChromaticsPalette.scaledFontMagnitude(13, forCanvasWidth: canvasSize.width)
                label.fontColor = ChromaticsPalette.ivoryScript
                label.verticalAlignmentMode = .center
                label.horizontalAlignmentMode = .center
                label.zPosition = 904
                btn.addChild(label)

                panelNode.addChild(btn)
                actionEscutcheons.append(btn)
                yOffset -= buttonHeight + buttonSpacing
            }
        } else {
            let buttonWidth = panelWidth * 0.36
            let totalButtonsWidth = CGFloat(actions.count) * buttonWidth + CGFloat(actions.count - 1) * 12
            var xOffset = -totalButtonsWidth / 2 + buttonWidth / 2
            let btnY = -panelHeight / 2 + bottomPadding + buttonHeight / 2

            for (index, action) in actions.enumerated() {
                let btn = SKShapeNode(rectOf: CGSize(width: buttonWidth, height: buttonHeight), cornerRadius: buttonHeight / 2)
                btn.fillColor = index == 0 ? ChromaticsPalette.escutcheonIdle : ChromaticsPalette.slateVeneer
                btn.strokeColor = .clear
                btn.position = CGPoint(x: xOffset, y: btnY)
                btn.zPosition = 903
                btn.name = "proclamationAction_\(index)"

                let label = SKLabelNode(fontNamed: "Menlo-Bold")
                label.text = action.0
                label.fontSize = ChromaticsPalette.scaledFontMagnitude(13, forCanvasWidth: canvasSize.width)
                label.fontColor = ChromaticsPalette.ivoryScript
                label.verticalAlignmentMode = .center
                label.horizontalAlignmentMode = .center
                label.zPosition = 904
                btn.addChild(label)

                panelNode.addChild(btn)
                actionEscutcheons.append(btn)
                xOffset += buttonWidth + 12
            }
        }

        // Store callbacks
        self.actionCallbacks = actions.map { $0.1 }
    }

    private var actionCallbacks: [() -> Void] = []

    // MARK: - Presentation

    func presentWithKinesis() {
        panelNode.setScale(0.5)
        panelNode.alpha = 0
        dimmingVeil.alpha = 0

        let fadeVeil = SKAction.fadeAlpha(to: 1.0, duration: 0.2)
        let scaleUp = SKAction.scale(to: 1.0, duration: 0.25)
        scaleUp.timingMode = .easeOut
        let fadeIn = SKAction.fadeAlpha(to: 1.0, duration: 0.2)

        dimmingVeil.run(fadeVeil)
        panelNode.run(SKAction.group([scaleUp, fadeIn]))
    }

    func dismissWithKinesis(completion: (() -> Void)? = nil) {
        let fadeVeil = SKAction.fadeAlpha(to: 0, duration: 0.15)
        let scaleDown = SKAction.scale(to: 0.8, duration: 0.15)
        let fadeOut = SKAction.fadeAlpha(to: 0, duration: 0.15)

        dimmingVeil.run(fadeVeil)
        panelNode.run(SKAction.group([scaleDown, fadeOut])) { [weak self] in
            self?.removeFromParent()
            completion?()
        }
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: panelNode)

        for btn in actionEscutcheons {
            if btn.contains(location) {
                btn.fillColor = ChromaticsPalette.escutcheonPressed
            }
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: panelNode)

        for (index, btn) in actionEscutcheons.enumerated() {
            if btn.contains(location), index < actionCallbacks.count {
                dismissWithKinesis { [weak self] in
                    self?.actionCallbacks[index]()
                }
                return
            }
        }

        // Reset button colors
        for (index, btn) in actionEscutcheons.enumerated() {
            btn.fillColor = index == 0 ? ChromaticsPalette.escutcheonIdle : ChromaticsPalette.slateVeneer
        }
    }
}
