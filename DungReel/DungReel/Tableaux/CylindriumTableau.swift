import SpriteKit

/// Main gameplay scene — combines dungeon map (top) with reel machine (bottom)
class CylindriumTableau: SKScene {

    // MARK: - Core Components
    private var steward: ExpeditionSteward!
    private var cylindrium: CylindriumApparatus!
    private var cartograph: CartographRenderer!
    private var invokeButton: InvokeEscutcheon!
    private var vitalityGauge: VitalityGaugeNode!
    private var gameContentLayer: SKNode!

    // MARK: - HUD Elements
    private var ducatsLabel: SKLabelNode!
    private var narrativeLabel: SKLabelNode!
    private var stratumLabel: SKLabelNode!
    private var adversaryContainer: SKNode?
    private var adversaryVitalityGauge: VitalityGaugeNode?
    private var adversaryNameLabel: SKLabelNode?
    private var adversaryIconLabel: SKLabelNode?
    private var stratumProgressDots: [SKShapeNode] = []
    private var streakLabel: SKLabelNode!

    // MARK: - Layout Constants
    private var safeTop: CGFloat = 0
    private var safeBottom: CGFloat = 0
    private var mapAreaHeight: CGFloat = 0
    private var reelAreaHeight: CGFloat = 0
    private var dividerY: CGFloat = 0
    private var hudBarHeight: CGFloat = 40

    override func didMove(to view: SKView) {
        backgroundColor = ChromaticsPalette.abyssBackground

        // Content layer for screen shake
        gameContentLayer = SKNode()
        gameContentLayer.position = .zero
        addChild(gameContentLayer)

        computeLayoutDimensions()
        fabricateBackgroundAmbience()
        fabricateMapArea()
        fabricateReelArea()
        fabricateHUD()
        fabricateRetreatEscutcheon()
        fabricateStratumProgressIndicator()

        steward = ExpeditionSteward()
        bindStewardCallbacks()
        steward.commenceNewExpedition()
    }

    // MARK: - Layout Computation

    private func computeLayoutDimensions() {
        if let view = self.view {
            safeTop = view.safeAreaInsets.top
            safeBottom = view.safeAreaInsets.bottom
        } else {
            safeTop = 44
            safeBottom = 34
        }

        let usableHeight = size.height - safeTop - safeBottom - hudBarHeight
        mapAreaHeight = usableHeight * 0.38
        reelAreaHeight = usableHeight * 0.62
        dividerY = safeBottom + hudBarHeight + reelAreaHeight
    }

    // MARK: - Background Ambience

    private func fabricateBackgroundAmbience() {
        EphemeraConjurer.conjureDungeonBackdrop(in: self, parentNode: gameContentLayer, style: .abyss)

        // Stardust particles
        EphemeraConjurer.conjureAmbientStardust(in: self, layerNode: gameContentLayer)
    }

    // MARK: - Map Area (Top)

    private func fabricateMapArea() {
        // Divider line
        let divider = SKShapeNode(rectOf: CGSize(width: size.width * 0.9, height: 1))
        divider.fillColor = ChromaticsPalette.ashenScript.withAlphaComponent(0.3)
        divider.strokeColor = .clear
        divider.position = CGPoint(x: size.width / 2, y: dividerY)
        divider.zPosition = 5
        gameContentLayer.addChild(divider)

        cartograph = CartographRenderer(canvasSize: CGSize(width: size.width, height: mapAreaHeight),
                                        mapHeight: mapAreaHeight)
        cartograph.position = CGPoint(x: size.width / 2, y: dividerY + mapAreaHeight * 0.45)
        cartograph.zPosition = 10
        gameContentLayer.addChild(cartograph)
    }

    // MARK: - Reel Area (Bottom)

