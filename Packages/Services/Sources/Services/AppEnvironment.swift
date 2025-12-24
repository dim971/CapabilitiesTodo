//
//  AppEnvironment.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation
import Observation
import SwiftUI

@MainActor
@Observable
public final class AppEnvironment {
    public var api: TodoAPI
    public var auth: AuthClient
    public var router: Router

    public init(api: TodoAPI, auth: AuthClient, router: Router) {
        self.api = api
        self.auth = auth
        self.router = router
    }

    public static var live: AppEnvironment {
        AppEnvironment(api: .live, auth: .live, router: Router())
    }

    public static var mock: AppEnvironment {
        AppEnvironment(api: .mock, auth: .mock, router: Router())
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
