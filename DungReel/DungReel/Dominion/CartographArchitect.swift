import Foundation

/// Types of dungeon map nodes
enum NexusArchetype: String {
    case skirmish   // Battle encounter
    case trove      // Treasure chest
    case emporium   // Shop
    case respite    // Rest/heal
    case overlord   // Boss fight
    case ingress    // Floor entrance
    case egress     // Floor exit
}

/// A single node on the dungeon map
class CartographNexus {
    let identifier: String
    let archetype: NexusArchetype
    var egressRoutes: [(label: String, destination: CartographNexus)] = []
    var isTraversed: Bool = false

    init(identifier: String, archetype: NexusArchetype) {
        self.identifier = identifier
        self.archetype = archetype
    }

    var iconGlyph: String {
        switch archetype {
        case .skirmish: return "⚔️"
        case .trove:    return "🎁"
        case .emporium: return "🏪"
        case .respite:  return "🏕️"
        case .overlord: return "👑"
        case .ingress:  return "🚪"
        case .egress:   return "🔽"
        }
    }
}

/// A single floor of the dungeon
class StratumBlueprint {
    let stratumIndex: Int
    let ingressNexus: CartographNexus
    var allNexuses: [CartographNexus] = []

    init(stratumIndex: Int, ingressNexus: CartographNexus) {
        self.stratumIndex = stratumIndex
        self.ingressNexus = ingressNexus
        self.allNexuses = [ingressNexus]
    }
}

/// Generates procedural dungeon maps
enum CartographArchitect {

    /// Generate a complete 20-floor dungeon
    static func fabricateExpeditionMap() -> [StratumBlueprint] {
        return (0..<20).map { fabricateStratum(index: $0) }
    }

