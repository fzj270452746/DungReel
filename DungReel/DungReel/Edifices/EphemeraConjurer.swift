import SpriteKit

/// Centralized factory for visual ephemera: particles, floating numbers, screen shake
enum EphemeraConjurer {

    // MARK: - Immersive Dungeon Background

    /// Builds a rich, layered dungeon background with fog, runes, torchlight, and vignette
    static func conjureDungeonBackdrop(in scene: SKScene, parentNode: SKNode? = nil, style: BackdropStyle = .abyss) {
        let target = parentNode ?? scene
        let w = scene.size.width
        let h = scene.size.height

        // 1) Multi-stop gradient
        let gradientNode = SKSpriteNode(texture: fabricateMultiStopGradient(size: scene.size, style: style))
        gradientNode.size = scene.size
        gradientNode.position = CGPoint(x: w / 2, y: h / 2)
        gradientNode.zPosition = -10
        target.addChild(gradientNode)

        // 2) Subtle stone texture pattern
        conjureStoneMosaic(size: scene.size, parent: target)

        // 3) Drifting fog layers
        conjureFogLayers(size: scene.size, parent: target)

        // 4) Floating rune glyphs
        conjureFloatingRunes(size: scene.size, parent: target)

        // 5) Flickering torch particles along edges
        conjureTorchEmbers(size: scene.size, parent: target)

        // 6) Vignette overlay
        conjureVignette(size: scene.size, parent: target)
    }

    enum BackdropStyle {
        case abyss      // deep purple-blue (gameplay)
        case overture   // darker, more mysterious (menu)
        case epilogue   // tinted by victory/defeat
        case crimson    // red-tinted for defeat
    }

    private static func fabricateMultiStopGradient(size: CGSize, style: BackdropStyle) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let colorSpace = CGColorSpaceCreateDeviceRGB()
            let colors: [CGColor]
            let locations: [CGFloat]

            switch style {
            case .abyss:
                colors = [
                    SKColor(red: 0.05, green: 0.02, blue: 0.20, alpha: 1.0).cgColor,
                    SKColor(red: 0.10, green: 0.04, blue: 0.35, alpha: 1.0).cgColor,
                    SKColor(red: 0.18, green: 0.06, blue: 0.40, alpha: 1.0).cgColor,
                    SKColor(red: 0.08, green: 0.15, blue: 0.35, alpha: 1.0).cgColor,
                ]
                locations = [0.0, 0.35, 0.7, 1.0]
            case .overture:
                colors = [
                    SKColor(red: 0.04, green: 0.01, blue: 0.18, alpha: 1.0).cgColor,
                    SKColor(red: 0.15, green: 0.03, blue: 0.35, alpha: 1.0).cgColor,
                    SKColor(red: 0.25, green: 0.05, blue: 0.45, alpha: 1.0).cgColor,
                    SKColor(red: 0.10, green: 0.10, blue: 0.40, alpha: 1.0).cgColor,
                ]
                locations = [0.0, 0.3, 0.65, 1.0]
            case .epilogue:
                colors = [
                    SKColor(red: 0.15, green: 0.10, blue: 0.02, alpha: 1.0).cgColor,
                    SKColor(red: 0.25, green: 0.18, blue: 0.05, alpha: 1.0).cgColor,
                    SKColor(red: 0.18, green: 0.08, blue: 0.30, alpha: 1.0).cgColor,
                    SKColor(red: 0.06, green: 0.05, blue: 0.25, alpha: 1.0).cgColor,
                ]
                locations = [0.0, 0.3, 0.65, 1.0]
            case .crimson:
                colors = [
                    SKColor(red: 0.25, green: 0.03, blue: 0.08, alpha: 1.0).cgColor,
                    SKColor(red: 0.35, green: 0.05, blue: 0.12, alpha: 1.0).cgColor,
                    SKColor(red: 0.20, green: 0.03, blue: 0.25, alpha: 1.0).cgColor,
                    SKColor(red: 0.08, green: 0.02, blue: 0.18, alpha: 1.0).cgColor,
                ]
                locations = [0.0, 0.3, 0.65, 1.0]
            }

