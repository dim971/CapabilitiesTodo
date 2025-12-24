//
//  AppEnvironment.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation
import Observation
import SwiftUI
import KeychainStore

@MainActor
@Observable
public final class AppEnvironment {
    public var api: TodoAPI
    public var auth: AuthClient
    public var router: Router
    public let keychain: KeychainStore

    public init(
        api: TodoAPI,
        auth: AuthClient,
        router: Router,
        keychain: KeychainStore
    ) {
        self.api = api
        self.auth = auth
        self.router = router
        self.keychain = keychain
    }

    public static var live: AppEnvironment {
        AppEnvironment(
            api: .live,
            auth: .live,
            router: Router(),
            keychain: KeychainStore()
        )
    }

    public static var mock: AppEnvironment {
        AppEnvironment(
            api: .mock,
            auth: .mock,
            router: Router(),
            keychain: KeychainStore(service: "com.capabilitiestodo.mock")
        )
    }
}

// MARK: - Environment Key

private struct AppEnvironmentKey: EnvironmentKey {
    @MainActor
    static let defaultValue: AppEnvironment = .mock
}

public extension EnvironmentValues {
    var appEnvironment: AppEnvironment {
        get { self[AppEnvironmentKey.self] }
        set { self[AppEnvironmentKey.self] = newValue }
    }
}
