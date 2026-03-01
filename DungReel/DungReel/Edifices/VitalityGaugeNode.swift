import SpriteKit

/// Animated HP bar component
class VitalityGaugeNode: SKNode {

    private let gaugeWidth: CGFloat
    private let gaugeHeight: CGFloat
    private let backdropBar: SKShapeNode
    private let fillBar: SKShapeNode
    private let vitalityLabel: SKLabelNode
    private let iconLabel: SKLabelNode

    init(gaugeWidth: CGFloat, gaugeHeight: CGFloat = 14) {
        self.gaugeWidth = gaugeWidth
        self.gaugeHeight = gaugeHeight

        // Background bar
        backdropBar = SKShapeNode(rectOf: CGSize(width: gaugeWidth, height: gaugeHeight), cornerRadius: gaugeHeight / 2)
        backdropBar.fillColor = ChromaticsPalette.vitalityDepleted
        backdropBar.strokeColor = .clear

        // Fill bar
        fillBar = SKShapeNode(rectOf: CGSize(width: gaugeWidth, height: gaugeHeight), cornerRadius: gaugeHeight / 2)
        fillBar.fillColor = ChromaticsPalette.vitalityReplete
        fillBar.strokeColor = .clear

        // Label
        vitalityLabel = SKLabelNode(fontNamed: "Menlo-Bold")
        vitalityLabel.fontSize = gaugeHeight * 0.75
        vitalityLabel.fontColor = ChromaticsPalette.ivoryScript
        vitalityLabel.verticalAlignmentMode = .center
        vitalityLabel.horizontalAlignmentMode = .center
        vitalityLabel.zPosition = 2

        // Heart icon
        iconLabel = SKLabelNode(text: "❤️")
        iconLabel.fontSize = gaugeHeight * 1.2
        iconLabel.verticalAlignmentMode = .center
        iconLabel.horizontalAlignmentMode = .center
        iconLabel.position = CGPoint(x: -gaugeWidth / 2 - gaugeHeight, y: 0)

        super.init()

        addChild(backdropBar)
        addChild(fillBar)
        addChild(vitalityLabel)
        addChild(iconLabel)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Update the gauge to reflect current vitality
    func refreshGauge(currentVitality: Int, ceilingVitality: Int) {
        let fraction = ceilingVitality > 0 ? CGFloat(currentVitality) / CGFloat(ceilingVitality) : 0
        let clampedFraction = max(0, min(1, fraction))

        // Animate fill width
        let targetWidth = gaugeWidth * clampedFraction
        let newPath = CGPath(roundedRect: CGRect(x: -gaugeWidth / 2, y: -gaugeHeight / 2,
                                                  width: targetWidth, height: gaugeHeight),
                             cornerWidth: gaugeHeight / 2, cornerHeight: gaugeHeight / 2, transform: nil)
        let animateResize = SKAction.run { [weak self] in
            self?.fillBar.path = newPath
        }
        fillBar.run(animateResize)

        // Color based on fraction
        if clampedFraction > 0.5 {
            fillBar.fillColor = ChromaticsPalette.vitalityReplete
        } else if clampedFraction > 0.25 {
            fillBar.fillColor = ChromaticsPalette.vitalityWaning
        } else {
            fillBar.fillColor = ChromaticsPalette.vitalityPerilous
        }

        vitalityLabel.text = "\(currentVitality)/\(ceilingVitality)"
    }
}
