//
//  AppEnvironment.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation
import SwiftUI
import KeychainStore

public struct AppEnvironment: Sendable {
    public let api: TodoAPI
    public let auth: AuthClient
    public let keychain: KeychainStore

    public init(
        api: TodoAPI,
        auth: AuthClient,
        keychain: KeychainStore
    ) {
        self.api = api
        self.auth = auth
        self.keychain = keychain
    }

    public static let live: AppEnvironment = AppEnvironment(
        api: .live,
        auth: .live,
        keychain: KeychainStore()
    )

    public static let mock: AppEnvironment = AppEnvironment(
        api: .mock,
        auth: .mock,
        keychain: KeychainStore(service: "com.capabilitiestodo.mock")
    )
}

// MARK: - Environment Key

private struct AppEnvironmentKey: EnvironmentKey {
    static let defaultValue: AppEnvironment = .mock
}

public extension EnvironmentValues {
    var appEnvironment: AppEnvironment {
        get { self[AppEnvironmentKey.self] }
        set { self[AppEnvironmentKey.self] = newValue }
    }
}