    /// Generate a single floor with branching paths
    static func fabricateStratum(index: Int) -> StratumBlueprint {
        let ingress = CartographNexus(identifier: "s\(index)_ingress", archetype: .ingress)
        let stratum = StratumBlueprint(stratumIndex: index, ingressNexus: ingress)

        // Floor layout varies by depth
        switch index {
        case 0:
            // Floor 1: Simple — battle → branch(treasure/shop) → exit
            let battle1 = CartographNexus(identifier: "s0_skirmish1", archetype: .skirmish)
            let trove1 = CartographNexus(identifier: "s0_trove1", archetype: .trove)
            let emporium1 = CartographNexus(identifier: "s0_emporium1", archetype: .emporium)
            let egress = CartographNexus(identifier: "s0_egress", archetype: .egress)

            ingress.egressRoutes = [("Forward", battle1)]
            battle1.egressRoutes = [("Left", trove1), ("Right", emporium1)]
            trove1.egressRoutes = [("Exit", egress)]
            emporium1.egressRoutes = [("Exit", egress)]

            stratum.allNexuses += [battle1, trove1, emporium1, egress]

        case 1:
            // Floor 2: battle → branch(battle/treasure) → exit
            let battle1 = CartographNexus(identifier: "s1_skirmish1", archetype: .skirmish)
            let battle2 = CartographNexus(identifier: "s1_skirmish2", archetype: .skirmish)
            let trove1 = CartographNexus(identifier: "s1_trove1", archetype: .trove)
            let egress = CartographNexus(identifier: "s1_egress", archetype: .egress)

            ingress.egressRoutes = [("Forward", battle1)]
            battle1.egressRoutes = [("Danger", battle2), ("Safe", trove1)]
            battle2.egressRoutes = [("Exit", egress)]
            trove1.egressRoutes = [("Exit", egress)]

            stratum.allNexuses += [battle1, battle2, trove1, egress]

        case 2:
            // Floor 3: battle → rest → boss
            let battle1 = CartographNexus(identifier: "s2_skirmish1", archetype: .skirmish)
            let respite1 = CartographNexus(identifier: "s2_respite1", archetype: .respite)
            let emporium1 = CartographNexus(identifier: "s2_emporium1", archetype: .emporium)
            let overlord1 = CartographNexus(identifier: "s2_overlord1", archetype: .overlord)
            let egress = CartographNexus(identifier: "s2_egress", archetype: .egress)

            ingress.egressRoutes = [("Forward", battle1)]
            battle1.egressRoutes = [("Rest", respite1), ("Shop", emporium1)]
            respite1.egressRoutes = [("Boss", overlord1)]
            emporium1.egressRoutes = [("Boss", overlord1)]
            overlord1.egressRoutes = [("Exit", egress)]

            stratum.allNexuses += [battle1, respite1, emporium1, overlord1, egress]

        case 3:
            // Floor 4: battle → battle → branch(treasure/rest) → exit
            let battle1 = CartographNexus(identifier: "s3_skirmish1", archetype: .skirmish)
            let battle2 = CartographNexus(identifier: "s3_skirmish2", archetype: .skirmish)
            let trove1 = CartographNexus(identifier: "s3_trove1", archetype: .trove)
            let respite1 = CartographNexus(identifier: "s3_respite1", archetype: .respite)
            let egress = CartographNexus(identifier: "s3_egress", archetype: .egress)

            ingress.egressRoutes = [("Forward", battle1)]
            battle1.egressRoutes = [("Forward", battle2)]
            battle2.egressRoutes = [("Loot", trove1), ("Rest", respite1)]
            trove1.egressRoutes = [("Exit", egress)]
            respite1.egressRoutes = [("Exit", egress)]

            stratum.allNexuses += [battle1, battle2, trove1, respite1, egress]

        case 4:
            // Floor 5: battle → shop → battle → boss → exit
            let battle1 = CartographNexus(identifier: "s4_skirmish1", archetype: .skirmish)
            let emporium1 = CartographNexus(identifier: "s4_emporium1", archetype: .emporium)
            let battle2 = CartographNexus(identifier: "s4_skirmish2", archetype: .skirmish)
            let overlord1 = CartographNexus(identifier: "s4_overlord1", archetype: .overlord)
            let egress = CartographNexus(identifier: "s4_egress", archetype: .egress)

            ingress.egressRoutes = [("Forward", battle1)]
            battle1.egressRoutes = [("Shop", emporium1), ("Fight", battle2)]
            emporium1.egressRoutes = [("Boss", overlord1)]
            battle2.egressRoutes = [("Boss", overlord1)]
            overlord1.egressRoutes = [("Exit", egress)]

            stratum.allNexuses += [battle1, emporium1, battle2, overlord1, egress]

        case 5:
            // Floor 6: battle → branch(battle/treasure) → battle → exit
            let battle1 = CartographNexus(identifier: "s5_skirmish1", archetype: .skirmish)
            let battle2 = CartographNexus(identifier: "s5_skirmish2", archetype: .skirmish)
            let trove1 = CartographNexus(identifier: "s5_trove1", archetype: .trove)
            let battle3 = CartographNexus(identifier: "s5_skirmish3", archetype: .skirmish)
            let egress = CartographNexus(identifier: "s5_egress", archetype: .egress)

            ingress.egressRoutes = [("Forward", battle1)]
            battle1.egressRoutes = [("Danger", battle2), ("Loot", trove1)]
            battle2.egressRoutes = [("Forward", battle3)]
            trove1.egressRoutes = [("Forward", battle3)]
            battle3.egressRoutes = [("Exit", egress)]

            stratum.allNexuses += [battle1, battle2, trove1, battle3, egress]

        case 6:
            // Floor 7: battle → rest → battle → boss → exit
            let battle1 = CartographNexus(identifier: "s6_skirmish1", archetype: .skirmish)
            let respite1 = CartographNexus(identifier: "s6_respite1", archetype: .respite)
            let emporium1 = CartographNexus(identifier: "s6_emporium1", archetype: .emporium)
            let battle2 = CartographNexus(identifier: "s6_skirmish2", archetype: .skirmish)
            let overlord1 = CartographNexus(identifier: "s6_overlord1", archetype: .overlord)
            let egress = CartographNexus(identifier: "s6_egress", archetype: .egress)

            ingress.egressRoutes = [("Forward", battle1)]
            battle1.egressRoutes = [("Rest", respite1), ("Shop", emporium1)]
            respite1.egressRoutes = [("Forward", battle2)]
            emporium1.egressRoutes = [("Forward", battle2)]
            battle2.egressRoutes = [("Boss", overlord1)]
            overlord1.egressRoutes = [("Exit", egress)]

            stratum.allNexuses += [battle1, respite1, emporium1, battle2, overlord1, egress]

        case 7:
            // Floor 8: battle → battle → branch(shop/rest) → battle → exit
            let battle1 = CartographNexus(identifier: "s7_skirmish1", archetype: .skirmish)
            let battle2 = CartographNexus(identifier: "s7_skirmish2", archetype: .skirmish)
            let emporium1 = CartographNexus(identifier: "s7_emporium1", archetype: .emporium)
            let respite1 = CartographNexus(identifier: "s7_respite1", archetype: .respite)
            let battle3 = CartographNexus(identifier: "s7_skirmish3", archetype: .skirmish)
            let egress = CartographNexus(identifier: "s7_egress", archetype: .egress)

            ingress.egressRoutes = [("Forward", battle1)]
            battle1.egressRoutes = [("Forward", battle2)]
            battle2.egressRoutes = [("Shop", emporium1), ("Rest", respite1)]
            emporium1.egressRoutes = [("Forward", battle3)]
            respite1.egressRoutes = [("Forward", battle3)]
            battle3.egressRoutes = [("Exit", egress)]

            stratum.allNexuses += [battle1, battle2, emporium1, respite1, battle3, egress]

        case 8:
            // Floor 9: battle → treasure → battle → rest → boss → exit
            let battle1 = CartographNexus(identifier: "s8_skirmish1", archetype: .skirmish)
            let trove1 = CartographNexus(identifier: "s8_trove1", archetype: .trove)
            let battle2 = CartographNexus(identifier: "s8_skirmish2", archetype: .skirmish)
            let respite1 = CartographNexus(identifier: "s8_respite1", archetype: .respite)
            let overlord1 = CartographNexus(identifier: "s8_overlord1", archetype: .overlord)
            let egress = CartographNexus(identifier: "s8_egress", archetype: .egress)

            ingress.egressRoutes = [("Forward", battle1)]
            battle1.egressRoutes = [("Loot", trove1), ("Fight", battle2)]
            trove1.egressRoutes = [("Forward", battle2)]
            battle2.egressRoutes = [("Rest", respite1)]
            respite1.egressRoutes = [("Boss", overlord1)]
            overlord1.egressRoutes = [("Exit", egress)]

            stratum.allNexuses += [battle1, trove1, battle2, respite1, overlord1, egress]

        case 9:
            // Floor 10: battle → shop → battle → battle → boss → exit
            let battle1 = CartographNexus(identifier: "s9_skirmish1", archetype: .skirmish)
            let emporium1 = CartographNexus(identifier: "s9_emporium1", archetype: .emporium)
            let respite1 = CartographNexus(identifier: "s9_respite1", archetype: .respite)
            let battle2 = CartographNexus(identifier: "s9_skirmish2", archetype: .skirmish)
            let battle3 = CartographNexus(identifier: "s9_skirmish3", archetype: .skirmish)
            let overlord1 = CartographNexus(identifier: "s9_overlord1", archetype: .overlord)
            let egress = CartographNexus(identifier: "s9_egress", archetype: .egress)

            ingress.egressRoutes = [("Forward", battle1)]
            battle1.egressRoutes = [("Shop", emporium1), ("Rest", respite1)]
            emporium1.egressRoutes = [("Forward", battle2)]
            respite1.egressRoutes = [("Forward", battle2)]
            battle2.egressRoutes = [("Forward", battle3)]
            battle3.egressRoutes = [("Boss", overlord1)]
            overlord1.egressRoutes = [("Exit", egress)]

            stratum.allNexuses += [battle1, emporium1, respite1, battle2, battle3, overlord1, egress]

        case 10:
            // Floor 11: battle → branch(battle/treasure) → battle → exit
            let battle1 = CartographNexus(identifier: "s10_skirmish1", archetype: .skirmish)
            let battle2 = CartographNexus(identifier: "s10_skirmish2", archetype: .skirmish)
            let trove1 = CartographNexus(identifier: "s10_trove1", archetype: .trove)
            let battle3 = CartographNexus(identifier: "s10_skirmish3", archetype: .skirmish)
            let egress = CartographNexus(identifier: "s10_egress", archetype: .egress)

            ingress.egressRoutes = [("Forward", battle1)]
            battle1.egressRoutes = [("Danger", battle2), ("Loot", trove1)]
            battle2.egressRoutes = [("Forward", battle3)]
            trove1.egressRoutes = [("Forward", battle3)]
            battle3.egressRoutes = [("Exit", egress)]

            stratum.allNexuses += [battle1, battle2, trove1, battle3, egress]

        case 11:
            // Floor 12: battle → rest → battle → boss → exit
            let battle1 = CartographNexus(identifier: "s11_skirmish1", archetype: .skirmish)
            let respite1 = CartographNexus(identifier: "s11_respite1", archetype: .respite)
            let battle2 = CartographNexus(identifier: "s11_skirmish2", archetype: .skirmish)
            let overlord1 = CartographNexus(identifier: "s11_overlord1", archetype: .overlord)
            let egress = CartographNexus(identifier: "s11_egress", archetype: .egress)

            ingress.egressRoutes = [("Forward", battle1)]
            battle1.egressRoutes = [("Rest", respite1)]
            respite1.egressRoutes = [("Forward", battle2)]
            battle2.egressRoutes = [("Boss", overlord1)]
            overlord1.egressRoutes = [("Exit", egress)]

            stratum.allNexuses += [battle1, respite1, battle2, overlord1, egress]

        case 12:
            // Floor 13: battle → battle → branch(shop/treasure) → battle → exit
            let battle1 = CartographNexus(identifier: "s12_skirmish1", archetype: .skirmish)
            let battle2 = CartographNexus(identifier: "s12_skirmish2", archetype: .skirmish)
            let emporium1 = CartographNexus(identifier: "s12_emporium1", archetype: .emporium)
            let trove1 = CartographNexus(identifier: "s12_trove1", archetype: .trove)
            let battle3 = CartographNexus(identifier: "s12_skirmish3", archetype: .skirmish)
            let egress = CartographNexus(identifier: "s12_egress", archetype: .egress)

            ingress.egressRoutes = [("Forward", battle1)]
            battle1.egressRoutes = [("Forward", battle2)]
            battle2.egressRoutes = [("Shop", emporium1), ("Loot", trove1)]
            emporium1.egressRoutes = [("Forward", battle3)]
            trove1.egressRoutes = [("Forward", battle3)]
            battle3.egressRoutes = [("Exit", egress)]

            stratum.allNexuses += [battle1, battle2, emporium1, trove1, battle3, egress]

        case 13:
            // Floor 14: battle → shop → battle → rest → boss → exit
            let battle1 = CartographNexus(identifier: "s13_skirmish1", archetype: .skirmish)
            let emporium1 = CartographNexus(identifier: "s13_emporium1", archetype: .emporium)
            let battle2 = CartographNexus(identifier: "s13_skirmish2", archetype: .skirmish)
            let respite1 = CartographNexus(identifier: "s13_respite1", archetype: .respite)
            let overlord1 = CartographNexus(identifier: "s13_overlord1", archetype: .overlord)
            let egress = CartographNexus(identifier: "s13_egress", archetype: .egress)

            ingress.egressRoutes = [("Forward", battle1)]
            battle1.egressRoutes = [("Shop", emporium1), ("Fight", battle2)]
            emporium1.egressRoutes = [("Forward", battle2)]
            battle2.egressRoutes = [("Rest", respite1)]
            respite1.egressRoutes = [("Boss", overlord1)]
            overlord1.egressRoutes = [("Exit", egress)]

            stratum.allNexuses += [battle1, emporium1, battle2, respite1, overlord1, egress]

        case 14:
            // Floor 15: battle → battle → branch(rest/treasure) → battle → exit
            let battle1 = CartographNexus(identifier: "s14_skirmish1", archetype: .skirmish)
            let battle2 = CartographNexus(identifier: "s14_skirmish2", archetype: .skirmish)
            let respite1 = CartographNexus(identifier: "s14_respite1", archetype: .respite)
            let trove1 = CartographNexus(identifier: "s14_trove1", archetype: .trove)
            let battle3 = CartographNexus(identifier: "s14_skirmish3", archetype: .skirmish)
            let egress = CartographNexus(identifier: "s14_egress", archetype: .egress)

            ingress.egressRoutes = [("Forward", battle1)]
            battle1.egressRoutes = [("Forward", battle2)]
            battle2.egressRoutes = [("Rest", respite1), ("Loot", trove1)]
            respite1.egressRoutes = [("Forward", battle3)]
            trove1.egressRoutes = [("Forward", battle3)]
            battle3.egressRoutes = [("Exit", egress)]

            stratum.allNexuses += [battle1, battle2, respite1, trove1, battle3, egress]

        case 15:
            // Floor 16: battle → rest → battle → shop → boss → exit
            let battle1 = CartographNexus(identifier: "s15_skirmish1", archetype: .skirmish)
            let respite1 = CartographNexus(identifier: "s15_respite1", archetype: .respite)
            let battle2 = CartographNexus(identifier: "s15_skirmish2", archetype: .skirmish)
            let emporium1 = CartographNexus(identifier: "s15_emporium1", archetype: .emporium)
            let overlord1 = CartographNexus(identifier: "s15_overlord1", archetype: .overlord)
            let egress = CartographNexus(identifier: "s15_egress", archetype: .egress)

            ingress.egressRoutes = [("Forward", battle1)]
            battle1.egressRoutes = [("Rest", respite1)]
            respite1.egressRoutes = [("Forward", battle2)]
            battle2.egressRoutes = [("Shop", emporium1), ("Boss", overlord1)]
            emporium1.egressRoutes = [("Boss", overlord1)]
            overlord1.egressRoutes = [("Exit", egress)]

            stratum.allNexuses += [battle1, respite1, battle2, emporium1, overlord1, egress]

        case 16:
            // Floor 17: battle → battle → battle → branch(rest/shop) → exit
            let battle1 = CartographNexus(identifier: "s16_skirmish1", archetype: .skirmish)
            let battle2 = CartographNexus(identifier: "s16_skirmish2", archetype: .skirmish)
            let battle3 = CartographNexus(identifier: "s16_skirmish3", archetype: .skirmish)
            let respite1 = CartographNexus(identifier: "s16_respite1", archetype: .respite)
            let emporium1 = CartographNexus(identifier: "s16_emporium1", archetype: .emporium)
            let egress = CartographNexus(identifier: "s16_egress", archetype: .egress)

            ingress.egressRoutes = [("Forward", battle1)]
            battle1.egressRoutes = [("Forward", battle2)]
            battle2.egressRoutes = [("Forward", battle3)]
            battle3.egressRoutes = [("Rest", respite1), ("Shop", emporium1)]
            respite1.egressRoutes = [("Exit", egress)]
            emporium1.egressRoutes = [("Exit", egress)]

            stratum.allNexuses += [battle1, battle2, battle3, respite1, emporium1, egress]

        case 17:
            // Floor 18: battle → treasure → battle → battle → boss → exit
            let battle1 = CartographNexus(identifier: "s17_skirmish1", archetype: .skirmish)
            let trove1 = CartographNexus(identifier: "s17_trove1", archetype: .trove)
            let battle2 = CartographNexus(identifier: "s17_skirmish2", archetype: .skirmish)
            let battle3 = CartographNexus(identifier: "s17_skirmish3", archetype: .skirmish)
            let overlord1 = CartographNexus(identifier: "s17_overlord1", archetype: .overlord)
            let egress = CartographNexus(identifier: "s17_egress", archetype: .egress)

            ingress.egressRoutes = [("Forward", battle1)]
            battle1.egressRoutes = [("Loot", trove1), ("Fight", battle2)]
            trove1.egressRoutes = [("Forward", battle2)]
            battle2.egressRoutes = [("Forward", battle3)]
            battle3.egressRoutes = [("Boss", overlord1)]
            overlord1.egressRoutes = [("Exit", egress)]

            stratum.allNexuses += [battle1, trove1, battle2, battle3, overlord1, egress]

        case 18:
            // Floor 19: battle → battle → rest → battle → battle → exit
            let battle1 = CartographNexus(identifier: "s18_skirmish1", archetype: .skirmish)
            let battle2 = CartographNexus(identifier: "s18_skirmish2", archetype: .skirmish)
            let respite1 = CartographNexus(identifier: "s18_respite1", archetype: .respite)
            let battle3 = CartographNexus(identifier: "s18_skirmish3", archetype: .skirmish)
            let battle4 = CartographNexus(identifier: "s18_skirmish4", archetype: .skirmish)
            let egress = CartographNexus(identifier: "s18_egress", archetype: .egress)

            ingress.egressRoutes = [("Forward", battle1)]
            battle1.egressRoutes = [("Forward", battle2)]
            battle2.egressRoutes = [("Rest", respite1)]
            respite1.egressRoutes = [("Forward", battle3)]
            battle3.egressRoutes = [("Forward", battle4)]
            battle4.egressRoutes = [("Exit", egress)]

            stratum.allNexuses += [battle1, battle2, respite1, battle3, battle4, egress]

        case 19:
            // Floor 20 (Final): battle → shop → battle → rest → battle → battle → final boss → exit
            let battle1 = CartographNexus(identifier: "s19_skirmish1", archetype: .skirmish)
            let emporium1 = CartographNexus(identifier: "s19_emporium1", archetype: .emporium)
            let battle2 = CartographNexus(identifier: "s19_skirmish2", archetype: .skirmish)
            let respite1 = CartographNexus(identifier: "s19_respite1", archetype: .respite)
            let battle3 = CartographNexus(identifier: "s19_skirmish3", archetype: .skirmish)
            let battle4 = CartographNexus(identifier: "s19_skirmish4", archetype: .skirmish)
            let overlord1 = CartographNexus(identifier: "s19_overlord1", archetype: .overlord)
            let egress = CartographNexus(identifier: "s19_egress", archetype: .egress)

            ingress.egressRoutes = [("Forward", battle1)]
            battle1.egressRoutes = [("Shop", emporium1), ("Fight", battle2)]
            emporium1.egressRoutes = [("Forward", battle2)]
            battle2.egressRoutes = [("Rest", respite1)]
            respite1.egressRoutes = [("Forward", battle3)]
            battle3.egressRoutes = [("Forward", battle4)]
            battle4.egressRoutes = [("Final Boss", overlord1)]
            overlord1.egressRoutes = [("Exit", egress)]

            stratum.allNexuses += [battle1, emporium1, battle2, respite1, battle3, battle4, overlord1, egress]

        default:
            // Fallback: reuse generic layout
            let battle1 = CartographNexus(identifier: "s\(index)_skirmish1", archetype: .skirmish)
            let battle2 = CartographNexus(identifier: "s\(index)_skirmish2", archetype: .skirmish)
            let overlord1 = CartographNexus(identifier: "s\(index)_overlord1", archetype: .overlord)
            let egress = CartographNexus(identifier: "s\(index)_egress", archetype: .egress)

            ingress.egressRoutes = [("Forward", battle1)]
            battle1.egressRoutes = [("Forward", battle2)]
            battle2.egressRoutes = [("Boss", overlord1)]
            overlord1.egressRoutes = [("Exit", egress)]

            stratum.allNexuses += [battle1, battle2, overlord1, egress]
        }

        return stratum
    }

    /// Determine which branch to take based on spin dominance
    static func arbitratePathSelection(
        from nexus: CartographNexus,
        dominance: SigilDominance
    ) -> CartographNexus {
        let routes = nexus.egressRoutes
        guard routes.count > 1 else {
            return routes.first?.destination ?? nexus
        }

        // If only 2 branches, pick based on dominance
        switch dominance {
        case .onslaught:
            // Prefer battle/dangerous path (first route by convention)
            return routes[0].destination
        case .fortification:
            // Prefer safe path (rest/shop — last route)
            return routes[routes.count - 1].destination
        case .prosperity:
            // Prefer treasure path — look for trove, else last route
            if let troveRoute = routes.first(where: { $0.destination.archetype == .trove }) {
                return troveRoute.destination
            }
            return routes[routes.count - 1].destination
        case .calamity:
            // Skull-heavy: random (bad luck)
            return routes.randomElement()!.destination
        case .equilibrium:
            return routes.randomElement()!.destination
        case .transcendent:
            // 3x star: player chooses the best path (first route = high reward)
            return routes[0].destination
        }
    }
}
