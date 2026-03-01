import Foundation

/// Monster/Boss definitions for each dungeon floor
struct AdversaryCombatant {
    let appellationText: String
    let iconGlyph: String
    let vitalityCeiling: Int
    var vitalityCurrent: Int
    let onslaughtPotency: Int
    let ducatsBounty: Int
    let isOverlord: Bool
    let stratumIndex: Int

    /// Boss special mechanic type
    let overlordMechanic: OverlordMechanic

    var isVanquished: Bool { vitalityCurrent <= 0 }

    var vitalityFraction: CGFloat {
        guard vitalityCeiling > 0 else { return 0 }
        return CGFloat(vitalityCurrent) / CGFloat(vitalityCeiling)
    }

    mutating func sustainWound(_ magnitude: Int) {
        vitalityCurrent = max(0, vitalityCurrent - magnitude)
    }
}

/// Boss special mechanics
enum OverlordMechanic {
    case none                    // No special ability (Floor 1 boss)
    case sigilProscription       // Seals one random symbol per spin (Floor 3)
    case mutableVulnerability    // Changes weakness symbol each spin (Floor 5)
    case regeneration            // Heals a small amount each turn (Floor 7)
    case dualStrike              // Attacks twice per turn (Floor 9)
    case finalForm               // Enrages below 50% HP, double damage (Floor 10)
    case sigilCorruption         // Corrupts matched symbols into skulls (Floor 12)
    case phantomShield           // Absorbs first hit each turn (Floor 14)
    case soulDrain               // Steals HP on attack (Floor 16)
    case temporalShift           // Randomizes reel order each spin (Floor 18)
    case apocalypse              // All mechanics combined at low HP (Floor 20)
}

/// Factory for creating adversaries per floor
enum AdversaryCompendium {

    /// Create a random regular monster for the given floor
    static func summonAdversary(forStratum stratumIndex: Int) -> AdversaryCombatant {
        let roster = regularAdversaries(forStratum: stratumIndex)
        let template = roster.randomElement()!
        return template
    }

