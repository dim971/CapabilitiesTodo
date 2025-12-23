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
final class AppEnvironment {
    var api: TodoAPI
    var router: Router

    init(api: TodoAPI, router: Router) {
        self.api = api
        self.router = router
    }

    static var live: AppEnvironment {
        AppEnvironment(api: .live, router: Router())
    }

    static var mock: AppEnvironment {
        AppEnvironment(api: .mock, router: Router())
    }
}

// MARK: - Environment Key

private struct AppEnvironmentKey: EnvironmentKey {
    @MainActor
    static let defaultValue: AppEnvironment = .mock
}

extension EnvironmentValues {
    var appEnvironment: AppEnvironment {
        get { self[AppEnvironmentKey.self] }
        set { self[AppEnvironmentKey.self] = newValue }
    }
}