    private func fabricateReelArea() {
        let reelAreaBottom = safeBottom + hudBarHeight
        let reelAreaCenterY = reelAreaBottom + reelAreaHeight / 2

        let reelBg = SKShapeNode(rectOf: CGSize(width: size.width, height: reelAreaHeight))
        reelBg.fillColor = ChromaticsPalette.obsidianSurface.withAlphaComponent(0.3)
        reelBg.strokeColor = .clear
        reelBg.position = CGPoint(x: size.width / 2, y: reelAreaCenterY)
        reelBg.zPosition = 0
        gameContentLayer.addChild(reelBg)

        cylindrium = CylindriumApparatus(canvasWidth: size.width)
        let reelCenterY = reelAreaBottom + reelAreaHeight * 0.58
        cylindrium.position = CGPoint(x: size.width / 2, y: reelCenterY)
        cylindrium.zPosition = 20
        gameContentLayer.addChild(cylindrium)

        let buttonRadius = size.width * 0.08
        invokeButton = InvokeEscutcheon(buttonRadius: buttonRadius)
        let buttonY = reelAreaBottom + reelAreaHeight * 0.12
        invokeButton.position = CGPoint(x: size.width / 2, y: buttonY)
        invokeButton.zPosition = 30
        invokeButton.onInvocationTriggered = { [weak self] in
            self?.handleInvocationTriggered()
        }
        gameContentLayer.addChild(invokeButton)

        // Streak label near spin button
        streakLabel = SKLabelNode(fontNamed: "Menlo-Bold")
        streakLabel.fontSize = ChromaticsPalette.scaledFontMagnitude(13, forCanvasWidth: size.width)
        streakLabel.fontColor = ChromaticsPalette.streakEmber
        streakLabel.position = CGPoint(x: size.width / 2, y: buttonY + buttonRadius + 16)
        streakLabel.verticalAlignmentMode = .center
        streakLabel.horizontalAlignmentMode = .center
        streakLabel.zPosition = 35
        streakLabel.alpha = 0
        gameContentLayer.addChild(streakLabel)
    }

    // MARK: - HUD

    private func fabricateHUD() {
        let hudCenterY = safeBottom + hudBarHeight / 2

        let hudBg = SKShapeNode(rectOf: CGSize(width: size.width, height: hudBarHeight))
        hudBg.fillColor = ChromaticsPalette.obsidianSurface
        hudBg.strokeColor = .clear
        hudBg.position = CGPoint(x: size.width / 2, y: hudCenterY)
        hudBg.zPosition = 45
        gameContentLayer.addChild(hudBg)

        let gaugeWidth = size.width * 0.32
        vitalityGauge = VitalityGaugeNode(gaugeWidth: gaugeWidth, gaugeHeight: 12)
        vitalityGauge.position = CGPoint(x: size.width * 0.25, y: hudCenterY)
        vitalityGauge.zPosition = 50
        gameContentLayer.addChild(vitalityGauge)

        ducatsLabel = SKLabelNode(fontNamed: "Menlo-Bold")
        ducatsLabel.fontSize = ChromaticsPalette.scaledFontMagnitude(13, forCanvasWidth: size.width)
        ducatsLabel.fontColor = ChromaticsPalette.auricGleam
        ducatsLabel.text = "💰 0"
        ducatsLabel.position = CGPoint(x: size.width * 0.78, y: hudCenterY)
        ducatsLabel.verticalAlignmentMode = .center
        ducatsLabel.zPosition = 50
        gameContentLayer.addChild(ducatsLabel)

        let reelAreaBottom = safeBottom + hudBarHeight
        narrativeLabel = SKLabelNode(fontNamed: "Menlo")
        narrativeLabel.fontSize = ChromaticsPalette.scaledFontMagnitude(11, forCanvasWidth: size.width)
        narrativeLabel.fontColor = ChromaticsPalette.ivoryScript
        narrativeLabel.numberOfLines = 2
        narrativeLabel.preferredMaxLayoutWidth = size.width * 0.85
        narrativeLabel.position = CGPoint(x: size.width / 2, y: reelAreaBottom + reelAreaHeight * 0.30)
        narrativeLabel.verticalAlignmentMode = .center
        narrativeLabel.horizontalAlignmentMode = .center
        narrativeLabel.zPosition = 50
        gameContentLayer.addChild(narrativeLabel)

        stratumLabel = SKLabelNode(fontNamed: "Menlo-Bold")
        stratumLabel.fontSize = ChromaticsPalette.scaledFontMagnitude(12, forCanvasWidth: size.width)
        stratumLabel.fontColor = ChromaticsPalette.ashenScript
        stratumLabel.text = "Floor 1"
        stratumLabel.position = CGPoint(x: size.width / 2, y: size.height - safeTop - 8)
        stratumLabel.verticalAlignmentMode = .top
        stratumLabel.zPosition = 50
        gameContentLayer.addChild(stratumLabel)
    }