    /// Create the boss for the given floor
    static func summonOverlord(forStratum stratumIndex: Int) -> AdversaryCombatant {
        switch stratumIndex {
        case 2: // Floor 3 boss
            return AdversaryCombatant(
                appellationText: "Shadow Warden",
                iconGlyph: "🧙",
                vitalityCeiling: 80,
                vitalityCurrent: 80,
                onslaughtPotency: 18,
                ducatsBounty: 80,
                isOverlord: true,
                stratumIndex: stratumIndex,
                overlordMechanic: .sigilProscription
            )
        case 4: // Floor 5 boss
            return AdversaryCombatant(
                appellationText: "Abyssal Sovereign",
                iconGlyph: "👹",
                vitalityCeiling: 120,
                vitalityCurrent: 120,
                onslaughtPotency: 25,
                ducatsBounty: 150,
                isOverlord: true,
                stratumIndex: stratumIndex,
                overlordMechanic: .mutableVulnerability
            )
        case 6: // Floor 7 boss
            return AdversaryCombatant(
                appellationText: "Lich Eternal",
                iconGlyph: "🧟",
                vitalityCeiling: 160,
                vitalityCurrent: 160,
                onslaughtPotency: 28,
                ducatsBounty: 200,
                isOverlord: true,
                stratumIndex: stratumIndex,
                overlordMechanic: .regeneration
            )
        case 8: // Floor 9 boss
            return AdversaryCombatant(
                appellationText: "Twin-Blade Archon",
                iconGlyph: "⚔️",
                vitalityCeiling: 200,
                vitalityCurrent: 200,
                onslaughtPotency: 32,
                ducatsBounty: 280,
                isOverlord: true,
                stratumIndex: stratumIndex,
                overlordMechanic: .dualStrike
            )
        case 9: // Floor 10 boss
            return AdversaryCombatant(
                appellationText: "Void Emperor",
                iconGlyph: "🐉",
                vitalityCeiling: 280,
                vitalityCurrent: 280,
                onslaughtPotency: 38,
                ducatsBounty: 500,
                isOverlord: true,
                stratumIndex: stratumIndex,
                overlordMechanic: .finalForm
            )
        case 11: // Floor 12 boss
            return AdversaryCombatant(
                appellationText: "Crimson Necrolord",
                iconGlyph: "🧛",
                vitalityCeiling: 340,
                vitalityCurrent: 340,
                onslaughtPotency: 42,
                ducatsBounty: 600,
                isOverlord: true,
                stratumIndex: stratumIndex,
                overlordMechanic: .sigilCorruption
            )
        case 13: // Floor 14 boss
            return AdversaryCombatant(
                appellationText: "Spectral Warlord",
                iconGlyph: "👻",
                vitalityCeiling: 400,
                vitalityCurrent: 400,
                onslaughtPotency: 46,
                ducatsBounty: 720,
                isOverlord: true,
                stratumIndex: stratumIndex,
                overlordMechanic: .phantomShield
            )
        case 15: // Floor 16 boss
            return AdversaryCombatant(
                appellationText: "Soul Harvester",
                iconGlyph: "💀",
                vitalityCeiling: 480,
                vitalityCurrent: 480,
                onslaughtPotency: 52,
                ducatsBounty: 850,
                isOverlord: true,
                stratumIndex: stratumIndex,
                overlordMechanic: .soulDrain
            )
        case 17: // Floor 18 boss
            return AdversaryCombatant(
                appellationText: "Chrono Devourer",
                iconGlyph: "⏳",
                vitalityCeiling: 560,
                vitalityCurrent: 560,
                onslaughtPotency: 58,
                ducatsBounty: 1000,
                isOverlord: true,
                stratumIndex: stratumIndex,
                overlordMechanic: .temporalShift
            )
        case 19: // Floor 20 final boss
            return AdversaryCombatant(
                appellationText: "Oblivion Incarnate",
                iconGlyph: "🌑",
                vitalityCeiling: 700,
                vitalityCurrent: 700,
                onslaughtPotency: 65,
                ducatsBounty: 1500,
                isOverlord: true,
                stratumIndex: stratumIndex,
                overlordMechanic: .apocalypse
            )
        default:
            return AdversaryCombatant(
                appellationText: "Dungeon Keeper",
                iconGlyph: "🗡️",
                vitalityCeiling: 50,
                vitalityCurrent: 50,
                onslaughtPotency: 12,
                ducatsBounty: 50,
                isOverlord: true,
                stratumIndex: stratumIndex,
                overlordMechanic: .none
            )
        }
    }

    // MARK: - Regular Monster Rosters

