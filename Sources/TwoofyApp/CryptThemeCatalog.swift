// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

import Foundation
import SwiftCoreGames

/// In-App Purchase product catalog for Twoofy seasonal worlds and bundles.
public struct CryptThemeProduct: Identifiable, Equatable, Sendable {
  public static let allWorldsBundleID = "com.sebastienrousseau.twoofy.bundle.allworlds"

  public let id: String
  public let world: GameWorldTheme?
  public let title: String
  public let subtitle: String
  public let priceUSD: String
  public let isFreeStarter: Bool
  public let unlocksAllWorlds: Bool

  public static let catalog: [CryptThemeProduct] = [
    CryptThemeProduct(
      id: "com.sebastienrousseau.twoofy.theme.tuxarctic",
      world: .tuxArctic,
      title: "Tux Arctic",
      subtitle: "Free 3D Linux Tux penguin starter world",
      priceUSD: "FREE",
      isFreeStarter: true,
      unlocksAllWorlds: false
    ),
    CryptThemeProduct(
      id: "com.sebastienrousseau.twoofy.theme.pumpkinraid",
      world: .pumpkinRaid,
      title: "Pumpkin Raid",
      subtitle: "3D Halloween Ghost, Ectoplasm Blade & Haunted Pumpkins",
      priceUSD: "$1.99",
      isFreeStarter: false,
      unlocksAllWorlds: false
    ),
    CryptThemeProduct(
      id: "com.sebastienrousseau.twoofy.theme.snowmandodge",
      world: .snowmanDodge,
      title: "Snowman Dodge",
      subtitle: "Winter Alpine Snowman, Snowballs & Frost Trail",
      priceUSD: "$1.99",
      isFreeStarter: false,
      unlocksAllWorlds: false
    ),
    CryptThemeProduct(
      id: "com.sebastienrousseau.twoofy.theme.uglyduckling",
      world: .uglyDuckling,
      title: "Ugly Duckling",
      subtitle: "Spring Meadow Duckling, Painted Eggs & Pond Ricochet",
      priceUSD: "$1.99",
      isFreeStarter: false,
      unlocksAllWorlds: false
    ),
    CryptThemeProduct(
      id: allWorldsBundleID,
      world: nil,
      title: "All-Worlds Master Pass",
      subtitle: "Unlocks Pumpkin Raid, Snowman Dodge & Ugly Duckling forever",
      priceUSD: "$3.99",
      isFreeStarter: false,
      unlocksAllWorlds: true
    ),
  ]

  public static func product(for world: GameWorldTheme) -> CryptThemeProduct? {
    catalog.first { $0.world == world }
  }
}