    // MARK: - Floor Progress Indicator

    private func fabricateStratumProgressIndicator() {
        let dotRadius: CGFloat = 4
        let dotSpacing: CGFloat = 18
        let totalWidth = dotSpacing * 4
        let startX = size.width / 2 - totalWidth / 2
        let dotY = size.height - safeTop - 26

        for i in 0..<5 {
            let dot = SKShapeNode(circleOfRadius: dotRadius)
            dot.fillColor = i == 0 ? ChromaticsPalette.auricGleam : ChromaticsPalette.slateVeneer
            dot.strokeColor = ChromaticsPalette.ashenScript.withAlphaComponent(0.5)
            dot.lineWidth = 1
            dot.position = CGPoint(x: startX + CGFloat(i) * dotSpacing, y: dotY)
            dot.zPosition = 50
            gameContentLayer.addChild(dot)
            stratumProgressDots.append(dot)
        }
    }

    private func refreshStratumProgress(_ floorIndex: Int) {
        for (i, dot) in stratumProgressDots.enumerated() {
            if i < floorIndex {
                dot.fillColor = ChromaticsPalette.verdantPulse
            } else if i == floorIndex {
                dot.fillColor = ChromaticsPalette.auricGleam
                // Pulse current dot
                dot.removeAction(forKey: "dotPulse")
                let pulse = SKAction.sequence([
                    SKAction.scale(to: 1.4, duration: 0.4),
                    SKAction.scale(to: 1.0, duration: 0.4)
                ])
                dot.run(SKAction.repeatForever(pulse), withKey: "dotPulse")
            } else {
                dot.fillColor = ChromaticsPalette.slateVeneer
                dot.removeAction(forKey: "dotPulse")
                dot.setScale(1.0)
            }
        }
    }

    // MARK: - Retreat Button

    private func fabricateRetreatEscutcheon() {
        let btnSize: CGFloat = 36
        let retreatBtn = SKShapeNode(rectOf: CGSize(width: btnSize, height: btnSize), cornerRadius: 8)
        retreatBtn.fillColor = ChromaticsPalette.slateVeneer.withAlphaComponent(0.8)
        retreatBtn.strokeColor = ChromaticsPalette.ashenScript.withAlphaComponent(0.4)
        retreatBtn.lineWidth = 1
        retreatBtn.position = CGPoint(x: 28 + (view?.safeAreaInsets.left ?? 0), y: size.height - safeTop - 12)
        retreatBtn.zPosition = 80
        retreatBtn.name = "retreatEscutcheon"

        let icon = SKLabelNode(fontNamed: "Menlo-Bold")
        icon.text = "✕"
        icon.fontSize = ChromaticsPalette.scaledFontMagnitude(16, forCanvasWidth: size.width)
        icon.fontColor = ChromaticsPalette.ivoryScript
        icon.verticalAlignmentMode = .center
        icon.horizontalAlignmentMode = .center
        icon.zPosition = 81
        retreatBtn.addChild(icon)

        gameContentLayer.addChild(retreatBtn)
    }

    private func presentRetreatConfirmation() {
        let overlay = ProclamationOverlay(canvasSize: size)
        overlay.position = CGPoint(x: size.width / 2, y: size.height / 2)
        overlay.configureProclamation(
            title: "⚠️ Retreat",
            body: "Abandon this expedition and return to the main menu?",
            actions: [
                ("Retreat", { [weak self] in
                    guard let self = self else { return }
                    let menuScene = OvertureTableau(size: self.size)
                    TableauTransmutator.transmuteToTableau(menuScene, from: self)
                }),
                ("Stay", {})
            ]
        )
        addChild(overlay)
        overlay.presentWithKinesis()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: gameContentLayer)

