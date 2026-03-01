import Foundation

/// Game state machine phases
enum ExpeditionDisposition {
    case embarkation
    case traversal
    case invocation
    case adjudication
    case skirmishEngagement
    case overlordConfrontation
    case troveDiscovery
    case emporiumBrowsing
    case respiteRecovery
    case stratumTransition
    case denouement
}

/// Random events between floors
enum IntermezzoOccurrence {
    case mysticBlessing      // Random +stat
    case cursedShrine        // -10 HP, +30 gold
    case fountainOfVitality  // Heal 20 HP
    case wanderingMerchant   // Discount shop item

    var titleText: String {
        switch self {
        case .mysticBlessing:     return "✨ Mystic Blessing"
        case .cursedShrine:       return "🔮 Cursed Shrine"
        case .fountainOfVitality: return "⛲ Fountain"
        case .wanderingMerchant:  return "🧳 Wandering Merchant"
        }
    }

    var descriptionText: String {
        switch self {
        case .mysticBlessing:     return "A mysterious force empowers you."
        case .cursedShrine:       return "Dark energy drains your life but reveals hidden gold."
        case .fountainOfVitality: return "Crystal clear water restores your vitality."
        case .wanderingMerchant:  return "A merchant offers a bargain."
        }
    }
}

/// Master game state controller
class ExpeditionSteward {

    // MARK: - State
    var currentDisposition: ExpeditionDisposition = .embarkation
    var preInvocationDisposition: ExpeditionDisposition = .embarkation
    let wayfarer = WayfarerManifest()
    var expeditionStrata: [StratumBlueprint] = []
    var currentStratum: StratumBlueprint?
    var currentNexus: CartographNexus?
    var currentAdversary: AdversaryCombatant?

    // Boss mechanics state
    var overlordProscribedGlyph: SigilGlyph? = nil
    var overlordVulnerabilityGlyph: SigilGlyph? = nil

    // Combat feedback for UI
    var lastDamageDealt: Int = 0
    var lastDamageReceived: Int = 0

    // MARK: - Callbacks (UI updates)
    var onDispositionChanged: ((ExpeditionDisposition) -> Void)?
    var onNarrativeEmitted: ((String) -> Void)?
    var onWayfarerUpdated: (() -> Void)?
    var onStratumChanged: ((StratumBlueprint, String) -> Void)?
    var onExpeditionConcluded: ((Bool) -> Void)?
    var onAdversaryEngaged: ((AdversaryCombatant) -> Void)?
    var onAdversaryUpdated: ((AdversaryCombatant) -> Void)?
    var onAdversaryVanquished: (() -> Void)?
    var onEmporiumPresented: (() -> Void)?
    var onTrovePresented: ((Int) -> Void)?
    var onRespitePresented: ((Int) -> Void)?
    var onNexusAdvanced: ((String) -> Void)?
    var onRelicOffered: (([VenerabileRelic]) -> Void)?
    var onIntermezzoPresented: ((IntermezzoOccurrence) -> Void)?

    // MARK: - Initialization

    func commenceNewExpedition() {
        wayfarer.resetForNewExpedition()
        expeditionStrata = CartographArchitect.fabricateExpeditionMap()
        currentDisposition = .embarkation
        lastDamageDealt = 0
        lastDamageReceived = 0
        transitionToStratum(0)
    }

    // MARK: - Floor Transitions

    func transitionToStratum(_ index: Int) {
        guard index < expeditionStrata.count else {
            concludeExpedition(isVictory: true)
            return
        }

        wayfarer.currentStratumIndex = index
        let stratum = expeditionStrata[index]
        currentStratum = stratum
        currentNexus = stratum.ingressNexus
        currentNexus?.isTraversed = true
        wayfarer.currentNexusIdentifier = stratum.ingressNexus.identifier

        currentDisposition = .traversal
        onDispositionChanged?(.traversal)
        onStratumChanged?(stratum, stratum.ingressNexus.identifier)
        onNarrativeEmitted?("Entered Floor \(index + 1)")

        // Random event between floors (30% chance, not on first floor)
        if index > 0 && Int.random(in: 0..<100) < 30 {
            let events: [IntermezzoOccurrence] = [.mysticBlessing, .cursedShrine, .fountainOfVitality, .wanderingMerchant]
            if let event = events.randomElement() {
                applyIntermezzoEffect(event)
                onIntermezzoPresented?(event)
            }
        }
    }

    // MARK: - Intermezzo Events

