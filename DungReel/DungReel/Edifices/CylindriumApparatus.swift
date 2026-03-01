import SpriteKit

/// The 3x3 slot reel machine with spin animation
class CylindriumApparatus: SKNode {

    private let canvasWidth: CGFloat
    private let tileMagnitude: CGFloat
    private let gridSpacing: CGFloat = 8
    private var tileMatrix: [[SigilTileNode]] = []  // [column][row]
    private var currentGrid: [[SigilGlyph]] = []
    private let frameNode: SKShapeNode
    private let middleRowHighlight: SKShapeNode

    var isCurrentlySpinning: Bool = false

    init(canvasWidth: CGFloat) {
        self.canvasWidth = canvasWidth
        self.tileMagnitude = floor((canvasWidth * 0.70 - gridSpacing * 4) / 3)

        let totalWidth = tileMagnitude * 3 + gridSpacing * 2 + 24
        let totalHeight = tileMagnitude * 3 + gridSpacing * 2 + 24

        // Outer frame
        frameNode = SKShapeNode(rectOf: CGSize(width: totalWidth, height: totalHeight), cornerRadius: 14)
        frameNode.fillColor = ChromaticsPalette.obsidianSurface
        frameNode.strokeColor = ChromaticsPalette.auricGleam.withAlphaComponent(0.5)
        frameNode.lineWidth = 2

        // Middle row highlight
        let highlightWidth = totalWidth - 10
        let highlightHeight = tileMagnitude + 6
        middleRowHighlight = SKShapeNode(rectOf: CGSize(width: highlightWidth, height: highlightHeight), cornerRadius: 8)
        middleRowHighlight.fillColor = ChromaticsPalette.auricGleam.withAlphaComponent(0.08)
        middleRowHighlight.strokeColor = ChromaticsPalette.auricGleam.withAlphaComponent(0.3)
        middleRowHighlight.lineWidth = 1.5
        middleRowHighlight.zPosition = 5

        super.init()

        addChild(frameNode)
        addChild(middleRowHighlight)

        // Initialize grid with random symbols
        currentGrid = SigilLexicon.conjurFullGrid()
        fabricateTileMatrix()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Grid Setup

    private func fabricateTileMatrix() {
        tileMatrix.forEach { column in column.forEach { $0.removeFromParent() } }
        tileMatrix.removeAll()

        let startX = -(tileMagnitude + gridSpacing)
        let startY = tileMagnitude + gridSpacing

        for col in 0..<3 {
            var column: [SigilTileNode] = []
            for row in 0..<3 {
                let tile = SigilTileNode(glyph: currentGrid[col][row], tileMagnitude: tileMagnitude)
                let x = startX + CGFloat(col) * (tileMagnitude + gridSpacing)
                let y = startY - CGFloat(row) * (tileMagnitude + gridSpacing)
                tile.position = CGPoint(x: x, y: y)
                tile.zPosition = 10
                addChild(tile)
                column.append(tile)
            }
            tileMatrix.append(column)
        }
    }

    // MARK: - Spin Animation

    func commenceInvocation(excluding proscribedGlyph: SigilGlyph? = nil,
                            completion: @escaping (CylindriumAdjudication) -> Void) {
        guard !isCurrentlySpinning else { return }
        isCurrentlySpinning = true

        // Reset highlights
        tileMatrix.flatMap { $0 }.forEach { $0.extinguishIllumination() }
        frameNode.strokeColor = ChromaticsPalette.auricGleam.withAlphaComponent(0.5)
        frameNode.removeAction(forKey: "tripleFlash")

        // Generate final result grid
        let finalGrid = SigilLexicon.conjurFullGrid(excluding: proscribedGlyph)

        // Animate each column with staggered stop
        let spinCycles = 8
        let columnDelays: [TimeInterval] = [0.0, 0.15, 0.30]
        let cycleDuration: TimeInterval = 0.06

        for col in 0..<3 {
            let delay = columnDelays[col]
            let column = tileMatrix[col]

            var actions: [SKAction] = []

            if delay > 0 {
                actions.append(SKAction.wait(forDuration: delay))
            }

            let totalCycles = spinCycles + col * 3
            for cycle in 0..<totalCycles {
                let isLastCycle = cycle == totalCycles - 1
                actions.append(SKAction.run { [weak self] in
                    guard let self = self else { return }
                    for row in 0..<3 {
                        if isLastCycle {
                            column[row].transmuteGlyph(finalGrid[col][row])
                        } else {
                            column[row].transmuteGlyph(SigilLexicon.conjurRandomGlyph())
                        }
                    }
                })

                let speedFactor: TimeInterval = cycle >= totalCycles - 3 ? 1.5 : 1.0
                actions.append(SKAction.wait(forDuration: cycleDuration * speedFactor))
            }

            // Enhanced column stop — stronger bounce
            actions.append(SKAction.run {
                for row in 0..<3 {
                    let bounce = SKAction.sequence([
                        SKAction.moveBy(x: 0, y: -6, duration: 0.04),
                        SKAction.moveBy(x: 0, y: 8, duration: 0.06),
                        SKAction.moveBy(x: 0, y: -2, duration: 0.04)
                    ])
                    column[row].run(bounce)
                }
            })

            let columnSequence = SKAction.sequence(actions)
            self.run(columnSequence, withKey: "spinColumn\(col)")
        }

        // After all columns stop, evaluate result
        let totalDuration = columnDelays[2] + Double(spinCycles + 6) * cycleDuration * 1.2 + 0.3
        let evaluateAction = SKAction.sequence([
            SKAction.wait(forDuration: totalDuration),
            SKAction.run { [weak self] in
                guard let self = self else { return }
                self.currentGrid = finalGrid
                self.isCurrentlySpinning = false

                let adjudication = SigilLexicon.adjudicateMiddleRow(grid: finalGrid)

                // Highlight middle row
                for col in 0..<3 {
                    self.tileMatrix[col][1].illuminateAsVictor()
                }

                // Skull warning on middle row skulls
                for col in 0..<3 {
                    if finalGrid[col][1] == .memento {
                        self.tileMatrix[col][1].manifestCalamityWarning()
                    }
                }

                // Triple match — frame flash
                if adjudication.isTrigram {
                    self.enactTrigramCelebration()
                }

                completion(adjudication)
            }
        ])
        run(evaluateAction, withKey: "evaluateResult")
    }

    // MARK: - Triple Match Celebration

    private func enactTrigramCelebration() {
        let flashGold = SKAction.run { [weak self] in
            self?.frameNode.strokeColor = ChromaticsPalette.auricGleam
            self?.frameNode.glowWidth = 10
        }
        let flashOff = SKAction.run { [weak self] in
            self?.frameNode.glowWidth = 0
        }
        let flashCycle = SKAction.sequence([
            flashGold,
            SKAction.wait(forDuration: 0.12),
            flashOff,
            SKAction.wait(forDuration: 0.08)
        ])
        let resetGlow = SKAction.run { [weak self] in
            self?.frameNode.strokeColor = ChromaticsPalette.auricGleam.withAlphaComponent(0.5)
            self?.frameNode.glowWidth = 0
        }
        frameNode.run(SKAction.sequence([
            SKAction.repeat(flashCycle, count: 4),
            resetGlow
        ]), withKey: "tripleFlash")
    }
}
