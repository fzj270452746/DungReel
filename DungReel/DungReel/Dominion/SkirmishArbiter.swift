import Foundation

/// Battle resolution engine
enum SkirmishArbiter {

    /// Result of a single combat exchange
    struct ExchangeVerdict {
        let wayfarerDamageDealt: Int
        let adversaryDamageDealt: Int
        let isAdversaryVanquished: Bool
        let ducatsEarned: Int
        let narrativeText: String
    }

    /// Resolve a single spin against an adversary
    static func arbitrateExchange(
        wayfarer: WayfarerManifest,
        adversary: inout AdversaryCombatant,
        adjudication: CylindriumAdjudication,
        proscribedGlyph: SigilGlyph? = nil,
        vulnerabilityGlyph: SigilGlyph? = nil
    ) -> ExchangeVerdict {

        // Calculate effective sword count
        var claymoreCount = adjudication.effectiveClaymoreCount

        if let proscribed = proscribedGlyph {
            let proscribedCount = adjudication.trigram.filter { $0 == proscribed }.count
            if proscribed == .claymore {
                claymoreCount -= proscribedCount
                claymoreCount = max(0, claymoreCount)
            }
        }

        // Base damage
        var wayfarerOnslaught = claymoreCount * 10 + wayfarer.onslaughtPotency
        wayfarerOnslaught *= wayfarer.ephemeralMultiplier

        // Streak multiplier
        if wayfarer.consecutiveVanquishments > 0 {
            wayfarerOnslaught = Int(Double(wayfarerOnslaught) * wayfarer.streakMultiplier)
        }

        // Boss vulnerability mechanic
        if let vulnerability = vulnerabilityGlyph {
            let hasVulnerabilityGlyph = adjudication.trigram.contains(vulnerability)
            if !hasVulnerabilityGlyph {
                wayfarerOnslaught = 0
            }
        }

        // Triple concordance bonus: 1.5x damage
        if adjudication.isTripleConcord && adjudication.predominantGlyph == .claymore {
            wayfarerOnslaught = wayfarerOnslaught * 3 / 2
        }

        // Apply damage to adversary
        adversary.sustainWound(wayfarerOnslaught)

        // Calculate adversary retaliation
        var aegisCount = adjudication.effectiveAegisCount
        if let proscribed = proscribedGlyph, proscribed == .aegis {
            let proscribedCount = adjudication.trigram.filter { $0 == proscribed }.count
            aegisCount -= proscribedCount
            aegisCount = max(0, aegisCount)
        }

        let adversaryOnslaught: Int
        if adversary.isVanquished {
            adversaryOnslaught = 0
        } else {
            let rawDamage = adversary.onslaughtPotency - aegisCount * 8 - wayfarer.effectiveBulwark
            adversaryOnslaught = max(0, rawDamage)
        }

        // Apply damage to wayfarer
        wayfarer.inflictWound(adversaryOnslaught)

        // Skull trap damage
        let mementoDamage = adjudication.mementoTally * 5
        if mementoDamage > 0 {
            wayfarer.inflictWound(mementoDamage)
        }

        // Ducats earned
        var ducatsEarned = adversary.isVanquished ? adversary.ducatsBounty : 0
        if ducatsEarned > 0 {
            wayfarer.registerVanquishment()
            wayfarer.accrueDucats(ducatsEarned)
            // accrueDucats already applies gold magnet relic
            ducatsEarned = wayfarer.possessesRelic(.auricMagnet) ? Int(Double(ducatsEarned) * 1.3) : ducatsEarned
        } else if adversaryOnslaught > 0 {
            // Player took damage without killing — don't reset streak here,
            // streak resets only when a full battle is lost (handled in steward)
        }

        // Build narrative
        var narrative = ""
        if wayfarerOnslaught > 0 {
            narrative += "⚔️ \(wayfarerOnslaught) damage!"
        } else {
            narrative += "Miss!"
        }

        if adversary.isVanquished {
            narrative += " 💀 \(adversary.appellationText) defeated!"
            if ducatsEarned > 0 {
                narrative += " +\(ducatsEarned)g"
            }
            if wayfarer.consecutiveVanquishments >= 2 {
                narrative += " 🔥x\(wayfarer.consecutiveVanquishments)"
            }
        } else if adversaryOnslaught > 0 {
            narrative += "\n🩸 Enemy strikes: -\(adversaryOnslaught) HP"
        }

        if mementoDamage > 0 {
            narrative += "\n💀 Trap: -\(mementoDamage) HP"
        }

        return ExchangeVerdict(
            wayfarerDamageDealt: wayfarerOnslaught,
            adversaryDamageDealt: adversaryOnslaught + mementoDamage,
            isAdversaryVanquished: adversary.isVanquished,
            ducatsEarned: ducatsEarned,
            narrativeText: narrative
        )
    }

    /// Resolve non-combat spin effects (healing, gold, traps)
    static func arbitrateAmbientEffects(
        wayfarer: WayfarerManifest,
        adjudication: CylindriumAdjudication
    ) -> String {
        var narrative = ""

        // Elixir healing
        let elixirCount = adjudication.trigram.filter { $0 == .elixir }.count
        if elixirCount > 0 {
            let healAmount = adjudication.isTripleConcord ? 30 : elixirCount * 12
            wayfarer.restoreVitality(healAmount)
            narrative += "🧪 +\(healAmount) HP! "
        }

        // Carbuncle gold
        let carbuncleCount = adjudication.trigram.filter { $0 == .carbuncle }.count
        if carbuncleCount > 0 {
            let goldAmount = adjudication.isTripleConcord ? 50 : carbuncleCount * 15
            wayfarer.accrueDucats(goldAmount)
            narrative += "💎 +\(goldAmount)g! "
        }

        // Triple star
        if adjudication.dominance == .transcendent {
            wayfarer.engageEphemeralMultiplier()
            narrative += "⭐ JACKPOT! 2x damage for 3 turns! "
        }

        // Skull trap
        let mementoDamage = adjudication.mementoTally * 5
        if mementoDamage > 0 {
            wayfarer.inflictWound(mementoDamage)
            narrative += "💀 Trap: -\(mementoDamage) HP "
        }

        if narrative.isEmpty {
            narrative = "You advance forward."
        }

        return narrative.trimmingCharacters(in: .whitespaces)
    }
}
