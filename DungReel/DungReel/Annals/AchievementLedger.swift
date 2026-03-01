import Foundation

/// A single achievement definition
struct AchievementMedallion {
    let identifier: String
    let iconGlyph: String
    let appellationText: String
    let descriptionText: String
    let category: AchievementCategory

    var isUnlocked: Bool {
        ChronicleKeeper.unlockedAchievementIDs.contains(identifier)
    }
}

enum AchievementCategory: String, CaseIterable {
    case exploration = "Exploration"
    case combat = "Combat"
    case wealth = "Wealth"
    case mastery = "Mastery"
    case collection = "Collection"
}

/// Central registry of all achievements and unlock evaluation
enum AchievementLedger {

    static let allAchievements: [AchievementMedallion] = [
        // MARK: - Exploration (7)
        AchievementMedallion(identifier: "explore_floor5", iconGlyph: "🚪", appellationText: "Delver",
            descriptionText: "Reach Floor 5", category: .exploration),
        AchievementMedallion(identifier: "explore_floor10", iconGlyph: "🏔️", appellationText: "Depths Seeker",
            descriptionText: "Reach Floor 10", category: .exploration),
        AchievementMedallion(identifier: "explore_floor15", iconGlyph: "🌋", appellationText: "Abyssal Pioneer",
            descriptionText: "Reach Floor 15", category: .exploration),
        AchievementMedallion(identifier: "explore_floor20", iconGlyph: "🌑", appellationText: "Void Walker",
            descriptionText: "Reach Floor 20", category: .exploration),
        AchievementMedallion(identifier: "explore_exp5", iconGlyph: "🗺️", appellationText: "Seasoned Adventurer",
            descriptionText: "Complete 5 expeditions", category: .exploration),
        AchievementMedallion(identifier: "explore_exp20", iconGlyph: "📜", appellationText: "Veteran Explorer",
            descriptionText: "Complete 20 expeditions", category: .exploration),
        AchievementMedallion(identifier: "explore_exp50", iconGlyph: "🏛️", appellationText: "Legendary Wayfarer",
            descriptionText: "Complete 50 expeditions", category: .exploration),

        // MARK: - Combat (8)
        AchievementMedallion(identifier: "combat_kill10", iconGlyph: "⚔️", appellationText: "Blooded",
            descriptionText: "Vanquish 10 enemies total", category: .combat),
        AchievementMedallion(identifier: "combat_kill50", iconGlyph: "🗡️", appellationText: "Slayer",
            descriptionText: "Vanquish 50 enemies total", category: .combat),
        AchievementMedallion(identifier: "combat_kill200", iconGlyph: "💀", appellationText: "Reaper",
            descriptionText: "Vanquish 200 enemies total", category: .combat),
        AchievementMedallion(identifier: "combat_kill500", iconGlyph: "☠️", appellationText: "Annihilator",
            descriptionText: "Vanquish 500 enemies total", category: .combat),
        AchievementMedallion(identifier: "combat_boss1", iconGlyph: "👑", appellationText: "Overlord Slayer",
            descriptionText: "Defeat your first boss", category: .combat),
        AchievementMedallion(identifier: "combat_boss10", iconGlyph: "🏆", appellationText: "Boss Hunter",
            descriptionText: "Defeat 10 bosses total", category: .combat),
        AchievementMedallion(identifier: "combat_boss30", iconGlyph: "🐲", appellationText: "Dragon Conqueror",
            descriptionText: "Defeat 30 bosses total", category: .combat),
        AchievementMedallion(identifier: "combat_victory1", iconGlyph: "🎖️", appellationText: "Dungeon Master",
            descriptionText: "Complete the dungeon for the first time", category: .combat),

        // MARK: - Wealth (6)
        AchievementMedallion(identifier: "wealth_gold100", iconGlyph: "🪙", appellationText: "Coin Collector",
            descriptionText: "Earn 100 gold in one run", category: .wealth),
        AchievementMedallion(identifier: "wealth_gold500", iconGlyph: "💰", appellationText: "Treasure Hoarder",
            descriptionText: "Earn 500 gold in one run", category: .wealth),
        AchievementMedallion(identifier: "wealth_gold1000", iconGlyph: "💎", appellationText: "Midas Touch",
            descriptionText: "Earn 1000 gold in one run", category: .wealth),
        AchievementMedallion(identifier: "wealth_total1000", iconGlyph: "🏦", appellationText: "Banker",
            descriptionText: "Earn 1000 gold total across all runs", category: .wealth),
        AchievementMedallion(identifier: "wealth_total5000", iconGlyph: "👸", appellationText: "Royal Treasury",
            descriptionText: "Earn 5000 gold total across all runs", category: .wealth),
        AchievementMedallion(identifier: "wealth_total20000", iconGlyph: "🤴", appellationText: "Golden Emperor",
            descriptionText: "Earn 20000 gold total across all runs", category: .wealth),

        // MARK: - Mastery (6)
        AchievementMedallion(identifier: "mastery_spin100", iconGlyph: "🎰", appellationText: "Spinner",
            descriptionText: "Perform 100 spins total", category: .mastery),
        AchievementMedallion(identifier: "mastery_spin500", iconGlyph: "🌀", appellationText: "Reel Addict",
            descriptionText: "Perform 500 spins total", category: .mastery),
        AchievementMedallion(identifier: "mastery_spin2000", iconGlyph: "♾️", appellationText: "Eternal Spinner",
            descriptionText: "Perform 2000 spins total", category: .mastery),
        AchievementMedallion(identifier: "mastery_victory3", iconGlyph: "⭐", appellationText: "Triple Crown",
            descriptionText: "Complete the dungeon 3 times", category: .mastery),
        AchievementMedallion(identifier: "mastery_victory10", iconGlyph: "🌟", appellationText: "Unstoppable",
            descriptionText: "Complete the dungeon 10 times", category: .mastery),
        AchievementMedallion(identifier: "mastery_kill20_run", iconGlyph: "🔥", appellationText: "Rampage",
            descriptionText: "Vanquish 20 enemies in a single run", category: .mastery),

        // MARK: - Collection (5)
        AchievementMedallion(identifier: "collect_trove10", iconGlyph: "🎁", appellationText: "Treasure Seeker",
            descriptionText: "Open 10 treasure chests total", category: .collection),
        AchievementMedallion(identifier: "collect_trove50", iconGlyph: "🗝️", appellationText: "Chest Breaker",
            descriptionText: "Open 50 treasure chests total", category: .collection),
        AchievementMedallion(identifier: "collect_relic5", iconGlyph: "🔮", appellationText: "Relic Finder",
            descriptionText: "Acquire 5 relics total", category: .collection),
        AchievementMedallion(identifier: "collect_relic20", iconGlyph: "📿", appellationText: "Relic Hoarder",
            descriptionText: "Acquire 20 relics total", category: .collection),
        AchievementMedallion(identifier: "collect_allcategory", iconGlyph: "🏅", appellationText: "Completionist",
            descriptionText: "Unlock at least one achievement in every category", category: .collection),
    ]

