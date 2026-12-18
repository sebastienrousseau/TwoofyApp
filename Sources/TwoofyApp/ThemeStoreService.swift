// SPDX-FileCopyrightText: 2026 Sebastien Rousseau
// SPDX-License-Identifier: Apache-2.0 OR MIT

import Combine
import Foundation
import SwiftCoreGames

#if canImport(StoreKit)
  import StoreKit
#endif

/// StoreKit 2 In-App Purchase manager for unlocking Twoofy seasonal worlds.
@MainActor
public final class ThemeStoreService: ObservableObject {
  @Published public private(set) var purchasedProductIDs: Set<String>
  @Published public private(set) var localizedPrices: [String: String] = [:]
  @Published public private(set) var isPurchasing = false
  @Published public var lastErrorMessage: String?

  private let defaults: UserDefaults
  private static let purchasedKey = "TwoofyApp.iap.purchased.v1"

  #if canImport(StoreKit)
    private var productsByID: [String: Product] = [:]
    private var updatesTask: Task<Void, Never>?
  #endif

  public init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
    let saved = defaults.stringArray(forKey: Self.purchasedKey) ?? []
    self.purchasedProductIDs = Set(saved)
    #if canImport(StoreKit)
      self.updatesTask = Task { [weak self] in
        await self?.listenForTransactions()
      }
      Task { [weak self] in
        await self?.loadProducts()
        await self?.refreshEntitlements()
      }
    #endif
  }

  deinit {
    #if canImport(StoreKit)
      updatesTask?.cancel()
    #endif
  }

  public func isWorldUnlocked(_ world: GameWorldTheme) -> Bool {
    if world.isFreeByDefault { return true }
    if purchasedProductIDs.contains(CryptThemeProduct.allWorldsBundleID) { return true }
    guard let product = CryptThemeProduct.product(for: world) else { return false }
    return purchasedProductIDs.contains(product.id)
  }

  public func displayPrice(for product: CryptThemeProduct) -> String {
    if product.isFreeStarter { return "FREE" }
    return localizedPrices[product.id] ?? product.priceUSD
  }

  public func loadProducts() async {
    #if canImport(StoreKit)
      let ids = CryptThemeProduct.catalog.filter { !$0.isFreeStarter }.map(\.id)
      do {
        let products = try await Product.products(for: ids)
        var map: [String: Product] = [:]
        var prices: [String: String] = [:]
        for product in products {
          map[product.id] = product
          prices[product.id] = product.displayPrice
        }
        productsByID = map
        localizedPrices = prices
      } catch {
        lastErrorMessage = error.localizedDescription
      }
    #endif
  }

  public func purchase(_ productID: String) async -> Bool {
    #if canImport(StoreKit)
      isPurchasing = true
      defer { isPurchasing = false }
      lastErrorMessage = nil
      if productsByID[productID] == nil {
        await loadProducts()
      }
      guard let product = productsByID[productID] else {
        lastErrorMessage = "App Store product unavailable yet. Try again shortly."
        return false
      }
      do {
        let result = try await product.purchase()
        switch result {
        case .success(let verification):
          let transaction = try checkVerified(verification)
          recordPurchase(transaction.productID)
          await transaction.finish()
          return true
        case .userCancelled, .pending:
          return false
        @unknown default:
          return false
        }
      } catch {
        lastErrorMessage = error.localizedDescription
        return false
      }
    #else
      return false
    #endif
  }

  public func restorePurchases() async {
    #if canImport(StoreKit)
      do {
        try await AppStore.sync()
        await refreshEntitlements()
      } catch {
        lastErrorMessage = error.localizedDescription
      }
    #endif
  }

  public func refreshEntitlements() async {
    #if canImport(StoreKit)
      var active: Set<String> = []
      for await result in Transaction.currentEntitlements {
        if let transaction = try? checkVerified(result), transaction.revocationDate == nil {
          active.insert(transaction.productID)
        }
      }
      if !active.isEmpty {
        purchasedProductIDs.formUnion(active)
        defaults.set(Array(purchasedProductIDs).sorted(), forKey: Self.purchasedKey)
      }
    #endif
  }

  private func recordPurchase(_ productID: String) {
    purchasedProductIDs.insert(productID)
    defaults.set(Array(purchasedProductIDs).sorted(), forKey: Self.purchasedKey)
  }

  #if canImport(StoreKit)
    private func listenForTransactions() async {
      for await result in Transaction.updates {
        if let transaction = try? checkVerified(result) {
          recordPurchase(transaction.productID)
          await transaction.finish()
        }
      }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
      switch result {
      case .verified(let safe): return safe
      case .unverified(_, let error): throw error
      }
    }
  #endif
}