            guard let gradient = CGGradient(
                colorsSpace: colorSpace,
                colors: colors as CFArray,
                locations: locations
            ) else { return }

            ctx.cgContext.drawLinearGradient(
                gradient,
                start: CGPoint(x: 0, y: 0),
                end: CGPoint(x: 0, y: size.height),
                options: []
            )
        }
        return SKTexture(image: image)
    }

    /// Faint grid of stone-like rectangles for texture
    private static func conjureStoneMosaic(size: CGSize, parent: SKNode) {
        let mosaicLayer = SKNode()
        mosaicLayer.zPosition = -9
        mosaicLayer.alpha = 0.12
        parent.addChild(mosaicLayer)

        let tileW: CGFloat = 40
        let tileH: CGFloat = 20
        let cols = Int(size.width / tileW) + 1
        let rows = Int(size.height / tileH) + 1

        for row in 0..<rows {
            let offsetX: CGFloat = row % 2 == 0 ? 0 : tileW / 2
            for col in 0..<cols {
                let rect = SKShapeNode(rectOf: CGSize(width: tileW - 1, height: tileH - 1), cornerRadius: 1)
                rect.fillColor = SKColor(white: CGFloat.random(in: 0.15...0.25), alpha: 1.0)
                rect.strokeColor = SKColor(white: 0.3, alpha: 0.3)
                rect.lineWidth = 0.5
                rect.position = CGPoint(
                    x: CGFloat(col) * tileW + offsetX + tileW / 2,
                    y: CGFloat(row) * tileH + tileH / 2
                )
                mosaicLayer.addChild(rect)
            }
        }
    }

    /// Two fog layers drifting horizontally in opposite directions
    private static func conjureFogLayers(size: CGSize, parent: SKNode) {
        for i in 0..<2 {
            let fogLayer = SKNode()
            fogLayer.zPosition = -5 + CGFloat(i)
            fogLayer.alpha = CGFloat.random(in: 0.10...0.20)
            parent.addChild(fogLayer)

            let fogCount = 6
            for _ in 0..<fogCount {
                let fogW = CGFloat.random(in: size.width * 0.4...size.width * 0.8)
                let fogH = CGFloat.random(in: 40...100)
                let fog = SKShapeNode(ellipseOf: CGSize(width: fogW, height: fogH))
                fog.fillColor = i == 0
                    ? ChromaticsPalette.amethystShimmer.withAlphaComponent(0.6)
                    : ChromaticsPalette.ceruleanGlow.withAlphaComponent(0.5)
                fog.strokeColor = .clear
                fog.position = CGPoint(
                    x: CGFloat.random(in: 0...size.width),
                    y: CGFloat.random(in: 0...size.height)
                )
                fog.glowWidth = 40
                fogLayer.addChild(fog)
            }

            let direction: CGFloat = i == 0 ? 1 : -1
            let drift = SKAction.moveBy(x: direction * size.width * 0.3, y: 0, duration: TimeInterval.random(in: 20...35))
            let driftBack = drift.reversed()
            let verticalSway = SKAction.sequence([
                SKAction.moveBy(x: 0, y: 15, duration: 8),
                SKAction.moveBy(x: 0, y: -15, duration: 8)
            ])
            fogLayer.run(SKAction.repeatForever(SKAction.group([
                SKAction.sequence([drift, driftBack]),
                verticalSway
            ])))

            let breathe = SKAction.sequence([
                SKAction.fadeAlpha(to: CGFloat.random(in: 0.06...0.12), duration: TimeInterval.random(in: 4...7)),
                SKAction.fadeAlpha(to: CGFloat.random(in: 0.15...0.25), duration: TimeInterval.random(in: 4...7))
            ])
            fogLayer.run(SKAction.repeatForever(breathe))
        }
    }

    /// Faint arcane rune glyphs that drift upward and fade
    private static func conjureFloatingRunes(size: CGSize, parent: SKNode) {
        let runeLayer = SKNode()
        runeLayer.zPosition = -4
        parent.addChild(runeLayer)

        let runes = ["ᚠ", "ᚢ", "ᚦ", "ᚨ", "ᚱ", "ᚲ", "ᚷ", "ᚹ", "ᛃ", "ᛈ", "ᛉ", "ᛊ", "ᛏ", "ᛒ", "ᛚ", "ᛗ"]

        let spawnRune = SKAction.run { [runes] in
            let rune = SKLabelNode(fontNamed: "Menlo")
            rune.text = runes.randomElement()
            rune.fontSize = CGFloat.random(in: 14...28)
            rune.fontColor = ChromaticsPalette.amethystShimmer.withAlphaComponent(CGFloat.random(in: 0.15...0.35))
            rune.position = CGPoint(
                x: CGFloat.random(in: 20...(size.width - 20)),
                y: -20
            )
            runeLayer.addChild(rune)

            let riseDuration = TimeInterval.random(in: 12...22)
            let sway = CGFloat.random(in: -60...60)
            let rise = SKAction.moveBy(x: sway, y: size.height + 40, duration: riseDuration)
            let rotate = SKAction.rotate(byAngle: CGFloat.random(in: -1...1), duration: riseDuration)
            let flicker = SKAction.sequence([
                SKAction.fadeAlpha(to: CGFloat.random(in: 0.10...0.20), duration: 2),
                SKAction.fadeAlpha(to: CGFloat.random(in: 0.25...0.40), duration: 2)
            ])

            rune.run(SKAction.sequence([
                SKAction.group([rise, rotate, SKAction.repeat(flicker, count: Int(riseDuration / 4))]),
                SKAction.removeFromParent()
            ]))
        }

        let spawnLoop = SKAction.sequence([
            spawnRune,
            SKAction.wait(forDuration: 2.5, withRange: 2.0)
        ])
        runeLayer.run(SKAction.repeatForever(spawnLoop))
    }

    /// Warm ember particles along left and right edges, simulating torchlight
    private static func conjureTorchEmbers(size: CGSize, parent: SKNode) {
        let emberLayer = SKNode()
        emberLayer.zPosition = -3
        parent.addChild(emberLayer)

        // Torch glow spots on edges
        let torchPositions: [CGPoint] = [
            CGPoint(x: 15, y: size.height * 0.3),
            CGPoint(x: 15, y: size.height * 0.7),
            CGPoint(x: size.width - 15, y: size.height * 0.3),
            CGPoint(x: size.width - 15, y: size.height * 0.7),
        ]

        for pos in torchPositions {
            // Warm glow circle
            let glow = SKShapeNode(circleOfRadius: 50)
            glow.fillColor = SKColor(red: 1.0, green: 0.6, blue: 0.1, alpha: 0.12)
            glow.strokeColor = .clear
            glow.glowWidth = 50
            glow.position = pos
            emberLayer.addChild(glow)

            let flicker = SKAction.sequence([
                SKAction.fadeAlpha(to: CGFloat.random(in: 0.06...0.10), duration: TimeInterval.random(in: 0.8...1.5)),
                SKAction.fadeAlpha(to: CGFloat.random(in: 0.12...0.20), duration: TimeInterval.random(in: 0.8...1.5))
            ])
            glow.run(SKAction.repeatForever(flicker))

            // Ember particles rising from torch
            let spawnEmber = SKAction.run {
                let ember = SKShapeNode(circleOfRadius: CGFloat.random(in: 1...2.5))
                ember.fillColor = [
                    SKColor(red: 1.0, green: 0.5, blue: 0.1, alpha: 0.6),
                    SKColor(red: 1.0, green: 0.7, blue: 0.2, alpha: 0.5),
                    SKColor(red: 1.0, green: 0.3, blue: 0.05, alpha: 0.7)
                ].randomElement()!
                ember.strokeColor = .clear
                ember.glowWidth = 2
                ember.position = CGPoint(
                    x: pos.x + CGFloat.random(in: -8...8),
                    y: pos.y + CGFloat.random(in: -5...5)
                )
                emberLayer.addChild(ember)

                let rise = SKAction.moveBy(
                    x: CGFloat.random(in: -15...15),
                    y: CGFloat.random(in: 30...80),
                    duration: TimeInterval.random(in: 1.5...3.0)
                )
                rise.timingMode = .easeOut
                let fade = SKAction.fadeOut(withDuration: 0.5)
                let shrink = SKAction.scale(to: 0.2, duration: 2.0)

                ember.run(SKAction.sequence([
                    SKAction.group([rise, shrink, SKAction.sequence([
                        SKAction.wait(forDuration: 1.0),
                        fade
                    ])]),
                    SKAction.removeFromParent()
                ]))
            }

            let emberLoop = SKAction.sequence([
                spawnEmber,
                SKAction.wait(forDuration: 0.4, withRange: 0.3)
            ])
            emberLayer.run(SKAction.repeatForever(emberLoop))
        }
    }

    /// Dark vignette around edges for depth
    private static func conjureVignette(size: CGSize, parent: SKNode) {
        let vignetteTexture = fabricateVignetteTexture(size: size)
        let vignette = SKSpriteNode(texture: vignetteTexture)
        vignette.size = size
        vignette.position = CGPoint(x: size.width / 2, y: size.height / 2)
        vignette.zPosition = -2
        vignette.alpha = 0.4
        parent.addChild(vignette)
    }

    private static func fabricateVignetteTexture(size: CGSize) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let context = ctx.cgContext
            let colorSpace = CGColorSpaceCreateDeviceRGB()
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = max(size.width, size.height) * 0.7

            let colors = [
                SKColor.clear.cgColor,
                SKColor.clear.cgColor,
                SKColor(red: 0, green: 0, blue: 0, alpha: 0.4).cgColor,
                SKColor(red: 0, green: 0, blue: 0, alpha: 0.8).cgColor,
            ] as CFArray
            let locations: [CGFloat] = [0.0, 0.4, 0.75, 1.0]

            guard let gradient = CGGradient(
                colorsSpace: colorSpace,
                colors: colors,
                locations: locations
            ) else { return }

            context.drawRadialGradient(
                gradient,
                startCenter: center, startRadius: 0,
                endCenter: center, endRadius: radius,
                options: .drawsAfterEndLocation
            )
        }
        return SKTexture(image: image)
    }

    // MARK: - Floating Numbers

    /// Spawns a label that rises and fades out
    static func conjureAscendingNumeral(
        text: String,
        pigment: SKColor,
        position: CGPoint,
        parent: SKNode,
        magnitude: CGFloat = 22
    ) {
        let label = SKLabelNode(fontNamed: "Menlo-Bold")
        label.text = text
        label.fontSize = magnitude
        label.fontColor = pigment
        label.position = position
        label.zPosition = 500
        label.setScale(0.4)
        parent.addChild(label)

        let drift = CGFloat.random(in: -20...20)
        let rise = SKAction.moveBy(x: drift, y: 65, duration: 0.9)
        rise.timingMode = .easeOut
        let scaleUp = SKAction.scale(to: 1.3, duration: 0.12)
        let scaleSettle = SKAction.scale(to: 1.0, duration: 0.2)
        let fadeOut = SKAction.fadeOut(withDuration: 0.35)

        label.run(SKAction.sequence([
            scaleUp,
            scaleSettle,
            SKAction.group([rise, SKAction.sequence([SKAction.wait(forDuration: 0.55), fadeOut])]),
            SKAction.removeFromParent()
        ]))
    }

    // MARK: - Screen Shake

    static func induceSeismicTremor(on node: SKNode, intensity: CGFloat = 8, duration: TimeInterval = 0.3) {
        let originalPos = node.position
        let shakeCount = Int(duration / 0.04)
        var actions: [SKAction] = []
        for i in 0..<shakeCount {
            let factor = 1.0 - (CGFloat(i) / CGFloat(shakeCount))
            let dx = CGFloat.random(in: -intensity...intensity) * factor
            let dy = CGFloat.random(in: -intensity...intensity) * factor
            actions.append(SKAction.moveBy(x: dx, y: dy, duration: 0.02))
            actions.append(SKAction.moveBy(x: -dx, y: -dy, duration: 0.02))
        }
        actions.append(SKAction.move(to: originalPos, duration: 0.02))
        node.run(SKAction.sequence(actions), withKey: "seismicTremor")
    }

    // MARK: - Combat Hit Sparks

    static func conjureCombatSparks(at position: CGPoint, parent: SKNode) {
        let sparkColors: [SKColor] = [
            ChromaticsPalette.auricGleam,
            ChromaticsPalette.crimsonFlare,
            SKColor(red: 1.0, green: 0.6, blue: 0.1, alpha: 1.0)
        ]
        for _ in 0..<16 {
            let spark = SKShapeNode(circleOfRadius: CGFloat.random(in: 1.5...3.5))
            spark.fillColor = sparkColors.randomElement()!
            spark.strokeColor = .clear
            spark.position = position
            spark.zPosition = 400
            spark.glowWidth = 2
            parent.addChild(spark)

            let angle = CGFloat.random(in: 0...(2 * .pi))
            let dist = CGFloat.random(in: 30...70)
            let dx = cos(angle) * dist
            let dy = sin(angle) * dist

            let scatter = SKAction.moveBy(x: dx, y: dy, duration: TimeInterval.random(in: 0.2...0.4))
            scatter.timingMode = .easeOut
            let fade = SKAction.fadeOut(withDuration: 0.25)
            let shrink = SKAction.scale(to: 0.1, duration: 0.35)

            spark.run(SKAction.sequence([
                SKAction.group([scatter, shrink, SKAction.sequence([SKAction.wait(forDuration: 0.15), fade])]),
                SKAction.removeFromParent()
            ]))
        }
    }

    // MARK: - Vanquish Explosion

    static func conjureVanquishExplosion(at position: CGPoint, parent: SKNode) {
        let burstColors: [SKColor] = [
            ChromaticsPalette.amethystShimmer,
            ChromaticsPalette.crimsonFlare,
            ChromaticsPalette.auricGleam
        ]

        // Central flash
        let flash = SKShapeNode(circleOfRadius: 8)
        flash.fillColor = .white
        flash.strokeColor = .clear
        flash.position = position
        flash.zPosition = 410
        flash.glowWidth = 15
        parent.addChild(flash)

        flash.run(SKAction.sequence([
            SKAction.scale(to: 4.0, duration: 0.15),
            SKAction.group([
                SKAction.fadeOut(withDuration: 0.2),
                SKAction.scale(to: 6.0, duration: 0.2)
            ]),
            SKAction.removeFromParent()
        ]))

        // Scattered particles
        for _ in 0..<24 {
            let particle = SKShapeNode(circleOfRadius: CGFloat.random(in: 2...5))
            particle.fillColor = burstColors.randomElement()!
            particle.strokeColor = .clear
            particle.position = position
            particle.zPosition = 405
            particle.glowWidth = 3
            parent.addChild(particle)

            let angle = CGFloat.random(in: 0...(2 * .pi))
            let dist = CGFloat.random(in: 40...100)
            let dx = cos(angle) * dist
            let dy = sin(angle) * dist
            let dur = TimeInterval.random(in: 0.3...0.6)

            let scatter = SKAction.moveBy(x: dx, y: dy, duration: dur)
            scatter.timingMode = .easeOut
            let fade = SKAction.fadeOut(withDuration: dur * 0.6)
            let shrink = SKAction.scale(to: 0.0, duration: dur)

            particle.run(SKAction.sequence([
                SKAction.group([scatter, shrink, SKAction.sequence([SKAction.wait(forDuration: dur * 0.4), fade])]),
                SKAction.removeFromParent()
            ]))
        }
    }

    // MARK: - Healing Particles

    static func conjureRestorationMotes(at position: CGPoint, parent: SKNode) {
        for _ in 0..<12 {
            let mote = SKShapeNode(circleOfRadius: CGFloat.random(in: 2...4))
            mote.fillColor = ChromaticsPalette.verdantPulse
            mote.strokeColor = .clear
            mote.glowWidth = 4
            mote.alpha = 0.8
            let startX = position.x + CGFloat.random(in: -30...30)
            let startY = position.y + CGFloat.random(in: -10...10)
            mote.position = CGPoint(x: startX, y: startY)
            mote.zPosition = 400
            parent.addChild(mote)

            let rise = SKAction.moveBy(x: CGFloat.random(in: -10...10), y: CGFloat.random(in: 40...70), duration: TimeInterval.random(in: 0.6...1.0))
            rise.timingMode = .easeOut
            let fade = SKAction.fadeOut(withDuration: 0.4)
            let pulse = SKAction.sequence([
                SKAction.scale(to: 1.4, duration: 0.2),
                SKAction.scale(to: 0.8, duration: 0.2)
            ])

            mote.run(SKAction.sequence([
                SKAction.group([rise, SKAction.repeat(pulse, count: 2)]),
                fade,
                SKAction.removeFromParent()
            ]))
        }
    }

    // MARK: - Gold Sparkle

    static func conjureProsperityGlitter(at position: CGPoint, parent: SKNode) {
        for _ in 0..<10 {
            let glint = SKShapeNode(rectOf: CGSize(width: 3, height: 3), cornerRadius: 1)
            glint.fillColor = ChromaticsPalette.auricGleam
            glint.strokeColor = .clear
            glint.glowWidth = 3
            let startX = position.x + CGFloat.random(in: -25...25)
            let startY = position.y + CGFloat.random(in: -15...15)
            glint.position = CGPoint(x: startX, y: startY)
            glint.zPosition = 400
            glint.setScale(0)
            parent.addChild(glint)

            let delay = SKAction.wait(forDuration: TimeInterval.random(in: 0...0.3))
            let appear = SKAction.scale(to: CGFloat.random(in: 0.8...1.5), duration: 0.15)
            let drift = SKAction.moveBy(x: CGFloat.random(in: -15...15), y: CGFloat.random(in: 20...45), duration: 0.5)
            let sparkle = SKAction.sequence([
                SKAction.fadeAlpha(to: 0.4, duration: 0.1),
                SKAction.fadeAlpha(to: 1.0, duration: 0.1)
            ])
            let fade = SKAction.fadeOut(withDuration: 0.2)

            glint.run(SKAction.sequence([
                delay,
                appear,
                SKAction.group([drift, SKAction.repeat(sparkle, count: 3)]),
                fade,
                SKAction.removeFromParent()
            ]))
        }
    }

    // MARK: - Background Stardust

    static func conjureAmbientStardust(in scene: SKScene, layerNode: SKNode? = nil) {
        let emitterLayer = SKNode()
        emitterLayer.zPosition = 1
        emitterLayer.name = "ambientStardustLayer"
        (layerNode ?? scene).addChild(emitterLayer)

        let spawnAction = SKAction.run {
            let mote = SKShapeNode(circleOfRadius: CGFloat.random(in: 0.5...1.5))
            mote.fillColor = ChromaticsPalette.auricGleam.withAlphaComponent(CGFloat.random(in: 0.15...0.35))
            mote.strokeColor = .clear
            mote.glowWidth = 1
            mote.position = CGPoint(
                x: CGFloat.random(in: 0...scene.size.width),
                y: scene.size.height + 10
            )
            emitterLayer.addChild(mote)

            let fallDuration = TimeInterval.random(in: 6...12)
            let sway = CGFloat.random(in: -30...30)
            let fall = SKAction.moveBy(x: sway, y: -(scene.size.height + 20), duration: fallDuration)
            let flicker = SKAction.sequence([
                SKAction.fadeAlpha(to: 0.1, duration: TimeInterval.random(in: 0.5...1.5)),
                SKAction.fadeAlpha(to: 0.4, duration: TimeInterval.random(in: 0.5...1.5))
            ])

            mote.run(SKAction.sequence([
                SKAction.group([fall, SKAction.repeatForever(flicker)]),
                SKAction.removeFromParent()
            ]))
        }

        let spawnLoop = SKAction.sequence([
            spawnAction,
            SKAction.wait(forDuration: 0.4)
        ])
        emitterLayer.run(SKAction.repeatForever(spawnLoop), withKey: "stardustSpawner")
    }

    // MARK: - Spin Result Banner

    static func conjureTriumphBanner(text: String, pigment: SKColor, in scene: SKScene) {
        let banner = SKLabelNode(fontNamed: "Menlo-Bold")
        banner.text = text
        banner.fontSize = ChromaticsPalette.scaledFontMagnitude(24, forCanvasWidth: scene.size.width)
        banner.fontColor = pigment
        banner.position = CGPoint(x: scene.size.width / 2, y: scene.size.height / 2)
        banner.zPosition = 600
        banner.setScale(0.3)
        banner.alpha = 0
        scene.addChild(banner)

        // Glow backdrop
        let glow = SKShapeNode(rectOf: CGSize(width: scene.size.width * 0.8, height: 50), cornerRadius: 25)
        glow.fillColor = pigment.withAlphaComponent(0.15)
        glow.strokeColor = pigment.withAlphaComponent(0.4)
        glow.lineWidth = 1.5
        glow.glowWidth = 8
        glow.zPosition = -1
        banner.addChild(glow)

        let appear = SKAction.group([
            SKAction.fadeIn(withDuration: 0.15),
            SKAction.scale(to: 1.1, duration: 0.2)
        ])
        let settle = SKAction.scale(to: 1.0, duration: 0.1)
        let hold = SKAction.wait(forDuration: 1.0)
        let disappear = SKAction.group([
            SKAction.fadeOut(withDuration: 0.3),
            SKAction.scale(to: 0.8, duration: 0.3)
        ])

        banner.run(SKAction.sequence([
            appear, settle, hold, disappear,
            SKAction.removeFromParent()
        ]))
    }

    // MARK: - Enemy Hit Feedback

    static func induceAdversaryRecoil(on node: SKNode) {
        let originalPos = node.position
        let flash = SKAction.sequence([
            SKAction.run { node.alpha = 0.3 },
            SKAction.wait(forDuration: 0.05),
            SKAction.run { node.alpha = 1.0 },
            SKAction.wait(forDuration: 0.05)
        ])
        let shake = SKAction.sequence([
            SKAction.moveBy(x: -6, y: 0, duration: 0.03),
            SKAction.moveBy(x: 12, y: 0, duration: 0.03),
            SKAction.moveBy(x: -8, y: 0, duration: 0.03),
            SKAction.moveBy(x: 4, y: 0, duration: 0.03),
            SKAction.move(to: originalPos, duration: 0.02)
        ])
        node.run(SKAction.group([SKAction.repeat(flash, count: 3), shake]))
    }

    // MARK: - Player Damage Flash

    static func induceVitalityFlash(in scene: SKScene) {
        let overlay = SKShapeNode(rectOf: scene.size)
        overlay.fillColor = ChromaticsPalette.crimsonFlare.withAlphaComponent(0.25)
        overlay.strokeColor = .clear
        overlay.position = CGPoint(x: scene.size.width / 2, y: scene.size.height / 2)
        overlay.zPosition = 800
        overlay.alpha = 0
        scene.addChild(overlay)

        overlay.run(SKAction.sequence([
            SKAction.fadeIn(withDuration: 0.08),
            SKAction.fadeOut(withDuration: 0.2),
            SKAction.removeFromParent()
        ]))
    }

    // MARK: - Victory Celebration

    static func conjureVictoryCelebration(in scene: SKScene) {
        let colors: [SKColor] = [
            ChromaticsPalette.auricGleam,
            ChromaticsPalette.verdantPulse,
            ChromaticsPalette.ceruleanGlow,
            ChromaticsPalette.amethystShimmer,
            .white
        ]

        for i in 0..<40 {
            let confetti = SKShapeNode(rectOf: CGSize(width: CGFloat.random(in: 3...6), height: CGFloat.random(in: 6...12)), cornerRadius: 1)
            confetti.fillColor = colors.randomElement()!
            confetti.strokeColor = .clear
            confetti.position = CGPoint(
                x: CGFloat.random(in: 0...scene.size.width),
                y: scene.size.height + 20
            )
            confetti.zPosition = 300
            confetti.zRotation = CGFloat.random(in: 0...(2 * .pi))
            scene.addChild(confetti)

            let delay = SKAction.wait(forDuration: TimeInterval(i) * 0.05)
            let fall = SKAction.moveBy(x: CGFloat.random(in: -40...40), y: -(scene.size.height + 40), duration: TimeInterval.random(in: 2.0...4.0))
            let spin = SKAction.rotate(byAngle: CGFloat.random(in: -4...4), duration: 3.0)
            let sway = SKAction.sequence([
                SKAction.moveBy(x: CGFloat.random(in: 10...25), y: 0, duration: 0.5),
                SKAction.moveBy(x: CGFloat.random(in: (-25)...(-10)), y: 0, duration: 0.5)
            ])

            confetti.run(SKAction.sequence([
                delay,
                SKAction.group([fall, spin, SKAction.repeatForever(sway)]),
                SKAction.removeFromParent()
            ]))
        }
    }

    // MARK: - Result Banner

    /// Large text banner that scales up and fades (e.g. "TRIPLE SWORDS!")
    static func conjureResultBanner(
        text: String,
        pigment: SKColor,
        position: CGPoint,
        parent: SKNode
    ) {
        let label = SKLabelNode(fontNamed: "Menlo-Bold")
        label.text = text
        label.fontSize = 26
        label.fontColor = pigment
        label.position = position
        label.zPosition = 600
        label.setScale(0.3)
        label.alpha = 0
        parent.addChild(label)

        let appear = SKAction.group([
            SKAction.fadeIn(withDuration: 0.15),
            SKAction.scale(to: 1.2, duration: 0.2)
        ])
        let settle = SKAction.scale(to: 1.0, duration: 0.1)
        let hold = SKAction.wait(forDuration: 0.8)
        let disappear = SKAction.group([
            SKAction.fadeOut(withDuration: 0.4),
            SKAction.moveBy(x: 0, y: 30, duration: 0.4)
        ])

        label.run(SKAction.sequence([appear, settle, hold, disappear, SKAction.removeFromParent()]))
    }

    // MARK: - Floor Transition Flash

    /// Brief white flash overlay for floor transitions
    static func conjureStratumTransitionFlash(in scene: SKScene) {
        let flash = SKShapeNode(rectOf: scene.size)
        flash.fillColor = .white
        flash.strokeColor = .clear
        flash.position = CGPoint(x: scene.size.width / 2, y: scene.size.height / 2)
        flash.zPosition = 800
        flash.alpha = 0
        scene.addChild(flash)

        flash.run(SKAction.sequence([
            SKAction.fadeAlpha(to: 0.6, duration: 0.1),
            SKAction.fadeOut(withDuration: 0.4),
            SKAction.removeFromParent()
        ]))
    }

    // MARK: - Gold Motes

    /// Gold sparkle particles for purchases and treasure
    static func conjureAuricMotes(at position: CGPoint, parent: SKNode) {
        for _ in 0..<10 {
            let mote = SKShapeNode(circleOfRadius: CGFloat.random(in: 2...4))
            mote.fillColor = ChromaticsPalette.auricGleam
            mote.strokeColor = .clear
            mote.glowWidth = 3
            mote.position = CGPoint(
                x: position.x + CGFloat.random(in: -25...25),
                y: position.y + CGFloat.random(in: -10...10)
            )
            mote.zPosition = 400
            parent.addChild(mote)

            let angle = CGFloat.random(in: 0...(2 * .pi))
            let dist = CGFloat.random(in: 20...50)
            let dx = cos(angle) * dist
            let dy = sin(angle) * dist + 20

            let scatter = SKAction.moveBy(x: dx, y: dy, duration: TimeInterval.random(in: 0.4...0.7))
            scatter.timingMode = .easeOut
            let fade = SKAction.fadeOut(withDuration: 0.3)
            let shrink = SKAction.scale(to: 0.2, duration: 0.5)

            mote.run(SKAction.sequence([
                SKAction.group([scatter, shrink, SKAction.sequence([SKAction.wait(forDuration: 0.3), fade])]),
                SKAction.removeFromParent()
            ]))
        }
    }
}