    private static func regularAdversaries(forStratum stratumIndex: Int) -> [AdversaryCombatant] {
        switch stratumIndex {
        case 0:
            return [
                AdversaryCombatant(appellationText: "Goblin Scout", iconGlyph: "👺",
                    vitalityCeiling: 20, vitalityCurrent: 20, onslaughtPotency: 8,
                    ducatsBounty: 10, isOverlord: false, stratumIndex: 0, overlordMechanic: .none),
                AdversaryCombatant(appellationText: "Cave Rat", iconGlyph: "🐀",
                    vitalityCeiling: 15, vitalityCurrent: 15, onslaughtPotency: 5,
                    ducatsBounty: 8, isOverlord: false, stratumIndex: 0, overlordMechanic: .none),
            ]
        case 1:
            return [
                AdversaryCombatant(appellationText: "Skeleton Warrior", iconGlyph: "💀",
                    vitalityCeiling: 30, vitalityCurrent: 30, onslaughtPotency: 12,
                    ducatsBounty: 15, isOverlord: false, stratumIndex: 1, overlordMechanic: .none),
                AdversaryCombatant(appellationText: "Dark Slime", iconGlyph: "🟣",
                    vitalityCeiling: 25, vitalityCurrent: 25, onslaughtPotency: 10,
                    ducatsBounty: 12, isOverlord: false, stratumIndex: 1, overlordMechanic: .none),
            ]
        case 2:
            return [
                AdversaryCombatant(appellationText: "Orc Brute", iconGlyph: "👹",
                    vitalityCeiling: 40, vitalityCurrent: 40, onslaughtPotency: 15,
                    ducatsBounty: 20, isOverlord: false, stratumIndex: 2, overlordMechanic: .none),
            ]
        case 3:
            return [
                AdversaryCombatant(appellationText: "Wraith", iconGlyph: "👻",
                    vitalityCeiling: 50, vitalityCurrent: 50, onslaughtPotency: 18,
                    ducatsBounty: 25, isOverlord: false, stratumIndex: 3, overlordMechanic: .none),
                AdversaryCombatant(appellationText: "Stone Golem", iconGlyph: "🗿",
                    vitalityCeiling: 60, vitalityCurrent: 60, onslaughtPotency: 14,
                    ducatsBounty: 30, isOverlord: false, stratumIndex: 3, overlordMechanic: .none),
            ]
        case 4:
            return [
                AdversaryCombatant(appellationText: "Demon Knight", iconGlyph: "😈",
                    vitalityCeiling: 70, vitalityCurrent: 70, onslaughtPotency: 22,
                    ducatsBounty: 35, isOverlord: false, stratumIndex: 4, overlordMechanic: .none),
            ]
        case 5:
            return [
                AdversaryCombatant(appellationText: "Frost Revenant", iconGlyph: "🥶",
                    vitalityCeiling: 80, vitalityCurrent: 80, onslaughtPotency: 24,
                    ducatsBounty: 40, isOverlord: false, stratumIndex: 5, overlordMechanic: .none),
                AdversaryCombatant(appellationText: "Venomous Hydra", iconGlyph: "🐍",
                    vitalityCeiling: 75, vitalityCurrent: 75, onslaughtPotency: 26,
                    ducatsBounty: 38, isOverlord: false, stratumIndex: 5, overlordMechanic: .none),
            ]
        case 6:
            return [
                AdversaryCombatant(appellationText: "Bone Colossus", iconGlyph: "🦴",
                    vitalityCeiling: 95, vitalityCurrent: 95, onslaughtPotency: 26,
                    ducatsBounty: 45, isOverlord: false, stratumIndex: 6, overlordMechanic: .none),
                AdversaryCombatant(appellationText: "Phantom Assassin", iconGlyph: "🥷",
                    vitalityCeiling: 65, vitalityCurrent: 65, onslaughtPotency: 32,
                    ducatsBounty: 48, isOverlord: false, stratumIndex: 6, overlordMechanic: .none),
            ]
        case 7:
            return [
                AdversaryCombatant(appellationText: "Infernal Djinn", iconGlyph: "🧞",
                    vitalityCeiling: 110, vitalityCurrent: 110, onslaughtPotency: 30,
                    ducatsBounty: 55, isOverlord: false, stratumIndex: 7, overlordMechanic: .none),
                AdversaryCombatant(appellationText: "Magma Wyrm", iconGlyph: "🔥",
                    vitalityCeiling: 100, vitalityCurrent: 100, onslaughtPotency: 28,
                    ducatsBounty: 50, isOverlord: false, stratumIndex: 7, overlordMechanic: .none),
            ]
        case 8:
            return [
                AdversaryCombatant(appellationText: "Void Stalker", iconGlyph: "👾",
                    vitalityCeiling: 130, vitalityCurrent: 130, onslaughtPotency: 34,
                    ducatsBounty: 65, isOverlord: false, stratumIndex: 8, overlordMechanic: .none),
                AdversaryCombatant(appellationText: "Chaos Sentinel", iconGlyph: "🤖",
                    vitalityCeiling: 120, vitalityCurrent: 120, onslaughtPotency: 30,
                    ducatsBounty: 60, isOverlord: false, stratumIndex: 8, overlordMechanic: .none),
            ]
        case 9:
            return [
                AdversaryCombatant(appellationText: "Abyssal Harbinger", iconGlyph: "👿",
                    vitalityCeiling: 150, vitalityCurrent: 150, onslaughtPotency: 36,
                    ducatsBounty: 80, isOverlord: false, stratumIndex: 9, overlordMechanic: .none),
                AdversaryCombatant(appellationText: "Doom Reaver", iconGlyph: "💀",
                    vitalityCeiling: 140, vitalityCurrent: 140, onslaughtPotency: 38,
                    ducatsBounty: 75, isOverlord: false, stratumIndex: 9, overlordMechanic: .none),
            ]
        case 10:
            return [
                AdversaryCombatant(appellationText: "Nether Fiend", iconGlyph: "😈",
                    vitalityCeiling: 170, vitalityCurrent: 170, onslaughtPotency: 40,
                    ducatsBounty: 90, isOverlord: false, stratumIndex: 10, overlordMechanic: .none),
                AdversaryCombatant(appellationText: "Cursed Paladin", iconGlyph: "🛡️",
                    vitalityCeiling: 160, vitalityCurrent: 160, onslaughtPotency: 36,
                    ducatsBounty: 85, isOverlord: false, stratumIndex: 10, overlordMechanic: .none),
            ]
        case 11:
            return [
                AdversaryCombatant(appellationText: "Blood Wraith", iconGlyph: "🩸",
                    vitalityCeiling: 190, vitalityCurrent: 190, onslaughtPotency: 42,
                    ducatsBounty: 100, isOverlord: false, stratumIndex: 11, overlordMechanic: .none),
                AdversaryCombatant(appellationText: "Crimson Gargoyle", iconGlyph: "🗿",
                    vitalityCeiling: 200, vitalityCurrent: 200, onslaughtPotency: 38,
                    ducatsBounty: 95, isOverlord: false, stratumIndex: 11, overlordMechanic: .none),
            ]
        case 12:
            return [
                AdversaryCombatant(appellationText: "Plague Bearer", iconGlyph: "🦠",
                    vitalityCeiling: 210, vitalityCurrent: 210, onslaughtPotency: 44,
                    ducatsBounty: 110, isOverlord: false, stratumIndex: 12, overlordMechanic: .none),
                AdversaryCombatant(appellationText: "Toxic Chimera", iconGlyph: "🐍",
                    vitalityCeiling: 220, vitalityCurrent: 220, onslaughtPotency: 40,
                    ducatsBounty: 105, isOverlord: false, stratumIndex: 12, overlordMechanic: .none),
            ]
        case 13:
            return [
                AdversaryCombatant(appellationText: "Ethereal Banshee", iconGlyph: "👻",
                    vitalityCeiling: 230, vitalityCurrent: 230, onslaughtPotency: 46,
                    ducatsBounty: 120, isOverlord: false, stratumIndex: 13, overlordMechanic: .none),
                AdversaryCombatant(appellationText: "Shadow Titan", iconGlyph: "🌑",
                    vitalityCeiling: 250, vitalityCurrent: 250, onslaughtPotency: 42,
                    ducatsBounty: 115, isOverlord: false, stratumIndex: 13, overlordMechanic: .none),
            ]
        case 14:
            return [
                AdversaryCombatant(appellationText: "Frost Lich", iconGlyph: "🥶",
                    vitalityCeiling: 260, vitalityCurrent: 260, onslaughtPotency: 48,
                    ducatsBounty: 130, isOverlord: false, stratumIndex: 14, overlordMechanic: .none),
                AdversaryCombatant(appellationText: "Crystal Golem", iconGlyph: "💎",
                    vitalityCeiling: 280, vitalityCurrent: 280, onslaughtPotency: 44,
                    ducatsBounty: 125, isOverlord: false, stratumIndex: 14, overlordMechanic: .none),
            ]
        case 15:
            return [
                AdversaryCombatant(appellationText: "Hellfire Drake", iconGlyph: "🔥",
                    vitalityCeiling: 300, vitalityCurrent: 300, onslaughtPotency: 52,
                    ducatsBounty: 145, isOverlord: false, stratumIndex: 15, overlordMechanic: .none),
                AdversaryCombatant(appellationText: "Molten Behemoth", iconGlyph: "🌋",
                    vitalityCeiling: 310, vitalityCurrent: 310, onslaughtPotency: 48,
                    ducatsBounty: 140, isOverlord: false, stratumIndex: 15, overlordMechanic: .none),
            ]
        case 16:
            return [
                AdversaryCombatant(appellationText: "Void Leviathan", iconGlyph: "🐙",
                    vitalityCeiling: 330, vitalityCurrent: 330, onslaughtPotency: 54,
                    ducatsBounty: 160, isOverlord: false, stratumIndex: 16, overlordMechanic: .none),
                AdversaryCombatant(appellationText: "Astral Devourer", iconGlyph: "🌀",
                    vitalityCeiling: 340, vitalityCurrent: 340, onslaughtPotency: 50,
                    ducatsBounty: 155, isOverlord: false, stratumIndex: 16, overlordMechanic: .none),
            ]
        case 17:
            return [
                AdversaryCombatant(appellationText: "Temporal Wraith", iconGlyph: "⏰",
                    vitalityCeiling: 360, vitalityCurrent: 360, onslaughtPotency: 56,
                    ducatsBounty: 175, isOverlord: false, stratumIndex: 17, overlordMechanic: .none),
                AdversaryCombatant(appellationText: "Chrono Specter", iconGlyph: "⌛",
                    vitalityCeiling: 370, vitalityCurrent: 370, onslaughtPotency: 52,
                    ducatsBounty: 170, isOverlord: false, stratumIndex: 17, overlordMechanic: .none),
            ]
        case 18:
            return [
                AdversaryCombatant(appellationText: "Oblivion Shade", iconGlyph: "🕳️",
                    vitalityCeiling: 400, vitalityCurrent: 400, onslaughtPotency: 60,
                    ducatsBounty: 195, isOverlord: false, stratumIndex: 18, overlordMechanic: .none),
                AdversaryCombatant(appellationText: "Entropy Warden", iconGlyph: "⚛️",
                    vitalityCeiling: 390, vitalityCurrent: 390, onslaughtPotency: 56,
                    ducatsBounty: 190, isOverlord: false, stratumIndex: 18, overlordMechanic: .none),
            ]
        case 19:
            return [
                AdversaryCombatant(appellationText: "Apocalypse Herald", iconGlyph: "☄️",
                    vitalityCeiling: 450, vitalityCurrent: 450, onslaughtPotency: 64,
                    ducatsBounty: 220, isOverlord: false, stratumIndex: 19, overlordMechanic: .none),
                AdversaryCombatant(appellationText: "World Ender", iconGlyph: "🌑",
                    vitalityCeiling: 460, vitalityCurrent: 460, onslaughtPotency: 60,
                    ducatsBounty: 210, isOverlord: false, stratumIndex: 19, overlordMechanic: .none),
            ]
        default:
            let scaledHP = 150 + (stratumIndex - 9) * 20
            let scaledAtk = 36 + (stratumIndex - 9) * 4
            let scaledGold = 80 + (stratumIndex - 9) * 10
            return [
                AdversaryCombatant(appellationText: "Abyssal Harbinger", iconGlyph: "👿",
                    vitalityCeiling: scaledHP, vitalityCurrent: scaledHP, onslaughtPotency: scaledAtk,
                    ducatsBounty: scaledGold, isOverlord: false, stratumIndex: stratumIndex, overlordMechanic: .none),
                AdversaryCombatant(appellationText: "Doom Reaver", iconGlyph: "💀",
                    vitalityCeiling: scaledHP, vitalityCurrent: scaledHP, onslaughtPotency: scaledAtk,
                    ducatsBounty: scaledGold, isOverlord: false, stratumIndex: stratumIndex, overlordMechanic: .none),
            ]
        }
    }
}
