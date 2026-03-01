import Foundation

/// Persists expedition records (high scores) via UserDefaults
enum ChronicleKeeper {

    private static let suiteName = "com.dungeonreel.chronicles"

    private static var defaults: UserDefaults {
        return UserDefaults(suiteName: suiteName) ?? .standard
    }

    // MARK: - Record Keys

    private enum AnnalKey: String {
        case deepestStratumReached = "chronicle_deepestStratum"
        case maximumDucatsAccrued = "chronicle_maxDucats"
        case maximumAdversariesVanquished = "chronicle_maxKills"
        case totalExpeditionsUndertaken = "chronicle_totalExpeditions"
        case totalAdversariesVanquished = "chronicle_totalKills"
        case totalDucatsAccrued = "chronicle_totalDucats"
        case totalOverlordsVanquished = "chronicle_totalBossKills"
        case totalTrovesOpened = "chronicle_totalTroves"
        case totalRelicsAcquired = "chronicle_totalRelics"
        case totalSpinsPerformed = "chronicle_totalSpins"
        case expeditionVictories = "chronicle_victories"
        case unlockedAchievements = "chronicle_achievements"
    }

    // MARK: - Read Records

    static var deepestStratumReached: Int {
        return defaults.integer(forKey: AnnalKey.deepestStratumReached.rawValue)
    }

    static var maximumDucatsAccrued: Int {
        return defaults.integer(forKey: AnnalKey.maximumDucatsAccrued.rawValue)
    }

    static var maximumAdversariesVanquished: Int {
        return defaults.integer(forKey: AnnalKey.maximumAdversariesVanquished.rawValue)
    }

    static var totalExpeditionsUndertaken: Int {
        return defaults.integer(forKey: AnnalKey.totalExpeditionsUndertaken.rawValue)
    }

    static var totalAdversariesVanquished: Int {
        return defaults.integer(forKey: AnnalKey.totalAdversariesVanquished.rawValue)
    }

    static var totalDucatsAccrued: Int {
        return defaults.integer(forKey: AnnalKey.totalDucatsAccrued.rawValue)
    }

    static var totalOverlordsVanquished: Int {
        return defaults.integer(forKey: AnnalKey.totalOverlordsVanquished.rawValue)
    }

    static var totalTrovesOpened: Int {
        return defaults.integer(forKey: AnnalKey.totalTrovesOpened.rawValue)
    }

    static var totalRelicsAcquired: Int {
        return defaults.integer(forKey: AnnalKey.totalRelicsAcquired.rawValue)
    }

    static var totalSpinsPerformed: Int {
        return defaults.integer(forKey: AnnalKey.totalSpinsPerformed.rawValue)
    }

    static var expeditionVictories: Int {
        return defaults.integer(forKey: AnnalKey.expeditionVictories.rawValue)
    }

    // MARK: - Achievement Persistence

    static var unlockedAchievementIDs: Set<String> {
        let arr = defaults.stringArray(forKey: AnnalKey.unlockedAchievements.rawValue) ?? []
        return Set(arr)
    }

    static func unlockAchievement(_ id: String) {
        var arr = defaults.stringArray(forKey: AnnalKey.unlockedAchievements.rawValue) ?? []
        guard !arr.contains(id) else { return }
        arr.append(id)
        defaults.set(arr, forKey: AnnalKey.unlockedAchievements.rawValue)
        defaults.synchronize()
    }

    // MARK: - Increment Helpers

    static func incrementTrovesOpened() {
        defaults.set(totalTrovesOpened + 1, forKey: AnnalKey.totalTrovesOpened.rawValue)
    }

    static func incrementRelicsAcquired() {
        defaults.set(totalRelicsAcquired + 1, forKey: AnnalKey.totalRelicsAcquired.rawValue)
    }

    static func incrementSpinsPerformed() {
        defaults.set(totalSpinsPerformed + 1, forKey: AnnalKey.totalSpinsPerformed.rawValue)
    }

    static func incrementOverlordsVanquished() {
        defaults.set(totalOverlordsVanquished + 1, forKey: AnnalKey.totalOverlordsVanquished.rawValue)
    }

    // MARK: - Write Records

    static func inscribeExpeditionResult(
        stratumReached: Int,
        ducatsAccrued: Int,
        adversariesVanquished: Int,
        isVictory: Bool = false
    ) {
        let d = defaults

        if stratumReached > deepestStratumReached {
            d.set(stratumReached, forKey: AnnalKey.deepestStratumReached.rawValue)
        }
        if ducatsAccrued > maximumDucatsAccrued {
            d.set(ducatsAccrued, forKey: AnnalKey.maximumDucatsAccrued.rawValue)
        }
        if adversariesVanquished > maximumAdversariesVanquished {
            d.set(adversariesVanquished, forKey: AnnalKey.maximumAdversariesVanquished.rawValue)
        }
        d.set(totalExpeditionsUndertaken + 1, forKey: AnnalKey.totalExpeditionsUndertaken.rawValue)
        d.set(totalAdversariesVanquished + adversariesVanquished, forKey: AnnalKey.totalAdversariesVanquished.rawValue)
        d.set(totalDucatsAccrued + ducatsAccrued, forKey: AnnalKey.totalDucatsAccrued.rawValue)
        if isVictory {
            d.set(expeditionVictories + 1, forKey: AnnalKey.expeditionVictories.rawValue)
        }
        d.synchronize()
    }

    /// Reset all records (for testing)
    static func expungeAllChronicles() {
        let d = defaults
        for key in [AnnalKey.deepestStratumReached, .maximumDucatsAccrued, .maximumAdversariesVanquished,
                    .totalExpeditionsUndertaken, .totalAdversariesVanquished, .totalDucatsAccrued,
                    .totalOverlordsVanquished, .totalTrovesOpened, .totalRelicsAcquired,
                    .totalSpinsPerformed, .expeditionVictories, .unlockedAchievements] {
            d.removeObject(forKey: key.rawValue)
        }
        d.synchronize()
    }
}
