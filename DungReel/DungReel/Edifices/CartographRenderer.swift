import SpriteKit

/// Renders the dungeon map with nodes, paths, and player position
class CartographRenderer: SKNode {

    private let canvasSize: CGSize
    private let mapHeight: CGFloat
    private var nexusNodes: [String: SKNode] = [:]
    private var nexusPositions: [String: CGPoint] = [:]
    private var wayfarerMarker: SKNode?
    private var pathLines: [SKShapeNode] = []

    init(canvasSize: CGSize, mapHeight: CGFloat) {
        self.canvasSize = canvasSize
        self.mapHeight = mapHeight
        super.init()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Render a stratum (floor) on the map
    func renderStratum(_ stratum: StratumBlueprint, currentNexusId: String) {
        removeAllChildren()
        nexusNodes.removeAll()
        nexusPositions.removeAll()
        pathLines.removeAll()

        let positions = computeNexusPositions(stratum: stratum)
        self.nexusPositions = positions

        // Draw connecting paths first (behind nodes)
        for nexus in stratum.allNexuses {
            guard let fromPos = positions[nexus.identifier] else { continue }
            for route in nexus.egressRoutes {
                guard let toPos = positions[route.destination.identifier] else { continue }
                let pathLine = fabricatePathLine(from: fromPos, to: toPos, isTraversed: nexus.isTraversed)
                addChild(pathLine)
                pathLines.append(pathLine)
            }
        }

        // Draw nodes
        for nexus in stratum.allNexuses {
            guard let pos = positions[nexus.identifier] else { continue }
            let isCurrent = nexus.identifier == currentNexusId
            let nodeVisual = fabricateNexusVisual(nexus: nexus, isCurrent: isCurrent)
            nodeVisual.position = pos
            nodeVisual.zPosition = 10
            addChild(nodeVisual)
            nexusNodes[nexus.identifier] = nodeVisual

            // Breathing glow on current node
            if isCurrent {
                applyBreathingAura(to: nodeVisual, archetype: nexus.archetype)
            }
        }

        placeWayfarerMarker(atNexusId: currentNexusId)
    }

    // MARK: - Position Computation

    private func computeNexusPositions(stratum: StratumBlueprint) -> [String: CGPoint] {
        var positions: [String: CGPoint] = [:]
        var layers: [[CartographNexus]] = []

        var visited = Set<String>()
        var queue: [(CartographNexus, Int)] = [(stratum.ingressNexus, 0)]
        var layerMap: [String: Int] = [:]

        while !queue.isEmpty {
            let (nexus, layer) = queue.removeFirst()
            guard !visited.contains(nexus.identifier) else { continue }
            visited.insert(nexus.identifier)
            layerMap[nexus.identifier] = layer

            while layers.count <= layer { layers.append([]) }
            layers[layer].append(nexus)

            for route in nexus.egressRoutes {
                if !visited.contains(route.destination.identifier) {
                    queue.append((route.destination, layer + 1))
                }
            }
        }

        let layerCount = layers.count
        let usableWidth = canvasSize.width * 0.75
        let usableHeight = mapHeight * 0.60

        for (layerIndex, layerNexuses) in layers.enumerated() {
            let y = usableHeight / 2 - CGFloat(layerIndex) / CGFloat(max(layerCount - 1, 1)) * usableHeight
            let nodeCount = layerNexuses.count
            for (nodeIndex, nexus) in layerNexuses.enumerated() {
                let x: CGFloat
                if nodeCount == 1 {
                    x = 0
                } else {
                    x = -usableWidth / 2 + CGFloat(nodeIndex) / CGFloat(nodeCount - 1) * usableWidth
                }
                positions[nexus.identifier] = CGPoint(x: x, y: y)
            }
        }

        return positions
    }

    // MARK: - Visual Fabrication

    private func fabricateNexusVisual(nexus: CartographNexus, isCurrent: Bool) -> SKNode {
        let container = SKNode()
        let radius: CGFloat = canvasSize.width * 0.04

        // Circle background
        let circle = SKShapeNode(circleOfRadius: radius)
        circle.fillColor = tintForArchetype(nexus.archetype)
        circle.strokeColor = isCurrent ? ChromaticsPalette.ivoryScript : circle.fillColor.withAlphaComponent(0.6)
        circle.lineWidth = isCurrent ? 2.5 : 1.5
        circle.name = "nexusCircle"

        if nexus.isTraversed && !isCurrent {
            circle.alpha = 0.45
        }

        // Icon
        let icon = SKLabelNode(text: nexus.iconGlyph)
        icon.fontSize = radius * 1.1
        icon.verticalAlignmentMode = .center
        icon.horizontalAlignmentMode = .center
        icon.zPosition = 1

        container.addChild(circle)
        container.addChild(icon)
        container.name = nexus.identifier

        return container
    }

    private func fabricatePathLine(from: CGPoint, to: CGPoint, isTraversed: Bool = false) -> SKShapeNode {
        let path = CGMutablePath()
        path.move(to: from)
        path.addLine(to: to)
        let line = SKShapeNode(path: path)
        line.strokeColor = isTraversed
            ? ChromaticsPalette.ashenScript.withAlphaComponent(0.25)
            : ChromaticsPalette.ashenScript.withAlphaComponent(0.5)
        line.lineWidth = isTraversed ? 1.5 : 2
        line.zPosition = 1

        // Subtle glow on untraversed paths
        if !isTraversed {
            line.glowWidth = 1
        }

        return line
    }

    // MARK: - Breathing Aura

    private func applyBreathingAura(to node: SKNode, archetype: NexusArchetype) {
        let radius: CGFloat = canvasSize.width * 0.055
        let aura = SKShapeNode(circleOfRadius: radius)
        aura.fillColor = .clear
        aura.strokeColor = tintForArchetype(archetype).withAlphaComponent(0.4)
        aura.lineWidth = 1.5
        aura.glowWidth = 8
        aura.zPosition = -1
        aura.name = "breathingAura"
        node.addChild(aura)

        let breathe = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.15, duration: 0.8),
            SKAction.fadeAlpha(to: 0.6, duration: 0.8)
        ])
        aura.run(SKAction.repeatForever(breathe))
    }

    // MARK: - Wayfarer Marker

    private func placeWayfarerMarker(atNexusId nexusId: String) {
        wayfarerMarker?.removeFromParent()

        guard let targetNode = nexusNodes[nexusId] else { return }
        let marker = SKLabelNode(text: "🧙")
        marker.fontSize = canvasSize.width * 0.055
        marker.verticalAlignmentMode = .bottom
        marker.position = CGPoint(x: 0, y: canvasSize.width * 0.045)
        marker.zPosition = 15

        let bob = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 4, duration: 0.5),
            SKAction.moveBy(x: 0, y: -4, duration: 0.5)
        ])
        marker.run(SKAction.repeatForever(bob))

        targetNode.addChild(marker)
        wayfarerMarker = marker
    }

    /// Animate wayfarer moving to a new node
    func translocateWayfarer(toNexusId nexusId: String) {
        guard let targetNode = nexusNodes[nexusId] else { return }
        wayfarerMarker?.removeFromParent()

        let marker = SKLabelNode(text: "🧙")
        marker.fontSize = canvasSize.width * 0.055
        marker.verticalAlignmentMode = .bottom
        marker.position = CGPoint(x: 0, y: canvasSize.width * 0.045)
        marker.zPosition = 15

        let bob = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 4, duration: 0.5),
            SKAction.moveBy(x: 0, y: -4, duration: 0.5)
        ])
        marker.run(SKAction.repeatForever(bob))

        targetNode.addChild(marker)
        wayfarerMarker = marker
    }

    // MARK: - Helpers

    private func tintForArchetype(_ archetype: NexusArchetype) -> SKColor {
        switch archetype {
        case .skirmish: return ChromaticsPalette.nexusSkirmish
        case .trove:    return ChromaticsPalette.nexusTrove
        case .emporium: return ChromaticsPalette.nexusEmporium
        case .respite:  return ChromaticsPalette.nexusRespite
        case .overlord: return ChromaticsPalette.nexusOverlord
        case .ingress:  return ChromaticsPalette.ashenScript
        case .egress:   return ChromaticsPalette.ashenScript
        }
    }
}