    private func applyIntermezzoEffect(_ event: IntermezzoOccurrence) {
        switch event {
        case .mysticBlessing:
            let stats = ["attack", "defense", "maxHP"]
            switch stats.randomElement()! {
            case "attack":
                wayfarer.onslaughtPotency += 3
                onNarrativeEmitted?("✨ Attack +3!")
            case "defense":
                wayfarer.bulwarkRating += 2
                onNarrativeEmitted?("✨ Defense +2!")
            default:
                wayfarer.vitalityCeiling += 8
                wayfarer.vitalityCurrent += 8
                onNarrativeEmitted?("✨ Max HP +8!")
            }
        case .cursedShrine:
            wayfarer.inflictWound(10)
            wayfarer.accrueDucats(30)
            onNarrativeEmitted?("🔮 -10 HP, +30 gold")
        case .fountainOfVitality:
            wayfarer.restoreVitality(20)
            onNarrativeEmitted?("⛲ +20 HP restored")
        case .wanderingMerchant:
            // Handled via overlay in UI
            break
        }
        onWayfarerUpdated?()
    }

    // MARK: - Spin Processing

    func processInvocationResult(_ adjudication: CylindriumAdjudication) {
        guard let nexus = currentNexus else { return }

        wayfarer.decrementEphemeralTurns()
        lastDamageDealt = 0
        lastDamageReceived = 0

        switch preInvocationDisposition {
        case .skirmishEngagement, .overlordConfrontation:
            processSkirmishSpin(adjudication)
        default:
            processTraversalSpin(adjudication, atNexus: nexus)
        }

        if wayfarer.isExpeditionTerminated {
            concludeExpedition(isVictory: false)
        }

        onWayfarerUpdated?()
    }

    // MARK: - Traversal Spin

    private func processTraversalSpin(_ adjudication: CylindriumAdjudication, atNexus nexus: CartographNexus) {
        let narrative = SkirmishArbiter.arbitrateAmbientEffects(wayfarer: wayfarer, adjudication: adjudication)
        onNarrativeEmitted?(narrative)

        if nexus.egressRoutes.isEmpty {
            return
        }

        let nextNexus: CartographNexus
        if nexus.egressRoutes.count == 1 {
            nextNexus = nexus.egressRoutes[0].destination
        } else {
            nextNexus = selectBranchDestination(from: nexus, adjudication: adjudication)
        }

        advanceToNexus(nextNexus)
    }

    private func selectBranchDestination(from nexus: CartographNexus, adjudication: CylindriumAdjudication) -> CartographNexus {
        let routes = nexus.egressRoutes
        guard routes.count > 1 else { return routes[0].destination }

        switch adjudication.dominance {
        case .onslaught:
            if let r = routes.first(where: { $0.destination.archetype == .skirmish || $0.destination.archetype == .overlord }) {
                return r.destination
            }
        case .fortification:
            if let r = routes.first(where: { $0.destination.archetype == .respite || $0.destination.archetype == .emporium }) {
                return r.destination
            }
        case .prosperity:
            if let r = routes.first(where: { $0.destination.archetype == .trove }) {
                return r.destination
            }
        default:
            break
        }

        return routes.randomElement()!.destination
    }

    // MARK: - Node Advancement

    func advanceToNexus(_ nexus: CartographNexus) {
        currentNexus = nexus
        nexus.isTraversed = true
        wayfarer.currentNexusIdentifier = nexus.identifier
        onNexusAdvanced?(nexus.identifier)

        switch nexus.archetype {
        case .skirmish:
            enterSkirmish(atNexus: nexus)
        case .overlord:
            enterOverlordConfrontation(atNexus: nexus)
        case .trove:
            enterTroveDiscovery()
        case .emporium:
            enterEmporiumBrowsing()
        case .respite:
            enterRespiteRecovery()
        case .egress:
            let nextFloor = wayfarer.currentStratumIndex + 1
            currentDisposition = .stratumTransition
            onDispositionChanged?(.stratumTransition)
            onNarrativeEmitted?("Floor \(wayfarer.currentStratumIndex + 1) cleared!")

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                self?.transitionToStratum(nextFloor)
            }
        case .ingress:
            currentDisposition = .traversal
            onDispositionChanged?(.traversal)
        }