    /// Evaluate all achievements and unlock any newly qualified ones.
    /// Returns array of newly unlocked achievements.
    @discardableResult
    static func evaluateAndUnlock() -> [AchievementMedallion] {
        var newlyUnlocked: [AchievementMedallion] = []
        let unlocked = ChronicleKeeper.unlockedAchievementIDs

        for achievement in allAchievements {
            guard !unlocked.contains(achievement.identifier) else { continue }
            if isQualified(achievement) {
                ChronicleKeeper.unlockAchievement(achievement.identifier)
                newlyUnlocked.append(achievement)
            }
        }
        return newlyUnlocked
    }

    private static func isQualified(_ a: AchievementMedallion) -> Bool {
        let floor = ChronicleKeeper.deepestStratumReached
        let exps = ChronicleKeeper.totalExpeditionsUndertaken
        let totalKills = ChronicleKeeper.totalAdversariesVanquished
        let maxKills = ChronicleKeeper.maximumAdversariesVanquished
        let maxGold = ChronicleKeeper.maximumDucatsAccrued
        let totalGold = ChronicleKeeper.totalDucatsAccrued
        let bossKills = ChronicleKeeper.totalOverlordsVanquished
        let victories = ChronicleKeeper.expeditionVictories
        let spins = ChronicleKeeper.totalSpinsPerformed
        let troves = ChronicleKeeper.totalTrovesOpened
        let relics = ChronicleKeeper.totalRelicsAcquired
        let currentUnlocked = ChronicleKeeper.unlockedAchievementIDs

        switch a.identifier {
        // Exploration
        case "explore_floor5":      return floor >= 5
        case "explore_floor10":     return floor >= 10
        case "explore_floor15":     return floor >= 15
        case "explore_floor20":     return floor >= 20
        case "explore_exp5":        return exps >= 5
        case "explore_exp20":       return exps >= 20
        case "explore_exp50":       return exps >= 50

        // Combat
        case "combat_kill10":       return totalKills >= 10
        case "combat_kill50":       return totalKills >= 50
        case "combat_kill200":      return totalKills >= 200
        case "combat_kill500":      return totalKills >= 500
        case "combat_boss1":        return bossKills >= 1
        case "combat_boss10":       return bossKills >= 10
        case "combat_boss30":       return bossKills >= 30
        case "combat_victory1":     return victories >= 1

        // Wealth
        case "wealth_gold100":      return maxGold >= 100
        case "wealth_gold500":      return maxGold >= 500
        case "wealth_gold1000":     return maxGold >= 1000
        case "wealth_total1000":    return totalGold >= 1000
        case "wealth_total5000":    return totalGold >= 5000
        case "wealth_total20000":   return totalGold >= 20000

        // Mastery
        case "mastery_spin100":     return spins >= 100
        case "mastery_spin500":     return spins >= 500
        case "mastery_spin2000":    return spins >= 2000
        case "mastery_victory3":    return victories >= 3
        case "mastery_victory10":   return victories >= 10
        case "mastery_kill20_run":  return maxKills >= 20

        // Collection
        case "collect_trove10":     return troves >= 10
        case "collect_trove50":     return troves >= 50
        case "collect_relic5":      return relics >= 5
        case "collect_relic20":     return relics >= 20
        case "collect_allcategory":
            let categories = AchievementCategory.allCases
            return categories.allSatisfy { cat in
                allAchievements.contains { $0.category == cat && currentUnlocked.contains($0.identifier) }
            }

        default: return false
        }
    }

    static var unlockedCount: Int {
        ChronicleKeeper.unlockedAchievementIDs.count
    }

    static var totalCount: Int {
        allAchievements.count
    }
}
