import Foundation

/// Passive relic bonuses earned from boss kills
enum VenerabileRelic: CaseIterable {
    case sanguineBlade      // Heal 5 HP on kill
    case auricMagnet        // +30% gold from all sources
    case ferricBulwark      // +5 base defense
    case stellarFortune     // Star probability boost
    case rejuvenationBand   // Heal 2 HP per spin

    var appellationText: String {
        switch self {
        case .sanguineBlade:    return "Vampiric Blade"
        case .auricMagnet:      return "Gold Magnet"
        case .ferricBulwark:    return "Iron Bulwark"
        case .stellarFortune:   return "Lucky Star"
        case .rejuvenationBand: return "Regen Ring"
        }
    }

    var descriptionText: String {
        switch self {
        case .sanguineBlade:    return "Heal 5 HP on each kill"
        case .auricMagnet:      return "+30% gold from all sources"
        case .ferricBulwark:    return "+5 base defense"
        case .stellarFortune:   return "⭐ appears more often"
        case .rejuvenationBand: return "Heal 2 HP per spin"
        }
    }

    var iconGlyph: String {
        switch self {
        case .sanguineBlade:    return "🗡️"
        case .auricMagnet:      return "🧲"
        case .ferricBulwark:    return "🛡️"
        case .stellarFortune:   return "🌟"
        case .rejuvenationBand: return "💍"
        }
    }
}

/// Represents the player's state during a single expedition (run)
class WayfarerManifest {

    // MARK: - Vital Statistics
    var vitalityCeiling: Int = 100
    var vitalityCurrent: Int = 100
    var onslaughtPotency: Int = 10
    var bulwarkRating: Int = 5
    var ducatsHoard: Int = 0

    // MARK: - Expedition Progress
    var currentStratumIndex: Int = 0
    var currentNexusIdentifier: String = "start"
    var adversariesVanquished: Int = 0

    // MARK: - Ephemeral Buffs
    var ephemeralMultiplier: Int = 1
    var ephemeralTurnsRemaining: Int = 0

    // MARK: - Streak System
    var consecutiveVanquishments: Int = 0

    /// Streak damage multiplier: +0.1x per consecutive kill, max 1.5x
    var streakMultiplier: Double {
        let bonus = Double(consecutiveVanquishments) * 0.1
        return min(1.5, 1.0 + bonus)
    }

    // MARK: - Relics
    var acquiredRelics: [VenerabileRelic] = []

    func possessesRelic(_ relic: VenerabileRelic) -> Bool {
        acquiredRelics.contains(relic)
    }

    // MARK: - Computed Properties

    var vitalityFraction: CGFloat {
        guard vitalityCeiling > 0 else { return 0 }
        return CGFloat(vitalityCurrent) / CGFloat(vitalityCeiling)
    }

    var isExpeditionTerminated: Bool {
        return vitalityCurrent <= 0
    }

    var effectiveBulwark: Int {
        var total = bulwarkRating
        if possessesRelic(.ferricBulwark) { total += 5 }
        return total
    }

    // MARK: - Mutation Methods

    func inflictWound(_ magnitude: Int) {
        vitalityCurrent = max(0, vitalityCurrent - magnitude)
    }

    func restoreVitality(_ magnitude: Int) {
        vitalityCurrent = min(vitalityCeiling, vitalityCurrent + magnitude)
    }

    func accrueDucats(_ quantity: Int) {
        var amount = quantity
        if possessesRelic(.auricMagnet) {
            amount = Int(Double(amount) * 1.3)
        }
        ducatsHoard += amount
    }

    func expendDucats(_ quantity: Int) -> Bool {
        guard ducatsHoard >= quantity else { return false }
        ducatsHoard -= quantity
        return true
    }

    func applyAugmentation(_ augmentation: EmporiumAugmentation) {
        switch augmentation {
        case .vitalityExpansion:
            vitalityCeiling += 10
            vitalityCurrent += 10
        case .onslaughtHoning:
            onslaughtPotency += 5
        case .bulwarkReinforcement:
            bulwarkRating += 3
        case .emergencyRestoration:
            restoreVitality(30)
        case .fortunateDice:
            // Handled via ephemeral buff in steward
            break
        }
    }

    func engageEphemeralMultiplier() {
        ephemeralMultiplier = 2
        ephemeralTurnsRemaining = 3
    }

    func decrementEphemeralTurns() {
        if ephemeralTurnsRemaining > 0 {
            ephemeralTurnsRemaining -= 1
            if ephemeralTurnsRemaining == 0 {
                ephemeralMultiplier = 1
            }
        }
        // Regen ring: heal 2 HP per spin
        if possessesRelic(.rejuvenationBand) {
            restoreVitality(2)
        }
    }

    func registerVanquishment() {
        consecutiveVanquishments += 1
        adversariesVanquished += 1
        // Vampiric blade: heal on kill
        if possessesRelic(.sanguineBlade) {
            restoreVitality(5)
        }
    }

    func resetStreakOnFailure() {
        consecutiveVanquishments = 0
    }

    func resetForNewExpedition() {
        vitalityCeiling = 100
        vitalityCurrent = 100
        onslaughtPotency = 10
        bulwarkRating = 5
        ducatsHoard = 0
        currentStratumIndex = 0
        currentNexusIdentifier = "start"
        adversariesVanquished = 0
        ephemeralMultiplier = 1
        ephemeralTurnsRemaining = 0
        consecutiveVanquishments = 0
        acquiredRelics.removeAll()
    }
}

/// Shop upgrade types
enum EmporiumAugmentation: CaseIterable {
    case vitalityExpansion      // +10 max HP
    case onslaughtHoning        // +5 base attack
    case bulwarkReinforcement   // +3 base defense
    case emergencyRestoration   // Heal 30 HP now
    case fortunateDice          // Star boost for 3 spins

    var appellationText: String {
        switch self {
        case .vitalityExpansion:     return "+10 Max HP"
        case .onslaughtHoning:       return "+5 Attack"
        case .bulwarkReinforcement:  return "+3 Defense"
        case .emergencyRestoration:  return "Heal 30 HP"
        case .fortunateDice:         return "Lucky Dice"
        }
    }

    var ducatsCost: Int {
        switch self {
        case .vitalityExpansion:     return 30
        case .onslaughtHoning:       return 40
        case .bulwarkReinforcement:  return 25
        case .emergencyRestoration:  return 20
        case .fortunateDice:         return 35
        }
    }

    var iconGlyph: String {
        switch self {
        case .vitalityExpansion:     return "❤️"
        case .onslaughtHoning:       return "⚔️"
        case .bulwarkReinforcement:  return "🛡️"
        case .emergencyRestoration:  return "🧪"
        case .fortunateDice:         return "🎲"
        }
    }
}