        if let retreatBtn = gameContentLayer.childNode(withName: "retreatEscutcheon"), retreatBtn.contains(location) {
            presentRetreatConfirmation()
        }
    }

    // MARK: - Steward Callbacks

    private func bindStewardCallbacks() {
        steward.onDispositionChanged = { [weak self] disposition in
            self?.handleDispositionChanged(disposition)
        }

        steward.onNarrativeEmitted = { [weak self] text in
            self?.displayNarrative(text)
        }

        steward.onWayfarerUpdated = { [weak self] in
            self?.refreshWayfarerHUD()
        }

        steward.onStratumChanged = { [weak self] stratum, nexusId in
            self?.cartograph.renderStratum(stratum, currentNexusId: nexusId)
            self?.stratumLabel.text = "Floor \(stratum.stratumIndex + 1)"
            self?.refreshStratumProgress(stratum.stratumIndex)
        }

        steward.onExpeditionConcluded = { [weak self] isVictory in
            self?.transitionToEpilogue(isVictory: isVictory)
        }

        steward.onAdversaryEngaged = { [weak self] adversary in
            self?.presentAdversaryDisplay(adversary)
        }

        steward.onAdversaryUpdated = { [weak self] adversary in
            self?.refreshAdversaryDisplay(adversary)
        }

        steward.onAdversaryVanquished = { [weak self] in
            self?.dismissAdversaryDisplay()
        }

        steward.onEmporiumPresented = { [weak self] in
            self?.presentEmporiumOverlay()
        }

        steward.onTrovePresented = { [weak self] ducats in
            self?.presentTroveOverlay(ducats: ducats)
        }

        steward.onRespitePresented = { [weak self] healAmount in
            self?.presentRespiteOverlay(healAmount: healAmount)
        }

        steward.onNexusAdvanced = { [weak self] nexusId in
            guard let self = self, let stratum = self.steward.currentStratum else { return }
            self.cartograph.renderStratum(stratum, currentNexusId: nexusId)
        }

        steward.onRelicOffered = { [weak self] relics in
            self?.presentRelicSelectionOverlay(relics)
        }

        steward.onIntermezzoPresented = { [weak self] event in
            self?.presentIntermezzoOverlay(event)
        }
    }

    // MARK: - Spin Handling

    private func handleInvocationTriggered() {
        guard !cylindrium.isCurrentlySpinning else { return }
        guard steward.currentDisposition == .traversal ||
              steward.currentDisposition == .skirmishEngagement ||
              steward.currentDisposition == .overlordConfrontation else { return }

        invokeButton.isInteractable = false
        steward.preInvocationDisposition = steward.currentDisposition
        steward.currentDisposition = .invocation

        let proscribed = steward.overlordProscribedGlyph

        cylindrium.commenceInvocation(excluding: proscribed) { [weak self] adjudication in
            guard let self = self else { return }
            self.presentAdjudicationBanner(adjudication)
            self.steward.processInvocationResult(adjudication)
            self.invokeButton.isInteractable = true
        }
    }

    // MARK: - Spin Result Banner

    private func presentAdjudicationBanner(_ adjudication: CylindriumAdjudication) {
        guard adjudication.isTrigram else { return }

        let bannerText: String
        let bannerColor: SKColor

        switch adjudication.predominantGlyph {
        case .claymore:
            bannerText = "⚔️ TRIPLE SWORDS!"
            bannerColor = ChromaticsPalette.crimsonFlare
        case .aegis:
            bannerText = "🛡️ TRIPLE SHIELDS!"
            bannerColor = ChromaticsPalette.ceruleanGlow
        case .carbuncle:
            bannerText = "💎 TRIPLE GEMS!"
            bannerColor = ChromaticsPalette.auricGleam
        case .elixir:
            bannerText = "🧪 TRIPLE POTIONS!"
            bannerColor = ChromaticsPalette.verdantPulse
        case .asterism:
            bannerText = "⭐ JACKPOT!"
            bannerColor = ChromaticsPalette.auricGleam
        default:
            return
        }

        EphemeraConjurer.conjureResultBanner(
            text: bannerText,
            pigment: bannerColor,
            position: CGPoint(x: size.width / 2, y: dividerY - reelAreaHeight * 0.08),
            parent: gameContentLayer
        )
    }

    // MARK: - HUD Updates

    private func refreshWayfarerHUD() {
        let w = steward.wayfarer
        vitalityGauge.refreshGauge(currentVitality: w.vitalityCurrent, ceilingVitality: w.vitalityCeiling)
        ducatsLabel.text = "💰 \(w.ducatsHoard)"

        let streak = w.consecutiveVanquishments
        if streak >= 2 {
            streakLabel.text = "🔥 x\(streak) STREAK"
            streakLabel.alpha = 1.0
            streakLabel.fontColor = streak >= 4 ? ChromaticsPalette.streakInferno : ChromaticsPalette.streakEmber
            streakLabel.removeAction(forKey: "streakPulse")
            let pulse = SKAction.sequence([
                SKAction.scale(to: 1.15, duration: 0.3),
                SKAction.scale(to: 1.0, duration: 0.3)
            ])
            streakLabel.run(SKAction.repeatForever(pulse), withKey: "streakPulse")
        } else {
            streakLabel.removeAction(forKey: "streakPulse")
            streakLabel.setScale(1.0)
            if streakLabel.alpha > 0 {
                streakLabel.run(SKAction.fadeOut(withDuration: 0.3))
            }
        }
    }

    private func displayNarrative(_ text: String) {
        narrativeLabel.text = text
        narrativeLabel.alpha = 0
        narrativeLabel.run(SKAction.sequence([
            SKAction.fadeIn(withDuration: 0.2),
            SKAction.wait(forDuration: 2.5),
            SKAction.fadeOut(withDuration: 0.5)
        ]))
    }

    // MARK: - Disposition Handling

    private func handleDispositionChanged(_ disposition: ExpeditionDisposition) {
        switch disposition {
        case .traversal:
            invokeButton.isInteractable = true
        case .stratumTransition:
            invokeButton.isInteractable = false
            let nextFloor = steward.wayfarer.currentStratumIndex + 1
            displayNarrative("Descending to Floor \(nextFloor + 1)...")

            EphemeraConjurer.conjureStratumTransitionFlash(in: self)

            run(SKAction.sequence([
                SKAction.wait(forDuration: 1.0),
                SKAction.run { [weak self] in
                    self?.steward.transitionToStratum(nextFloor)
                }
            ]))
        default:
            break
        }
    }

    // MARK: - Adversary Display

    private func presentAdversaryDisplay(_ adversary: AdversaryCombatant) {
        dismissAdversaryDisplay()

        adversaryContainer = SKNode()
        adversaryContainer!.position = CGPoint(x: size.width / 2, y: dividerY + mapAreaHeight * 0.12)
        adversaryContainer!.zPosition = 60

        let panelWidth = size.width * 0.72
        let panelHeight: CGFloat = 56
        let panel = SKShapeNode(rectOf: CGSize(width: panelWidth, height: panelHeight), cornerRadius: 10)
        panel.fillColor = ChromaticsPalette.slateVeneer.withAlphaComponent(0.9)
        panel.strokeColor = adversary.isOverlord ? ChromaticsPalette.amethystShimmer : ChromaticsPalette.crimsonFlare
        panel.lineWidth = 2
        adversaryContainer!.addChild(panel)

        adversaryIconLabel = SKLabelNode(text: adversary.iconGlyph)
        adversaryIconLabel!.fontSize = ChromaticsPalette.scaledFontMagnitude(22, forCanvasWidth: size.width)
        adversaryIconLabel!.position = CGPoint(x: -panelWidth * 0.35, y: 0)
        adversaryIconLabel!.verticalAlignmentMode = .center
        adversaryContainer!.addChild(adversaryIconLabel!)

        adversaryNameLabel = SKLabelNode(fontNamed: "Menlo-Bold")
        adversaryNameLabel!.text = adversary.appellationText
        adversaryNameLabel!.fontSize = ChromaticsPalette.scaledFontMagnitude(11, forCanvasWidth: size.width)
        adversaryNameLabel!.fontColor = ChromaticsPalette.ivoryScript
        adversaryNameLabel!.position = CGPoint(x: 0, y: 10)
        adversaryNameLabel!.verticalAlignmentMode = .center
        adversaryContainer!.addChild(adversaryNameLabel!)

        let enemyGaugeWidth = panelWidth * 0.48
        adversaryVitalityGauge = VitalityGaugeNode(gaugeWidth: enemyGaugeWidth, gaugeHeight: 8)
        adversaryVitalityGauge!.position = CGPoint(x: 10, y: -10)
        adversaryVitalityGauge!.refreshGauge(currentVitality: adversary.vitalityCurrent, ceilingVitality: adversary.vitalityCeiling)
        adversaryContainer!.addChild(adversaryVitalityGauge!)

        gameContentLayer.addChild(adversaryContainer!)

        adversaryContainer!.alpha = 0
        adversaryContainer!.setScale(0.8)
        adversaryContainer!.run(SKAction.group([
            SKAction.fadeIn(withDuration: 0.3),
            SKAction.scale(to: 1.0, duration: 0.3)
        ]))
    }

    private func refreshAdversaryDisplay(_ adversary: AdversaryCombatant) {
        adversaryVitalityGauge?.refreshGauge(currentVitality: adversary.vitalityCurrent, ceilingVitality: adversary.vitalityCeiling)

        // Shake enemy panel when hit
        if let container = adversaryContainer {
            EphemeraConjurer.induceSeismicTremor(on: container, intensity: 4, duration: 0.15)
            EphemeraConjurer.conjureCombatSparks(at: container.position, parent: gameContentLayer)
        }

        // Floating damage number
        if let container = adversaryContainer {
            let dmg = steward.lastDamageDealt
            if dmg > 0 {
                EphemeraConjurer.conjureAscendingNumeral(
                    text: "-\(dmg)",
                    pigment: ChromaticsPalette.crimsonFlare,
                    position: CGPoint(x: container.position.x + 30, y: container.position.y + 20),
                    parent: gameContentLayer
                )
            }
        }

        // Screen shake + red flash if player took damage
        let playerDmg = steward.lastDamageReceived
        if playerDmg > 0 {
            EphemeraConjurer.induceSeismicTremor(on: gameContentLayer, intensity: 6, duration: 0.25)
            EphemeraConjurer.conjureAscendingNumeral(
                text: "-\(playerDmg)",
                pigment: ChromaticsPalette.crimsonFlare,
                position: CGPoint(x: size.width * 0.25, y: safeBottom + hudBarHeight + 20),
                parent: self
            )
        }
    }

    private func dismissAdversaryDisplay() {
        if let container = adversaryContainer {
            // Vanquish explosion
            EphemeraConjurer.conjureVanquishExplosion(at: container.position, parent: gameContentLayer)

            container.run(SKAction.sequence([
                SKAction.fadeOut(withDuration: 0.2),
                SKAction.removeFromParent()
            ]))
        }
        adversaryContainer = nil
        adversaryVitalityGauge = nil
    }

    // MARK: - Overlay Presentations

    private func presentEmporiumOverlay() {
        let overlay = ProclamationOverlay(canvasSize: size)
        overlay.position = CGPoint(x: size.width / 2, y: size.height / 2)

        let items = EmporiumAugmentation.allCases
        let bodyText = items.map { "\($0.iconGlyph) \($0.appellationText) — \($0.ducatsCost)g" }.joined(separator: "\n")

        var actions: [(String, () -> Void)] = []

        for item in items.prefix(3) {
            let label = "\(item.iconGlyph)\(item.ducatsCost)g"
            actions.append((label, { [weak self] in
                self?.purchaseAugmentation(item, overlay: overlay)
            }))
        }
        actions.append(("Leave", { [weak self] in
            self?.steward.concludeNodeInteraction()
        }))

        overlay.configureProclamation(
            title: "🏪 Emporium",
            body: "💰 \(steward.wayfarer.ducatsHoard) gold\n\n\(bodyText)",
            actions: actions
        )

        addChild(overlay)
        overlay.presentWithKinesis()
    }

    private func purchaseAugmentation(_ augmentation: EmporiumAugmentation, overlay: ProclamationOverlay) {
        if steward.wayfarer.expendDucats(augmentation.ducatsCost) {
            steward.wayfarer.applyAugmentation(augmentation)
            refreshWayfarerHUD()
            displayNarrative("Purchased \(augmentation.appellationText)!")
            EphemeraConjurer.conjureAuricMotes(
                at: CGPoint(x: size.width * 0.78, y: safeBottom + hudBarHeight / 2),
                parent: gameContentLayer
            )
        } else {
            displayNarrative("Not enough gold!")
        }
        steward.concludeNodeInteraction()
    }

    private func presentTroveOverlay(ducats: Int) {
        let overlay = ProclamationOverlay(canvasSize: size)
        overlay.position = CGPoint(x: size.width / 2, y: size.height / 2)
        overlay.configureProclamation(
            title: "🎁 Treasure!",
            body: "You found \(ducats) gold!",
            actions: [
                ("Collect", { [weak self] in
                    guard let self = self else { return }
                    EphemeraConjurer.conjureAuricMotes(
                        at: CGPoint(x: self.size.width / 2, y: self.size.height / 2),
                        parent: self.gameContentLayer
                    )
                    self.steward.concludeNodeInteraction()
                })
            ]
        )
        addChild(overlay)
        overlay.presentWithKinesis()
    }

    private func presentRespiteOverlay(healAmount: Int) {
        let overlay = ProclamationOverlay(canvasSize: size)
        overlay.position = CGPoint(x: size.width / 2, y: size.height / 2)
        overlay.configureProclamation(
            title: "🏕️ Rest",
            body: "You rest and recover \(healAmount) HP.",
            actions: [
                ("Continue", { [weak self] in
                    guard let self = self else { return }
                    EphemeraConjurer.conjureRestorationMotes(
                        at: CGPoint(x: self.size.width * 0.25, y: self.safeBottom + self.hudBarHeight / 2),
                        parent: self.gameContentLayer
                    )
                    self.steward.concludeNodeInteraction()
                })
            ]
        )
        addChild(overlay)
        overlay.presentWithKinesis()
    }

    // MARK: - Relic Selection

    private func presentRelicSelectionOverlay(_ relics: [VenerabileRelic]) {
        let overlay = ProclamationOverlay(canvasSize: size)
        overlay.position = CGPoint(x: size.width / 2, y: size.height / 2)

        let bodyText = relics.map { "\($0.iconGlyph) \($0.appellationText)\n  \($0.descriptionText)" }.joined(separator: "\n\n")

        var actions: [(String, () -> Void)] = relics.map { relic in
            (relic.iconGlyph, { [weak self] in
                self?.steward.acceptRelic(relic)
            })
        }
        actions.append(("Skip", {}))

        overlay.configureProclamation(
            title: "🏆 Relic Found!",
            body: bodyText,
            actions: actions
        )
        addChild(overlay)
        overlay.presentWithKinesis()
    }

    // MARK: - Intermezzo Events

    private func presentIntermezzoOverlay(_ event: IntermezzoOccurrence) {
        let overlay = ProclamationOverlay(canvasSize: size)
        overlay.position = CGPoint(x: size.width / 2, y: size.height / 2)
        overlay.configureProclamation(
            title: event.titleText,
            body: event.descriptionText,
            actions: [
                ("Continue", {})
            ]
        )
        addChild(overlay)
        overlay.presentWithKinesis()
    }

    // MARK: - Scene Transition

    private func transitionToEpilogue(isVictory: Bool) {
        invokeButton.isInteractable = false
        run(SKAction.sequence([
            SKAction.wait(forDuration: 1.5),
            SKAction.run { [weak self] in
                guard let self = self else { return }
                let epilogue = EpilogueTableau(size: self.size)
                epilogue.isVictorious = isVictory
                epilogue.stratumReached = self.steward.wayfarer.currentStratumIndex + 1
                epilogue.adversariesVanquished = self.steward.wayfarer.adversariesVanquished
                epilogue.ducatsAccrued = self.steward.wayfarer.ducatsHoard
                TableauTransmutator.transmuteToTableau(epilogue, from: self)
            }
        ]))
    }
}