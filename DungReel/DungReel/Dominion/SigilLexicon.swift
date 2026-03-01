import Foundation

/// The six arcane symbols that appear on the cylindrium (reel)
enum SigilGlyph: String, CaseIterable {
    case claymore  = "⚔️"   // Sword — attack
    case aegis     = "🛡️"   // Shield — defense
    case carbuncle = "💎"   // Gem — gold
    case elixir    = "🧪"   // Potion — heal
    case memento   = "💀"   // Skull — trap/damage
    case asterism  = "⭐"   // Star — wild

    var appellationText: String {
        switch self {
        case .claymore:  return "Sword"
        case .aegis:     return "Shield"
        case .carbuncle: return "Gem"
        case .elixir:    return "Potion"
        case .memento:   return "Skull"
        case .asterism:  return "Star"
        }
    }

    /// Weighted probability for reel distribution
    var prevalenceWeight: Int {
        switch self {
        case .claymore:  return 25
        case .aegis:     return 20
        case .carbuncle: return 18
        case .elixir:    return 15
        case .memento:   return 15
        case .asterism:  return 7
        }
    }
}

/// The dominant category derived from a spin result
enum SigilDominance {
    case onslaught    // Sword-heavy
    case fortification // Shield/Potion-heavy
    case prosperity   // Gem-heavy
    case calamity     // Skull-heavy
    case equilibrium  // All different / no clear winner
    case transcendent // 3x Star
}

/// Result of evaluating the middle row of the cylindrium
struct CylindriumAdjudication {
    let trigram: [SigilGlyph]           // The 3 symbols in the middle row
    let concordanceCount: Int           // How many of the dominant glyph matched (2 or 3)
    let predominantGlyph: SigilGlyph?   // The most frequent glyph (nil if all different)
    let isTripleConcord: Bool           // True if all 3 match
    let mementoTally: Int               // Number of skulls in the result
    let dominance: SigilDominance       // Overall category

    /// Alias for isTripleConcord
    var isTrigram: Bool { isTripleConcord }

    /// Effective claymore (sword) count, treating asterisms as claymores in battle context
    var effectiveClaymoreCount: Int {
        let swords = trigram.filter { $0 == .claymore }.count
        let wilds = trigram.filter { $0 == .asterism }.count
        return swords + wilds
    }

    /// Effective aegis (shield) count, treating asterisms as shields in battle context
    var effectiveAegisCount: Int {
        let shields = trigram.filter { $0 == .aegis }.count
        let wilds = trigram.filter { $0 == .asterism }.count
        return shields + wilds
    }
}

/// Handles reel symbol generation and result adjudication
enum SigilLexicon {

    // MARK: - Weighted Random Generation

    /// Generate a single random sigil based on weighted probability
    static func conjurRandomGlyph(excluding proscribedGlyph: SigilGlyph? = nil) -> SigilGlyph {
        var candidates = SigilGlyph.allCases
        if let proscribed = proscribedGlyph {
            candidates.removeAll { $0 == proscribed }
        }
        let totalWeight = candidates.reduce(0) { $0 + $1.prevalenceWeight }
        var roll = Int.random(in: 0..<totalWeight)
        for glyph in candidates {
            roll -= glyph.prevalenceWeight
            if roll < 0 { return glyph }
        }
        return candidates.last!
    }

    /// Generate a full 3x3 grid of sigils (9 total, 3 columns x 3 rows)
    static func conjurFullGrid(excluding proscribedGlyph: SigilGlyph? = nil) -> [[SigilGlyph]] {
        return (0..<3).map { _ in
            (0..<3).map { _ in conjurRandomGlyph(excluding: proscribedGlyph) }
        }
    }

    // MARK: - Adjudication (Judgment)

    /// Evaluate the middle row (index 1 of each column) to produce a result
    static func adjudicateMiddleRow(grid: [[SigilGlyph]]) -> CylindriumAdjudication {
        let middleRow = grid.map { $0[1] }
        return adjudicateTrigram(middleRow)
    }

    /// Core judgment logic for 3 symbols
    static func adjudicateTrigram(_ trigram: [SigilGlyph]) -> CylindriumAdjudication {
        let mementoTally = trigram.filter { $0 == .memento }.count

        // Count occurrences of each glyph
        var tallyMap: [SigilGlyph: Int] = [:]
        for glyph in trigram {
            tallyMap[glyph, default: 0] += 1
        }

        // Find the most frequent glyph
        let sortedTally = tallyMap.sorted { $0.value > $1.value }
        let topGlyph = sortedTally.first!
        let concordanceCount = topGlyph.value
        let isTriple = concordanceCount == 3
        let predominant: SigilGlyph? = concordanceCount >= 2 ? topGlyph.key : nil

        // Determine dominance category
        let dominance: SigilDominance
        if isTriple && topGlyph.key == .asterism {
            dominance = .transcendent
        } else if let dominant = predominant {
            switch dominant {
            case .claymore:  dominance = .onslaught
            case .aegis, .elixir: dominance = .fortification
            case .carbuncle: dominance = .prosperity
            case .memento:   dominance = .calamity
            case .asterism:  dominance = .onslaught // 2x star treated as attack-leaning
            }
        } else {
            dominance = .equilibrium
        }

        return CylindriumAdjudication(
            trigram: trigram,
            concordanceCount: concordanceCount,
            predominantGlyph: predominant,
            isTripleConcord: isTriple,
            mementoTally: mementoTally,
            dominance: dominance
        )
    }
}
