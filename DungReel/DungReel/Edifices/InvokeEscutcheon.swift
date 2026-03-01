import SpriteKit

/// Stylish SPIN button with glow and pulse animation
class InvokeEscutcheon: SKNode {

    private let escutcheonBody: SKShapeNode
    private let captionLabel: SKLabelNode
    private let glowRing: SKShapeNode
    private let buttonRadius: CGFloat
    var isInteractable: Bool = true {
        didSet { refreshAppearance() }
    }

    var onInvocationTriggered: (() -> Void)?

    init(buttonRadius: CGFloat) {
        self.buttonRadius = buttonRadius

        // Outer glow ring
        glowRing = SKShapeNode(circleOfRadius: buttonRadius + 6)
        glowRing.fillColor = ChromaticsPalette.escutcheonIdle.withAlphaComponent(0.2)
        glowRing.strokeColor = ChromaticsPalette.escutcheonIdle.withAlphaComponent(0.5)
        glowRing.lineWidth = 2
        glowRing.glowWidth = 8

        // Main button body
        escutcheonBody = SKShapeNode(circleOfRadius: buttonRadius)
        escutcheonBody.fillColor = ChromaticsPalette.escutcheonIdle
        escutcheonBody.strokeColor = .clear
        escutcheonBody.zPosition = 1

        // Label
        captionLabel = SKLabelNode(fontNamed: "Menlo-Bold")
        captionLabel.text = "SPIN"
        captionLabel.fontSize = buttonRadius * 0.45
        captionLabel.fontColor = ChromaticsPalette.ivoryScript
        captionLabel.verticalAlignmentMode = .center
        captionLabel.horizontalAlignmentMode = .center
        captionLabel.zPosition = 2

        super.init()
        isUserInteractionEnabled = true

        addChild(glowRing)
        addChild(escutcheonBody)
        addChild(captionLabel)

        commenceIdlePulsation()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Appearance

    private func refreshAppearance() {
        if isInteractable {
            escutcheonBody.fillColor = ChromaticsPalette.escutcheonIdle
            glowRing.alpha = 1.0
            captionLabel.fontColor = ChromaticsPalette.ivoryScript
        } else {
            escutcheonBody.fillColor = ChromaticsPalette.escutcheonDisabled
            glowRing.alpha = 0.3
            captionLabel.fontColor = ChromaticsPalette.ashenScript
        }
    }

    private func commenceIdlePulsation() {
        let scaleUp = SKAction.scale(to: 1.08, duration: 0.8)
        scaleUp.timingMode = .easeInEaseOut
        let scaleDown = SKAction.scale(to: 1.0, duration: 0.8)
        scaleDown.timingMode = .easeInEaseOut
        glowRing.run(SKAction.repeatForever(SKAction.sequence([scaleUp, scaleDown])), withKey: "idlePulse")
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isInteractable else { return }
        escutcheonBody.fillColor = ChromaticsPalette.escutcheonPressed
        let shrink = SKAction.scale(to: 0.92, duration: 0.08)
        escutcheonBody.run(shrink)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isInteractable else { return }
        escutcheonBody.fillColor = ChromaticsPalette.escutcheonIdle
        let expand = SKAction.scale(to: 1.0, duration: 0.08)
        escutcheonBody.run(expand)

        if let touch = touches.first {
            let location = touch.location(in: self)
            if escutcheonBody.contains(location) {
                onInvocationTriggered?()
            }
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        escutcheonBody.fillColor = isInteractable ? ChromaticsPalette.escutcheonIdle : ChromaticsPalette.escutcheonDisabled
        escutcheonBody.setScale(1.0)
    }
}