        onStratumChanged?(currentStratum!, nexus.identifier)
    }

    // MARK: - Battle

    private func enterSkirmish(atNexus nexus: CartographNexus) {
        let adversary = AdversaryCompendium.summonAdversary(forStratum: wayfarer.currentStratumIndex)
        currentAdversary = adversary
        currentDisposition = .skirmishEngagement
        onDispositionChanged?(.skirmishEngagement)
        onAdversaryEngaged?(adversary)
        onNarrativeEmitted?("\(adversary.iconGlyph) \(adversary.appellationText) appears!")
    }

    private func enterOverlordConfrontation(atNexus nexus: CartographNexus) {
        let overlord = AdversaryCompendium.summonOverlord(forStratum: wayfarer.currentStratumIndex)
        currentAdversary = overlord
        currentDisposition = .overlordConfrontation
        overlordProscribedGlyph = nil
        overlordVulnerabilityGlyph = nil

        applyOverlordMechanic(overlord)

        onDispositionChanged?(.overlordConfrontation)
        onAdversaryEngaged?(overlord)
        onNarrativeEmitted?("👑 BOSS: \(overlord.appellationText)!")
    }

    private func applyOverlordMechanic(_ overlord: AdversaryCombatant) {
        switch overlord.overlordMechanic {
        case .none:
            break
        case .sigilProscription:
            let sealable: [SigilGlyph] = [.claymore, .aegis, .carbuncle, .elixir]
            overlordProscribedGlyph = sealable.randomElement()
            onNarrativeEmitted?("Boss seals \(overlordProscribedGlyph!.rawValue) \(overlordProscribedGlyph!.appellationText)!")
        case .mutableVulnerability:
            let weaknesses: [SigilGlyph] = [.claymore, .aegis, .carbuncle, .elixir]
            overlordVulnerabilityGlyph = weaknesses.randomElement()
            onNarrativeEmitted?("Boss is weak to \(overlordVulnerabilityGlyph!.rawValue) \(overlordVulnerabilityGlyph!.appellationText)!")
        case .regeneration:
            onNarrativeEmitted?("Boss regenerates HP each turn!")
        case .dualStrike:
            onNarrativeEmitted?("Boss attacks twice per turn!")
        case .finalForm:
            onNarrativeEmitted?("Boss will enrage at low HP!")
        case .sigilCorruption:
            onNarrativeEmitted?("Boss corrupts your matched symbols!")
        case .phantomShield:
            onNarrativeEmitted?("Boss absorbs the first hit each turn!")
        case .soulDrain:
            onNarrativeEmitted?("Boss drains your life force on attack!")
        case .temporalShift:
            onNarrativeEmitted?("Boss warps time, randomizing your reels!")
        case .apocalypse:
            onNarrativeEmitted?("Boss wields all powers of the abyss!")
        }
    }

    private func processSkirmishSpin(_ adjudication: CylindriumAdjudication) {
        guard var adversary = currentAdversary else { return }

        let verdict = SkirmishArbiter.arbitrateExchange(
            wayfarer: wayfarer,
            adversary: &adversary,
            adjudication: adjudication,
            proscribedGlyph: overlordProscribedGlyph,
            vulnerabilityGlyph: overlordVulnerabilityGlyph
        )

        currentAdversary = adversary
        lastDamageDealt = verdict.wayfarerDamageDealt
        lastDamageReceived = verdict.adversaryDamageDealt

        // Apply new boss mechanics after exchange
        if var boss = currentAdversary, boss.isOverlord, !boss.isVanquished {
            switch boss.overlordMechanic {
            case .regeneration:
                let healAmt = min(10, boss.vitalityCeiling - boss.vitalityCurrent)
                if healAmt > 0 {
                    boss.vitalityCurrent += healAmt
                    currentAdversary = boss
                    onNarrativeEmitted?("\(verdict.narrativeText) Boss heals \(healAmt) HP!")
                    onAdversaryUpdated?(boss)
                } else {
                    onNarrativeEmitted?(verdict.narrativeText)
                    onAdversaryUpdated?(boss)
                }
            case .dualStrike:
                let extraDmg = boss.onslaughtPotency / 2
                wayfarer.inflictWound(extraDmg)
                lastDamageReceived += extraDmg
                onNarrativeEmitted?("\(verdict.narrativeText) Boss strikes again for \(extraDmg)!")
                onAdversaryUpdated?(boss)
            case .finalForm:
                if boss.vitalityFraction < 0.5 {
                    let extraDmg = boss.onslaughtPotency / 2
                    wayfarer.inflictWound(extraDmg)
                    lastDamageReceived += extraDmg
                    onNarrativeEmitted?("\(verdict.narrativeText) Boss enrages! +\(extraDmg) dmg!")
                    onAdversaryUpdated?(boss)
                } else {
                    onNarrativeEmitted?(verdict.narrativeText)
                    onAdversaryUpdated?(boss)
                }
            default:
                onNarrativeEmitted?(verdict.narrativeText)
                onAdversaryUpdated?(adversary)
            }
        } else {
            onNarrativeEmitted?(verdict.narrativeText)
            onAdversaryUpdated?(adversary)
        }

        if verdict.isAdversaryVanquished {
            currentAdversary = nil
            overlordProscribedGlyph = nil
            overlordVulnerabilityGlyph = nil
            onAdversaryVanquished?()

            // Offer relic after boss kill
            if adversary.isOverlord {
                offerRelicSelection()
            }

            if let nexus = currentNexus, !nexus.egressRoutes.isEmpty {
                currentDisposition = .traversal
                onDispositionChanged?(.traversal)
            }
        } else if preInvocationDisposition == .overlordConfrontation {
            currentDisposition = .overlordConfrontation
            onDispositionChanged?(.overlordConfrontation)
            if let overlord = currentAdversary, overlord.isOverlord {
                applyOverlordMechanic(overlord)
            }
        } else {
            currentDisposition = .skirmishEngagement
            onDispositionChanged?(.skirmishEngagement)
        }
    }

    // MARK: - Relic System

    private func offerRelicSelection() {
        // Offer 2 random relics the player doesn't already have
        let available = VenerabileRelic.allCases.filter { !wayfarer.possessesRelic($0) }
        guard !available.isEmpty else { return }

        let offered = Array(available.shuffled().prefix(2))
        onRelicOffered?(offered)
    }

    func acceptRelic(_ relic: VenerabileRelic) {
        wayfarer.acquiredRelics.append(relic)
        onNarrativeEmitted?("Acquired \(relic.iconGlyph) \(relic.appellationText)!")
        onWayfarerUpdated?()
    }

    // MARK: - Non-Combat Nodes

    private func enterTroveDiscovery() {
        let goldAmount = Int.random(in: 15...35) + wayfarer.currentStratumIndex * 5
        wayfarer.accrueDucats(goldAmount)
        currentDisposition = .troveDiscovery
        onDispositionChanged?(.troveDiscovery)
        onNarrativeEmitted?("🎁 Treasure chest! +\(goldAmount) gold")
        onTrovePresented?(goldAmount)
    }

    private func enterEmporiumBrowsing() {
        currentDisposition = .emporiumBrowsing
        onDispositionChanged?(.emporiumBrowsing)
        onNarrativeEmitted?("🏪 Welcome to the shop!")
        onEmporiumPresented?()
    }

    private func enterRespiteRecovery() {
        let healAmount = 20 + wayfarer.currentStratumIndex * 5
        wayfarer.restoreVitality(healAmount)
        currentDisposition = .respiteRecovery
        onDispositionChanged?(.respiteRecovery)
        onNarrativeEmitted?("🏕️ You rest and recover \(healAmount) HP")
        onRespitePresented?(healAmount)
    }

    // MARK: - Shop Interaction

    func purchaseAugmentation(_ augmentation: EmporiumAugmentation) -> Bool {
        guard wayfarer.expendDucats(augmentation.ducatsCost) else { return false }
        wayfarer.applyAugmentation(augmentation)
        onWayfarerUpdated?()
        onNarrativeEmitted?("Purchased \(augmentation.appellationText)!")
        return true
    }

    func concludeEmporiumVisit() {
        if let nexus = currentNexus, !nexus.egressRoutes.isEmpty {
            currentDisposition = .traversal
            onDispositionChanged?(.traversal)
        }
    }

    func concludeNodeInteraction() {
        proceedFromCurrentNexus()
    }

    func proceedFromCurrentNexus() {
        guard let nexus = currentNexus else { return }
        if nexus.egressRoutes.count == 1 {
            advanceToNexus(nexus.egressRoutes[0].destination)
        } else {
            currentDisposition = .traversal
            onDispositionChanged?(.traversal)
        }
    }

    // MARK: - Expedition End

    private func concludeExpedition(isVictory: Bool) {
        currentDisposition = .denouement

        ChronicleKeeper.inscribeExpeditionResult(
            stratumReached: wayfarer.currentStratumIndex + 1,
            ducatsAccrued: wayfarer.ducatsHoard,
            adversariesVanquished: wayfarer.adversariesVanquished,
            isVictory: isVictory
        )

        onDispositionChanged?(.denouement)
        onExpeditionConcluded?(isVictory)
    }
}
